#!/usr/bin/env python3
"""Generate the original Rustudio Mobile+ launcher icon.

No Roblox branding, text, or copyrighted characters are used. The icon is a
simple geometric isometric block with a play triangle and a creation plus,
drawn procedurally so the source is reproducible and editable.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "assets" / "icons"
SIZE = 1024

BG = (12, 40, 48, 255)
TOP = (57, 217, 160, 255)
LEFT = (22, 165, 122, 255)
RIGHT = (13, 118, 99, 255)
EDGE = (7, 86, 74, 255)
WHITE = (235, 255, 248, 255)


def make_icon() -> Image.Image:
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Rounded-square app icon background.
    d.rounded_rectangle((40, 40, SIZE - 40, SIZE - 40), radius=220, fill=BG)
    d.rounded_rectangle(
        (64, 64, SIZE - 64, SIZE - 64),
        radius=200,
        outline=(35, 92, 94, 255),
        width=10,
    )

    # Isometric game-block / world cube.
    top = [(512, 232), (784, 384), (512, 536), (240, 384)]
    left = [(240, 384), (512, 536), (512, 776), (240, 624)]
    right = [(784, 384), (512, 536), (512, 776), (784, 624)]

    d.polygon(left, fill=LEFT)
    d.polygon(right, fill=RIGHT)
    d.polygon(top, fill=TOP)

    # Edges keep the cube readable when scaled down.
    d.line([(240, 384), (512, 536), (784, 384)], fill=EDGE, width=14, joint="curve")
    d.line([(512, 536), (512, 776)], fill=EDGE, width=14)
    d.line([(240, 384), (240, 624), (512, 776), (784, 624), (784, 384)], fill=EDGE, width=14, joint="curve")

    # Play triangle on the right face.
    d.polygon([(590, 476), (590, 620), (716, 548)], fill=WHITE)

    # Creation plus in the upper-left corner.
    d.rounded_rectangle((248, 208, 356, 244), radius=16, fill=WHITE)
    d.rounded_rectangle((284, 172, 320, 280), radius=16, fill=WHITE)

    return img


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    icon = make_icon()
    icon.save(OUT_DIR / "mobile-plus-logo-source.png")

    for size in (48, 64, 128, 256, 512):
        resized = icon.resize((size, size), Image.Resampling.LANCZOS)
        resized.save(OUT_DIR / f"mobile-plus-{size}.png", optimize=True)
        print(OUT_DIR / f"mobile-plus-{size}.png")


if __name__ == "__main__":
    main()
