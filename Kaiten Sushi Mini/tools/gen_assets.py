"""Pembuat aset: PNG sprite, font bitmap, dan berkas XML resource.

Pakai:  python3 tools/gen_assets.py      (butuh Pillow)
Semua PNG adalah hasil generator ini; ubah gambarnya di sushi_art.py / guest_art.py.
"""
import json
import os
import sys
from xml.sax.saxutils import escape

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import guest_art as ga  # noqa: E402
import sushi_art as sa  # noqa: E402

RES = os.path.join(ROOT, "resources")


def save(im, name, k):
    path = os.path.join(RES, "drawables", name + ".png")
    im.resize((im.width * k, im.height * k), Image.NEAREST).save(path, optimize=True)


def sprites():
    os.makedirs(os.path.join(RES, "drawables"), exist_ok=True)
    names = []

    def add(im, name, k):
        save(im, name, k)
        names.append(name)

    for i in range(48):
        add(sa.sushi(i), "s%02d" % i, 2)
    for i in range(16):
        add(ga.guest(i, False), "g%02d" % i, 3)
        add(ga.guest(i, True), "h%02d" % i, 3)
    for i in range(6):
        add(ga.decor(i), "d%d" % i, 2)
    for k in "crsx":
        add(ga.plate(k), "plate_" + k, 2)
    for n, f in ga.ICONS.items():
        add(f().im, n, 2)
    save(ga.launcher(), "launcher", 2)
    with open(os.path.join(RES, "drawables", "drawables.xml"), "w") as f:
        f.write("<drawables>\n    <bitmap id=\"LauncherIcon\" filename=\"launcher.png\" dithering=\"none\"/>\n")
        for n in names:
            f.write('    <bitmap id="%s" filename="%s.png" dithering="none"/>\n' % (n, n))
        f.write("</drawables>\n")


CHARS = "".join(chr(c) for c in range(32, 127)) + "×"


# Bentuk asli karakter ini di Pixelify Sans mudah tertukar (5/S, B/G, 2/8), jadi digambar
# ulang di grid 5x7 yang sama (huruf kecil 5x5).
REDRAW = {
    "1": "..#..|.##..|..#..|..#..|..#..|..#..|.###.", "2": ".###.|#...#|....#|..##.|.#...|#....|#####",
    "5": "#####|#....|####.|....#|....#|#...#|.###.", "7": "#####|....#|...#.|..#..|..#..|..#..|..#..",
    "B": "####.|#...#|#...#|####.|#...#|#...#|####.", "C": ".###.|#...#|#....|#....|#....|#...#|.###.",
    "E": "#####|#....|#....|####.|#....|#....|#####", "G": ".###.|#...#|#....|#.###|#...#|#...#|.###.",
    "S": ".####|#....|#....|.###.|....#|....#|####.", "T": "#####|..#..|..#..|..#..|..#..|..#..|..#..",
    "e": ".###.|#...#|#####|#....|.####",
}


def redraw(ch, px, asc, lh):
    """Glyph pengganti dengan raster setara font aslinya (sel 91.5 unit, em 1000)."""
    k, rows = 8, REDRAW[ch].split("|")
    big = Image.new("L", (px * 2 * k, lh * k), 0)
    d, u, bold = ImageDraw.Draw(big), px * k / 1000.0, 13
    for r, row in enumerate(rows):
        for c, v in enumerate(row):
            if v == "#":
                x, y = px // 2 * k + (56 + c * 91.5) * u, asc * k - (628 if len(rows) == 7 else 446) * u + r * 91.5 * u
                d.rectangle((x - bold * u, y - bold * u, x + (91.5 + bold) * u, y + (91.5 + bold) * u), fill=255)
    return big.resize((px * 2, lh), Image.BOX)


def font(fid, px, weight):
    """Rasterisasi Pixelify Sans ke BMFont teks + atlas PNG."""
    os.makedirs(os.path.join(RES, "fonts"), exist_ok=True)
    f = ImageFont.truetype(os.path.join(HERE, "fonts", "PixelifySans.ttf"), px)
    f.set_variation_by_axes([weight])
    asc, desc = f.getmetrics()
    lh, pad, w, x, y, out = asc + desc, 1, 256, 0, 0, []
    atlas = Image.new("L", (w, 1024), 0)
    for ch in CHARS:
        if ch in REDRAW:
            m = redraw(ch, px, asc, lh)
        else:
            m = Image.new("L", (px * 2, lh), 0)
            ImageDraw.Draw(m).text((px // 2, 0), ch, font=f, fill=255)
        m = m.point(lambda v: 255 if v >= 128 else 0)
        box = m.getbbox() or (px // 2, 0, px // 2 + 1, 1)
        g = m.crop(box)
        if x + g.width + pad > w:
            x, y = 0, y + lh + pad
        atlas.paste(g, (x, y))
        out.append((ord(ch), x, y, g.width, g.height, box[0] - px // 2, box[1], int(round(f.getlength(ch)))))
        x += g.width + pad
    h = y + lh + pad
    atlas.crop((0, 0, w, h)).save(os.path.join(RES, "fonts", fid + ".png"))
    with open(os.path.join(RES, "fonts", fid + ".fnt"), "w") as o:
        o.write('info face="Pixelify Sans" size=%d bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0\n' % px)
        o.write("common lineHeight=%d base=%d scaleW=%d scaleH=%d pages=1 packed=0 alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0\n" % (lh, asc, w, h))
        o.write('page id=0 file="%s.png"\nchars count=%d\n' % (fid, len(out)))
        for c in out:
            o.write("char id=%d x=%d y=%d width=%d height=%d xoffset=%d yoffset=%d xadvance=%d page=0 chnl=15\n" % c)


def strings():
    d = json.load(open(os.path.join(HERE, "strings.json"), encoding="utf-8"))
    for lang, folder in ((0, "resources/strings"), (1, "resources-ind/strings")):
        path = os.path.join(ROOT, folder)
        os.makedirs(path, exist_ok=True)
        with open(os.path.join(path, "strings.xml"), "w", encoding="utf-8") as f:
            f.write("<strings>\n")
            for sid, pair in d.items():
                scope = ' scope="glance"' if sid.startswith("Glance") or sid == "AppName" else ""
                f.write('    <string id="%s"%s>%s</string>\n' % (sid, scope, escape(pair[lang])))
            f.write("</strings>\n")


if __name__ == "__main__":
    sprites()
    font("pix_s", 26, 500)
    font("pix_m", 33, 500)
    with open(os.path.join(RES, "fonts", "fonts.xml"), "w") as fx:
        fx.write('<fonts>\n    <font id="PixS" filename="pix_s.fnt"/>\n    <font id="PixM" filename="pix_m.fnt"/>\n</fonts>\n')
    if os.path.exists(os.path.join(HERE, "strings.json")):
        strings()
