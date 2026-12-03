#!/bin/sh
. /koolshare/scripts/base.sh
BASE=/koolshare/scripts/iptvbridge-base.sh
LOG=/tmp/upload/iptvbridge_log.txt
DIAG=/tmp/upload/iptvbridge_diag.txt
mkdir -p /tmp/upload || exit 1
case "$1" in
    start|boot_up|stop)
        sh "$BASE" "$1" >>"$LOG" 2>&1
        exit $? ;;
    start_nat|restart)
        # N99 钩子（ks-nat-start.sh）会传 start_nat；重新同步一次配置再拉起
        sh "$BASE" start >>"$LOG" 2>&1
        exit $? ;;
    kill)
        sh "$BASE" stop >>"$LOG" 2>&1
        exit $? ;;
esac
case "$2" in
    web_submit)
        mkdir -p /var/lock || exit 1
        exec 9>/var/lock/iptvbridge.lock || exit 1
        flock -n 9 || { http_response busy; exit 1; }
        : >"$LOG"
        http_response "$1"
        case "$(dbus get iptvbridge_enable)" in
            1|2) dbus set iptvbridge_enable=1; action=start ;;
            *) dbus set iptvbridge_enable=0; action=stop ;;
        esac
        if sh "$BASE" "$action" >>"$LOG" 2>&1; then
            sh "$BASE" status >>"$LOG"
        else
            echo "操作失败，请检查接口、VLAN ID 和以上日志。" >>"$LOG"
        fi
        echo IPTVBRIDGEDONE >>"$LOG" ;;
    status|ifaces) http_response "$(sh "$BASE" "$2")" ;;
    version) http_response "$(dbus get iptvbridge_version)" ;;
    log)
        tmp=$(mktemp /tmp/upload/.iptvbridge-diag.XXXXXX) || exit 1
        sh "$BASE" log >"$tmp" && mv -f "$tmp" "$DIAG" || { rm -f "$tmp"; exit 1; }
        http_response "$1" ;;
    *) exit 1 ;;
esac
