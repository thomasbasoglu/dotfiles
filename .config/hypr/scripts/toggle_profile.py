#!/usr/bin/env python3

import subprocess

profiles = ["Quiet", "Balanced", "Performance"]

result = subprocess.run(["asusctl", "profile", "get"], capture_output=True, text=True)
output = result.stdout

current = "Balanced"

for line in output.splitlines():
    if line.startswith("Active profile:"):
        current = line.split(":")[1].strip()
        break

# Find the next profile
index = profiles.index(current)
new_profile = profiles[(index+1) % len(profiles)]

subprocess.run(["asusctl", "profile", "set", new_profile], capture_output=True, text=True)

# Notfy on change
subprocess.run(["notify-send", "ASUS Profile", f"Switched to {new_profile}"])
    
