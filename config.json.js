{
    "author": "2TimesMeta",
    "build_date": "2026-11-03_19:17:35",
    "changelog": "- 规范：config.json.js 补齐 changelog / build_date / link 字段，tags 改为空格分隔 - 规范：新增仓库根 version 文件（第 1 行版本号、第 2 行 md5） - 规范：install.sh 不再硬编码版本兜底值，缺 version 文件直接失败 - 规范：卸载脚本补齐 softcenter_module_*_md5 与 iptvbridge_last_* 清理 - 规范：安装 S99 与 N99 双钩子，并支持 start_nat / restart / kill 动作 - 规范：build.py 改为 Python 3，生成根 version 并回写 md5 / changelog / build_date - docs：新增 docs/ 开发文档",
    "description": "创建 IPTV VLAN 透明二层桥，让普通 LAN 与 IPTV VLAN 共用同一个物理 LAN 口，不接管 igmpproxy。",
    "home_url": "Module_iptvbridge.asp",
    "link": "https://github.com/2TimesMeta/koolcenter_iptvbridge",
    "md5": "f33ac95604a8386f7829e53687f69e0a",
    "module": "iptvbridge",
    "tags": "IPTV 网络",
    "title": "IPTV 单线桥",
    "version": "1.0.4"
}
