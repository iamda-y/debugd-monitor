#!/usr/bin/env python3
from __future__ import annotations

import os
import signal
import subprocess
import time
from contextlib import contextmanager, suppress
from fnmatch import fnmatchcase
from typing import NamedTuple

STATE = 0
PPID  = 1
UTIME = 11
STIME = 12


class Proc(NamedTuple):
    comm:  bytes
    state: bytes
    ppid:  int
    tick:  int


def procs() -> dict[int, Proc]:
    output: dict[int, Proc] = {}
    for pid in filter(str.isdigit, os.listdir('/proc')):
        try:
            with open(f'/proc/{pid}/stat', 'rb') as file:
                data = file.read()
        except OSError:
            continue

        left = data.find(b'(')
        right = data.rfind(b')')
        if left == -1 or right == -1:
            continue

        fields = data[right + 2:].split()
        output[int(pid)] = Proc(
            data[left + 1:right],
            fields[STATE],
            int(fields[PPID]),
            int(fields[UTIME]) + int(fields[STIME]),
        )

    return output


def probe(pid: int) -> bool:
    try:
        fds = os.listdir(f'/proc/{pid}/fd')
    except OSError:
        return False

    for fd in fds:
        try:
            link = os.readlink(f'/proc/{pid}/fd/{fd}')
        except OSError:
            continue
        if fnmatchcase(link, '/dev/pts/* (deleted)'):
            return True
    return False


def stale(table: dict[int, Proc], pid: int) -> bool:
    proc = table.get(pid)
    parent = table.get(proc.ppid) if proc else None
    return (
        proc is not None
        and parent is not None
        and proc.comm == b'debugd'
        and parent.comm == b'debugd'
        and proc.state != b'Z'
        and probe(pid)
    )


def check() -> tuple[dict[int, Proc], float]:
    start = time.monotonic()
    time.sleep(1)
    return procs(), time.monotonic() - start


def purge() -> None:
    table = procs()
    child = {pid: proc.tick for pid, proc in table.items() if stale(table, pid)}
    if not child:
        return

    snapshot, delta = check()
    limit = os.sysconf('SC_CLK_TCK') * delta

    for debugd, observed in child.items():
        if not stale(snapshot, debugd):
            continue
        if (snapshot[debugd].tick - observed) * 100 < limit * 3:
            continue
        try:
            os.kill(debugd, signal.SIGKILL)
        except ProcessLookupError:
            continue
        print(time.strftime('%F %T'), f'dbus-monitor: killed {debugd}', flush=True)


@contextmanager
def shell():
    event = subprocess.Popen(
        [
            'dbus-monitor',
            '--system',
            "type='signal',"
            "interface='org.freedesktop.DBus',"
            "member='NameOwnerChanged'",
        ],
        stdout=subprocess.PIPE,
    )
    try:
        yield event.stdout
    finally:
        event.terminate()
        with suppress(Exception):
            event.stdout.close()
        event.wait()


def event(lines):  # yields once per client that left the bus
    watch = False
    args: list[bytes] = []
    for raw in lines:
        line = raw.strip()
        if line.startswith(b'signal '):
            watch, args = b'member=NameOwnerChanged' in line, []
        elif watch and line.startswith(b'string "'):
            args.append(line[8:-1])
            if len(args) == 3:
                watch = False
                if args[0].startswith(b':') and not args[2]:
                    yield


def fixes() -> None:
    if os.geteuid():
        raise SystemExit('dbus-monitor: must run as root')

    with shell() as lines:
        purge()
        for _ in event(lines):
            purge()

    raise SystemExit('dbus-monitor: exited')


def debugd() -> None:
    print('dbus-monitor: started', flush=True)
    fixes()


if __name__ == '__main__':
    debugd()


__author__ = 'Days'