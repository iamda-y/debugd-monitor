#!/bin/bash
set -e

DIR="/usr/local/bin/debugd-monitor"
CONF="/etc/init/debugd-monitor.conf"
ZIP="/tmp/debugd-monitor.zip"

if sudo test -w /etc/init || sudo mount -o remount,rw / 2>/dev/null; then
    echo "Installing debugd-monitor..."
    sudo chmod 0755 "$DIR/debugd-monitor.py" "$DIR/install.sh" "$DIR/uninstall.sh"
    sudo cp "$DIR/debugd-monitor.conf" "$CONF"
    sudo chmod 0644 "$CONF"
    sudo rm -f "$ZIP"
    sudo initctl reload-configuration
    sudo initctl restart debugd-monitor 2>/dev/null || sudo initctl start debugd-monitor
    echo ""
    status debugd-monitor
    croslog --identifier=debugd-monitor --lines=5 2>/dev/null || true
else
    echo "Disabling rootfs verification..."
    sudo /usr/share/vboot/bin/make_dev_ssd.sh --remove_rootfs_verification --force
    echo "Re-run 'sudo $DIR/install.sh' after rebooting."
    read -r -p "Reboot now? [Y/n]: " confirm </dev/tty
    [[ -z "$confirm" || "${confirm,,}" == y* ]] && sudo reboot
fi
