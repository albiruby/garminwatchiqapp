#!/usr/bin/env python3
"""Rebuilds the generated resources after editing sprites.txt or the strings.

  python3 tools/build_assets.py path/to/PixelifySans.ttf      (needs Pillow)

Sprites become run-length lists: each number is (run length * 16 + colour).
Fonts contain only the glyphs that the English and Indonesian strings use.
"""
import json
import pathlib
import sys
import xml.etree.ElementTree as ET

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
COLOURS = ".KWGRDOYBCNTEFPV"  # same order as CarSprites.PALETTE
# Pixelify Sans draws these almost like S and G, so they are redrawn on the
# font's own 5x7 grid to keep the minutes readable.
REDRAWN = {
    "2": (".###.", "#...#", "....#", "..##.", ".#...", "#....", "#####"),
    "5": ("#####", "#....", "####.", "....#", "....#", "#...#", ".###."),
    "B": ("####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."),
}
FONTS = {"Small": (26, None), "Big": (72, "P1234")}


def sprites():
    cars, name = [], None
    for line in (ROOT / "tools/sprites.txt").read_text().splitlines():
        if not line or line.startswith("# ") or line.startswith("#"):
            continue
        if line[0].isdigit():
            assert int(line.split()[0]) == len(cars), line
            cars.append([])
        else:
            assert len(line) == 16, (len(cars) - 1, line)
            cars[-1].append(line)
    out = ["<jsonDataResources>"]
    for i, rows in enumerate(cars):
        assert len(rows) == 16, i
        runs = []
        for row in rows:  # a run never crosses a row
            start = 0
            for x in range(1, 17):
                if x == 16 or row[x] != row[start]:
                    runs.append((x - start) * 16 + COLOURS.index(row[start]))
                    start = x
        out.append(f'    <jsonData id="Sprite{i:02d}">{json.dumps(runs, separators=(",", ":"))}</jsonData>')
    out.append("</jsonDataResources>\n")
    (ROOT / "resources/sprites").mkdir(exist_ok=True)
    (ROOT / "resources/sprites/sprites.xml").write_text("\n".join(out))
    return len(cars)


def used_glyphs():
    chars = set("0123456789+-/ ")
    for folder in ("resources", "resources-ind"):
        for s in ET.parse(ROOT / folder / "strings/strings.xml").getroot():
            chars |= set(s.text) - {"$"}
    return "".join(sorted(chars))


def redraw(draw, face, ch, x, y):
    probe = Image.new("L", (200, 200), 0)
    pen = ImageDraw.Draw(probe)
    pen.fontmode = "1"
    pen.text((0, 0), "3", font=face, fill=255)  # "3" fills the whole 5x7 grid
    left, top, right, bottom = probe.getbbox()
    w, h = right - left, bottom - top
    for r, row in enumerate(REDRAWN[ch]):
        for c, cell in enumerate(row):
            if cell == "#":
                draw.rectangle((
                    x + left + round(c * w / 5), y + top + round(r * h / 7),
                    x + left + round((c + 1) * w / 5) - 1, y + top + round((r + 1) * h / 7) - 1,
                ), fill=255)


def font(name, size, glyphs, ttf):
    face = ImageFont.truetype(ttf, size)
    face.set_variation_by_axes([500])
    ascent, descent = face.getmetrics()
    height = ascent + descent
    cells, x, y, width = [], 0, 0, 256
    for ch in glyphs:
        left, _, right, _ = face.getbbox(ch)
        left = min(left, 0)
        w = max(1, right - left)
        if x + w + 1 > width:
            x, y = 0, y + height + 1
        cells.append((ch, x, y, w, left, round(face.getlength(ch))))
        x += w + 1
    sheet = Image.new("L", (width, y + height), 0)
    draw = ImageDraw.Draw(sheet)
    draw.fontmode = "1"  # hard pixel edges
    for ch, cx, cy, _, left, _ in cells:
        if ch in REDRAWN:
            redraw(draw, face, ch, cx - left, cy)
        else:
            draw.text((cx - left, cy), ch, font=face, fill=255)
    base = f"pixelify_{name.lower()}"
    sheet.save(ROOT / f"resources/fonts/{base}.png")
    lines = [
        f'info face="Pixelify Sans" size={size} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
        f"common lineHeight={height} base={ascent} scaleW={width} scaleH={sheet.height} pages=1 packed=0",
        f'page id=0 file="{base}.png"',
        f"chars count={len(cells)}",
    ]
    for ch, cx, cy, w, left, advance in cells:
        lines.append(f"char id={ord(ch)} x={cx} y={cy} width={w} height={height} xoffset={left} yoffset=0 xadvance={advance} page=0 chnl=15")
    (ROOT / f"resources/fonts/{base}.fnt").write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    print(sprites(), "sprites")
    if len(sys.argv) > 1:
        for name, (size, glyphs) in FONTS.items():
            font(name, size, glyphs or used_glyphs(), sys.argv[1])
        print("fonts:", ", ".join(FONTS), "| glyphs:", used_glyphs())
