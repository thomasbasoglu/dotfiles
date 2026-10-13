#!/usr/bin/env python3

from pathlib import Path
import random
import subprocess
import time

WALLPAPER_DIR = Path.home() / "Pictures" / "Wallpapers"
INTERVAL = 600


def get_wallpapers():
    return [
        path
        for path in WALLPAPER_DIR.iterdir()
        if path.is_file() and path.suffix.lower() in {".jpg", ".jpeg"}
    ]


def get_monitors():
    result = subprocess.run(
        ["hyprctl", "monitors", "-j"],
        capture_output=True,
        text=True,
        check=True,
    )

    import json
    monitors = json.loads(result.stdout)

    return [monitor["name"] for monitor in monitors]


def set_wallpaper(path):
    for monitor in get_monitors():
        subprocess.run([
            "hyprctl",
            "hyprpaper",
            "wallpaper",
            f"{monitor},{path}",
        ])


def main():
    time.sleep(1)

    last_wallpaper = None

    while True:
        wallpapers = get_wallpapers()

        if not wallpapers:
            time.sleep(INTERVAL)
            continue

        choices = [
            wallpaper
            for wallpaper in wallpapers
            if wallpaper != last_wallpaper
        ]

        selected = random.choice(choices or wallpapers)

        set_wallpaper(selected)
    
        subprocess.run([
            "python3",
            str(Path.home() / ".config/hypr/scripts/browser-theme.py"),
            str(selected),
        ], check=False)

        last_wallpaper = selected

        time.sleep(INTERVAL)


if __name__ == "__main__":
    main()
