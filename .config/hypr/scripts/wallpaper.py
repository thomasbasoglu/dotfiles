
#!/usr/bin/env python3

import json
import random
import subprocess
import time
from pathlib import Path

WALLPAPER_DIR = Path.home() / "Pictures" / "Wallpapers"
INTERVAL = 600

PALETTE_SCRIPT = (
    Path.home()
    / ".config"
    / "hypr"
    / "scripts"
    / "generate-palette.py"
)


def get_wallpapers():
    if not WALLPAPER_DIR.is_dir():
        print(f"Wallpaper directory not found: {WALLPAPER_DIR}")
        return []

    return [
        path
        for path in WALLPAPER_DIR.iterdir()
        if path.is_file()
        and path.suffix.lower() in {".jpg", ".jpeg"}
    ]


def get_monitors():
    result = subprocess.run(
        ["hyprctl", "monitors", "-j"],
        capture_output=True,
        text=True,
        check=True,
    )

    monitors = json.loads(result.stdout)
    return [monitor["name"] for monitor in monitors]


def set_wallpaper(path):
    monitors = get_monitors()

    for monitor in monitors:
        result = subprocess.run(
            [
                "hyprctl",
                "hyprpaper",
                "wallpaper",
                f"{monitor},{path}",
            ],
            capture_output=True,
            text=True,
        )

        if result.returncode != 0:
            print(
                f"Failed to set wallpaper on {monitor}: "
                f"{result.stderr.strip()}"
            )

def wait_for_wallpaper(path, timeout=5):
    deadline = time.monotonic() + timeout
    expected = str(path.resolve())

    while time.monotonic() < deadline:
        result = subprocess.run(
            ["hyprctl", "hyprpaper", "listactive"],
            capture_output=True,
            text=True,
        )

        if result.returncode == 0:
            active = [
                line.split(":", 1)[1].strip()
                for line in result.stdout.splitlines()
                if ":" in line
            ]

            if expected in active:
                return True

        time.sleep(0.1)

    print(f"Timed out waiting for wallpaper refresh: {path}")
    return False

def generate_palette():
    if not PALETTE_SCRIPT.is_file():
        print(f"Palette script not found: {PALETTE_SCRIPT}")
        return

    result = subprocess.run(
        ["python3", str(PALETTE_SCRIPT)],
        capture_output=True,
        text=True,
    )

    if result.returncode == 0:
        print(result.stdout.strip())
    else:
        print(f"Palette generation failed: {result.stderr.strip()}")

def main():
    time.sleep(1)
    last_wallpaper = None

    while True:
        try:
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

            if wait_for_wallpaper(selected):
                generate_palette()
                last_wallpaper = selected 
                print(f"Wallpaper changed to: {selected}")

        except (subprocess.SubprocessError, json.JSONDecodeError, OSError) as error:
            print(f"Wallpaper rotation error: {error}")

        time.sleep(INTERVAL)


if __name__ == "__main__":
    main()
