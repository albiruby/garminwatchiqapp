#!/usr/bin/env python3
"""Rebuild sprites, silhouettes, icon, fonts, strings and docs/OBJECTS.md.
Usage: pip install pillow && python3 tools/build_assets.py"""
import os
from xml.sax.saxutils import escape
from PIL import Image, ImageDraw, ImageFont
from catalog import GLANCE_UI, LAYERS, LAYER_PALETTES, OBJECTS, SKY, UI
from sprites import all_sprites

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "resources")
CHARS = "".join(chr(c) for c in range(32, 127)) + "\u00b0"


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def sprites():
    out = os.path.join(RES, "drawables", "sprites")
    rows = ['<drawables>', '    <bitmap id="LauncherIcon" filename="launcher_icon.png" dithering="none" />']
    for i, im in enumerate(all_sprites(), 1):
        im.save(f"{out}/o{i:02d}.png", optimize=True)
        sil = Image.new("RGBA", im.size, (0, 0, 0, 0))
        sil.paste((0x2A, 0x35, 0x57, 255), mask=im.getchannel("A"))
        sil.save(f"{out}/s{i:02d}.png", optimize=True)
        rows.append(f'    <bitmap id="O{i:02d}" filename="sprites/o{i:02d}.png" dithering="none" scope="glance" />')
        rows.append(f'    <bitmap id="S{i:02d}" filename="sprites/s{i:02d}.png" dithering="none" />')
    write(os.path.join(RES, "drawables", "drawables.xml"), "\n".join(rows + ["</drawables>", ""]))
    icon = Image.new("RGBA", (54, 54), (0, 0, 0, 0))
    d = ImageDraw.Draw(icon)
    d.ellipse((0, 0, 53, 53), fill="#2A3557"); d.ellipse((3, 3, 50, 50), fill="#0B1024")
    for x, y in [(12, 14), (40, 12), (44, 30), (10, 34), (30, 7), (36, 45)]:
        d.rectangle((x, y, x + 1, y + 1), fill="#E6EBFF")
    icon.alpha_composite(all_sprites()[0], (11, 11))
    icon.save(os.path.join(RES, "drawables", "launcher_icon.png"), optimize=True)


def clear_glyph(ch, k):
    """In Pixelify Sans 2 and 5 read as S and 8, B as G and H as M. Redraw them on the same pixel grid."""
    x0, x1, stroke, pad = {2: (1, 12, 3, 2), 3: (2, 18, 4, 3), 4: (3, 24, 5, 4)}[k]
    left, right, full, mid = (x0, x0 + stroke), (x1 - stroke, x1), (x0, x1), (x0 + pad, x1 - pad)
    half = (x0 + x1) // 2
    rows = {"5": [[full], [left], [(x0, x1 - pad)], [right], [right], [left, right], [mid]],
            "B": [[(x0, x1 - pad)], [left, right], [left, right], [(x0, x1 - pad)], [left, right], [left, right], [(x0, x1 - pad)]],
            "H": [[left, right]] * 3 + [[full]] + [[left, right]] * 3,
            "2": [[mid], [left, right], [right], [(half, x1 - pad)], [(x0 + pad, half + 1)], [left], [full]]}[ch]
    im = Image.new("L", (x1, 7 * k), 0)
    d = ImageDraw.Draw(im)
    for y, spans in enumerate(rows):
        for a, b in spans:
            d.rectangle((a, y * k, b - 1, y * k + k - 1), fill=255)
    return im


