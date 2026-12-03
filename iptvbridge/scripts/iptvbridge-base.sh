#!/bin/sh
# IPTV 单线桥 - 核心脚本
# 只负责路由器侧透明 VLAN 桥：
#   WAN(vlan) === brv<vid> === LAN(vlan)
# 不修改 br0、不改 nvram、不接管 igmpproxy。

source /koolshare/scripts/base.sh

MODULE=iptvbridge
LOG_FILE=/tmp/upload/${MODULE}_log.txt

log_msg(){
echo_date "$*"
}

load_config(){
eval $(dbus export iptvbridge_)
[ -z "${iptvbridge_enable}" ] && iptvbridge_enable=0
[ -z "${iptvbridge_wan}" ] && iptvbridge_wan=eth1
# LAN 口没有配置时退回 br0 的最后一个成员口（写死 lan4 在 eth 命名的机型上不存在）
if [ -z "${iptvbridge_lan}" ]; then
iptvbridge_lan=""
for _P in $(ls /sys/class/net/br0/brif 2>/dev/null); do
[ -n "${_P}" ] && iptvbridge_lan="${_P}"
done
[ -n "${iptvbridge_lan}" ] || iptvbridge_lan=lan4
fi
[ -z "${iptvbridge_vid}" ] && iptvbridge_vid=43
[ -z "${iptvbridge_snooping}" ] && iptvbridge_snooping=0
[ -z "${iptvbridge_querier}" ] && iptvbridge_querier=0

case "${iptvbridge_vid}" in
''|*[!0-9]*) iptvbridge_vid=43 ;;
esac
[ "${iptvbridge_vid}" -lt 2 ] 2>/dev/null && iptvbridge_vid=43
[ "${iptvbridge_vid}" -gt 4094 ] 2>/dev/null && iptvbridge_vid=43

case "${iptvbridge_wan}" in
''|*[!A-Za-z0-9._-]*) iptvbridge_wan=eth1 ;;
esac
case "${iptvbridge_lan}" in
''|*[!A-Za-z0-9._-]*) iptvbridge_lan=lan4 ;;
esac
[ "${iptvbridge_snooping}" = "1" ] || iptvbridge_snooping=0
[ "${iptvbridge_querier}" = "1" ] || iptvbridge_querier=0

BR="brv${iptvbridge_vid}"
WANV="${iptvbridge_wan}.${iptvbridge_vid}"
LANV="${iptvbridge_lan}.${iptvbridge_vid}"
}

wait_iface(){
# 只等开机早期网口注册的那一小会儿（最多 5 秒）。配置写错时不能在这里长等：
# 网页提交是同步等待后端返回的，等 30 秒会让页面像卡死一样。
_i=0
while [ ! -e "/sys/class/net/$1" ]; do
_i=$((_i+1))
[ ${_i} -ge 5 ] && return 1
sleep 1
done
return 0
}

do_status(){
load_config
_members=""
_up=""
_sn=""
_sq=""
if [ -d "/sys/class/net/${BR}" ]; then
_members=$(ls /sys/class/net/${BR}/brif 2>/dev/null | tr '\n' ' ')
_up=$(cat /sys/class/net/${BR}/operstate 2>/dev/null)
_sn=$(cat /sys/class/net/${BR}/bridge/multicast_snooping 2>/dev/null)
_sq=$(cat /sys/class/net/${BR}/bridge/multicast_querier 2>/dev/null)
fi
if [ "${iptvbridge_enable}" != "1" ]; then
if [ -d "/sys/class/net/${BR}" ]; then
_state="已关闭（存在残留桥，可再点一次关闭清理）"
else
_state="已关闭"
fi
elif [ -d "/sys/class/net/${BR}" ] && \
   echo " ${_members} " | grep -q " ${WANV} " && \
   echo " ${_members} " | grep -q " ${LANV} "; then
_state="运行中"
elif [ -d "/sys/class/net/${BR}" ]; then
_state="桥存在但成员不完整"
else
_state="未运行"
fi
if [ -d "/sys/class/net/${BR}" ]; then
_desc="${BR}: ${_members}"
_flags="up=${_up:-?} snooping=${_sn:-?} querier=${_sq:-?}"
else
_desc="无"
_flags="—"
fi
echo "${_state}|${_desc}|${_flags}"
}

