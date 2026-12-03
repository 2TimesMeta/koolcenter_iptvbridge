# iptvbridge 开发文档

IPTV 单线桥：在路由器上创建 IPTV VLAN 透明二层桥，让普通 LAN 与 IPTV VLAN 共用
同一个物理 LAN 口。

- 模块名：`iptvbridge`
- 当前版本：`1.0.3`
- 适用平台：`.valid` 声明 `hnd` / `mtk` / `qca`
- 规范条文见 [SPEC.md](SPEC.md)

## 1. 它做什么

```text
WAN(eth1) ── vlan43 ── brv43 ── vlan43 ── LAN(lan4)
```

- 在 WAN 侧与 LAN 侧各建一个 VLAN 子接口（`<iface>.<vid>`）；
- 把两个子接口放进新建的桥 `brv<vid>`；
- 普通 LAN 继续走 `br0` 的 untagged 流量，**不修改 br0、不改 nvram、不接管 igmpproxy**；
- 默认关闭桥的 multicast snooping / querier，保持纯透明二层转发。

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

`start` / `boot_up` / `start_nat` / `restart` 都走同一个幂等分支：桥已存在时
`ip link add` / `brctl addif` 失败被忽略，不会破坏正在运行的桥。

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
| `ifaces` | 返回 `WAN候选|LAN候选|` 供下拉框使用 |
| `version` | 返回 dbus 里的版本号 |

## 4. dbus 键

| 键 | 默认 | 说明 |
| --- | --- | --- |
| `iptvbridge_enable` | `0` | 0 关闭 / 1 开启（提交时 2 也归一化为 1） |
| `iptvbridge_wan` | `eth1` | WAN 侧物理接口 |
| `iptvbridge_lan` | `lan4` | LAN 侧物理接口 |
| `iptvbridge_vid` | `43` | VLAN ID，2–4094，非法值回落 43 |
| `iptvbridge_snooping` | `0` | 桥 multicast_snooping |
| `iptvbridge_querier` | `0` | 桥 multicast_querier |
| `iptvbridge_last_br` | 运行态 | 上次创建的桥名（换 VLAN 后仍能拆干净） |
| `iptvbridge_last_wanv` | 运行态 | 上次的 WAN 侧 VLAN 子接口 |
| `iptvbridge_last_lanv` | 运行态 | 上次的 LAN 侧 VLAN 子接口 |
| `iptvbridge_version` | 版本 | 由 install.sh 写入 |

所有字段在 `load_config` / `apply_defaults` 里做白名单清洗：

- `vid`：非数字或超出 2–4094 → 43；
- 接口名：只允许 `[A-Za-z0-9._-]`，防止把非法字符拼进 `ip`/`brctl` 命令；
- 布尔项：只有 `1` 视为开。

## 5. 桥的建立与拆除

建立（`do_start`）：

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

拆除（`do_stop`）同时处理「当前配置」与「上次运行记录」两套名字，因此改过
VLAN ID 或接口后点关闭也能拆干净。

> `do_start` 会先 `wait_iface` 等物理接口出现（最多 30 秒），避免开机早期
> 网口还没注册就建桥失败。

## 6. 状态判定

`do_status` 返回三字段 `状态|桥信息|flags`：

| 状态 | 条件 |
| --- | --- |
| 已关闭 | `enable!=1` 且桥不存在 |
| 已关闭（存在残留桥） | `enable!=1` 但桥还在 |
| 运行中 | 桥存在且两个 VLAN 子接口都是成员 |
| 桥存在但成员不完整 | 桥在，成员缺 |
| 未运行 | 桥不存在 |

## 7. 接口候选（`ifaces`）

- WAN 候选：`nvram wan0_ifname` / `wan1_ifname` 优先，再补 `eth* / wan*`
  （`eth0` 是 CPU 内部口，除非 nvram 明确把它当 WAN，否则不列）；
- LAN 候选：`lan[0-9]*` 优先，没有时退回 `eth*`（排除 `eth0`）；
- 去重后按空格拼接，页面端会再追加「其它（手动输入）」。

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

## 10. 维护提示

- 新增设置项：改 `config.json.js` 不需要动，只需在 `install.sh` 默认值、
  `apply_defaults` / `sanitize`、ASP 表单、`uninstall.sh` 清理列表四处同步；
- 新增桥参数（如 `multicast_router`）：只改 `iptvbridge-base.sh` 的 `do_start`，
  状态展示同步改 `do_status`；
- 任何拼进 shell 命令的用户输入都必须先过 `sanitize`。

## 按钮语义

页面上的「开启 / 重启 / 关闭」与 IPTV Proxy 插件使用同一套实现（规范见
[SPEC.md](SPEC.md) 第 7 节）：

- 未开启只显示「开启」；已开启显示「重启」与「关闭」；
- `save(flag)`：`1` 开启、`2` 重启、`0` 关闭，提交成功后按返回 id 回显日志；
- 状态轮询用后端实测状态校正按钮，避免「显示关闭但服务还在」；
- VLAN ID 在提交前先做 2–4094 范围校验。
