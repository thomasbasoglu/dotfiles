#!/usr/bin/env python3

import subprocess
import colorsys
import json
import sys
from collections import Counter
from pathlib import Path

from PIL import Image


THEME_DIR = Path.home() / ".config" / "hypr" / "palette"

BASE_BACKGROUND = (16, 19, 24)
BASE_FOREGROUND = (235, 239, 245)
BASE_MUTED = (151, 160, 174)
ERROR_COLOR = (255, 100, 110)
CURRENT_WALLPAPER = Path.home() / ".config/hypr/current-wallpaper"


def get_colors(wallpaper):
    image = Image.open(wallpaper).convert("RGB")
    image.thumbnail((150, 150))
    image = image.quantize(colors=8, method=Image.Quantize.MEDIANCUT)

    palette = image.getpalette()
    counts = image.getcolors(maxcolors=256)

    if not counts or not palette:
        return []

    colors = Counter()

    for count, index in counts:
        offset = index * 3
        rgb = tuple(palette[offset:offset + 3])
        colors[rgb] += count

    return colors.most_common()


def to_hex(rgb):
    return "#{:02x}{:02x}{:02x}".format(*rgb)


def mix(color_a, color_b, amount):
    """Blend color_a toward color_b by amount, from 0 to 1."""
    return tuple(
        round(a * (1 - amount) + b * amount)
        for a, b in zip(color_a, color_b)
    )


def luminance(rgb):
    channels = []

    for value in rgb:
        value = value / 255
        channels.append(
            value / 12.92
            if value <= 0.04045
            else ((value + 0.055) / 1.055) ** 2.4
        )

    return (
        0.2126 * channels[0]
        + 0.7152 * channels[1]
        + 0.0722 * channels[2]
    )


def contrast_ratio(color_a, color_b):
    light = max(luminance(color_a), luminance(color_b))
    dark = min(luminance(color_a), luminance(color_b))
    return (light + 0.05) / (dark + 0.05)


def choose_accents(colors):
    """Prefer saturated colors that aren't nearly black or white."""
    candidates = []

    for rgb, count in colors:
        hue, saturation, value = colorsys.rgb_to_hsv(
            *(channel / 255 for channel in rgb)
        )

        if saturation < 0.25 or not 0.20 < value < 0.95:
            continue

        score = saturation * (0.5 + min(count, 1000) / 2000)
        candidates.append((score, hue, rgb))

    candidates.sort(reverse=True)

    if not candidates:
        fallback = colors[0][0]
        return fallback, mix(fallback, (255, 255, 255), 0.25)

    accent = candidates[0][2]
    accent_hue = candidates[0][1]

    alternate = next(
        (
            rgb
            for _, hue, rgb in candidates[1:]
            if min(
                abs(hue - accent_hue),
                1 - abs(hue - accent_hue),
            ) >= 0.12
        ),
        None,
    )

    if alternate is None:
        alternate_hue = (accent_hue + 0.45) % 1
        alternate = colorsys.hsv_to_rgb(
            alternate_hue, 0.55, 0.95
        )
        alternate = tuple(round(channel * 255) for channel in alternate)

    return accent, alternate


def ensure_contrast(color, background, minimum=3.0):
    """Brighten an accent until it has usable contrast on the background."""
    if contrast_ratio(color, background) >= minimum:
        return color

    for amount in (0.10, 0.20, 0.30, 0.40, 0.50, 0.60, 0.70, 0.80, 0.90, 1.0):
        candidate = mix(color, (255, 255, 255), amount)

        if contrast_ratio(candidate, background) >= minimum:
            return candidate

    return (255, 255, 255)


def build_palette(colors, wallpaper):
    extracted = [rgb for rgb, _ in colors]
    dominant = extracted[0]

    accent, accent_alt = choose_accents(colors)

    # Keep the desktop dark, but subtly tint the background from the wallpaper.
    background = mix(BASE_BACKGROUND, dominant, 0.12)
    surface = mix(background, (255, 255, 255), 0.07)
    border = mix(background, accent, 0.35)

    accent = ensure_contrast(accent, background)
    accent_alt = ensure_contrast(accent_alt, background)

    roles = {
        "background": background,
        "surface": surface,
        "foreground": BASE_FOREGROUND,
        "muted": BASE_MUTED,
        "accent": accent,
        "accent_alt": accent_alt,
        "border": border,
        "error": ERROR_COLOR,
    }

    return {
        "schema_version": 1,
        "source": {
            "wallpaper": str(wallpaper),
        },
        # Keep these for compatibility with the original generator.
        "wallpaper": str(wallpaper),
        "colors": [to_hex(rgb) for rgb in extracted],
        "dominant": to_hex(dominant),
        "mode": "dark",
        "roles": {
            name: to_hex(rgb)
            for name, rgb in roles.items()
        },
    }


