#!/bin/bash
set -e

REPO="https://raw.githubusercontent.com/iamda-y/debugd-monitor/main"

# Try remounting rw first in case rootfs verification is already off
if ! sudo test -w /etc/init; then
    echo "Remounting root filesystem read-write..."
    sudo mount -o remount,rw / 2>/dev/null || true
fi

if sudo test -w /etc/init; then
    echo "Downloading debugd-monitor.py..."
    sudo curl -fsSL "$REPO/debugd-monitor.py" -o /usr/local/bin/debugd-monitor.py
    sudo chmod 0755 /usr/local/bin/debugd-monitor.py
    echo "Downloading debugd-monitor.conf..."
    sudo curl -fsSL "$REPO/debugd-monitor.conf" -o /etc/init/debugd-monitor.conf
    sudo chmod 0644 /etc/init/debugd-monitor.conf
    sudo initctl reload-configuration
    sudo initctl restart debugd-monitor 2>/dev/null || sudo initctl start debugd-monitor
else
    sudo /usr/share/vboot/bin/make_dev_ssd.sh --remove_rootfs_verification --force
    read -r -p "Rootfs verification disabled. Reboot now? (Re-run install.sh after reboot) [Y/n]: " confirm </dev/tty
    [[ -z "$confirm" || "${confirm,,}" == y* ]] && sudo reboot
fi
