#!/bin/sh
# IPTV 单线桥。只记录并回收本次开机由本插件创建的接口。
PATH="$PATH:/koolshare/bin:/usr/sbin:/sbin"
RUN=/var/run/iptvbridge
STATE=$RUN/interfaces
SWSTATE=$RUN/switch
SYS=/sys/class/net
SW=ssdk_sh
LOG=/tmp/upload/iptvbridge_log.txt
get() { dbus get "iptvbridge_$1"; }
msg() { printf '%s  %s\n' "$(date '+%H:%M:%S')" "$*"; }
fail() { msg "$*" >&2; return 1; }
has_cmd() {
    which "$1" >/dev/null 2>&1 && return 0
    type "$1" >/dev/null 2>&1
}

# 解析 VLAN 子接口的父口（eth1.1 -> eth1），普通接口原样返回。
vlan_parent() {
    _vp=$1
    case "$_vp" in ''|*[!A-Za-z0-9_.-]*) return 0 ;; esac
    if [ -f "/proc/net/vlan/$_vp" ]; then
        awk '/^Device:/ {print $2; exit}' "/proc/net/vlan/$_vp"
    else
        printf '%s' "$_vp"
    fi
}

# 识别 LAN 口由交换芯片聚合的机型（如 TUF-BE6500 的 QCA8386）。
# 输出 "<ssdk 设备> <CPU 父口>"；普通每口独立网卡的机型返回 1，继续走旧逻辑。
switch_info() {
    _si_product=$(nvram get productid 2>/dev/null)
    _si_model=$(nvram get odmpid 2>/dev/null)
    _si_model2=$(nvram get model 2>/dev/null)
    case " $_si_product $_si_model $_si_model2 " in
        *" TUF-BE6500 "*|*" TUF_6500 "*|*" RT-BE50 "*)
            has_cmd "$SW" || return 1
            [ -d "$SYS/eth1" ] || return 1
            printf 'sw1 eth1\n'
            ;;
        *) return 1 ;;
    esac
}

# 供页面下拉框使用的 LAN 物理口标签；没有交换芯片配置能力的机型不显示。
switch_labels() {
    switch_info >/dev/null 2>&1 || return 1
    printf 'LAN1 LAN2 LAN3'
}

# 物理标签 -> 交换芯片端口号（来源：华硕 3.0.0.6.102 源码
# shared/sysdeps/qca/ipq53xx_qca8386.c 的 vport_to_ssdkport）。
switch_map() {
    switch_info >/dev/null 2>&1 || return 1
    _sm_product=$(nvram get productid 2>/dev/null)
    _sm_model=$(nvram get odmpid 2>/dev/null)
    _sm_model2=$(nvram get model 2>/dev/null)
    case " $_sm_product $_sm_model $_sm_model2 " in
        *" RT-BE50 "*)
            case "$1" in LAN1) printf '1' ;; LAN2) printf '2' ;; LAN3) printf '3' ;; *) return 1 ;; esac ;;
        *)
            case "$1" in LAN1) printf '3' ;; LAN2) printf '2' ;; LAN3) printf '1' ;; *) return 1 ;; esac ;;
    esac
}

hexnorm() {
    _hn=$(printf '%s' "$1" | tr 'A-F' 'a-f')
    _hn=${_hn#0x}
    while :; do
        case "$_hn" in
            0?*) _hn=${_hn#0} ;;
            *) break ;;
        esac
    done
    [ -n "$_hn" ] || _hn=0
    printf '%s' "$_hn"
}

# 读取交换芯片 VLAN 表项的成员位图：member tagged untagged unmodify。
sw_members() {
    has_cmd "$SW" || return 1
    _swm_out=$("$SW" "$1" vlan entry find "$2" </dev/null 2>&1) || return 1
    case "$_swm_out" in
        *'Entry not found'*|*'invalid'*|*'Illegal'*) return 1 ;;
    esac
    printf '%s\n' "$_swm_out" | awk '
        {
            for (i = 1; i <= NF; i++) {
                if ($i ~ /^\[member\]:/) { v = $i; sub(/^\[member\]:/, "", v); member = v }
                else if ($i ~ /^\[tagged_member\]:/) { v = $i; sub(/^\[tagged_member\]:/, "", v); tagged = v }
                else if ($i ~ /^\[untagged_member\]:/) { v = $i; sub(/^\[untagged_member\]:/, "", v); untagged = v }
                else if ($i ~ /^\[unmodify_member\]:/) { v = $i; sub(/^\[unmodify_member\]:/, "", v); unmodify = v }
            }
        }
        END {
            if (member == "" || tagged == "" || untagged == "" || unmodify == "") exit 1
            printf "%s %s %s %s\n", member, tagged, untagged, unmodify
        }'
}

