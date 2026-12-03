# IPTV 单线桥（iptvbridge）

Koolshare 软件中心插件，用于创建 IPTV VLAN 透明二层桥：

```text
WAN(vlan43) <-> brv43 <-> LAN(vlan43)
```

普通 LAN 仍走 br0 的 untagged 流量，不修改 br0、不改 nvram、不接管 igmpproxy。

## 功能

- 可配置 WAN 接口、LAN 接口、VLAN ID
- 自动创建/删除 VLAN 子接口和桥
- 默认关闭 multicast snooping/querier，保持透明二层桥
- Koolshare `S99iptvbridge.sh` 钩子：WAN 启动/重连时自动重建
- 网页显示桥状态、成员、up、snooping/querier
- 诊断日志

## 默认配置

- WAN: 取 `nvram wan0_ifname`，取不到时用 `eth1`
- LAN: 取 `br0` 的最后一个成员口（取不到时用 `lan4`）
  > 不同机型网口命名差异很大：GT-AC5300 是 `eth1`~`eth8`，部分机型是 `lan1`~`lan4`，
  > 所以默认值按本机实际网口推导，安装后请到页面确认。
- VLAN ID: 43（留空按 43 处理，请以宽带运营商告知的值为准）
- multicast snooping: 0
- multicast querier: 0

## 构建

```sh
python3 build.py
```

输出 `iptvbridge.tar.gz`，同时回写 `config.json.js` 的 md5 与仓库根 `version`
（第 1 行版本号、第 2 行 md5），通过 Koolshare 软件中心离线安装。

打包与目录规范见 [docs/SPEC.md](docs/SPEC.md)，实现说明见
[docs/DEVELOPMENT.md](docs/DEVELOPMENT.md)。
