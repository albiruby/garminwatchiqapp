# Draws the 54x54 launcher icon in the Night Forest palette.
# Usage: python -I tools/make-icon.py resources/drawables/launcher_icon.png
import sys
from PIL import Image, ImageDraw

S = 54
img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(img)

BG = (0x17, 0x27, 0x22)
PANEL = (0x1E, 0x33, 0x29)
CREAM = (0xFC, 0xF4, 0xC5)
CORAL = (0xFA, 0x5D, 0x52)
GOLD = (0xFF, 0xC8, 0x3D)
AQUA = (0x50, 0xD8, 0xC8)
MOSS = (0x58, 0xD7, 0x53)
INK = (0x0B, 0x1A, 0x12)

# Cream rim keeps the dark icon readable on every launcher background.
d.ellipse([0, 0, S - 1, S - 1], fill=CREAM + (255,))
d.ellipse([3, 3, S - 4, S - 4], fill=BG + (255,))
d.ellipse([7, 34, S - 8, S - 6], fill=PANEL + (255,))
d.rectangle([8, 44, S - 9, 46], fill=MOSS + (255,))

for x, y in ((10, 9), (42, 11), (44, 37), (9, 35)):
    d.rectangle([x, y, x + 2, y + 2], fill=AQUA + (255,))

mushroom = [
    "..............",
    ".....kkkkk.....",
    "...kkCCCCCkk...",
    "..kCCdCCdCCk...",
    ".kCCCCCCCCCk...",
    ".kCdCCCCCdCk...",
    ".kCCCCCCCCCk...",
    "..kkkSSSSkkk...",
    "....kSSSSk.....",
    "....kSSSSk.....",
    "....kSSSSk.....",
    ".....kkkk......",
]
pal = {"k": INK, "C": CORAL, "d": GOLD, "S": CREAM}
px = 3
ox = (S - len(mushroom[0]) * px) // 2
oy = 4
for y, row in enumerate(mushroom):
    for x, ch in enumerate(row):
        if ch in pal:
            d.rectangle([ox + x * px, oy + y * px,
                         ox + x * px + px - 1, oy + y * px + px - 1],
                        fill=pal[ch] + (255,))

img.save(sys.argv[1])
print("wrote", sys.argv[1])
