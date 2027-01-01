#!/bin/bash
set -euo pipefail

MONITOR_DIR="/usr/local/bin/debugd-monitor"
MONITOR_CONF="/etc/init/debugd-monitor.conf"

ensure_rw_rootfs() {
    if ! test -w /etc/init && ! mount -o remount,rw / 2>/dev/null; then
        echo "Error: rootfs is read-only; disable rootfs verification first." >&2
        exit 1
    fi
}

main() {
    ensure_rw_rootfs

    initctl stop debugd-monitor 2>/dev/null || true
    rm -f "$MONITOR_CONF"
    rm -rf "$MONITOR_DIR"
    initctl reload-configuration
}

main "$@"