do_start(){
load_config
if [ "${iptvbridge_enable}" != "1" ]; then
log_msg "插件未开启，跳过启动。"
return 0
fi
wait_iface "${iptvbridge_wan}" || { log_msg "❌ 上游接口 ${iptvbridge_wan} 不存在"; return 1; }
wait_iface "${iptvbridge_lan}" || { log_msg "❌ LAN 接口 ${iptvbridge_lan} 不存在"; return 1; }

log_msg "▶️ 启动 IPTV 单线桥：${iptvbridge_wan}(vlan${iptvbridge_vid}) <-> ${iptvbridge_lan}(vlan${iptvbridge_vid})"

ip link add link "${iptvbridge_wan}" name "${WANV}" type vlan id "${iptvbridge_vid}" 2>/dev/null
ip link add link "${iptvbridge_lan}" name "${LANV}" type vlan id "${iptvbridge_vid}" 2>/dev/null
ip link set "${WANV}" up 2>/dev/null
ip link set "${LANV}" up 2>/dev/null
brctl addbr "${BR}" 2>/dev/null
brctl addif "${BR}" "${WANV}" 2>/dev/null
brctl addif "${BR}" "${LANV}" 2>/dev/null
ip link set "${BR}" up 2>/dev/null

# 重定向顺序必须是「先静音 stderr、再写文件」：
# echo x > file 2>/dev/null 里 stderr 是在文件打开失败之后才重定向的，
# 打开失败（例如非 root、或该内核没有这个 sysfs 属性）仍会把错误打进日志。
echo "${iptvbridge_snooping}" 2>/dev/null > /sys/class/net/${BR}/bridge/multicast_snooping
echo "${iptvbridge_querier}" 2>/dev/null > /sys/class/net/${BR}/bridge/multicast_querier

dbus set iptvbridge_last_br="${BR}"
dbus set iptvbridge_last_wanv="${WANV}"
dbus set iptvbridge_last_lanv="${LANV}"

do_status | while IFS='|' read -r a b c; do log_msg "状态：$a ｜ $b ｜ $c"; done
return 0
}

do_stop(){
load_config
_old_br=$(dbus get iptvbridge_last_br)
_old_wanv=$(dbus get iptvbridge_last_wanv)
_old_lanv=$(dbus get iptvbridge_last_lanv)
log_msg "⏹ 停止 IPTV 单线桥 ${BR}"
for _b in "${BR}" "${_old_br}"; do
[ -z "${_b}" ] && continue
for _v in "${WANV}" "${LANV}" "${_old_wanv}" "${_old_lanv}"; do
[ -n "${_v}" ] && brctl delif "${_b}" "${_v}" 2>/dev/null
done
done
for _v in "${WANV}" "${LANV}" "${_old_wanv}" "${_old_lanv}"; do
[ -n "${_v}" ] || continue
ip link set "${_v}" down 2>/dev/null
ip link del "${_v}" 2>/dev/null
done
for _b in "${BR}" "${_old_br}"; do
[ -n "${_b}" ] || continue
brctl delbr "${_b}" 2>/dev/null
ip link set "${_b}" down 2>/dev/null
ip link del "${_b}" 2>/dev/null
done
dbus remove iptvbridge_last_br >/dev/null 2>&1
dbus remove iptvbridge_last_wanv >/dev/null 2>&1
dbus remove iptvbridge_last_lanv >/dev/null 2>&1
log_msg "✅ 已停止"
return 0
}

do_log(){
echo "===== IPTV 单线桥诊断日志 $(date) ====="
echo "配置: $(dbus get iptvbridge_enable) | WAN=$(dbus get iptvbridge_wan) | LAN=$(dbus get iptvbridge_lan) | VID=$(dbus get iptvbridge_vid)"
echo "----- 状态 -----"
do_status
echo "----- 历史日志 -----"
[ -f "${LOG_FILE}" ] && tail -200 "${LOG_FILE}"
echo "IPTVBRIDGEDONE"
}

case "$1" in
start|boot_up) do_start ;;
stop) do_stop ;;
status) do_status ;;
log) do_log ;;
*)
echo "用法: $0 {start|stop|status|log}"
exit 1
;;
esac
