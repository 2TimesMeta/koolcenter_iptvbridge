#!/bin/sh
# IPTV 单线桥 —— Koolshare 软件中心安装脚本

source /koolshare/scripts/base.sh

MODULE=iptvbridge
DIR=$(cd "$(dirname "$0")" && pwd)
PLUVER=$(cat ${DIR}/version 2>/dev/null)
[ -z "${PLUVER}" ] && PLUVER=1.0.0

echo_date "========================================================================"
echo_date "                        IPTV 单线桥 插件安装"
echo_date "========================================================================"

# 1. 复制文件
mkdir -p /koolshare/scripts /koolshare/webs /koolshare/res /koolshare/init.d
cp -f ${DIR}/scripts/iptvbridge-base.sh   /koolshare/scripts/iptvbridge-base.sh
cp -f ${DIR}/scripts/iptvbridge_config.sh /koolshare/scripts/iptvbridge_config.sh
cp -f ${DIR}/webs/Module_iptvbridge.asp   /koolshare/webs/Module_iptvbridge.asp
[ -f ${DIR}/res/icon-iptvbridge.png ] && cp -f ${DIR}/res/icon-iptvbridge.png /koolshare/res/icon-iptvbridge.png
[ -f ${DIR}/uninstall.sh ] && cp -f ${DIR}/uninstall.sh /koolshare/scripts/uninstall_iptvbridge.sh
chmod +x /koolshare/scripts/iptvbridge-base.sh /koolshare/scripts/iptvbridge_config.sh
[ -f /koolshare/scripts/uninstall_iptvbridge.sh ] && chmod +x /koolshare/scripts/uninstall_iptvbridge.sh

# 2. S* 钩子：由 ks-wan-start.sh 在 WAN 启动/重连时调用
#    清掉早期手工版本的同名钩子，避免重复执行
rm -f /koolshare/init.d/S99iptv-vlan.sh /koolshare/init.d/S99${MODULE}.sh
ln -sf /koolshare/scripts/${MODULE}_config.sh /koolshare/init.d/S99${MODULE}.sh
chmod +x /koolshare/init.d/S99${MODULE}.sh

# 3. 软件中心元数据
dbus set softcenter_module_${MODULE}_install="1"
dbus set softcenter_module_${MODULE}_name="${MODULE}"
dbus set softcenter_module_${MODULE}_title="IPTV 单线桥"
dbus set softcenter_module_${MODULE}_version="${PLUVER}"
dbus set softcenter_module_${MODULE}_description="创建 IPTV VLAN 透明二层桥，让普通 LAN 与 IPTV VLAN 共用同一个物理 LAN 口，不接管 igmpproxy。"
dbus set ${MODULE}_version="${PLUVER}"

# 首次安装写入默认值；升级不覆盖已有设置
[ -z "$(dbus get ${MODULE}_enable)" ]   && dbus set ${MODULE}_enable="0"
[ -z "$(dbus get ${MODULE}_wan)" ]      && dbus set ${MODULE}_wan="eth1"
[ -z "$(dbus get ${MODULE}_lan)" ]      && dbus set ${MODULE}_lan="lan4"
[ -z "$(dbus get ${MODULE}_vid)" ]      && dbus set ${MODULE}_vid="43"
[ -z "$(dbus get ${MODULE}_snooping)" ] && dbus set ${MODULE}_snooping="0"
[ -z "$(dbus get ${MODULE}_querier)" ]  && dbus set ${MODULE}_querier="0"

mkdir -p /tmp/upload
: > /tmp/upload/${MODULE}_log.txt

# 升级/重装时如果插件本来是开启的，立即按当前配置恢复桥
if [ "$(dbus get ${MODULE}_enable)" = "1" ]; then
sh /koolshare/scripts/${MODULE}_config.sh start >/dev/null 2>&1
fi

sync
echo_date "✅ IPTV 单线桥 安装完成，版本 v${PLUVER}"
echo_date "   打开 软件中心 → IPTV 单线桥，配置 WAN/LAN/VLAN 后点击开启。"
echo_date "========================================================================"
exit 0
