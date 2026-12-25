#!/usr/bin/env python3
"""Membangun ulang aset: tema (RLE 3-bit), string EN/ID, font terfilter, ikon.

Pakai: python3 tools/build_assets.py [path/PixelifySans.ttf]
Tanpa argumen, font yang sudah ada di resources/fonts dibiarkan.
"""
import json
import os
import sys
from xml.sax.saxutils import escape

from PIL import Image, ImageDraw, ImageFont

from figurines import F, FIGURINES
from scenes import CATEGORIES, STRINGS, THEMES

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "resources")
RES_ID = os.path.join(ROOT, "resources-ind")

# Ukuran font: Pixelify Sans tajam pada kelipatan grid pikselnya.
FONTS = {"PixelSmall": 24, "PixelLarge": 36}


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(text)


def encode_rle(rows):
    """Run (warna 3 bit, panjang 6 bit) per baris; 3 run dipadatkan per integer."""
    runs = []
    for row in rows:
        x = 0
        while x < len(row):
            n = 1
            while x + n < len(row) and row[x + n] == row[x]:
                n += 1
            runs.append(row[x] | n << 3)
            x += n
    runs += [0] * (-len(runs) % 3)
    return [runs[i] | runs[i + 1] << 9 | runs[i + 2] << 18 for i in range(0, len(runs), 3)]


def build_themes():
    assert len(THEMES) == len(FIGURINES) == 36
    lines = []
    for i, ((draw, palette), theme) in enumerate(zip(FIGURINES, THEMES)):
        _, _, particle, base, backdrop, sky, back, ground, auto = theme
        fig = F()
        draw(fig)
        rows = fig.rows()
        assert max(map(max, rows)) <= len(palette) <= 7, draw.__name__
        scene = [particle, base, backdrop, auto, *sky, *back, *ground]
        data = [palette, encode_rle(rows), scene]
        write(f"{RES}/themes/theme_{i:02d}.json", json.dumps(data, separators=(",", ":")))
        lines.append(f'    <jsonData id="Theme{i:02d}" filename="theme_{i:02d}.json"/>')
    write(f"{RES}/themes/themes.xml", "<resources>\n" + "\n".join(lines) + "\n</resources>\n")


def build_strings():
    for lang, folder in ((0, RES), (1, RES_ID)):
        out = ["<resources>",
               '    <string id="AppName" scope="glance">Pocket Snow Globe</string>',
               f'    <string id="GlanceTitle" scope="glance">{("Snow Globe", "Bola Salju")[lang]}</string>']
        entries = [(s[0], s[1 + lang]) for s in STRINGS]
        entries += [(f"Category{i}", c[lang]) for i, c in enumerate(CATEGORIES)]
        entries += [(f"Name{i:02d}", t[lang]) for i, t in enumerate(THEMES)]
        out += [f'    <string id="{k}">{escape(v)}</string>' for k, v in entries]
        write(f"{folder}/strings/strings.xml", "\n".join(out + ["</resources>", ""]))


def used_glyphs():
    text = "0123456789/+ "
    for s in STRINGS:
        text += s[1] + s[2]
    for row in CATEGORIES + THEMES:
        text += row[0] + row[1]
    return sorted(set(text) - {"$"})


def draw_five(pen, x, box, size):
    """Angka 5 asli Pixelify Sans terbaca "S" di harga, jadi digambar bersudut."""
    x0, y0, x1, y1 = box[0] + x, box[1], box[2] + x - 1, box[3] - 1
    s, mid = size // 12, (box[1] + box[3]) // 2 - size // 12
    for r in ((x0, y0, x1, y0 + s - 1), (x0, y0, x0 + s - 1, mid + s - 1), (x0, mid, x1 - s, mid + s - 1),
              (x1 - s + 1, mid + s, x1, y1 - s), (x0, y1 - s + 1, x1 - s, y1)):
        pen.rectangle(r, fill=1)


