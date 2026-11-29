"""Write the Night Forest palette exports and swatch sheet.

Usage: python tools/make-palette.py
Outputs:
    docs/palette/master_palette.gpl
    docs/palette/master_palette.hex
    docs/palette/palette_swatches.png
"""
import pathlib

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "palette"

COLORS = [
    ("BG", 0x172722, "deep forest background"),
    ("PANEL", 0x1E3329, "raised list and card backing"),
    ("PANEL2", 0x243D31, "second panel step"),
    ("CREAM", 0xFCF4C5, "primary text"),
    ("MUTED", 0xA9C39A, "secondary text"),
    ("LOCKED", 0x7C9A6B, "disabled and locked"),
    ("CORAL", 0xFA5D52, "action and selected row"),
    ("GOLD", 0xFFC83D, "value, price, secondary action"),
    ("AQUA", 0x50D8C8, "progress and discovery"),
    ("GREEN", 0x58D753, "success and ON"),
    ("VIOLET", 0xA6439E, "rare accent"),
    ("OUTLINE", 0x0B1A12, "panels and sprite outline"),
    ("SHADOW", 0x0A1710, "drop shadow"),
    ("MOSS", 0x72E23E, "sunlit garden grass"),
    ("MOSS_D", 0x3E8E2A, "shaded garden grass"),
    ("PATH", 0xC8E39A, "garden path"),
    ("WATER", 0x4FA8E8, "pond water"),
    ("STONE", 0x8A9A8C, "stone and arch"),
    ("BARK", 0x8A5A3A, "stump and wood"),
    ("NIGHT", 0x1A2230, "night sky shift"),
    ("LIGHT", 0xFFF8DD, "sparkle and highlight"),
]


def lum(h):
    r = (h >> 16) & 255
    g = (h >> 8) & 255
    b = h & 255

    def f(c):
        c = c / 255.0
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4

    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)


def contrast(a, b):
    l1, l2 = lum(a), lum(b)
    if l1 < l2:
        l1, l2 = l2, l1
    return (l1 + 0.05) / (l2 + 0.05)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    bg = 0x172722

    gpl = ["GIMP Palette", "Name: MUSHROOM TALES Night Forest", "Columns: 4", "#"]
    for name, c, role in COLORS:
        gpl.append("%3d %3d %3d %s" % ((c >> 16) & 255, (c >> 8) & 255, c & 255, name))
    (OUT / "master_palette.gpl").write_text("\n".join(gpl) + "\n", encoding="utf-8")

    hexlines = ["# MUSHROOM TALES Night Forest palette",
                "# token hex role contrast-against-BG"]
    for name, c, role in COLORS:
        hexlines.append("%-8s %06X %s %.2f:1" % (name, c, role, contrast(c, bg)))
    (OUT / "master_palette.hex").write_text("\n".join(hexlines) + "\n", encoding="utf-8")

    cell_w, cell_h = 180, 72
    cols = 4
    rows = (len(COLORS) + cols - 1) // cols
    img = Image.new("RGB", (cols * cell_w, rows * cell_h + 44), (0x17, 0x27, 0x22))
    d = ImageDraw.Draw(img)
    try:
        font = ImageFont.truetype("C:/Windows/Fonts/consola.ttf", 12)
        small = ImageFont.truetype("C:/Windows/Fonts/consola.ttf", 10)
    except OSError:
        font = ImageFont.load_default()
        small = font
    d.text((12, 12), "MUSHROOM TALES - NIGHT FOREST", font=font, fill=(0xFC, 0xF4, 0xC5))
    for i, (name, c, role) in enumerate(COLORS):
        x = (i % cols) * cell_w
        y = 40 + (i // cols) * cell_h
        rgb = ((c >> 16) & 255, (c >> 8) & 255, c & 255)
        d.rectangle([x + 6, y + 6, x + cell_w - 6, y + cell_h - 6], fill=rgb,
                    outline=(0x0B, 0x1A, 0x12))
        fg = (0x0B, 0x1A, 0x12) if lum(c) > 0.35 else (0xFC, 0xF4, 0xC5)
        d.text((x + 12, y + 12), name, font=font, fill=fg)
        d.text((x + 12, y + 30), "#%06X" % c, font=small, fill=fg)
        d.text((x + 12, y + 46), "%.2f:1" % contrast(c, bg), font=small, fill=fg)
    img.save(OUT / "palette_swatches.png")
    print("wrote palette exports and swatches")


if __name__ == "__main__":
    main()
