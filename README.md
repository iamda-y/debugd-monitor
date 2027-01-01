# debugd-monitor

  The daemon reaps orphaned `debugd` workers left behind `shell --isolated` disconnections.  
  The daemon instantly terminates runaway processes while leaving active sessions untouched.  
The daemon idles with zero CPU usage and wakes immediately when a D-Bus client disconnects.  
The daemon checks child `debugd` workers for closed terminals paired with high CPU activity.  

## Installation

```bash
sudo mkdir -p /usr/local/bin/debugd-monitor
curl -fsSL https://github.com/iamda-y/debugd-monitor/archive/refs/heads/main.zip -o /tmp/debugd-monitor.zip
sudo bsdtar -xf /tmp/debugd-monitor.zip --strip-components=1 -C /usr/local/bin/debugd-monitor
rm -f /tmp/debugd-monitor.zip
sudo /usr/local/bin/debugd-monitor/install.sh
```

## Uninstallation

```bash
sudo /usr/local/bin/debugd-monitor/uninstall.sh
```

**Related issue:** b/598892770
