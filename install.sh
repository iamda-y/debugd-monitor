#!/bin/bash
set -euo pipefail

MONITOR_DIR="/usr/local/bin/debugd-monitor"
MONITOR_CONF="/etc/init/debugd-monitor.conf"
LIB_DIR="/usr/local/lib64"
LIB_NAME="libpython3.11.so.1.0"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

ensure_rw_rootfs() {
    if ! test -w /etc/init && ! mount -o remount,rw / 2>/dev/null; then
        echo "Error: rootfs is read-only; disable rootfs verification first." >&2
        exit 1
    fi
}

ensure_linker() {
    if ldconfig -p 2>/dev/null | grep -qE "[[:space:]]${LIB_NAME}[[:space:]]"; then
        return 0
    fi
    [[ -e "${LIB_DIR}/${LIB_NAME}" ]] || return 0
    command -v ldconfig >/dev/null 2>&1 || return 0

    if [[ -d /etc/ld.so.conf.d && -w /etc/ld.so.conf.d ]]; then
        printf '%s\n' "$LIB_DIR" > /etc/ld.so.conf.d/debugd-monitor-python.conf
    elif [[ -w /etc/ld.so.conf || ( ! -e /etc/ld.so.conf && -w /etc ) ]]; then
        grep -qxF "$LIB_DIR" /etc/ld.so.conf 2>/dev/null || printf '%s\n' "$LIB_DIR" >> /etc/ld.so.conf
    fi

    ldconfig
}

main() {
    ensure_rw_rootfs

    mkdir -p "$MONITOR_DIR"
    if [[ "$SCRIPT_DIR" != "$MONITOR_DIR" ]]; then
        cp -a "$SCRIPT_DIR/." "$MONITOR_DIR/"
    fi
    chmod 0755 "$MONITOR_DIR/debugd-monitor.py" "$MONITOR_DIR/install.sh" "$MONITOR_DIR/uninstall.sh"

    if [[ -f "$MONITOR_DIR/debugd-monitor.conf" ]]; then
        install -m 0644 "$MONITOR_DIR/debugd-monitor.conf" "$MONITOR_CONF"
    fi

    ensure_linker

    initctl reload-configuration
    initctl restart debugd-monitor 2>/dev/null || initctl start debugd-monitor
}

main "$@"