def build_fonts(ttf):
    glyphs = used_glyphs()
    xml = []
    for name, size in FONTS.items():
        font = ImageFont.truetype(ttf, size)
        ascent, descent = font.getmetrics()
        height = ascent + descent
        cells, x, y, width = [], 1, 1, 256
        for ch in glyphs:
            adv = round(font.getlength(ch))
            x0, _, x1, _ = font.getbbox(ch) if ch != " " else (0, 0, 1, 0)
            w = max(1, x1 - x0)
            if x + w + 1 > width:
                x, y = 1, y + height + 1
            cells.append((ch, x, y, w, x0, adv))
            x += w + 1
        sheet = Image.new("1", (width, y + height + 1), 0)
        pen = ImageDraw.Draw(sheet)
        pen.fontmode = "1"
        for ch, cx, cy, _, x0, _ in cells:
            if ch == "5":
                bx0, by0, bx1, by1 = font.getbbox(ch)
                draw_five(pen, cx - x0, (bx0, by0 + cy, bx1, by1 + cy), size)
            else:
                pen.text((cx - x0, cy), ch, font=font, fill=1)
        os.makedirs(f"{RES}/fonts", exist_ok=True)
        sheet.convert("L").save(f"{RES}/fonts/{name}.png", optimize=True)
        fnt = [f'info face="Pixelify Sans" size={size} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
               f"common lineHeight={height} base={ascent} scaleW={width} scaleH={sheet.height} pages=1 packed=0 alphaChnl=0 redChnl=0 greenChnl=0 blueChnl=0",
               f'page id=0 file="{name}.png"', f"chars count={len(cells)}"]
        fnt += [f"char id={ord(c)} x={cx} y={cy} width={w} height={height} xoffset={x0} yoffset=0 xadvance={adv} page=0 chnl=15"
                for c, cx, cy, w, x0, adv in cells]
        write(f"{RES}/fonts/{name}.fnt", "\n".join(fnt) + "\n")
        xml.append(f'    <font id="{name}" filename="{name}.fnt" antialias="false"/>')
    write(f"{RES}/fonts/fonts.xml", "<resources>\n" + "\n".join(xml) + "\n</resources>\n")


def build_icon():
    """Ikon 70x70: kubah kaca 35x35 blok 2 px dengan rumah Desa Salju."""
    icon = Image.new("RGBA", (35, 35), (0, 0, 0, 0))
    pen = ImageDraw.Draw(icon)
    pen.ellipse([2, 0, 32, 30], fill=(95, 169, 221), outline=(214, 240, 255))
    pen.chord([3, 1, 31, 29], 25, 155, fill=(242, 248, 255))
    pen.polygon([(9, 15), (17, 8), (25, 15)], fill=(255, 255, 255))
    pen.rectangle([11, 15, 23, 23], fill=(201, 123, 74))
    pen.rectangle([16, 18, 18, 23], fill=(122, 62, 34))
    pen.rectangle([12, 17, 14, 19], fill=(255, 212, 94))
    pen.rectangle([20, 17, 22, 19], fill=(255, 212, 94))
    for p in ((8, 9), (12, 4), (22, 5), (27, 10), (6, 16), (28, 17)):
        icon.putpixel(p, (255, 255, 255, 255))
    pen.arc([5, 3, 29, 27], 200, 245, fill=(255, 255, 255))
    pen.rectangle([8, 28, 26, 30], fill=(176, 107, 64))
    pen.rectangle([6, 31, 28, 34], fill=(138, 82, 48))
    os.makedirs(f"{RES}/drawables", exist_ok=True)
    icon.resize((70, 70), Image.NEAREST).save(f"{RES}/drawables/launcher_icon.png", optimize=True)
    write(f"{RES}/drawables/drawables.xml",
          '<resources>\n    <bitmap id="LauncherIcon" filename="launcher_icon.png"/>\n</resources>\n')


if __name__ == "__main__":
    build_themes()
    build_strings()
    build_icon()
    if len(sys.argv) > 1:
        build_fonts(sys.argv[1])
