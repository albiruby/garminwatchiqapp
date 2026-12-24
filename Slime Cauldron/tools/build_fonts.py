#!/usr/bin/env python3
"""Buat font bitmap (BMFont .fnt + .png) dari Pixelify Sans dalam 3 ukuran.

Jalankan:  python3 tools/build_fonts.py     (butuh: pip install fonttools pillow)
Tiap piksel font dibesarkan bulat (2x, 3x, 4x) supaya tepi selalu tajam. Beberapa glyph digambar ulang
di OVERRIDE karena di desain aslinya 2, 5, S, Z serta B, G, 8 hampir tidak bisa dibedakan di layar jam. Layar AMOLED bulat
360-454 px punya kerapatan hampir sama (sekitar 325 ppi), jadi satu set ukuran berlaku untuk semua.
"""
import io
import pathlib

from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
TTF = ROOT / "tools/fonts/PixelifySans.ttf"
OUT = ROOT / "resources/fonts"
CHARS = [chr(c) for c in range(32, 127)] + ["×", "·"]
SIZES = {"micro": (2, 1), "body": (3, 0), "title": (4, 0)}   # nama: (kelipatan, piksel penebal)
OVERRIDE = {
    "2": ".###. #...# ....# ...#. ..#.. .#... #####",
    "5": "##### #.... ####. ....# ....# #...# .###.",
    "7": "##### ....# ...#. ..#.. ..#.. ..#.. ..#..",
    "B": "####. #...# #...# ####. #...# #...# ####.",
    "E": "##### #.... #.... ####. #.... #.... #####",
    "G": ".#### #.... #.... #.### #...# #...# .###.",
    "Z": "##### ....# ...#. ..#.. .#... #.... #####",
    "(": ".# #. #. #. #. #. .#",
    ")": "#. .# .# .# .# .# #.",
    " ": ".. .. .. .. .. .. ..",
    "j": "...# .... ..## ...# ...# ...# ...# #..# .##.",
    ",": ".. .. .. .. .. .. .# .# #.",
    "×": "..... ..... #...# .#.#. ..#.. .#.#. #...#",
}
CELL, TOP, DESC = 16, 7, 2      # contoh per piksel font; 7 baris huruf besar, 2 baris turunan


def lowres():
    """char -> (baris bit, geser x, lebar maju) dalam satuan piksel font."""
    f = instantiateVariableFont(TTFont(TTF), {"wght": 400})
    buf = io.BytesIO()
    f.save(buf)
    cmap, hmtx, glyf = f.getBestCmap(), f["hmtx"], f["glyf"]
    unit = max(y for _, y in glyf[cmap[ord("A")]].getCoordinates(glyf)[0]) / TOP
    font = ImageFont.truetype(io.BytesIO(buf.getvalue()), CELL * f["head"].unitsPerEm / unit)
    out = {}
    for ch in CHARS:
        if ch in OVERRIDE:
            rows = [[c == "#" for c in r] for r in OVERRIDE[ch].split()]
            w = len(rows[0])
            blank = [False] * w
            out[ch] = ([blank, blank] + rows + [blank] * (TOP + DESC - len(rows)), 1, w + 1)
            continue
        name = cmap[ord(ch)]
        adv = round(hmtx[name][0] / unit)
        w = adv + 3
        im = Image.new("L", (w * CELL, (TOP + DESC + 2) * CELL))
        ImageDraw.Draw(im).text((CELL, (TOP + 2) * CELL), ch, font=font, fill=255, anchor="ls")
        # grid huruf bergeser sebagian piksel dari titik asal; pilih geseran dengan sel paling penuh
        best = None
        for off in range(-CELL // 2, CELL // 2):
            score, rows = 0, []
            for r in range(TOP + DESC + 2):
                row = []
                for c in range(w):
                    x0 = c * CELL + off
                    pts = [im.getpixel((min(max(x0 + i, 0), im.width - 1), r * CELL + j)) > 127 for i in (3, 8, 12) for j in (3, 8, 12)]
                    row.append(sum(pts) >= 5)
                    score += abs(sum(pts) - 4.5)
                rows.append(row)
            if best is None or score > best[0]:
                best = (score, rows)
        rows = [[c for c in r] for r in best[1]]
        cols = [c for r in rows for c, v in enumerate(r) if v]
        shift = 1 if not cols else min(cols)
        out[ch] = ([r[shift:max(cols) + 1] if cols else [] for r in rows], shift - 1, adv)
    return out


def write(name, k, bold):
    glyphs = lowres()
    line, base = 11 * k, 9 * k      # huruf besar tepat di tengah tinggi baris
    items, x, y, W = [], 1, 1, 256
    row_h = 0
    for ch in CHARS:
        rows, xo, adv = glyphs[ch]
        used = [i for i, r in enumerate(rows) if any(r)]
        gw = len(rows[0]) * k + bold if used else 1
        gh = (used[-1] - used[0] + 1) * k if used else 1
        if x + gw + 1 > W:
            x, y, row_h = 1, y + row_h + 1, 0
        items.append((ch, x, y, gw, gh, xo * k if used else 0, used[0] * k if used else 0, adv * k + bold, rows, used))
        x += gw + 1
        row_h = max(row_h, gh)
    H = 1
    while H < y + row_h + 1:
        H *= 2
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = ImageDraw.Draw(im)
    for ch, gx, gy, gw, gh, xo, yo, adv, rows, used in items:
        for i in used:
            for c, v in enumerate(rows[i]):
                if v:
                    X, Y = gx + c * k, gy + (i - used[0]) * k
                    px.rectangle([X, Y, X + k - 1 + bold, Y + k - 1], fill=(255, 255, 255, 255))
    im.save(OUT / f"{name}.png", optimize=True)
    lines = [f'info face="Pixelify Sans" size={line} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
             f"common lineHeight={line} base={base} scaleW={W} scaleH={H} pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4",
             f'page id=0 file="{name}.png"', f"chars count={len(items)}"]
    lines += [f"char id={ord(ch)} x={gx} y={gy} width={gw} height={gh} xoffset={xo} yoffset={yo} xadvance={adv} page=0 chnl=15"
              for ch, gx, gy, gw, gh, xo, yo, adv, _, _ in items]
    (OUT / f"{name}.fnt").write_text("\n".join(lines) + "\n")
    print(f"{name}: tinggi baris {line}, huruf besar {TOP * k} px, atlas {W}x{H}, {len(items)} glyph")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "OFL.txt").write_bytes((ROOT / "tools/fonts/OFL.txt").read_bytes())
    for n, (k, b) in SIZES.items():
        write(n, k, b)
