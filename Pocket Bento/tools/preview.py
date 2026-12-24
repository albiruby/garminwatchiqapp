"""Contact sheet of all sprites: python3 preview.py out.png"""
import sys
from PIL import Image, ImageDraw
from content import DISHES
from sprites import ALL, UI_KEYS
S = 4
img = Image.new("RGB", (8 * 118, 7 * 128), (0x7F, 0xC8, 0x4A))
d = ImageDraw.Draw(img)
for i, (k, en, _) in enumerate(DISHES + [(k, k, "") for k in UI_KEYS]):
    pal, g = ALL[k]
    ox, oy = (i % 8) * 118 + 11, (i // 8) * 128 + 8
    for y in range(24):
        for x in range(24):
            if g[y][x]:
                c = pal[g[y][x] - 1]
                d.rectangle([ox + x * S, oy + y * S, ox + x * S + S - 1, oy + y * S + S - 1], fill=(c >> 16, c >> 8 & 255, c & 255))
    d.text((ox, oy + 100), en, fill=(20, 40, 10))
img.save(sys.argv[1])
print(max(len(p) for p, _ in ALL.values()), "colours max")
