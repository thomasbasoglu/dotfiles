#!/usr/bin/env python3

import subprocess

def get_setting(key):
    result = subprocess.run(
        ["gsettings", "get", "org.gnome.desktop.interface", key],
        capture_output=True,
        text=True,
        check=True,
    )
    return result.stdout.strip().strip("'")


def set_setting(key, value):
    subprocess.run(
        ["gsettings", "set", "org.gnome.desktop.interface", key, value],
        check=True,
    )


dark_mode = get_setting("color-scheme") == "prefer-dark"

if dark_mode:
    set_setting("color-scheme", "prefer-light")
    set_setting("gtk-theme", "Adwaita")
else:
    set_setting("color-scheme", "prefer-dark")
    set_setting("gtk-theme", "Adwaita-dark")
