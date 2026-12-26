# debugd-monitor

A zero-idle Upstart daemon that automatically reaps debugd workers left behind when `shell --isolated` disconnects.

**Related issue:** 
[b/598892770](https://issuetracker.google.com/issues/598892770)

## How It Works:

The daemon sleeps with zero CPU overhead and reacts the instant a D-Bus client disconnects. On each disconnect, it inspects child debugd workers to find any whose terminal has closed and that remain stuck consuming CPU. Only confirmed runaway workers are terminated, freeing CPU within a second while keeping active sessions and normal debugd operations completely uninterrupted.

## Installation:

#### <u>Requires ChromeOS Developer Mode</u>
#### <u>Installation disables rootfs verification.</u>

```shell
sudo mkdir -p /usr/local/bin/debugd-monitor
curl -fsSL [https://github.com/iamda-y/debugd-monitor/archive/refs/heads/main.zip](https://github.com/iamda-y/debugd-monitor/archive/refs/heads/main.zip) -o /tmp/debugd-monitor.zip
sudo bsdtar -xf /tmp/debugd-monitor.zip --strip-components=1 -C /usr/local/bin/debugd-monitor
sudo /usr/local/bin/debugd-monitor/install.sh
```

## Uninstallation:

```shell
sudo /usr/local/bin/debugd-monitor/uninstall.sh
```