#!/bin/bash
set -e

if ! sudo test -w /etc/init; then
    sudo mount -o remount,rw / 2>/dev/null || true
fi

sudo initctl stop debugd-monitor 2>/dev/null || true
sudo rm -f /etc/init/debugd-monitor.conf /usr/local/bin/debugd-monitor.py
sudo initctl reload-configuration
echo "debugd-monitor: uninstalled."