def update_hyprlock(roles):
    config = Path.home() / ".config/hypr/hyprlock.conf"

    if not config.exists():
        print("Hyprlock config not found; skipping theme update.")
        return

    text = config.read_text(encoding="utf-8")

    def rgba(role, alpha="ff"):
        color = roles[role].lstrip("#")
        return f"rgba({color}{alpha})"

    replacements = {
        "background": {
            "color": rgba("background"),
        },
        "label": {
            "color": rgba("foreground", "cc"),
        },
        "input-field": {
            "inner_color": rgba("background"),
            "font_color": rgba("foreground"),
            "outer_color": rgba("accent", "66"),
            "check_color": rgba("accent"),
            "fail_color": rgba("error"),
            "capslock_color": rgba("accent_alt"),
            "placeholder_text_color": rgba("muted"),
        },
    }

    lines = text.splitlines()
    output = []
    current_block = None
    found = {block: set() for block in replacements}

    for line in lines:
        stripped = line.strip()

        if stripped.endswith("{"):
            current_block = stripped[:-1].strip()
            output.append(line)
            continue

        if stripped == "}":
            if current_block in replacements:
                for key, value in replacements[current_block].items():
                    if key not in found[current_block]:
                        output.append(f"    {key} = {value}")
            output.append(line)
            current_block = None
            continue

        if current_block in replacements and "=" in stripped:
            key = stripped.split("=", 1)[0].strip()
            if key in replacements[current_block]:
                value = replacements[current_block][key]
                output.append(f"    {key} = {value}")
                found[current_block].add(key)
                continue

        output.append(line)

    config.write_text("\n".join(output) + "\n", encoding="utf-8")
    print(f"Updated Hyprlock colors: {config}")


def get_active_wallpaper():
    result = subprocess.run(
        ["hyprctl", "hyprpaper", "listactive"],
        capture_output=True,
        text=True,
        check=True,
    )

    for line in result.stdout.splitlines():
        if ":" in line:
            _, path = line.split(":", 1)
            wallpaper = Path(path.strip()).expanduser()

            if wallpaper.is_file():
                return wallpaper

    raise RuntimeError("Could not detect an active wallpaper")


def main():
    if len(sys.argv) > 2:
        raise SystemExit("Usage: generate-palette.py wallpaper-path")

    if len(sys.argv) == 2:
        wallpaper = Path(sys.argv[1]).expanduser()
    else:
        wallpaper = get_active_wallpaper()

    if not wallpaper.is_file():
        raise SystemExit(f"Wallpaper not found: {wallpaper}")

    CURRENT_WALLPAPER = Path.home() / ".config/hypr/current-wallpaper"
    CURRENT_WALLPAPER.parent.mkdir(parents=True, exist_ok=True)
    CURRENT_WALLPAPER.unlink(missing_ok=True)
    CURRENT_WALLPAPER.symlink_to(wallpaper.resolve())

    colors = get_colors(wallpaper)

    if not colors:
        raise SystemExit("Could not extract colors from wallpaper")

    palette = build_palette(colors, wallpaper)

    THEME_DIR.mkdir(parents=True, exist_ok=True)

    output = THEME_DIR / "palette.json"
    output.write_text(
        json.dumps(palette, indent=2) + "\n",
        encoding="utf-8",
    )

    update_hyprlock(palette["roles"])
    print(f"Generated palette: {output}")
    print(f"Dominant color: {palette['dominant']}")
    print(f"Accent: {palette['roles']['accent']}")

    # Regenerate Kitty and Zsh themes from the new palette.
    theme_adapter = theme_adapter = Path(__file__).resolve().with_name("kitty-theme.py") 
    subprocess.run(
        [sys.executable, str(theme_adapter)],
        check=True,
    )


if __name__ == "__main__":
    main()
