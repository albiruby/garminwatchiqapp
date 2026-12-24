# Draws the launcher icons: a capybara with a yuzu on its head in a round bath.
# Usage: python tools/make-icon.py
import os
import sys

from PIL import Image, ImageDraw

sys.dont_write_bytecode = True
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "tools"))
import sprite_art as art  # noqa: E402

SIZES = {54: "resources", 56: "resources-icon56", 60: "resources-icon60", 65: "resources-icon65", 70: "resources-icon70"}
PAL = dict(zip("KBSLA", art.MAIN_PAL), E=art.MAIN_PAL[0])


def rows(text):
    return text.strip("\n").split("\n")


def put(img, grid, pal, ox, oy, s):
    d = ImageDraw.Draw(img)
    for y, r in enumerate(grid):
        for x, c in enumerate(r):
            if c in pal:
                d.rectangle([ox + x * s, oy + y * s, ox + x * s + s - 1, oy + y * s + s - 1], fill="#" + pal[c])


for size, folder in SIZES.items():
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([0, 0, size - 1, size - 1], fill="#7C7F86")
    d.ellipse([3, 3, size - 4, size - 4], fill="#2F8FA8")
    inner = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    half = rows(art.HALF["capybara"])
    ox, oy = size // 2 - 24, size // 2 - 13
    put(inner, [r + r[::-1] for r in half], PAL, ox, oy, 2)
    yuzu, sink, pal = art.OVERLAY["yuzu"]
    g = rows(yuzu)
    put(inner, g, {str(i + 1): c for i, c in enumerate(pal)}, size // 2 - len(g[0]),
        oy + (art.HEAD_TOP["capybara"] - len(g) + sink) * 2, 2)
    ImageDraw.Draw(inner).rectangle([0, oy + 36, size, size], fill="#58BDBB")
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).ellipse([3, 3, size - 4, size - 4], fill=255)
    img.paste(inner, (0, 0), Image.composite(inner.getchannel("A"), Image.new("L", (size, size), 0), mask))
    out = os.path.join(ROOT, folder, "drawables")
    os.makedirs(out, exist_ok=True)
    img.save(os.path.join(out, "launcher_icon.png"))
    with open(os.path.join(out, "drawables.xml"), "w", newline="\n") as f:
        f.write('<drawables>\n    <bitmap id="LauncherIcon" filename="launcher_icon.png"/>\n</drawables>\n')
print("icons:", ", ".join(map(str, SIZES)))
