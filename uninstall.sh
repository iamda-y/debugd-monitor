#!/bin/bash
set -e
sudo test -w /etc/init || sudo mount -o remount,rw /
echo "Uninstalling debugd-monitor..."
sudo initctl stop debugd-monitor 2>/dev/null || true
sudo rm -f /etc/init/debugd-monitor.conf /usr/local/bin/debugd-monitor.py
sudo initctl reload-configuration
echo "Done."