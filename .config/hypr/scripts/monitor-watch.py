#!/usr/bin/env python3

import json
import subprocess
import time

CHECK_INTERVAL = 2

def get_monitor_state():
    try:
        result = subprocess.run(
            ["hyprctl", "monitors", "-j"],
            capture_output=True,
            text=True,
            check=True,
        )
        return json.loads(result.stdout)
    except (subprocess.SubprocessError, json.JSONDecodeError):
        return None


def apply_layout(monitors):
    x = 0

    for monitor in monitors:
        name = monitor["name"]
        width = monitor["width"]
        height = monitor["height"]
        refresh = monitor["refreshRate"]
        scale = monitor.get("scale", 1)

        mode = f"{width}x{height}@{refresh:.3f}"
        position = f"{x}x0"

        command = (
            f"monitor {name},{mode},{position},{scale}"
        )

        result = subprocess.run(
            ["hyprctl", "keyword", command],
            capture_output=True,
            text=True,
        )

        if result.returncode != 0:
            print(f"Failed to configure {name}: {result.stderr.strip()}")
            continue

        print(f"{name}: {mode}, position={position}, scale={scale}")

        x += int(width / scale)


def main():
    last_state = None

    while True:
        monitors = get_monitor_state()

        if monitors is not None:
            state = tuple(
                sorted(monitor["name"] for monitor in monitors)
            )

            if state != last_state:
                apply_layout(monitors)
                last_state = state

        time.sleep(CHECK_INTERVAL)

if __name__ == "__main__":
    main()
