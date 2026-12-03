#!/bin/sh
# IPTV 单线桥 —— Koolshare 软件中心安装脚本

. /koolshare/scripts/base.sh

MODULE=iptvbridge
DIR=$(cd "$(dirname "$0")" && pwd)
PLUVER=$(cat ${DIR}/version 2>/dev/null)
[ -z "${PLUVER}" ] && exit 1

echo_date "========================================================================"
echo_date "                        IPTV 单线桥 插件安装"
echo_date "========================================================================"

# 旧离线版没有记录 ifindex，请先由旧版本释放其桥。
old_bridge=$(dbus get iptvbridge_last_br)
case "$old_bridge" in
    brv[0-9]*) if [ -d "/sys/class/net/$old_bridge/bridge" ] && [ ! -s /var/run/iptvbridge/interfaces ]; then
        echo_date "请先在旧版 IPTV 单线桥页面关闭桥接，再重新安装。"
        exit 1
    fi ;;
esac
set -e
# 1. 复制文件
mkdir -p /koolshare/scripts /koolshare/webs /koolshare/res /koolshare/init.d
cp -f ${DIR}/scripts/iptvbridge-base.sh   /koolshare/scripts/iptvbridge-base.sh
cp -f ${DIR}/scripts/iptvbridge_config.sh /koolshare/scripts/iptvbridge_config.sh
cp -f ${DIR}/webs/Module_iptvbridge.asp   /koolshare/webs/Module_iptvbridge.asp
[ -f ${DIR}/res/icon-iptvbridge.png ] && cp -f ${DIR}/res/icon-iptvbridge.png /koolshare/res/icon-iptvbridge.png
[ -f ${DIR}/uninstall.sh ] && cp -f ${DIR}/uninstall.sh /koolshare/scripts/uninstall_iptvbridge.sh
chmod +x /koolshare/scripts/iptvbridge-base.sh /koolshare/scripts/iptvbridge_config.sh
[ -f /koolshare/scripts/uninstall_iptvbridge.sh ] && chmod +x /koolshare/scripts/uninstall_iptvbridge.sh

# 2. init.d 钩子（软件中心插件规范：同时安装 S99 与 N99）
#    S99：由 ks-wan-start.sh 在 WAN 启动/重连时调用（参数 start/stop/restart/kill）
#    N99：由 ks-nat-start.sh 在防火墙 / NAT 重启后调用（参数 start_nat）
rm -f /koolshare/init.d/S99${MODULE}.sh
ln -sf /koolshare/scripts/${MODULE}_config.sh /koolshare/init.d/S99${MODULE}.sh
ln -sf /koolshare/scripts/${MODULE}_config.sh /koolshare/init.d/N99${MODULE}.sh
chmod +x /koolshare/init.d/S99${MODULE}.sh

# 3. 软件中心元数据
dbus set softcenter_module_${MODULE}_install="1"
dbus set softcenter_module_${MODULE}_name="${MODULE}"
dbus set softcenter_module_${MODULE}_title="IPTV 单线桥"
dbus set softcenter_module_${MODULE}_version="${PLUVER}"
dbus set softcenter_module_${MODULE}_description="创建 IPTV VLAN 透明二层桥，让普通 LAN 与 IPTV VLAN 共用同一个物理 LAN 口，不接管 igmpproxy。"
dbus set ${MODULE}_version="${PLUVER}"

# 首次安装写入默认值；升级不覆盖已有设置
# WAN / LAN 的默认值按本机实际网口推导，不同机型网口命名差异很大
# （GT-AC5300 是 eth1~eth8，部分机型是 lan1~lan4），写死 lan4 会让配置
# 指向一个不存在的接口。
_DEF_WAN=$(nvram get wan0_ifname 2>/dev/null)
[ -n "${_DEF_WAN}" ] || _DEF_WAN="eth1"
# LAN 默认取 br0 里的最后一个成员口（通常是离 WAN 最远的那个物理口）
_DEF_LAN=""
for _P in $(ls /sys/class/net/br0/brif 2>/dev/null); do
[ -n "${_P}" ] && _DEF_LAN="${_P}"
done
[ -n "${_DEF_LAN}" ] || _DEF_LAN="lan4"
[ "${_DEF_LAN}" = "${_DEF_WAN}" ] && _DEF_LAN="lan4"

[ -z "$(dbus get ${MODULE}_enable)" ]   && dbus set ${MODULE}_enable="0"
[ -z "$(dbus get ${MODULE}_wan)" ]      && dbus set ${MODULE}_wan="${_DEF_WAN}"
[ -z "$(dbus get ${MODULE}_lan)" ]      && dbus set ${MODULE}_lan="${_DEF_LAN}"
[ -z "$(dbus get ${MODULE}_vid)" ]      && dbus set ${MODULE}_vid="43"
[ -z "$(dbus get ${MODULE}_snooping)" ] && dbus set ${MODULE}_snooping="0"
[ -z "$(dbus get ${MODULE}_querier)" ]  && dbus set ${MODULE}_querier="0"

mkdir -p /tmp/upload
: > /tmp/upload/${MODULE}_log.txt

# 升级/重装时如果插件本来是开启的，立即按当前配置恢复桥
if [ "$(dbus get ${MODULE}_enable)" = "1" ]; then
sh /koolshare/scripts/${MODULE}_config.sh start || echo_date "桥接尚未启动，请查看插件日志。"
fi

sync
echo_date "✅ IPTV 单线桥 安装完成，版本 v${PLUVER}"
echo_date "   打开 软件中心 → IPTV 单线桥，配置 WAN/LAN/VLAN 后点击开启。"
echo_date "========================================================================"
exit 0
