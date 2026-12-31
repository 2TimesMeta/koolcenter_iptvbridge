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

# 1.0.4 及更早版本建的桥没有 ifindex 记录。1.0.7 起改为按拓扑认领现存接口，
# 升级时不再要求先去旧版页面关桥；下面的 start 会直接接管正在运行的桥。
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
# LAN 默认走与页面相同的接口探测逻辑：会自动跳过 Wi-Fi、解析 VLAN 子接口
# 的父口（如 eth1.1 -> eth1），共享交换芯片的机型只得到 CPU 侧父口。
_DEF_LAN=""
for _P in $(sh /koolshare/scripts/iptvbridge-base.sh ifaces 2>/dev/null | awk -F'|' '{print $2}'); do
[ -n "${_P}" ] && _DEF_LAN="${_P}"
done
if [ -z "${_DEF_LAN}" ]; then
# 探测失败时退回 br0 成员，并把 LAN 的 VLAN 子接口还原成父口。
for _P in $(ls /sys/class/net/br0/brif 2>/dev/null); do
[ -n "${_P}" ] && _DEF_LAN="${_P}"
done
if [ -n "${_DEF_LAN}" ] && [ -f "/proc/net/vlan/${_DEF_LAN}" ]; then
_DEF_LAN=$(awk '/^Device:/ {print $2; exit}' "/proc/net/vlan/${_DEF_LAN}")
fi
fi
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
echo_date "   打开 软件中心 → IPTV 单线桥，确认 WAN/LAN/VLAN 与 LAN 物理口后点击开启。"
echo_date "========================================================================"
exit 0
