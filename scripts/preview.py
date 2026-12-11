#!/usr/bin/env python3
"""Draws the icons the file manager uses most from a theme into a PNG.

Usage: preview.py THEME_DIR OUT.png [SIZE]

Each icon is drawn with rsvg-convert, the way librsvg draws it in WayStep's
file manager, from the theme's largest copy. Needs Pillow.
"""
import io
import os
import subprocess
import sys

from PIL import Image

NAMES = [
    "folder", "folder-open", "user-home", "user-desktop", "folder-documents",
    "folder-download", "folder-music", "folder-pictures", "folder-videos",
    "folder-remote", "user-trash", "user-trash-full",
    "text-x-generic", "text-html", "text-x-script", "image-x-generic",
    "audio-x-generic", "video-x-generic", "application-pdf",
    "application-x-executable", "package-x-generic", "x-office-document",
    "drive-harddisk", "unknown",
]


def find(theme, name):
    """The largest file for `name` in `theme`, preferring SVG."""
    best = None
    for root, _, files in os.walk(theme):
        if "symbolic" in root:
            continue
        for ext in (".svg", ".png"):
            if name + ext in files:
                size = int(os.path.basename(os.path.dirname(root)).split("x")[0] or 0)
                key = (ext == ".svg", size)
                if best is None or key > best[0]:
                    best = (key, os.path.join(root, name + ext))
    return best and best[1]


def render(path, size):
    if path.endswith(".png"):
        return Image.open(path).convert("RGBA").resize((size, size), Image.LANCZOS)
    png = subprocess.run(["rsvg-convert", "-w", str(size), "-h", str(size), path],
                         capture_output=True, check=True).stdout
    return Image.open(io.BytesIO(png)).convert("RGBA")


def main():
    theme, out = sys.argv[1], sys.argv[2]
    size = int(sys.argv[3]) if len(sys.argv) > 3 else 96
    cols, gap = 6, size // 6
    rows = (len(NAMES) + cols - 1) // cols
    sheet = Image.new("RGBA", (cols * (size + gap) + gap, rows * (size + gap) + gap), "white")
    for i, name in enumerate(NAMES):
        path = find(theme, name)
        if path is None:
            print(f"missing: {name}", file=sys.stderr)
            continue
        sheet.alpha_composite(render(path, size),
                              (gap + i % cols * (size + gap), gap + i // cols * (size + gap)))
    sheet.save(out)


main()
