# debugd-monitor

A zero-idle Upstart daemon that automatically reaps debugd workers left behind when `shell --isolated` disconnects.

**Related issue:** 
[b/598892770](https://issuetracker.google.com/issues/598892770)

## How It Works:

The daemon sleeps with zero CPU overhead and reacts the instant a D-Bus client disconnects. On each disconnect, it inspects child debugd workers to find any whose terminal has closed and that remain stuck consuming CPU. Only confirmed runaway workers are terminated, freeing CPU within a second while keeping active sessions and normal debugd operations completely uninterrupted.

## Installation:

#### <u>Requires ChromeOS Developer Mode with rootfs verification disabled.</u>

```shell
bash -c "$(curl -fsSL https://raw.githubusercontent.com/iamda-y/debugd-monitor/main/install.sh)"
```

## Verification:

```shell
status debugd-monitor
croslog --identifier=debugd-monitor
```

## Uninstallation:

```shell
# TODO
```