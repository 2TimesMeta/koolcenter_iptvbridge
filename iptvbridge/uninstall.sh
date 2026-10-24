#!/bin/sh
# IPTV 单线桥 —— 卸载脚本

source /koolshare/scripts/base.sh

MODULE=iptvbridge
PLUVER=$(dbus get softcenter_module_${MODULE}_version)

echo_date "========================================================================"
echo_date "                        IPTV 单线桥 插件卸载"
echo_date "========================================================================"

if [ -f /koolshare/scripts/${MODULE}_config.sh ]; then
sh /koolshare/scripts/${MODULE}_config.sh stop >/dev/null 2>&1
fi

rm -f /koolshare/init.d/S99${MODULE}.sh
rm -f /koolshare/scripts/${MODULE}_config.sh
rm -f /koolshare/scripts/${MODULE}-base.sh
rm -f /koolshare/scripts/uninstall_${MODULE}.sh
rm -f /koolshare/webs/Module_${MODULE}.asp
rm -f /koolshare/res/icon-${MODULE}.png
rm -f /tmp/upload/${MODULE}_log.txt
rm -f /var/lock/${MODULE}.lock

for K in enable wan lan vid snooping querier version; do
dbus remove ${MODULE}_${K} >/dev/null 2>&1
done
for K in install version name title description; do
dbus remove softcenter_module_${MODULE}_${K} >/dev/null 2>&1
done

sync
echo_date "✅ IPTV 单线桥（v${PLUVER:-?}）已卸载"
echo_date "========================================================================"
exit 0
