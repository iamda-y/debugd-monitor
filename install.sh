#!/bin/bash
set -e
REPO="https://raw.githubusercontent.com/iamda-y/debugd-monitor/main"
if sudo test -w /etc/init || sudo mount -o remount,rw / 2>/dev/null; then
    echo "Installing debugd-monitor..."
    sudo curl -fsSL "$REPO/debugd-monitor.py" -o /usr/local/bin/debugd-monitor.py
    sudo chmod 0755 /usr/local/bin/debugd-monitor.py
    sudo curl -fsSL "$REPO/debugd-monitor.conf" -o /etc/init/debugd-monitor.conf
    sudo chmod 0644 /etc/init/debugd-monitor.conf
    sudo initctl reload-configuration
    sudo initctl restart debugd-monitor 2>/dev/null || sudo initctl start debugd-monitor
    echo "Done."
else
    echo "Disabling rootfs verification..."
    sudo /usr/share/vboot/bin/make_dev_ssd.sh --remove_rootfs_verification --force
    echo "Re-run install.sh after rebooting."
    read -r -p "Reboot now? [Y/n]: " confirm </dev/tty
    [[ -z "$confirm" || "${confirm,,}" == y* ]] && sudo reboot
fi
