# Bakes fonts/src/PixelifySans.ttf into Connect IQ BMFont resources (.fnt + .png), without
# antialiasing so glyph edges stay as sharp as the sprites. Only glyphs used by the EN/ID
# strings (plus digits and number punctuation) are included, to keep the glance small.
# Usage: python -I tools/make-fonts.py      Requires: pip install pillow
import os
import re
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "fonts", "src", "PixelifySans.ttf")
OUT = os.path.join(ROOT, "resources", "fonts")
# id, pixel size, weight, glance only
SETS = [("PixG", 20, 500, True), ("PixS", 20, 500, False), ("PixM", 26, 500, False), ("PixL", 34, 600, False)]


def used_chars(glance_only):
    chars = set("0123456789./+- kmi")
    for folder in ("resources", "resources-ind"):
        with open(os.path.join(ROOT, folder, "strings", "strings.xml"), encoding="utf-8") as f:
            xml = f.read()
        for attrs, text in re.findall(r"<string ([^>]*)>([^<]*)</string>", xml):
            if not glance_only or "glance" in attrs:
                chars |= set(text.replace("$1$", ""))
    return sorted(chars)


def bake(fid, px, weight, chars):
    font = ImageFont.truetype(SRC, px)
    font.set_variation_by_axes([weight])
    ascent, descent = font.getmetrics()
    line_h = ascent + descent
    glyphs = []
    for ch in chars:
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
    lines, x = [], 0
    for ch, img, w, h, xo, yo, adv in glyphs:
        if img is not None:
            white = Image.new("RGBA", (w, h), (255, 255, 255, 255))
            atlas.paste(white, (x, yo), img.point(lambda v: 255 if v > 127 else 0))
        lines.append(f"char id={ord(ch)} x={x} y={yo} width={w} height={h} "
                     f"xoffset={xo} yoffset={yo} xadvance={adv} page=0 chnl=15")
        x += w + 1
    name = fid.lower()
    atlas.save(os.path.join(OUT, name + ".png"), optimize=True)
    head = [
        f'info face="Pixelify Sans" size={px} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=0 padding=0,0,0,0 spacing=1,1',
        f"common lineHeight={line_h} base={ascent} scaleW={atlas_w} scaleH={line_h} pages=1 packed=0",
        f'page id=0 file="{name}.png"',
        f"chars count={len(glyphs)}",
    ]
    with open(os.path.join(OUT, name + ".fnt"), "w", newline="\n") as f:
        f.write("\n".join(head + lines) + "\n")
    print(f"{fid}: {px}px, {len(glyphs)} glyphs, line height {line_h}")


for fid, px, weight, glance in SETS:
    bake(fid, px, weight, used_chars(glance))
with open(os.path.join(OUT, "fonts.xml"), "w", newline="\n") as f:
    f.write("<fonts>\n")
    for fid, _, _, glance in SETS:
        scope = ' scope="glance"' if glance else ""
        f.write(f'    <font id="{fid}" filename="{fid.lower()}.fnt" antialias="false"{scope}/>\n')
    f.write("</fonts>\n")
