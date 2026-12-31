# iptvbridge 开发文档

IPTV 单线桥：在路由器上创建 IPTV VLAN 透明二层桥，让普通 LAN 与 IPTV VLAN 共用
同一个物理 LAN 口。

- 模块名：`iptvbridge`
- 当前版本：`1.1.0`
- 适用平台：`.valid` 声明 `hnd` / `mtk` / `qca` / `ipq32` / `ipq64`
- 规范条文见 [SPEC.md](SPEC.md)

## 1. 它做什么

```text
WAN(eth1) ── vlan43 ── brv43 ── vlan43 ── LAN(lan4)
```

- 在 WAN 侧与 LAN 侧各建一个 VLAN 子接口（`<iface>.<vid>`）；
- 把两个子接口放进新建的桥 `brv<vid>`；
- 普通 LAN 继续走 `br0` 的 untagged 流量，**不修改 br0、不改 nvram、不接管 igmpproxy**；
- 默认关闭桥的 multicast snooping / querier，保持纯透明二层转发。

LAN 口由交换芯片聚合的机型（如 TUF-BE6500 / TUF_6500、RT-BE50）：

```text
WAN(eth0) ── eth0.43 ── brv43 ── eth1.43 ── QCA8386/QCA8384
                                               ├ CPU 口 0（unmodified）
                                               └ 目标 LAN 口（tagged，仍留在 VLAN1 untagged）
```

固件给 `br0` 的是 VLAN 子接口（`eth1.1`），插件自动还原到父口 `eth1`，
再在交换芯片里创建 VLAN43 并加入 CPU 口与所选物理 LAN 口，普通 LAN 流量不受影响。

典型用途：光猫只给一条网线同时承载上网与 IPTV（VLAN 43），路由器 WAN 口接光猫，
lan4 接 IPTV 盒子，盒子自己按 VLAN 拨号/组播。

## 2. 文件与职责

| 文件 | 职责 |
| --- | --- |
| `iptvbridge/install.sh` | 落文件、写 dbus 元数据与默认值、装 S99+N99 钩子 |
| `iptvbridge/uninstall.sh` | 停桥、删文件、清 dbus |
| `iptvbridge/scripts/iptvbridge-base.sh` | 桥引擎：建/删 VLAN 子接口与桥、状态、诊断日志 |
| `iptvbridge/scripts/iptvbridge_config.sh` | 软件中心后端 + init.d 入口（web_submit / status / log / version / ifaces） |
| `iptvbridge/webs/Module_iptvbridge.asp` | 页面：状态、接口下拉、VLAN ID、snooping/querier、诊断日志 |
| `iptvbridge/version` | 版本号（由 `build.py` 从 `config.json.js` 生成） |
| `iptvbridge/.valid` | 平台白名单 |

## 3. 调用约定

### 3.1 init.d 钩子

安装时建立两个软链：

```sh
/koolshare/init.d/S99iptvbridge.sh -> /koolshare/scripts/iptvbridge_config.sh
/koolshare/init.d/N99iptvbridge.sh -> /koolshare/scripts/iptvbridge_config.sh
```

| 钩子 | 调用方 | 参数 | 行为 |
| --- | --- | --- | --- |
| S99 | `ks-wan-start.sh`（开机 / WAN 重拨） | `start` / `stop` / `restart` / `kill` | `enable=1` 时重建桥 |
| N99 | `ks-nat-start.sh`（防火墙 / NAT 重启） | `start_nat` | `enable=1` 时校准（幂等重建） |

`start` / `boot_up` / `start_nat` / `restart` 都走同一个幂等分支：桥与两个
VLAN 成员都在时只校准 snooping / querier，不会拆掉正在运行的桥。

### 3.2 网页后端

```text
POST /_api/  {"id":<n>, "method":"iptvbridge_config.sh", "params":["web_submit"], "fields":{...}}
GET  /_api/iptvbridge_          → 读全部 iptvbridge_* dbus 键
GET  /_temp/iptvbridge_log.txt  → 诊断日志正文（以 IPTVBRIDGEDONE 结束）
```

| 命令 | 说明 |
| --- | --- |
| `web_submit` | 软件中心先把 fields 写进 dbus，再调用；脚本重新 `dbus export` 后清洗、落库、启停 |
| `status` | 返回 `状态|桥成员|flags` |
| `log` | 生成诊断日志到 `/tmp/upload/iptvbridge_log.txt` |
| `ifaces` | 返回 `WAN候选|LAN候选|LAN物理口标签` 供下拉框使用 |
| `version` | 返回 dbus 里的版本号 |

## 4. dbus 键

| 键 | 默认 | 说明 |
| --- | --- | --- |
| `iptvbridge_enable` | `0` | 0 关闭 / 1 开启（提交时 2 也归一化为 1） |
| `iptvbridge_wan` | `eth1` | WAN 侧物理接口 |
| `iptvbridge_lan` | `lan4` | LAN 侧物理父口（共享交换芯片时为 CPU 父口，如 `eth1`） |
| `iptvbridge_swport` | 空 | 聚合 LAN 机型的 LAN 物理口标签（`LAN1`/`LAN2`/`LAN3`）；其它机型忽略 |
| `iptvbridge_vid` | `43` | VLAN ID，2–4094，非法值回落 43 |
| `iptvbridge_snooping` | `0` | 桥 multicast_snooping |
| `iptvbridge_querier` | `0` | 桥 multicast_querier |
| `iptvbridge_version` | 版本 | 由 install.sh 写入 |

