"""Contact sheets for the pixel-art review: python3 tools/preview.py OUT_DIR"""
import sys
from PIL import Image
from sprites import *

out = sys.argv[1]
bg = (40, 34, 52, 255)


def sheet(cells, cols, name):
    w = max(c.width for c in cells) + 8
    h = max(c.height for c in cells) + 8
    im = Image.new("RGBA", (w * cols, h * -(-len(cells) // cols)), bg)
    for i, c in enumerate(cells):
        im.alpha_composite(c, (i % cols * w + 4, i // cols * h + 4))
    im.save(f"{out}/{name}.png")


sheet([f().image(6) for f in WEAPONS + SHIELDS + HELMS], 15, "gear")
sheet([knight(f).image(6) for f in range(4)] + [knight(f, WEAPONS[i], SHIELDS[i], HELMS[i]).image(6) for i, f in ((0, 0), (0, 1), (0, 2), (0, 3))], 4, "knight")
sheet([knight(i % 4, WEAPONS[i], SHIELDS[i], HELMS[i]).image(4) for i in range(15)], 5, "sets")
sheet([f().image(6) for f in BOSSES] + [f().image(6) for f in UI.values()], 5, "bosses")
n = [len(f().packed()) for f in WEAPONS + SHIELDS + HELMS]
print("gear rects avg/max", sum(n) / 45, max(n), "| hamster", [len(hamster(i).packed()) for i in range(4)], "| boss", [len(f().packed()) for f in BOSSES])
