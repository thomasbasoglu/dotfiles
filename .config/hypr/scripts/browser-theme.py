#!/usr/bin/env python3

import json
import sys
from pathlib import Path

from PIL import Image
from collections import Counter

THEME_DIR = (
    Path.home()
    / ".config"
    / "hypr"
    / "browser-theme"
)


def get_colors(wallpaper):
    image = Image.open(wallpaper).convert("RGB")
    image.thumbnail((150, 150))
    image = image.quantize(colors=8, method=Image.Quantize.MEDIANCUT)

    palette = image.getpalette()
    counts = image.getcolors()

    colors = Counter()

    for count, index in counts:
        offset = index * 3
        rgb = tuple(palette[offset:offset + 3])
        colors[rgb] += count

    return colors.most_common()


def to_hex(rgb):
    return "#{:02x}{:02x}{:02x}".format(*rgb)


def main():
    if len(sys.argv) != 2:
        raise SystemExit("Usage: browser-theme.py /path/to/wallpaper.jpg")

    wallpaper = Path(sys.argv[1]).expanduser()

    if not wallpaper.is_file():
        raise SystemExit(f"Wallpaper not found: {wallpaper}")

    colors = get_colors(wallpaper)

    if not colors:
        raise SystemExit("Could not extract colors from wallpaper")

    palette = [to_hex(rgb) for rgb, _ in colors[:8]]

    THEME_DIR.mkdir(parents=True, exist_ok=True)

    output = THEME_DIR / "palette.json"
    output.write_text(
        json.dumps(
            {
                "wallpaper": str(wallpaper),
                "colors": palette,
                "dominant": palette[0],
            },
            indent=2,
        )
        + "\n"
    )

    print(f"Generated palette: {output}")
    print(f"Dominant color: {palette[0]}")


if __name__ == "__main__":
    main()