> `iptvbridge_last_br` / `_last_wanv` / `_last_lanv` 是 1.0.4 及更早版本的
> 运行态键，1.0.5 起改用 `/var/run/iptvbridge/interfaces` 记录 ifindex，不再
> 写入这三个键；卸载脚本仍会清理它们。

运行态新增 `/var/run/iptvbridge/switch`（`swid vid port`），只在交换芯片
模式下存在，记录插件拥有的 VLAN 表项，供关闭/改配置/固件重置后回收。

所有字段在 `config()` 里做白名单清洗：

- `vid`：非数字或超出 2–4094 → 43；
- 接口名：只允许 `[A-Za-z0-9._-]`，防止把非法字符拼进 `ip`/`brctl` 命令；
- 布尔项：只有 `1` 视为开。

### 4.1 交换芯片后端（QCA8386/8384）

由 `switch_info()` 根据 `productid`/`odmpid`/`model` 自动识别，目前支持：

| 机型 | ssdk 设备 | LAN 标签 → 端口 |
| --- | --- | --- |
| TUF-BE6500 / TUF_6500 | `sw1` | LAN1→3、LAN2→2、LAN3→1 |
| RT-BE50 | `sw1` | LAN1→1、LAN2→2、LAN3→3 |

映射取自华硕 GPL 源码 `shared/sysdeps/qca/ipq53xx_qca8386.c` 的
`vport_to_ssdkport`。普通每口独立网卡的机型不走该分支。

`switch_up()` 执行（均 `ssdk_sh sw1 ...`）：

1. `vlan entry create <vid>`（VLAN 已存在则检查是否正好是本插件要的拓扑）；
2. `vlan member add <vid> 0 unmodified`（CPU 口）；
3. `vlan member add <vid> <port> tagged`（目标 LAN 口，保留其 VLAN1 成员与 PVID）；
4. 读回 `vlan entry find <vid>` 校验 member / tagged / untagged / unmodify；
5. 写 `/var/run/iptvbridge/switch`。

`switch_down()` 只在拓扑与记录一致时删成员和 VLAN 表项，发现其它配置占用就保留。
固件 `__pre_config_switch()` 会清空 VLAN 表，所以每次 `start_bridge`（含 N99
nat-start 与 S99 wan-start）都先确认交换芯片 VLAN，不存在时自动重建。

## 5. 桥的建立与拆除

建立（`start_bridge`）：

```sh
ip link add link <wan> name <wan>.<vid> type vlan id <vid>
ip link add link <lan> name <lan>.<vid> type vlan id <vid>
ip link set <wan>.<vid> up ; ip link set <lan>.<vid> up
brctl addbr brv<vid>
brctl addif brv<vid> <wan>.<vid> ; brctl addif brv<vid> <lan>.<vid>
ip link set brv<vid> up
echo <snooping> > /sys/class/net/brv<vid>/bridge/multicast_snooping
echo <querier>  > /sys/class/net/brv<vid>/bridge/multicast_querier
```

博通机型（`hnd`，`bcm_mcast` 驱动）的硬件组播嗅探不读桥的
`multicast_snooping` sysfs（部分固件上这个文件不存在），而由 `bcmmcastctl`
控制。`brv<vid>` 不是原生 `br0`，驱动维护不了它的 MDB，嗅探开着时直播组播
会被当成未知组播丢弃（RT-AC86U 上表现为点播正常、直播十几秒后黑屏）。因此
`set_options` 在检测到 `bcmmcastctl` 时同步设置桥的两个端口：`snooping=0`
对应模式 `0`（关闭嗅探并泛洪组播），`snooping=1` 对应模式 `1`（开启嗅探但
泛洪未知组播）。`bcmmcastctl` 不可用的平台（`mtk` / `qca`）自动跳过；开启
snooping 且桥没有该 sysfs 时，只要存在 `bcmmcastctl` 也算支持。

接口所有权按「名称 + ifindex」记在 `/var/run/iptvbridge/interfaces`
（`owned` / `remember`）。该目录在 tmpfs 上，重启或 `/var/run` 被清理后记录
会消失，而旧版本（1.0.4 及更早）创建的桥本来就没有这条记录。因此：

- `start_bridge` 在建桥前先做拓扑比对（`topology`）：`brv<vid>` 必须是一个
  桥，成员恰好只有 `<wan>.<vid>` 与 `<lan>.<vid>`，且两个 VLAN 的父口与 VID
  都与当前配置一致。全部符合时用 `adopt` 补记 ifindex 直接接管，**不拆桥**，
  避免打断正在转发的 IPTV；任何一项不符都按外部占用保留原接口。
