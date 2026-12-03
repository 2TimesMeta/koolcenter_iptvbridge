#!/bin/sh
# IPTV 单线桥。只记录并回收本次开机由本插件创建的接口。
PATH="$PATH:/koolshare/bin"
RUN=/var/run/iptvbridge
STATE=$RUN/interfaces
SYS=/sys/class/net
LOG=/tmp/upload/iptvbridge_log.txt
get() { dbus get "iptvbridge_$1"; }
msg() { printf '%s  %s\n' "$(date '+%H:%M:%S')" "$*"; }
fail() { msg "$*" >&2; return 1; }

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
    printf '%s|' "$(echo $wans)"
    for iface in $lans; do
        case " $(echo $wans) " in *" $iface "*) continue ;; esac
        printf '%s ' "$iface"
    done
    printf '|\n'
}
config() {
    wan=$(get wan); lan=$(get lan); vid=$(get vid); vid=${vid:-43}
    # LAN 口没有配置时退回 br0 的最后一个成员口（写死 lan4 在 eth 命名的机型上不存在）
    if [ -z "$lan" ]; then
        for _P in $(ls "$SYS/br0/brif" 2>/dev/null); do
            [ -n "$_P" ] && lan="$_P"
        done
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
owned() {
    [ -f "$STATE" ] && [ -r "$SYS/$1/ifindex" ] || return 1
    grep -Fxq "$1 $(cat "$SYS/$1/ifindex")" "$STATE"
}
remember() {
    idx=$(cat "$SYS/$1/ifindex") && printf '%s %s\n' "$1" "$idx" >>"$STATE"
}
complete() {
    owned "$br" && owned "$wv" && owned "$lv" &&
        [ -d "$SYS/$br/brif/$wv" ] && [ -d "$SYS/$br/brif/$lv" ]
}
stop_bridge() {
    [ -s "$STATE" ] || return 0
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
}
set_options() {
    for opt in multicast_snooping multicast_querier; do
        file=$SYS/$br/bridge/$opt
        case "$opt" in multicast_snooping) value=$snoop ;; *) value=$query ;; esac
        if [ -f "$file" ]; then
            [ "$(cat "$file")" = "$value" ] || echo "$value" >"$file" || return 1
        elif [ "$value" != 0 ]; then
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
        set_options && ip link set "$wv" up && ip link set "$lv" up &&
        ip link set "$br" up && complete
}
start_bridge() {
    [ "$(get enable)" = 1 ] || return 0
    config || { fail "请选择两个不同的有效接口，VLAN ID 范围为 2–4094"; return 1; }
    [ -d "$SYS/$wan" ] && [ -d "$SYS/$lan" ] || { fail "找不到配置的接口 $wan 或 $lan"; return 1; }
    if complete; then set_options; return $?; fi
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
    _cd_wan=$(get wan); _cd_lan=$(get lan); _cd_vid=$(get vid)
    [ -n "$_cd_vid" ] || _cd_vid=43
    # LAN 留空时与 config() 一致：退回 br0 的最后一个成员口
    if [ -z "$_cd_lan" ]; then
        for _P in $(ls "$SYS/br0/brif" 2>/dev/null); do
            [ -n "$_P" ] && _cd_lan="$_P"
        done
    fi
    [ -n "$_cd_wan" ] || _cd_wan="(未配置)"
    [ -n "$_cd_lan" ] || _cd_lan="(未配置)"
    printf '%s(vlan%s) ↔ %s(vlan%s)' "$_cd_wan" "$_cd_vid" "$_cd_lan" "$_cd_vid"
}
status() {
    if [ "$(get enable)" != 1 ]; then
        if [ -s "$STATE" ]; then
            printf '已关闭（有待清理接口）|%s|残留 %s 个接口\n' \
                "$(config_desc)" "$(grep -c . "$STATE" 2>/dev/null)"
        else
            printf '已关闭|%s|无残留\n' "$(config_desc)"
        fi
    elif config && complete; then
        printf '运行中|%s: %s %s|up=%s\n' "$br" "$wv" "$lv" "$(bridge_state)"
    else
        printf '未运行|%s|无残留\n' "$(config_desc)"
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
