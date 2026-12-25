#!/usr/bin/env python3
"""Generates every binary asset of Tiny Beehive: bee sprites, launcher icon, bitmap fonts.

Usage: python3 tools/generate_assets.py      (needs Pillow)
Re-run after changing strings: the fonts only contain the glyphs that the strings use.
"""
import os, re, glob
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "resources")

# Left half of a 16x16 bee, mirrored to the right.
# o outline, b body, h highlight, s stripe, w wing, e eye, c cheek
FRAME_A = ["........", ".....o..", "......o.", ".ww..ooo", "wwwwobbb", "wwwobhbb", ".wwobbbb", "..obbebb",
           "..obbebb", "..obcbbb", "..osssss", "..obbbbb", "...ossss", "....obbb", ".....ooo", ".......o"]
FRAME_B = ["........", ".....o..", "......o.", ".....ooo", "....obbb", "...obhbb", ".wwobbbb", "wwobbebb",
           "wwobbebb", ".wobcbbb", "..osssss", "..obbbbb", "...ossss", "....obbb", ".....ooo", ".......o"]

def rows(*spec):
    """spec: (y, x0, x1, color) spans, mirrored by construction."""
    return [(x, y, c) for (y, x0, x1, c) in spec for x in range(x0, x1 + 1)]

def leaf(c):    return rows((0, 7, 8, c), (1, 6, 9, c), (2, 5, 6, c), (2, 9, 10, c), (2, 7, 8, c))
def flower(c):  return rows((0, 6, 9, c), (1, 5, 10, c), (2, 5, 10, c), (3, 6, 9, c), (1, 7, 8, "#FFE45C"), (2, 7, 8, "#FFE45C"))
def star(c):    return rows((0, 7, 8, c), (1, 4, 11, c), (2, 6, 9, c), (3, 5, 6, c), (3, 9, 10, c), (3, 7, 8, c))
def crown(c):   return rows((0, 5, 5, c), (0, 7, 8, c), (0, 10, 10, c), (1, 5, 10, c), (2, 5, 10, c), (2, 7, 8, "#E8364F"))
def moon(c):    return rows((0, 7, 9, c), (1, 6, 7, c), (2, 6, 7, c), (3, 7, 9, c))
def puff(c):    return rows((0, 7, 8, c), (1, 5, 10, c), (2, 4, 11, c), (3, 5, 10, c))
def bean(c):    return rows((0, 6, 9, c), (1, 5, 10, c), (2, 5, 10, c), (3, 6, 9, c), (1, 8, 8, "#F3D9B1"), (2, 7, 7, "#F3D9B1"))
def berry(c):   return rows((0, 7, 8, "#5DBB4B"), (1, 6, 9, c), (2, 5, 10, c), (3, 6, 9, c), (1, 7, 7, "#FFFFFF"))
def bow(c):     return rows((0, 5, 10, "#FF5D5D"), (1, 4, 11, "#FFC145"), (2, 4, 5, "#5DC8FF"), (2, 10, 11, "#5DC8FF"), (2, 6, 9, c))
def none(c):    return []

