#!/bin/sh
# IPTV 单线桥 - Koolshare 主控脚本
# init.d 钩子: iptvbridge_config.sh start|boot_up|stop
# 软件中心  : iptvbridge_config.sh <id> web_submit|status|log|version

source /koolshare/scripts/base.sh

MODULE=iptvbridge
BASE=/koolshare/scripts/${MODULE}-base.sh
LOG_FILE=/tmp/upload/${MODULE}_log.txt
LOCK_FILE=/var/lock/${MODULE}.lock

log_msg(){
echo_date "$*" | tee -a "${LOG_FILE}"
}

apply_defaults(){
[ -z "${iptvbridge_enable}" ]   && iptvbridge_enable=0
[ -z "${iptvbridge_wan}" ]      && iptvbridge_wan=eth1
# LAN 口没有配置时退回 br0 的最后一个成员口（写死 lan4 在 eth 命名的机型上不存在）
if [ -z "${iptvbridge_lan}" ]; then
iptvbridge_lan=""
for _P in $(ls /sys/class/net/br0/brif 2>/dev/null); do
[ -n "${_P}" ] && iptvbridge_lan="${_P}"
done
[ -n "${iptvbridge_lan}" ] || iptvbridge_lan=lan4
fi
[ -z "${iptvbridge_vid}" ]      && iptvbridge_vid=43
[ -z "${iptvbridge_snooping}" ] && iptvbridge_snooping=0
[ -z "${iptvbridge_querier}" ]  && iptvbridge_querier=0
}

sanitize(){
case "${iptvbridge_vid}" in ''|*[!0-9]*) iptvbridge_vid=43 ;; esac
[ "${iptvbridge_vid}" -lt 2 ] 2>/dev/null && iptvbridge_vid=43
[ "${iptvbridge_vid}" -gt 4094 ] 2>/dev/null && iptvbridge_vid=43
case "${iptvbridge_wan}" in ''|*[!A-Za-z0-9._-]*) iptvbridge_wan=eth1 ;; esac
case "${iptvbridge_lan}" in ''|*[!A-Za-z0-9._-]*) iptvbridge_lan=lan4 ;; esac
[ "${iptvbridge_snooping}" = "1" ] || iptvbridge_snooping=0
[ "${iptvbridge_querier}" = "1" ] || iptvbridge_querier=0
}

set_lock(){
if [ -x "$(which flock 2>/dev/null)" ]; then
exec 999>${LOCK_FILE}
flock -n 999 || return 1
else
[ -f "${LOCK_FILE}" ] && return 1
: > "${LOCK_FILE}"
fi
return 0
}

unset_lock(){
[ -x "$(which flock 2>/dev/null)" ] && flock -u 999
rm -f "${LOCK_FILE}"
}

start_service(){
mkdir -p /tmp/upload
: >> "${LOG_FILE}"
sh "${BASE}" start >> "${LOG_FILE}" 2>&1
}

stop_service(){
mkdir -p /tmp/upload
: >> "${LOG_FILE}"
sh "${BASE}" stop >> "${LOG_FILE}" 2>&1
}

case "$1" in
start)
eval $(dbus export iptvbridge_)
if [ "${iptvbridge_enable}" = "1" ]; then
logger "[软件中心-WAN启动]: IPTV 单线桥自启动"
start_service
else
logger "[软件中心-WAN启动]: IPTV 单线桥未开启"
fi
;;
boot_up|start_nat|restart)
eval $(dbus export iptvbridge_)
apply_defaults
if [ "${iptvbridge_enable}" = "1" ]; then
logger "[软件中心-${1}]: 校准 IPTV 单线桥"
start_service
fi
;;
kill)
stop_service
;;
stop)
stop_service
;;
*)
case "$2" in
web_submit)
set_lock || exit 1
: > "${LOG_FILE}"
http_response "$1"
# Koolshare 会先把网页字段写入 dbus，再调用脚本；
# 这里重新从 dbus 读取，拿到的就是本次提交的新值。
eval $(dbus export iptvbridge_)
apply_defaults
sanitize

log_msg "提交配置: enable=${iptvbridge_enable} wan=${iptvbridge_wan} lan=${iptvbridge_lan} vid=${iptvbridge_vid} snooping=${iptvbridge_snooping} querier=${iptvbridge_querier}"

# 用上次保存的桥信息 + 当前配置拆除旧桥
stop_service

dbus set iptvbridge_wan="${iptvbridge_wan}"
dbus set iptvbridge_lan="${iptvbridge_lan}"
dbus set iptvbridge_vid="${iptvbridge_vid}"
dbus set iptvbridge_snooping="${iptvbridge_snooping}"
dbus set iptvbridge_querier="${iptvbridge_querier}"

case "${iptvbridge_enable}" in
1|2)
dbus set iptvbridge_enable="1"
iptvbridge_enable=1
start_service
;;
*)
dbus set iptvbridge_enable="0"
;;
esac
echo "IPTVBRIDGEDONE" >> "${LOG_FILE}"
unset_lock
;;
status)
http_response "$(sh "${BASE}" status)"
;;
log)
: > "${LOG_FILE}"
http_response "$1"
sh "${BASE}" log > "${LOG_FILE}" 2>&1
;;
version)
http_response "$(dbus get iptvbridge_version)"
;;
ifaces)
_wan=""
_lan=""
for _v in $(nvram get wan0_ifname 2>/dev/null) $(nvram get wan1_ifname 2>/dev/null); do
[ -n "${_v}" ] && _wan="${_wan} ${_v}"
done
for _i in $(ls /sys/class/net 2>/dev/null); do
case "${_i}" in
lan[0-9]|lan[0-9][0-9])
_lan="${_lan} ${_i}" ;;
eth[0-9]|eth[0-9][0-9]|wan[0-9]|wan[0-9][0-9])
# eth0 通常是 CPU 内部口，不是可用 WAN；除非 nvram 明确把它当 WAN
if [ "${_i}" != "eth0" ] || echo " ${_wan} " | grep -q " eth0 "; then
_wan="${_wan} ${_i}"
fi
;;
esac
done
if [ -z "${_lan}" ]; then
for _i in $(ls /sys/class/net 2>/dev/null); do
case "${_i}" in
eth[0-9]|eth[0-9][0-9])
[ "${_i}" != "eth0" ] && _lan="${_lan} ${_i}" ;;
esac
done
fi
_wan=$(echo ${_wan} | tr ' ' '\n' | awk 'NF && !seen[$0]++' | tr '\n' ' ')
_lan=$(echo ${_lan} | tr ' ' '\n' | awk 'NF && !seen[$0]++' | tr '\n' ' ')
http_response "${_wan}|${_lan}|"
;;
default)
echo "unknown"
;;
esac
;;
esac
