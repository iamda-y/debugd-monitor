#!/bin/bash
set -e

DIR="/usr/local/bin/debugd-monitor"
CONF="/etc/init/debugd-monitor.conf"
ZIP="/tmp/debugd-monitor.zip"

sudo test -w /etc/init || sudo mount -o remount,rw / 2>/dev/null

echo "Uninstalling debugd-monitor..."
sudo initctl stop debugd-monitor 2>/dev/null || true
sudo rm -f "$CONF" "$ZIP"
sudo rm -rf "$DIR"
sudo initctl reload-configuration
echo "Done."