def fonts():
    # One font pixel of Pixelify Sans is 0.09 em, so these sizes land on whole pixels.
    src = os.path.join(ROOT, "tools", "PixelifySans.ttf")
    for name, k in (("small", 2), ("medium", 3), ("large", 4)):
        ft = ImageFont.truetype(src, k * 100 / 9)
        ft.set_variation_by_axes([600])
        asc, desc = ft.getmetrics()
        sheet = Image.new("L", (512, 512), 0)
        d = ImageDraw.Draw(sheet); d.fontmode = "1"
        x = y = 0; row = 0; lines = []
        for ch in CHARS:
            l, t, r, b = d.textbbox((0, 0), ch, font=ft)
            glyph = clear_glyph(ch, k) if ch in "25BH" else None
            w, h = glyph.size if glyph else (r - l, b - t)
            advance = 3 * k if ch == " " else round(ft.getlength(ch))  # the original space is too tight
            if x + w + 1 > 512:
                x, y, row = 0, y + row + 1, 0
            if glyph:
                sheet.paste(glyph, (x, y))
            elif w and h:
                d.text((x - l, y - t), ch, font=ft, fill=255)
            lines.append(f"char id={ord(ch)} x={x} y={y} width={w} height={h} xoffset={l} yoffset={t} xadvance={advance} page=0 chnl=15")
            x += w + 1; row = max(row, h)
        height = 1
        while height < y + row:
            height *= 2
        sheet.crop((0, 0, 512, height)).save(os.path.join(RES, "fonts", f"pixel_{name}.png"), optimize=True)
        write(os.path.join(RES, "fonts", f"pixel_{name}.fnt"), "\n".join([
            f'info face="Pixelify Sans" size={-round(k * 100 / 9)} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
            f"common lineHeight={asc + desc} base={asc} scaleW=512 scaleH={height} pages=1 packed=0 alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0",
            f'page id=0 file="pixel_{name}.png"', f"chars count={len(lines)}"] + lines + [""]))
    write(os.path.join(RES, "fonts", "fonts.xml"), "<fonts>\n" + "".join(
        f'    <font id="Pixel{n.capitalize()}" filename="pixel_{n}.fnt" />\n' for n in ("small", "medium", "large")) + "</fonts>\n")


def strings():
    for lang, folder in ((0, "resources"), (1, "resources-ind")):
        rows = ["<strings>", '    <string id="AppName" scope="glance">Tiny Observatory</string>']
        rows += [f'    <string id="{k}" scope="glance">{escape(v[lang])}</string>' for k, v in GLANCE_UI.items()]
        rows += [f'    <string id="{k}">{escape(v[lang])}</string>' for k, v in UI.items()]
        rows += [f'    <string id="Layer{i}">{escape(v[lang])}</string>' for i, v in enumerate(LAYERS, 1)]
        for i, o in enumerate(OBJECTS, 1):
            rows.append(f'    <string id="N{i:02d}">{escape(o[lang])}</string>')
            rows.append(f'    <string id="D{i:02d}">{escape(o[2 + lang])}</string>')
        write(os.path.join(ROOT, folder, "strings", "strings.xml"), "\n".join(rows + ["</strings>", ""]))


def docs():
    out = ["# Katalog Objek Langit & Palet (Fase 0, terkunci)", "",
           "Dibuat oleh `tools/build_assets.py` dari `tools/catalog.py`. Objek langka (R) adalah tiga nomor terakhir tiap lapisan.", ""]
    for l, (en, ind) in enumerate(LAYERS):
        out += [f"## Lens Lv.{l + 1}: {en} / {ind}", "", "| No | EN | ID | |", "|---|---|---|---|"]
        out += [f"| {l * 12 + i + 1:02d} | {o[0]} | {o[1]} | {'R' if i >= 9 else ''} |" for i, o in enumerate(OBJECTS[l * 12:l * 12 + 12])] + [""]
    out += ["## Palet", "", "| Peran | Warna |", "|---|---|"] + [f"| {k} | `#{v}` |" for k, v in SKY.items()] + ["", "| Lapisan | Debu | Bintang redup | Bintang terang | Aksen |", "|---|---|---|---|---|"]
    out += [f"| Lv.{i} | " + " | ".join(f"`#{c}`" for c in p) + " |" for i, p in enumerate(LAYER_PALETTES, 1)] + [""]
    write(os.path.join(ROOT, "docs", "OBJECTS.md"), "\n".join(out))


if __name__ == "__main__":
    assert len(OBJECTS) == 48
    sprites(); fonts(); strings(); docs()
    print("ok")
