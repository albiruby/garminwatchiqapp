#!/usr/bin/env python3
"""Optional helper: regenerate Connect IQ BMFonts directly from PixelifySans-Bold.ttf.
Usage: python3 scripts/build_pixelify_bmfont.py /path/to/PixelifySans-Bold.ttf
Requires: pip install pillow
"""
import sys, os, math
from PIL import Image, ImageDraw, ImageFont

def render_ttf_bmfont(ttf_path, size_px, out_name, out_dir):
    font = ImageFont.truetype(ttf_path, size_px)
    chars = [chr(c) for c in range(32, 127)]
    cols = 16
    cell = size_px + 8
    rows = math.ceil(len(chars) / cols)
    aw, ah = cols * cell, rows * cell
    img = Image.new("RGBA", (aw, ah), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    lines = [
        f'info face="Pixelify Sans" size={size_px} bold=1 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1',
        f'common lineHeight={size_px + 2} base={size_px} scaleW={aw} scaleH={ah} pages=1 packed=0',
        f'page id=0 file="{out_name}.png"',
        f'chars count={len(chars)}',
    ]
    for i, ch in enumerate(chars):
        r, c = divmod(i, cols)
        x0, y0 = c * cell + 2, r * cell + 2
        draw.text((x0, y0), ch, font=font, fill=(255, 255, 255, 255))
        bbox = font.getbbox(ch)
        adv = max(4, int(round(font.getlength(ch))))
        w = max(1, (bbox[2] - bbox[0]) + 2) if bbox else adv
        h = max(1, (bbox[3] - bbox[1]) + 2) if bbox else size_px
        lines.append(f'char id={ord(ch)} x={x0} y={y0} width={min(w, cell-2)} height={min(h, cell-2)} xoffset=0 yoffset=0 xadvance={adv} page=0 chnl=0')
    # Threshold alpha to crisp 1-bit pixel edges
    arr = img.load()
    for y in range(ah):
        for x in range(aw):
            rv, gv, bv, av = arr[x, y]
            arr[x, y] = (255, 255, 255, 255) if av >= 128 else (0, 0, 0, 0)
    img.save(os.path.join(out_dir, f"{out_name}.png"), "PNG", optimize=True)
    with open(os.path.join(out_dir, f"{out_name}.fnt"), "w") as f:
        f.write("\n".join(lines) + "\n")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 scripts/build_pixelify_bmfont.py /path/to/PixelifySans-Bold.ttf")
        sys.exit(1)
    ttf = sys.argv[1]
    out_dir = os.path.join(os.path.dirname(__file__), "..", "resources", "fonts")
    render_ttf_bmfont(ttf, 15, "pixelify_xs", out_dir)
    render_ttf_bmfont(ttf, 20, "pixelify_sm", out_dir)
    render_ttf_bmfont(ttf, 28, "pixelify_lg", out_dir)
    print("Regenerated Pixelify Sans BMFonts in", out_dir)