# id order == GameData bee ids. name, body, stripe, wing, accessory
BEES = [
    ("honey",      "#FFC629", "#4A2A0A", "#DFF3FF", none("")),
    ("clover",     "#C9DE5A", "#3E5A1E", "#E9FFE0", leaf("#5DBB4B")),
    ("sunny",      "#FFB000", "#7A3B00", "#FFF2C4", flower("#FF8A00")),
    ("daisy",      "#FFE98A", "#6B4E12", "#FFFFFF", flower("#FFFFFF")),
    ("lavender",   "#C7A4F2", "#4E3280", "#EFE4FF", flower("#9A6BE0")),
    ("butter",     "#FFE66B", "#B5831A", "#FFFBE0", puff("#FFF6C2")),
    ("strawberry", "#FF6B81", "#9C1C36", "#FFE0E6", leaf("#4FAE45")),
    ("blueberry",  "#6C8CF0", "#26337A", "#DDE6FF", berry("#4460D0")),
    ("cherry",     "#F0435A", "#6E0F22", "#FFD6DB", berry("#D01F3C")),
    ("grape",      "#A56BE0", "#43206E", "#EBDCFF", berry("#7C3FC4")),
    ("peach",      "#FFB38A", "#B5532E", "#FFECE0", leaf("#6BBF59")),
    ("lime",       "#A6E04B", "#3B6E12", "#ECFFD6", leaf("#3E9A3A")),
    ("coffee",     "#A9744A", "#3B1E0C", "#F3E2CF", bean("#6B3E1E")),
    ("star",       "#5866C8", "#1E2358", "#DDE2FF", star("#FFE45C")),
    ("moon",       "#D9DCEB", "#5A6080", "#F5F6FF", moon("#FFE9A0")),
    ("firefly",    "#8FE07A", "#24402A", "#D8FFE9", star("#E8FF6B")),
    ("cocoa",      "#7A4A34", "#F0D9C0", "#EAD9CF", puff("#FFFFFF")),
    ("midnight",   "#3F4A78", "#A8B4F0", "#C4CCF5", moon("#C9D2FF")),
    ("cloud",      "#EAF6FF", "#8FB9DC", "#FFFFFF", puff("#FFFFFF")),
    ("sakura",     "#FFB7D0", "#C2587F", "#FFEAF2", flower("#FF7FAE")),
    ("rainbow",    "#FFD166", "#EF476F", "#D8F7FF", bow("#8BE28B")),
    ("mint",       "#8FE8CC", "#2B7C68", "#E3FFF7", leaf("#2FA37E")),
    ("snow",       "#F4FAFF", "#7FA7C9", "#E4F3FF", star("#A9DBFF")),
    ("queen",      "#FFD23F", "#8A4B00", "#FFF3BF", crown("#FFB000")),
]

def rgba(h): return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) + (255,)

def lighten(h, f=0.55):
    r, g, b, a = rgba(h)
    return (int(r + (255 - r) * f), int(g + (255 - g) * f), int(b + (255 - b) * f), 255)

def bee_image(frame, body, stripe, wing, acc):
    pal = {"o": (43, 24, 12, 255), "b": rgba(body), "h": lighten(body), "s": rgba(stripe), "w": rgba(wing),
           "e": (26, 14, 8, 255), "c": (255, 122, 122, 255)}
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    for y, half in enumerate(frame):
        for x, ch in enumerate(half + half[::-1]):
            if ch != ".":
                im.putpixel((x, y), pal[ch])
    im.putpixel((10, 5), pal["b"])               # highlight on one side only
    for x, y, c in acc:
        im.putpixel((x, y), rgba(c))
    return im

def sprites():
    out = os.path.join(RES, "drawables", "bees")
    xml = ["<drawables>", '    <bitmap id="LauncherIcon" filename="launcher_icon.png" />']
    for i, (name, body, stripe, wing, acc) in enumerate(BEES):
        a = bee_image(FRAME_A, body, stripe, wing, acc)
        b = bee_image(FRAME_B, body, stripe, wing, acc)
        a.resize((32, 32), Image.NEAREST).save(f"{out}/bee{i:02d}_a.png")
        b.resize((32, 32), Image.NEAREST).save(f"{out}/bee{i:02d}_b.png")
        a.resize((80, 80), Image.NEAREST).save(f"{out}/bee{i:02d}_l.png")
        for s in "abl":
            xml.append(f'    <bitmap id="Bee{i:02d}{s.upper()}" filename="bees/bee{i:02d}_{s}.png" dithering="none" />')
    # One silhouette stands for every bee that is still locked.
    shape = bee_image(FRAME_A, "#3A230A", "#3A230A", "#3A230A", none(""))
    lock = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    lock.paste((58, 35, 10, 255), (0, 0), shape.getchannel("A"))
    lock.resize((80, 80), Image.NEAREST).save(f"{out}/bee_locked.png")
    xml.append('    <bitmap id="BeeLocked" filename="bees/bee_locked.png" dithering="none" />')
    xml.append("</drawables>")
    open(os.path.join(RES, "drawables", "drawables.xml"), "w").write("\n".join(xml) + "\n")