# 期望的成员位图：CPU 口 0 以 unmodified 加入，目标 LAN 口以 tagged 加入。
sw_expect() {
    case "$1" in
        1) printf '3 2 0 1' ;;
        2) printf '5 4 0 1' ;;
        3) printf '9 8 0 1' ;;
        *) return 1 ;;
    esac
}

sw_entry_ok() {
    _seo_bits=$(sw_members "$1" "$2") || return 1
    _seo_expect=$(sw_expect "$3") || return 1
    set -- $_seo_bits $_seo_expect
    [ "$#" -eq 8 ] || return 1
    [ "$(hexnorm "$1")" = "$5" ] && [ "$(hexnorm "$2")" = "$6" ] &&
        [ "$(hexnorm "$3")" = "$7" ] && [ "$(hexnorm "$4")" = "$8" ]
}

sw_clear_entry() {
    if ! has_cmd "$SW"; then
        msg "找不到 $SW，跳过交换芯片 VLAN 清理"
        return 0
    fi
    sw_members "$1" "$2" >/dev/null 2>&1 || return 0
    if ! sw_entry_ok "$1" "$2" "$3"; then
        fail "交换芯片 $1 的 VLAN $2 已被其它配置修改，已保留"
        return 1
    fi
    "$SW" "$1" vlan member del "$2" "$3" </dev/null >/dev/null 2>&1
    "$SW" "$1" vlan member del "$2" 0 </dev/null >/dev/null 2>&1
    "$SW" "$1" vlan entry del "$2" </dev/null >/dev/null 2>&1
    if sw_members "$1" "$2" >/dev/null 2>&1; then
        fail "清理交换芯片 $1 的 VLAN $2 失败"
        return 1
    fi
    return 0
}

sw_apply_entry() {
    if ! has_cmd "$SW"; then
        fail "找不到 $SW，无法配置交换芯片"
        return 1
    fi
    if sw_members "$1" "$2" >/dev/null 2>&1; then
        sw_entry_ok "$1" "$2" "$3" && return 0
        fail "交换芯片 $1 的 VLAN $2 已被其它配置占用，已保留"
        return 1
    fi
    "$SW" "$1" vlan entry create "$2" </dev/null >/dev/null 2>&1
    "$SW" "$1" vlan member add "$2" 0 unmodified </dev/null >/dev/null 2>&1
    "$SW" "$1" vlan member add "$2" "$3" tagged </dev/null >/dev/null 2>&1
    if ! sw_entry_ok "$1" "$2" "$3"; then
        "$SW" "$1" vlan member del "$2" "$3" </dev/null >/dev/null 2>&1
        "$SW" "$1" vlan member del "$2" 0 </dev/null >/dev/null 2>&1
        "$SW" "$1" vlan entry del "$2" </dev/null >/dev/null 2>&1
        fail "配置交换芯片 $1 的 VLAN $2（LAN 口端口 $3）失败"
        return 1
    fi
    return 0
}

