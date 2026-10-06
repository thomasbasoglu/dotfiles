#!/usr/bin/env python3

import json
import subprocess
import sys


def hyprctl_json(command):
    return json.loads(
        subprocess.check_output(
            ["hyprctl", "-j", command],
            text=True
        )
    )


def move_window(direction):
    subprocess.run([
        "hyprctl",
        "eval",
        f'hl.dispatch(hl.dsp.window.move({{ direction = "{direction}" }}))'
    ])


def move_to_workspace(direction):
    subprocess.run([
        "hyprctl",
        "eval",
        f'hl.dispatch(hl.dsp.window.move({{ workspace = "{direction}" }}))'
    ])


direction = sys.argv[1]

clients = hyprctl_json("clients")
active = hyprctl_json("activewindow")

workspace = active["workspace"]["id"]

windows = [
    client
    for client in clients
    if client["workspace"]["id"] == workspace
    and not client["floating"]
]

windows.sort(key=lambda window: window["at"][0])

index = next(
    (
        i
        for i, window in enumerate(windows)
        if window["address"] == active["address"]
    ),
    None,
)

if index is None:
    sys.exit(0)


if direction == "l":
    if index == 0:
            if workspace > 1:
                move_to_workspace("-1")
    else:
        move_window("left")

elif direction == "r":
    if index == len(windows) - 1:
        move_to_workspace("+1")
    else:
        move_window("right")

elif direction == "u":
    move_window("up")

elif direction == "d":
    move_window("down")
