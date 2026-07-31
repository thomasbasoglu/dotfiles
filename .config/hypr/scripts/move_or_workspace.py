#!/usr/bin/env python3

import json
import subprocess
import sys

def hyprctl_json(command):
    return json.loads(subprocess.check_output(["hyprctl", "-j", command], text = True))

def dispatch(*args):
    subprocess.run(["hyprctl", "dispatch", *args])

direction = sys.argv[1]     # This is right or left

clients = hyprctl_json("clients")
active = hyprctl_json("activewindow")

workspace = active["workspace"]["id"]

windows = [
    c for c in clients 
    if c["workspace"]["id"] == workspace and not c["floating"]
]

windows.sort(key=lambda w: w["at"][0])      # At the x position

index = next(i for i, w in enumerate(windows) if w["address"] == active["address"]) 

if direction == "l":
    if index == 0:
        dispatch("movetoworkspace", "-1")

    else:
        dispatch("movewindow", "l")

if direction == "r":
    if index == len(windows) - 1:
        dispatch("movetoworkspace", "+1")

    else:
        dispatch("movewindow", "r")
