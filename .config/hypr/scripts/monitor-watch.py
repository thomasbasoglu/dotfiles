#!/usr/bin/env python3

import json
import subprocess
import time

CHECK_INTERVAL = 2

LAPTOP = "eDP-1"
EXTERNAL = "HDMI-A-1"


def get_monitors():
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


def run_lua(code):
    return subprocess.run(
        ["hyprctl", "eval", code],
        capture_output=True,
        text=True,
    )


def assign_workspace_1(monitor):
    code = (
        'hl.workspace_rule({ '
        'workspace = "1", '
        f'monitor = "{monitor}" '
        '})'
    )

    result = run_lua(code)

    if result.returncode == 0:
        print(f"Workspace 1 assigned to {monitor}")
    else:
        print(f"Failed to assign workspace 1: {result.stderr}")


def main():
    last_state = None

    while True:
        monitors = get_monitors()

        if monitors is not None:
            connected = {monitor["name"] for monitor in monitors}

            if connected != last_state:
                if EXTERNAL in connected:
                    assign_workspace_1(EXTERNAL)
                elif LAPTOP in connected:
                    assign_workspace_1(LAPTOP)

                last_state = connected

        time.sleep(CHECK_INTERVAL)


if __name__ == "__main__":
    main()