switch_up() {
    [ -n "$swport" ] || return 0
    [ -n "$swid" ] || { fail "交换芯片识别失败"; return 1; }
    mkdir -p "$RUN" || return 1
    if [ -f "$SWSTATE" ]; then
        read -r _su_old_sw _su_old_vid _su_old_port < "$SWSTATE" 2>/dev/null || :
        case "$_su_old_sw" in ''|*[!A-Za-z0-9]*) _su_old_sw="" ;; esac
        case "$_su_old_vid" in ''|*[!0-9]*) _su_old_vid="" ;; esac
        case "$_su_old_port" in ''|*[!0-9]*) _su_old_port="" ;; esac
        if [ -n "$_su_old_sw" ] && [ -n "$_su_old_vid" ] && [ -n "$_su_old_port" ]; then
            if [ "$_su_old_sw" != "$swid" ] || [ "$_su_old_vid" != "$vid" ] || [ "$_su_old_port" != "$swport" ]; then
                sw_clear_entry "$_su_old_sw" "$_su_old_vid" "$_su_old_port" || return 1
                rm -f "$SWSTATE"
            fi
        else
            rm -f "$SWSTATE"
        fi
    fi
    sw_apply_entry "$swid" "$vid" "$swport" || return 1
    _su_tmp="$SWSTATE.$$"
    if ! printf '%s %s %s\n' "$swid" "$vid" "$swport" > "$_su_tmp" || ! mv -f "$_su_tmp" "$SWSTATE"; then
        rm -f "$_su_tmp"
        sw_clear_entry "$swid" "$vid" "$swport"
        fail "无法保存交换芯片配置状态"
        return 1
    fi
    return 0
}

switch_down() {
    [ -f "$SWSTATE" ] || return 0
    read -r _sd_sw _sd_vid _sd_port < "$SWSTATE" 2>/dev/null || :
    case "$_sd_sw" in ''|*[!A-Za-z0-9]*) _sd_sw="" ;; esac
    case "$_sd_vid" in ''|*[!0-9]*) _sd_vid="" ;; esac
    case "$_sd_port" in ''|*[!0-9]*) _sd_port="" ;; esac
    if [ -z "$_sd_sw" ] || [ -z "$_sd_vid" ] || [ -z "$_sd_port" ]; then
        rm -f "$SWSTATE"
        return 0
    fi
    sw_clear_entry "$_sd_sw" "$_sd_vid" "$_sd_port" || return 1
    rm -f "$SWSTATE"
    return 0
}

switch_ok() {
    [ -n "$swport" ] || return 0
    [ -n "$swid" ] || return 1
    sw_entry_ok "$swid" "$vid" "$swport"
}