def icon():
    im = Image.new("RGBA", (54, 54), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    def hexa(r): return [(27 + r * x, 27 + r * y) for x, y in ((0, -1), (.866, -.5), (.866, .5), (0, 1), (-.866, .5), (-.866, -.5))]
    d.polygon(hexa(27), fill=(255, 176, 0, 255))
    d.polygon(hexa(22), fill=(92, 50, 8, 255))
    n, body, stripe, wing, acc = BEES[0]
    bee = bee_image(FRAME_A, body, stripe, wing, acc).resize((32, 32), Image.NEAREST)
    im.alpha_composite(bee, (11, 10))
    im.save(os.path.join(RES, "drawables", "launcher_icon.png"))

def used_glyphs():
    chars = set("0123456789+-/%.,:!?() x")
    for f in glob.glob(os.path.join(ROOT, "resources*", "strings", "*.xml")):
        for s in re.findall(r"<string [^>]*>(.*?)</string>", open(f, encoding="utf-8").read(), re.S):
            s = s.replace("&amp;", "&")
            chars |= set(s) | set(s.upper())
    chars.discard("\n")
    return "".join(sorted(chars))

# Pixelify Sans draws 2 like 8 and 5 like S, which misreads prices. These glyphs replace
# its digits on the same 7-row pixel grid (cap height = 7 font pixels).
DIGITS = {
    "0": [".###.", "##.##", "##.##", "##.##", "##.##", "##.##", ".###."],
    "1": ["..##.", ".###.", "..##.", "..##.", "..##.", "..##.", ".####"],
    "2": ["####.", "...##", "...##", ".###.", "##...", "##...", "#####"],
    "3": ["####.", "...##", "...##", ".###.", "...##", "...##", "####."],
    "4": ["##.##", "##.##", "##.##", "#####", "...##", "...##", "...##"],
    "5": ["#####", "##...", "##...", "####.", "...##", "...##", "####."],
    "6": [".###.", "##...", "##...", "####.", "##.##", "##.##", ".###."],
    "7": ["#####", "...##", "...##", "..##.", "..##.", ".##..", ".##.."],
    "8": [".###.", "##.##", "##.##", ".###.", "##.##", "##.##", ".###."],
    "9": [".###.", "##.##", "##.##", ".####", "...##", "...##", ".###."],
    "%": ["##..#", "##.##", "...#.", "..#..", ".#...", "##.##", "#..##"],
}

def font(name, px, weight, glyphs):
    f = ImageFont.truetype(os.path.join(ROOT, "tools", "fonts", "PixelifySans.ttf"), px)
    f.set_variation_by_axes([weight])
    asc, desc = f.getmetrics()
    line = asc + desc
    unit = px // 11                              # one font pixel: 2 px at 22, 3 px at 33
    cells, x, y, W = [], 1, 1, 256
    for g in glyphs:
        adv = 6 * unit if g in DIGITS else int(round(f.getlength(g)))
        w = max(adv, 1) + 2
        if x + w + 1 > W: x, y = 1, y + line + 1
        cells.append((g, x, y, w, adv)); x += w + 1
    H = y + line + 1
    page = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(page); d.fontmode = "1"
    for g, gx, gy, w, adv in cells:
        if g in DIGITS:
            for row, line_px in enumerate(DIGITS[g]):
                for col, on in enumerate(line_px):
                    if on == "#":
                        x0, y0 = gx + 1 + col * unit, gy + asc - (7 - row) * unit
                        d.rectangle((x0, y0, x0 + unit - 1, y0 + unit - 1), fill=255)
        else:
            d.text((gx + 1, gy), g, font=f, fill=255)
    out = os.path.join(RES, "fonts")
    page.save(f"{out}/{name}.png")
    L = [f'info face="Pixelify Sans" size={px} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
         f'common lineHeight={line} base={asc} scaleW={W} scaleH={H} pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4',
         f'page id=0 file="{name}.png"', f"chars count={len(cells)}"]
    for g, gx, gy, w, adv in cells:
        L.append(f"char id={ord(g)} x={gx} y={gy} width={w} height={line} xoffset=-1 yoffset=0 xadvance={adv} page=0 chnl=15")
    open(f"{out}/{name}.fnt", "w").write("\n".join(L) + "\n")
    print(name, "line", line, "asc", asc, "page", page.size, "glyphs", len(cells))

if __name__ == "__main__":
    sprites(); icon()
    g = used_glyphs()
    font("pixelify_s", 22, 550, g)
    font("pixelify_l", 33, 550, g)
    open(os.path.join(RES, "fonts", "fonts.xml"), "w").write(
        '<fonts>\n    <font id="PixS" filename="pixelify_s.fnt" />\n    <font id="PixL" filename="pixelify_l.fnt" />\n</fonts>\n')
