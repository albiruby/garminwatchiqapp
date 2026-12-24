# Bakes fonts/src/PixelifySans.ttf into Connect IQ BMFont resources (.fnt + .png),
# rendered without antialiasing so glyph edges stay pixel-sharp like the sprites.
# The layout is written for 390 px and scaled with Ui.s(); fonts are baked per screen size
# instead, so text stays sharp on every watch:
#   resources/fonts                    390 x 390 (Forerunner 165 and the base set)
#   resources-round-WxH/fonts          the same sizes scaled by W / 390
# Usage: python -I tools/make-fonts.py            all sets
#        python -I tools/make-fonts.py --scaled   only the per-resolution sets
#        python -I tools/make-fonts.py --redraw   only the clearer glyphs, in the baked atlases
import os
import re
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "fonts", "src", "PixelifySans.ttf")
OUT = os.path.join(ROOT, "resources", "fonts")
BASE = 390
SCREENS = [360, 416, 454]   # round AMOLED screens other than 390
# FreeType's 1-bit hinting garbles Pixelify Sans at these sizes ("2" turns into "8");
# a set that would land on one takes the nearest clean size instead.
BAD_PX = {12, 17, 18}


def clean_size(px):
    for d in (0, 1, -1, 2, -2):
        if px + d not in BAD_PX:
            return px + d
    return px
CHARS = "".join(chr(c) for c in range(32, 127))

# id, pixel size, weight (variable axis)
SETS = [("PixS", 20, 500), ("PixM", 26, 500), ("PixL", 34, 600)]

# In Pixelify Sans 2 and 3 look like 8, 5 like S, 7 like 1, B like G, C like O, c like o and
# f like F. The game is full of prices, so these are redrawn inside the original glyph's box.
REDRAW = {
    "2": ["####.", "....#", "....#", ".###.", "#....", "#....", "#####"],
    "3": ["####.", "....#", "....#", ".###.", "....#", "....#", "####."],
    "5": ["#####", "#....", "#....", "####.", "....#", "#...#", ".###."],
    "7": ["#####", "....#", "....#", "...#.", "...#.", ".##..", ".##.."],
    "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
    "C": [".####", "#....", "#....", "#....", "#....", "#....", ".####"],
    "c": [".####", "#....", "#....", "#....", "#....", "#....", ".####"],
    "f": ["..###", ".#...", ".#...", "####.", ".#...", ".#...", ".#..."],
}


def stretch(pattern, w, h, t):
    """5 x 7 pattern to w x h pixels with strokes t pixels thick."""
    m = min(t, (w - 2 * t) // 2)
    cols = [t, m, w - 2 * t - 2 * m, m, t]
    rest = h - 3 * t
    part = [rest // 4 + (1 if i < rest % 4 else 0) for i in range(4)]
    rows = [t, part[0], part[2], t, part[1], part[3], t]
    out = []
    for line, rh in zip(pattern, rows):
        out += ["".join(c * cw for c, cw in zip(line, cols))] * rh
    return out


def redraw(folder, name):
    png = os.path.join(folder, name + ".png")
    atlas = Image.open(png).convert("RGBA")
    glyphs = {}
    with open(os.path.join(folder, name + ".fnt")) as f:
        for line in f:
            if line.startswith("char "):
                kv = {k: int(v) for k, v in re.findall(r"(\w+)=(-?\d+)", line)}
                glyphs[chr(kv["id"])] = kv

    def ink(ch):
        g = glyphs[ch]
        box = (g["x"], g["y"], g["x"] + g["width"], g["y"] + g["height"])
        b = atlas.crop(box).getchannel("A").getbbox()
        return (g["x"] + b[0], g["y"] + b[1], b[2] - b[0], b[3] - b[1])

    # Stroke width: the left stem of the O, halfway down
    x, y, w, h = ink("O")
    t = 0
    while atlas.getpixel((x + t, y + h // 2))[3]:
        t += 1
    for ch, pattern in REDRAW.items():
        x, y, w, h = ink(ch)
        for r, line in enumerate(stretch(pattern, w, h, t)):
            for c, on in enumerate(line):
                atlas.putpixel((x + c, y + r), (255, 255, 255, 255) if on == "#" else (0, 0, 0, 0))
    atlas.save(png)


def bake(fid, px, weight, out):
    font = ImageFont.truetype(SRC, px)
    try:
        font.set_variation_by_axes([weight])
    except Exception:
        pass
    ascent, descent = font.getmetrics()
    line_h = ascent + descent
    glyphs = []
    for ch in CHARS:
        adv = round(font.getlength(ch))
        box = font.getbbox(ch, anchor="la")
        if ch == " " or box[2] <= box[0]:
            glyphs.append((ch, None, 0, 0, 0, 0, adv))
            continue
        w, h = box[2] - box[0], box[3] - box[1]
        img = Image.new("L", (w, h), 0)
        d = ImageDraw.Draw(img)
        d.fontmode = "1"
        d.text((-box[0], -box[1]), ch, font=font, fill=255, anchor="la")
        glyphs.append((ch, img, w, h, box[0], box[1], adv))

    atlas_w = sum(g[2] + 1 for g in glyphs) + 1
    atlas = Image.new("RGBA", (atlas_w, line_h), (0, 0, 0, 0))
    lines = []
    x = 0
    for ch, img, w, h, xo, yo, adv in glyphs:
        if img is not None:
            white = Image.new("RGBA", (w, h), (255, 255, 255, 255))
            atlas.paste(white, (x, yo), img.point(lambda v: 255 if v > 127 else 0))
        lines.append(f"char id={ord(ch)} x={x} y={yo if img else 0} width={w} height={h} "
                     f"xoffset={xo} yoffset={yo if img else 0} xadvance={adv} page=0 chnl=15")
        x += w + 1
    name = fid.lower()
    atlas.save(os.path.join(out, name + ".png"))
    head = [
        f'info face="Pixelify Sans" size={px} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=0 padding=0,0,0,0 spacing=1,1',
        f"common lineHeight={line_h} base={ascent} scaleW={atlas_w} scaleH={line_h} pages=1 packed=0",
        f'page id=0 file="{name}.png"',
        f"chars count={len(glyphs)}",
    ]
    with open(os.path.join(out, name + ".fnt"), "w", newline="\n") as f:
        f.write("\n".join(head + lines) + "\n")
    redraw(out, name)
    print(f"{os.path.relpath(out, ROOT)} {fid}: {px}px, line height {line_h}")


def bake_set(out, scale):
    os.makedirs(out, exist_ok=True)
    for fid, px, weight in SETS:
        bake(fid, clean_size(round(px * scale)), weight, out)
    with open(os.path.join(out, "fonts.xml"), "w", newline="\n") as f:
        f.write("<fonts>\n")
        for fid, _, _ in SETS:
            scope = ' scope="glance"' if fid == "PixS" else ""   # the glance uses the small one
            f.write(f'    <font id="{fid}" filename="{fid.lower()}.fnt" antialias="false"{scope}/>\n')
        f.write("</fonts>\n")


SCALED = [(os.path.join(ROOT, f"resources-round-{w}x{w}", "fonts"), w / BASE) for w in SCREENS]
if "--redraw" in sys.argv:
    for folder in [OUT] + [s[0] for s in SCALED]:
        for fid, _, _ in SETS:
            redraw(folder, fid.lower())
else:
    if "--scaled" not in sys.argv:
        bake_set(OUT, 1.0)
    for folder, scale in SCALED:
        bake_set(folder, scale)