# LAN 可能以普通 LAN 的 VLAN（如 eth1.1）加入 br0。IPTV 标签应放在其父口上。
ports() {
    for iface in "$@"; do
        case "$iface" in ''|*[!A-Za-z0-9_.-]*) continue ;; esac
        if [ -f "/proc/net/vlan/$iface" ]; then
            iface=$(awk '/^Device:/ {print $2; exit}' "/proc/net/vlan/$iface")
        fi
        case "$iface" in eth[0-9]*|lan[0-9]*|wan[0-9]*|bond[0-9]*) ;; *) continue ;; esac
        [ -d "$SYS/$iface" ] && printf '%s\n' "$iface"
    done | awk '!seen[$0]++'
}
interfaces() {
    wans=$(ports $(nvram get wan0_ifname) $(nvram get wan1_ifname))
    lans=$(ports $(nvram get lan_ifnames))
    [ -n "$lans" ] || lans=$(ports $(ls "$SYS/br0/brif" 2>/dev/null))
    [ -n "$lans" ] || lans=$(ports $(ls "$SYS" 2>/dev/null))
    if [ -z "$wans" ]; then
        for _if in $(ports $(ls "$SYS" 2>/dev/null)); do
            case " $lans " in *" $_if "*) continue ;; esac
            wans="${wans:+$wans }$_if"
        done
    fi
    printf '%s|' "$(echo $wans)"
    for iface in $lans; do
        case " $(echo $wans) " in *" $iface "*) continue ;; esac
        printf '%s ' "$iface"
    done
    printf '|%s\n' "$(switch_labels 2>/dev/null)"
}
config() {
    wan=$(get wan); lan=$(vlan_parent "$(get lan)"); vid=$(get vid); vid=${vid:-43}
    swid=""; swconduit=""; swport=""
    # LAN 口没有配置时退回 br0 的最后一个成员口（写死 lan4 在 eth 命名的机型上不存在）
    if [ -z "$lan" ]; then
        for _P in $(ports $(ls "$SYS/br0/brif" 2>/dev/null)); do
            [ -n "$_P" ] && lan="$_P"
        done
    fi
    if _cfg_sw=$(switch_info); then
        set -- $_cfg_sw
        swid=$1; swconduit=$2
        swport=$(switch_map "$(get swport)") || return 1
        [ "$lan" = "$swconduit" ] || return 1
    fi
    snoop=$(get snooping); query=$(get querier)
    snoop=${snoop:-0}; query=${query:-0}
    case "$vid" in ''|*[!0-9]*|0*|?????*) return 1 ;; esac
    [ "$vid" -ge 2 ] && [ "$vid" -le 4094 ] || return 1
    case "$snoop:$query" in 0:0|0:1|1:0|1:1) ;; *) return 1 ;; esac
    for iface in "$wan" "$lan"; do
        case "$iface" in ''|-*|.*|lo|*[!a-zA-Z0-9_.-]*) return 1 ;; esac
        [ ! -d "$SYS/$iface/bridge" ] || return 1
    done
    [ "$wan" != "$lan" ] || return 1
    br=brv$vid; wv=$wan.$vid; lv=$lan.$vid
    [ "${#wv}" -le 15 ] && [ "${#lv}" -le 15 ]
}
# 判断 <iface>.<vid> 是否确实是父口上的同名 VLAN 标签口。
vlan_match() {
    [ -d "$SYS/$1" ] && [ -f "/proc/net/vlan/$1" ] || return 1
    [ "$(awk '/^Device:/ {print $2; exit}' "/proc/net/vlan/$1")" = "$2" ] || return 1
    [ "$(awk '/VID:/ {print $3; exit}' "/proc/net/vlan/$1")" = "$3" ]
}
# 现存接口是否正好是当前配置会建出来的那一套。升级、重装或 /var/run 被清理
# 之后，本插件上次建的桥会失去 ifindex 记录；只有拓扑完全对得上才认领，多一
# 个成员、少一个成员或 VLAN 父口 / VID 不符都按外部占用处理。
topology() {
    [ -d "$SYS/$br/bridge" ] || return 1
    vlan_match "$wv" "$wan" "$vid" && vlan_match "$lv" "$lan" "$vid" || return 1
    set -- $(ls "$SYS/$br/brif" 2>/dev/null)
    [ "$#" -eq 2 ] || return 1
    for _member in "$@"; do
        [ "$_member" = "$wv" ] || [ "$_member" = "$lv" ] || return 1
    done
}
owned() {
    [ -f "$STATE" ] && [ -r "$SYS/$1/ifindex" ] || return 1
    grep -Fxq "$1 $(cat "$SYS/$1/ifindex")" "$STATE"
}
remember() {
    idx=$(cat "$SYS/$1/ifindex") && printf '%s %s\n' "$1" "$idx" >>"$STATE"
}
# 认领现存且与当前配置一致的接口，补回 ifindex 记录。
adopt() {
    topology || return 1
    for _name in "$br" "$wv" "$lv"; do
        owned "$_name" || remember "$_name" || return 1
    done
}
complete() {
    owned "$br" && owned "$wv" && owned "$lv" &&
        [ -d "$SYS/$br/brif/$wv" ] && [ -d "$SYS/$br/brif/$lv" ]
}
stop_bridge() {
    # 运行态记录丢失时（旧版建的桥、升级或 /var/run 被清理），先证明现存接口
    # 就是当前配置这一套再认领；证明不了就原样保留，不碰别人的接口。
    if [ ! -s "$STATE" ] && config >/dev/null 2>&1 && topology; then
        adopt || return 1
    fi
    if [ -s "$STATE" ]; then
        # 保留固件或用户后来接管的接口。
        while read -r name idx; do
            owned "$name" || continue
            if [ -d "$SYS/$name/bridge" ]; then
                for port in "$SYS/$name/brif/"*; do
                    [ -e "$port" ] || continue
                    owned "${port##*/}" || { fail "$name 包含外部端口，已保留"; return 1; }
                done
            elif [ -e "$SYS/$name/master" ]; then
                master=$(readlink "$SYS/$name/master")
                owned "${master##*/}" || { fail "$name 已加入其它桥，已保留"; return 1; }
            fi
        done <"$STATE"
        while read -r name idx; do
            owned "$name" || continue
            [ -d "$SYS/$name/bridge" ] || ip link del "$name" || return 1
        done <"$STATE"
        while read -r name idx; do
            owned "$name" || continue
            if [ -d "$SYS/$name/bridge" ]; then
                ip link set "$name" down && brctl delbr "$name" || return 1
            fi
        done <"$STATE"
        rm -f "$STATE"
    fi
    switch_down || return 1
    return 0
}
set_options() {
    # 博通机型（bcm_mcast 驱动）的硬件组播嗅探由 bcmmcastctl 控制，不读桥的
    # multicast_snooping sysfs（部分固件上这个文件不存在）。brvXXXX 这类非 br0
    # 的桥上驱动维护不了 MDB，嗅探开着时直播组播会被当成未知组播丢弃
    # （RT-AC86U 实测：点播正常，直播十几秒后黑屏）。模式 0 = 关闭嗅探并泛洪
    # 组播，1 = 开启嗅探但泛洪未知组播，2 = 开启嗅探并丢弃未知组播。
    # 这里与软件 snooping 保持一致：关对应 0，开对应 1。没有该命令的平台跳过。
    if has_cmd bcmmcastctl; then
        if [ "$snoop" = 0 ]; then _bcm_mode=0; else _bcm_mode=1; fi
        for _bcm_port in 1 2; do
            bcmmcastctl mode -i "$br" -p "$_bcm_port" -m "$_bcm_mode" >/dev/null 2>&1 ||
                msg "bcmmcastctl 设置 $br 端口 $_bcm_port 为模式 $_bcm_mode 失败"
        done
    fi
    for opt in multicast_snooping multicast_querier; do
        file=$SYS/$br/bridge/$opt
        case "$opt" in multicast_snooping) value=$snoop ;; *) value=$query ;; esac
        if [ -f "$file" ]; then
            [ "$(cat "$file")" = "$value" ] || echo "$value" >"$file" || return 1
        elif [ "$value" != 0 ] &&
            ! { [ "$opt" = multicast_snooping ] && has_cmd bcmmcastctl; }; then
            fail "固件未提供 $opt，无法启用此选项"; return 1
        fi
    done
}
create_vlan() {
    ip link add link "$1" name "$2" type vlan id "$vid" || return 1
    remember "$2" || { ip link del "$2"; return 1; }
}
create_bridge() {
    brctl addbr "$br" || return 1
    remember "$br" || { brctl delbr "$br"; return 1; }
    create_vlan "$wan" "$wv" && create_vlan "$lan" "$lv" &&
        brctl addif "$br" "$wv" && brctl addif "$br" "$lv" &&
        ip link set "$wv" up && ip link set "$lv" up &&
        ip link set "$br" up && set_options && complete
}
start_bridge() {
    [ "$(get enable)" = 1 ] || return 0
    config || { fail "请检查 WAN/LAN 接口、LAN 物理口和 VLAN ID（2–4094）"; return 1; }
    [ -d "$SYS/$wan" ] && [ -d "$SYS/$lan" ] || { fail "找不到配置的接口 $wan 或 $lan"; return 1; }
    if complete; then
        switch_up || return 1
        set_options
        return $?
    fi
    # 升级 / 重装后运行态可能已丢失。现存桥只要与当前配置完全一致，就沿用并
    # 认领，而不是当成外部占用：桥上可能正在转发 IPTV，拆了重建会打断业务。
    if topology; then
        adopt || { fail "无法接管已存在的 $br"; return 1; }
        msg "接管已存在的 $br（$wv ↔ $lv）"
        switch_up || return 1
        set_options || return 1
        ip link set "$wv" up && ip link set "$lv" up && ip link set "$br" up ||
            { fail "接管 $br 后拉起接口失败"; return 1; }
        complete || { fail "接管 $br 后成员校验失败"; return 1; }
        return 0
    fi
    for name in "$br" "$wv" "$lv"; do
        if [ -e "$SYS/$name" ] && ! owned "$name"; then
            fail "$name 已被其它配置使用，已保留原接口"; return 1
        fi
    done
    stop_bridge || return 1
    msg "创建 $wan (VLAN $vid) ↔ $br ↔ $lan (VLAN $vid)"
    if ! create_bridge; then
        stop_bridge
        fail "建桥失败，请检查上面的固件报错"; return 1
    fi
    if ! switch_up; then
        stop_bridge
        fail "交换芯片 VLAN 配置失败"; return 1
    fi
}
# 读桥的 operstate。网桥刚建好、端口还没进入 forwarding 时，内核会先返回
# unknown（实测 GT-AC5300 / 388 平台都是 1 秒内转为 up）。这里只对 unknown
# 做短暂重试，up/down 立即返回，避免拖慢正常查询。
bridge_state() {
    _bs=""
    _bs_i=0
    while [ "$_bs_i" -lt 2 ]; do
        _bs=$(cat "$SYS/$br/operstate" 2>/dev/null)
        [ "$_bs" = "unknown" ] || break
        _bs_i=$((_bs_i + 1))
        sleep 1
    done
    [ -n "$_bs" ] || _bs="unknown"
    printf '%s' "$_bs"
}
# 关闭 / 未运行时也能显示出「将来会用的那套配置」。
# 这里不走 config()：它会校验接口是否存在、是否互为同口，关闭状态下这些
# 都还没意义，用户就想知道当前存的是什么。
config_desc() {
    _cd_wan=$(get wan); _cd_lan=$(vlan_parent "$(get lan)"); _cd_vid=$(get vid)
    [ -n "$_cd_vid" ] || _cd_vid=43
    # LAN 留空时与 config() 一致：退回 br0 的最后一个成员口
    if [ -z "$_cd_lan" ]; then
        for _P in $(ports $(ls "$SYS/br0/brif" 2>/dev/null)); do
            [ -n "$_P" ] && _cd_lan="$_P"
        done
    fi
    _cd_sw=$(get swport)
    case "$_cd_sw" in ''|*[!A-Za-z0-9]*) _cd_sw="" ;; esac
    [ -n "$_cd_wan" ] || _cd_wan="(未配置)"
    [ -n "$_cd_lan" ] || _cd_lan="(未配置)"
    if [ -n "$_cd_sw" ]; then
        printf '%s(vlan%s) ↔ %s(vlan%s,%s)' "$_cd_wan" "$_cd_vid" "$_cd_lan" "$_cd_vid" "$_cd_sw"
    else
        printf '%s(vlan%s) ↔ %s(vlan%s)' "$_cd_wan" "$_cd_vid" "$_cd_lan" "$_cd_vid"
    fi
}
status() {
    if [ "$(get enable)" != 1 ]; then
        if [ -s "$STATE" ] || [ -f "$SWSTATE" ]; then
            _st_n=0
            [ -s "$STATE" ] && _st_n=$(grep -c . "$STATE" 2>/dev/null)
            [ -f "$SWSTATE" ] && _st_n=$((_st_n + 1))
            printf '已关闭（有待清理接口）|%s|残留 %s 个接口\n' \
                "$(config_desc)" "$_st_n"
        elif config >/dev/null 2>&1 && topology; then
            printf '已关闭（存在残留桥）|%s|残留 3 个接口\n' "$(config_desc)"
        else
            printf '已关闭|%s|无残留\n' "$(config_desc)"
        fi
    elif config && topology && switch_ok; then
        printf '运行中|%s: %s %s|up=%s\n' "$br" "$wv" "$lv" "$(bridge_state)"
    else
        _st_note="无残留"
        if config >/dev/null 2>&1 && topology && ! switch_ok; then
            _st_note="交换芯片 VLAN 未配置"
        fi
        printf '未运行|%s|%s\n' "$(config_desc)" "$_st_note"
    fi
}
case "$1" in
    ifaces) interfaces ;;
    status) status ;;
    log)
        echo "===== IPTV 单线桥诊断 $(date) ====="
        status
        [ ! -f "$LOG" ] || tail -200 "$LOG" | grep -v '^IPTVBRIDGEDONE$'
        echo IPTVBRIDGEDONE ;;
    start|boot_up|stop)
        umask 077
        mkdir -p "$RUN" || exit 1
        exec 9>"$RUN/lock" || exit 1
        flock -x 9 || exit 1
        if [ "$1" = stop ]; then stop_bridge; else start_bridge; fi ;;
    *) exit 1 ;;
esac
