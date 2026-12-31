#!/usr/bin/env python3
"""Report whether the pointer is over the centered Waybar clock area.

Polls the MangoWC IPC socket instead of using an overlay surface so clicks on
the clock still reach Waybar. Prints "1" / "0" on state changes.
"""
import json
import os
import socket
import sys
import time

INTERVAL = 0.05
HOT_WIDTH = float(sys.argv[1]) if len(sys.argv) > 1 else 150.0
HOT_HEIGHT = float(sys.argv[2]) if len(sys.argv) > 2 else 28.0
SOCKET_PATH = os.environ.get("MANGO_INSTANCE_SIGNATURE")


def query(command):
    sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    sock.settimeout(0.25)
    try:
        sock.connect(SOCKET_PATH)
        sock.sendall((command + "\n").encode())
        data = b""
        while not data.endswith(b"\n"):
            chunk = sock.recv(4096)
            if not chunk:
                break
            data += chunk
        return json.loads(data.decode())
    finally:
        sock.close()


def main():
    monitors = {}
    was_hot = False
    first = True

    while True:
        hot = False
        now = time.monotonic()
        if SOCKET_PATH:
            try:
                if not monitors:
                    info = query("get all-monitors")
                    monitors = {
                        m.get("name"): m
                        for m in info.get("monitors", [])
                        if m.get("name")
                    }
                pos = query("get cursorpos")
                name = pos.get("monitor")
                monitor = monitors.get(name)
                if monitor is None and name:
                    monitor = query("get monitor " + name)
                    monitors[name] = monitor
                if monitor is not None:
                    x = pos.get("x", -1)
                    y = pos.get("y", -1)
                    mx = monitor.get("x", 0)
                    my = monitor.get("y", 0)
                    mw = monitor.get("width", 0)
                    left = mx + (mw - HOT_WIDTH) / 2.0
                    hot = (
                        left <= x < left + HOT_WIDTH
                        and my <= y < my + HOT_HEIGHT
                    )
            except Exception:
                hot = False

        if first or hot != was_hot:
            print("1" if hot else "0", flush=True)
            was_hot = hot
            first = False
        time.sleep(INTERVAL)


if __name__ == "__main__":
    main()
