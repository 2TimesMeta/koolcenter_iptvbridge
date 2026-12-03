#!/bin/sh
# IPTV 单线桥 —— 卸载脚本
#
# 软件中心卸载约定：
#   * 必须先停服务、撤掉 init.d 钩子与运行态文件；
#   * 必须清理 softcenter_module_<module>_* 与 <module>_* 全部 dbus 键，
#     否则重装后页面会读到上一次的残留设置；
#   * 退出码 0 表示卸载成功，非 0 会让软件中心提示失败。

source /koolshare/scripts/base.sh

MODULE=iptvbridge
PLUVER=$(dbus get softcenter_module_${MODULE}_version)

echo_date "========================================================================"
echo_date "                        IPTV 单线桥 插件卸载"
echo_date "========================================================================"

# 1. 停止桥（含上次运行记录里的桥，保证换过 VLAN/接口也能拆干净）
if [ -f /koolshare/scripts/${MODULE}_config.sh ]; then
sh /koolshare/scripts/${MODULE}_config.sh stop >/dev/null 2>&1
fi

# 2. 删除 init.d 钩子（S99 / N99 两个）
rm -f /koolshare/init.d/S99${MODULE}.sh
rm -f /koolshare/init.d/N99${MODULE}.sh

# 3. 删除插件文件
rm -f /koolshare/scripts/${MODULE}_config.sh
rm -f /koolshare/scripts/${MODULE}-base.sh
rm -f /koolshare/scripts/uninstall_${MODULE}.sh
rm -f /koolshare/webs/Module_${MODULE}.asp
rm -f /koolshare/res/icon-${MODULE}.png

# 4. 删除运行态文件
rm -f /tmp/upload/${MODULE}_log.txt
rm -f /var/lock/${MODULE}.lock

# 5. 清理 dbus 设置（含运行态记录 iptvbridge_last_*）
for K in enable wan lan vid snooping querier version last_br last_wanv last_lanv; do
dbus remove ${MODULE}_${K} >/dev/null 2>&1
done
for K in install version name title description md5; do
dbus remove softcenter_module_${MODULE}_${K} >/dev/null 2>&1
done

sync
echo_date "✅ IPTV 单线桥（v${PLUVER:-?}）已卸载"
echo_date "========================================================================"
exit 0