- `stop_bridge` 在运行态记录为空时也先做同样的比对，符合才认领后拆除；不符合
  则原样保留，不碰别人的接口。
- 拆除时仍逐个校验 ifindex 与端口归属，端口被固件或其它插件接走时保留并报错。
- 交换芯片模式再叠加一层所有权：`/var/run/iptvbridge/switch` 记录
  `swid vid port`，读回 VLAN 表校验通过才清理；配置变化时先回收旧 VLAN 再建新表项。

## 6. 状态判定

`status` 返回三字段 `状态|桥信息|flags`：

| 状态 | 条件 |
| --- | --- |
| 已关闭 | `enable!=1`，且没有记录、也没有与配置一致的桥 |
| 已关闭（有待清理接口） | `enable!=1`，运行态记录里还有接口 |
| 已关闭（存在残留桥） | `enable!=1`，记录为空但现存桥与当前配置完全一致 |
| 运行中 | `enable=1`，现存桥与两个 VLAN 成员与当前配置完全一致（不论是否在记录里） |
| 未运行 | 其余情况（配置无效、桥不存在、成员不符，或交换芯片 VLAN 未就绪） |

## 7. 接口候选（`ifaces`）

- 返回值：`WAN候选|LAN候选|LAN物理口标签`（页面按 `|` 切分，旧字段位置不变）；
- WAN 候选：`nvram wan0_ifname` / `wan1_ifname` 优先，为空时取系统里非 LAN 的
  `eth*/lan*/wan*` 物理口；VLAN 子接口自动解析父口；
- LAN 候选：`nvram lan_ifnames` 解析父口并过滤 Wi-Fi；为空时依次退回 `br0`
  成员、系统物理网卡；与 WAN 重复的去掉；
- LAN 物理口标签：只有识别到交换芯片聚合机型时返回 `LAN1 LAN2 LAN3`，页面
  显示「LAN 物理口」下拉；普通机型返回空，页面保持原样隐藏该行；
- 去重后按空格拼接，WAN/LAN 下拉仍支持「其它（手动输入）」。

## 8. 与固件 / 其它插件的关系

- **不碰 nvram**：不修改 `mr_enable_x`、不写 `sc_skin`；
- **不接管 igmpproxy**：桥是二层透明转发，组播由 IPTV 设备自己处理；
- **与 iptvproxy 互不干扰**：iptvproxy 工作在 IP 层（IGMP/udpxy），本插件工作在二层；
  两者可同时使用，前提是 VLAN 规划不冲突。

## 9. 真机验证要点

```sh
# 建桥后
ls /sys/class/net/brv43/brif        # 应看到 eth1.43 与 lan4.43
cat /sys/class/net/brv43/operstate  # up
cat /sys/class/net/brv43/bridge/multicast_snooping

# 关闭后
ls /sys/class/net | grep -E 'brv43|eth1\.43|lan4\.43'   # 应为空
```

已验证（GT-AC5300 / hnd / 386_51529_koolcenter，aarch64）：

- `ip link add ... type vlan` 与 `brctl addbr` 均可用；
- 离线安装、开启、重建、关闭、卸载全流程；
- S99 / N99 钩子在 WAN 重拨与 NAT 重启后按预期触发。

已验证（TUF-BE6500 / ipq64 / 3.0.0.6.102_57143_koolcenter，aarch64）：

- `lan_ifnames=eth1.1 ath0 ...` → 页面 LAN 接口只显示父口 `eth1`，并自动
  出现 LAN1/LAN2/LAN3 物理口下拉；默认 LAN 自动解析为 `eth1`；
- 开启后交换芯片 `sw1` 出现 `[member]=CPU口|目标口`、CPU 口 unmodified、
  目标口 tagged，目标口仍在 VLAN1 且 PVID=1；
- 关闭后 VLAN 表恢复只有 VLAN1（`member 0xf / untagged 0xe / unmodify 0x1`），
  `/var/run/iptvbridge/switch` 删除；
- 普通 LAN 与 SSH 在整个开启/关闭过程中不断流；
- 固件 `vlan entry flush`（或重启/服务重启）后再次 start/N99 能自动补建。

## 10. 维护提示

- 新增设置项：`config.json.js` 不用动，只需在 `install.sh` 默认值、`config()`
  校验、ASP 表单、`uninstall.sh` 清理列表四处同步；
- 新增桥参数（如 `multicast_router`）：只改 `iptvbridge-base.sh` 的
  `create_bridge` / `set_options`，状态展示同步改 `status`；
- 任何拼进 shell 命令的用户输入都必须先过 `sanitize`。

## 按钮语义

页面上的「开启 / 重启 / 关闭」与 IPTV Proxy 插件使用同一套实现（规范见
[SPEC.md](SPEC.md) 第 7 节）：

- 未开启只显示「开启」；已开启显示「重启」与「关闭」；
- `save(flag)`：`1` 开启、`2` 重启、`0` 关闭，提交成功后按返回 id 回显日志；
- 状态轮询用后端实测状态校正按钮，避免「显示关闭但服务还在」；
- VLAN ID 在提交前先做 2–4094 范围校验。
