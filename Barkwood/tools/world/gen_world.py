"""Scenery, icons, launcher icon, fonts and breed data for Barkwood.

    python tools/world/gen_world.py

Every region is one seamless strip per layer, in art pixels (the watch scales them up):
far_NN 128x34 (skyline) and near_NN 160x46 (trees and buildings on the bottom 18 rows of ground).
"""
import json
import math
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
RES = os.path.join(ROOT, "resources")
sys.path.insert(0, os.path.join(ROOT, "tools", "dogs"))
from dogs import DOGS, REGIONS  # noqa: E402

INK = (0x1C, 0x16, 0x34)


def rgb(h):
    return (h >> 16) & 255, (h >> 8) & 255, h & 255


def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


# far shape, far colour, snow; ground, path, leaf; props placed along the strip
WORLD = {
    "BI": ("hills", 0x7C8CB0, 0, 0x6CA05C, 0xC8B490, 0x4C8450, "wall cottage bush oak wall heather oak heather"),
    "FR": ("hills", 0x98A8D0, 0, 0x8CB45C, 0xD8C098, 0x6C9C4C, "lavender lavender mill lavender poplar poplar lavender cottage"),
    "IB": ("peaks", 0xC89478, 0, 0xC8B058, 0xE0C898, 0x88984C, "olive casa olive rock olive bull olive"),
    "IT": ("hills", 0xB0A8C0, 0, 0xA4B054, 0xE0C8A0, 0x4C7844, "cypress cypress casa cypress vine vine cypress column"),
    "AL": ("alps", 0x7C94C0, 1, 0x74B854, 0xD0BC94, 0x3C7850, "pine chalet pine flowers pine rock pine flowers"),
    "NO": ("alps", 0x5C7CA4, 1, 0x5C9C6C, 0xB8B09C, 0x2C6858, "pine redhouse pine rock birch birch redhouse pine"),
    "CE": ("hills", 0x8C9CB4, 0, 0x90B050, 0xD0B88C, 0x5C8C44, "hay cottage sunflower sunflower oak well hay oak"),
    "RU": ("pines", 0x64849C, 0, 0xDCE8F0, 0xB8C8D8, 0x3C6C68, "snowpine izba snowpine birch snowpine birch snowpine"),
    "ME": ("dunes", 0xE0A870, 0, 0xDCB468, 0xF0D8A0, 0x8C9C44, "acacia hut rock acacia grass acacia hut grass"),
    "SA": ("alps", 0x8C88B8, 1, 0x80A85C, 0xD0B08C, 0x548C54, "stupa flags pine flags rock stupa pine"),
    "EA": ("peaks", 0x84A8A8, 0, 0x78B068, 0xD8C8A0, 0x4C9858, "bamboo torii bamboo sakura bamboo pagoda sakura"),
    "OC": ("mesa", 0xC06C4C, 0, 0xD08850, 0xE8B080, 0x849C54, "gum rock grass gum windpump grass gum"),
    "LA": ("hills", 0x74A498, 0, 0x7CB84C, 0xD8B880, 0x3C8C50, "palm casa palm bush palm fern palm"),
    "NA": ("mesa", 0xB07C78, 0, 0xA8A858, 0xDCC090, 0x487850, "cactus barn pine rock cactus fence pine"),
}


def canvas(w, h):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def far_strip(shape, color, snow, seed):
    w, h = 128, 34
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    base, back = rgb(color), mix(rgb(color), (255, 255, 255), 0.28)
    r = random.Random(seed)

    def ridge(kind, lo, hi):
        top = [0] * w
        if kind in ("hills", "dunes"):
            p1, p2 = r.random() * 6.28, r.random() * 6.28
            for x in range(w):
                a = x / w * 2 * math.pi
                top[x] = lo + (hi - lo) * (0.5 + 0.3 * math.sin(2 * a + p1) + 0.2 * math.sin((3 if kind == "dunes" else 5) * a + p2))
        else:
            n = {"alps": 5, "peaks": 7, "mesa": 4, "pines": 21}[kind]
            step = w / n
            tops = [(i * step + step / 2 + r.uniform(-step, step) * (0.2 if kind != "pines" else 0), r.uniform(0.6, 1.0) * hi) for i in range(n)]
            for x in range(w):
                best = lo
                for cx, t in tops:
                    d = min(abs(x - cx), w - abs(x - cx))
                    if kind == "mesa":
                        v = t if d < step * 0.27 else t - (d - step * 0.27) * 2.6
                    elif kind == "pines":
                        v = t - d * 2.6
                    else:
                        v = t - d * (1.25 if kind == "alps" else 1.0)
                    best = max(best, v)
                top[x] = best
        return top

    for layer, (col, lo, hi) in enumerate(((back, 6, 31 if shape != "hills" else 24), (base, 3, 20 if shape != "pines" else 24))):
        kind = shape if layer == 0 or shape in ("pines", "dunes", "mesa") else "hills"
        top = ridge(kind, lo, hi)
        for x in range(w):
            t = int(top[x])
            for y in range(t):
                c = col
                if kind in ("alps", "peaks", "mesa") and top[(x + 1) % w] < top[x] and y > t - 9:
                    c = mix(col, INK, 0.14)
                if snow and layer == 0 and y > t - 5 - (x * 7 % 3) and t > 14:
                    c = (0xF4, 0xF8, 0xFF)
                if y == t - 1 and not (snow and layer == 0):
                    c = mix(col, (255, 255, 255), 0.22)
                px[x, h - 1 - y] = c + (255,)
    return im


def outlined(draw_fn, w, h):
    """Runs draw_fn on a transparent tile, then adds the same tinted outline the dogs have."""
    im, d = canvas(w, h)
    draw_fn(d, w, h)
    px, src = im.load(), im.copy().load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] == 0:
                nb = [src[q][:3] for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)) if 0 <= q[0] < w and 0 <= q[1] < h and src[q][3]]
                if nb:
                    px[x, y] = mix(min(nb, key=sum), INK, 0.72) + (255,)
    return im


def prop(kind, leaf):
    L, D, H = rgb(leaf), mix(rgb(leaf), INK, 0.28), mix(rgb(leaf), (255, 250, 200), 0.28)
    trunk, stone, white = (0x84, 0x5C, 0x40), (0xA0, 0xA0, 0xA8), (0xF4, 0xEE, 0xE0)

    def tree(d, w, h, fol, r, y):
        d.rectangle([w // 2 - 1, y, w // 2, h - 1], fill=trunk)
        d.ellipse([w // 2 - r, y - r - 3, w // 2 + r - 1, y + r - 5], fill=fol)
        d.ellipse([w // 2 - r + 2, y - r - 2, w // 2 + 1, y - 3], fill=mix(fol, (255, 250, 210), 0.28))

    def conifer(d, w, h, fol, tip=None):
        d.rectangle([w // 2 - 1, h - 4, w // 2, h - 1], fill=trunk)
        for i, y in enumerate((h - 12, h - 18, h - 23)):
            d.polygon([(w // 2 - 6 + i * 1.6, y + 9), (w // 2 + 5 - i * 1.6, y + 9), (w // 2 - 0.5, y)], fill=fol if i % 2 else mix(fol, INK, 0.16))
            if tip:
                d.polygon([(w // 2 - 3, y + 4), (w // 2 + 2, y + 4), (w // 2 - 0.5, y)], fill=tip)

    def house(d, w, h, wall, roof, door=(0x74, 0x4C, 0x3C), tall=0):
        d.rectangle([3, h - 10 - tall, w - 4, h - 1], fill=wall)
        d.polygon([(1, h - 10 - tall), (w - 2, h - 10 - tall), (w - 6, h - 17 - tall), (5, h - 17 - tall)], fill=roof)
        d.rectangle([w // 2 + 2, h - 7, w // 2 + 5, h - 1], fill=door)
        d.rectangle([6, h - 8, 9, h - 5], fill=(0xFF, 0xE0, 0x8C))

    P = {
        "oak": (18, 26, lambda d, w, h: tree(d, w, h, L, 7, 14)), "olive": (16, 18, lambda d, w, h: tree(d, w, h, L, 6, 11)),
        "gum": (18, 27, lambda d, w, h: (tree(d, w, h, L, 7, 12), d.rectangle([w // 2 - 1, 14, w // 2, h - 1], fill=(0xE0, 0xD4, 0xC4)))),
        "sakura": (18, 24, lambda d, w, h: tree(d, w, h, (0xF4, 0xA8, 0xC0), 7, 13)),
        "birch": (12, 27, lambda d, w, h: (tree(d, w, h, (0xD8, 0xC0, 0x54), 5, 12), d.rectangle([w // 2 - 1, 12, w // 2, h - 1], fill=white), d.point([(w // 2, 16), (w // 2 - 1, 20)], fill=INK))),
        "poplar": (9, 29, lambda d, w, h: (d.rectangle([4, 20, 4, h - 1], fill=trunk), d.ellipse([1, 1, 7, 23], fill=L), d.ellipse([2, 3, 4, 16], fill=H))),
        "cypress": (9, 30, lambda d, w, h: (d.rectangle([4, 24, 4, h - 1], fill=trunk), d.ellipse([1, 1, 7, 26], fill=D), d.ellipse([2, 5, 4, 20], fill=L))),
        "pine": (16, 27, lambda d, w, h: conifer(d, w, h, L)), "snowpine": (16, 27, lambda d, w, h: conifer(d, w, h, L, (0xF4, 0xF8, 0xFF))),
        "bush": (14, 9, lambda d, w, h: (d.ellipse([1, 2, 8, 9], fill=L), d.ellipse([5, 1, 12, 9], fill=H))),
        "fern": (14, 10, lambda d, w, h: [d.line([(7, h), (x, 2 + abs(x - 7) // 2)], fill=H if x % 4 else L) for x in (1, 4, 7, 10, 12)]),
        "palm": (20, 28, lambda d, w, h: (d.line([(9, h), (10, 8)], fill=trunk, width=2), [d.line([(10, 7), (x, y)], fill=L if x % 2 else H, width=2) for x, y in ((2, 9), (4, 3), (10, 1), (16, 3), (18, 9))])),
        "acacia": (24, 21, lambda d, w, h: (d.line([(12, h), (12, 9)], fill=trunk, width=2), d.line([(12, 13), (6, 7)], fill=trunk), d.ellipse([1, 2, 22, 8], fill=L), d.ellipse([3, 2, 14, 5], fill=H))),
        "cactus": (12, 18, lambda d, w, h: (d.rectangle([5, 2, 7, h - 1], fill=L), d.rectangle([1, 7, 2, 11], fill=L), d.rectangle([2, 10, 5, 11], fill=L), d.rectangle([9, 5, 10, 9], fill=L), d.rectangle([7, 8, 10, 9], fill=L), d.line([(5, 3), (5, h - 2)], fill=H))),
        "bamboo": (14, 30, lambda d, w, h: [(d.line([(x, y), (x, h)], fill=c, width=2), d.line([(x, y + 4), (x + 3, y + 2)], fill=H)) for x, y, c in ((2, 4, L), (6, 1, H), (10, 6, D))]),
        "vine": (16, 9, lambda d, w, h: (d.line([(1, 4), (14, 4)], fill=trunk), [d.ellipse([x, 2, x + 4, 7], fill=L) for x in (1, 6, 10)], d.point([(4, 7), (9, 7), (13, 7)], fill=(0x84, 0x48, 0x90)))),
        "lavender": (20, 7, lambda d, w, h: [(d.line([(x, 3), (x, h)], fill=L), d.line([(x, 1), (x, 3)], fill=(0x9C, 0x74, 0xD0))) for x in range(1, 19, 2)]),
        "heather": (16, 6, lambda d, w, h: [(d.point([(x, 4), (x, 5)], fill=L), d.point([(x, 2 + x % 2), (x, 3)], fill=(0xB8, 0x6C, 0xA8))) for x in range(1, 15, 2)]),
        "flowers": (14, 6, lambda d, w, h: [(d.line([(x, 3), (x, h)], fill=L), d.point([(x, 2)], fill=((0xFF, 0xE0, 0x5C), white, (0xF0, 0x7C, 0x7C))[x % 3])) for x in range(1, 13, 3)]),
        "sunflower": (10, 14, lambda d, w, h: [(d.line([(x, 5), (x, h)], fill=L), d.ellipse([x - 2, y, x + 2, y + 4], fill=(0xFC, 0xC8, 0x3C)), d.point([(x, y + 2)], fill=trunk)) for x, y in ((3, 3), (7, 1))]),
        "grass": (12, 6, lambda d, w, h: [d.line([(x, h), (x + 1, 1 + x % 3)], fill=H if x % 2 else L) for x in range(1, 11, 2)]),
        "rock": (14, 9, lambda d, w, h: (d.polygon([(1, h), (3, 3), (8, 1), (12, 5), (13, h)], fill=stone), d.polygon([(3, 4), (7, 2), (6, 5)], fill=(0xC8, 0xC8, 0xD0)))),
        "wall": (24, 7, lambda d, w, h: [d.rectangle([x + (y // 2 % 2) * 2, y, x + 2 + (y // 2 % 2) * 2, y + 1], fill=stone if (x + y) % 3 else (0xC0, 0xC0, 0xC4)) for y in (1, 3, 5) for x in range(0, 20, 4)]),
        "fence": (24, 9, lambda d, w, h: (d.line([(1, 3), (22, 3)], fill=trunk), d.line([(1, 6), (22, 6)], fill=trunk), [d.line([(x, 1), (x, h)], fill=trunk, width=2) for x in (2, 11, 20)])),
        "hay": (14, 11, lambda d, w, h: (d.ellipse([1, 1, 12, 18], fill=(0xE4, 0xBC, 0x54)), d.line([(5, 2), (3, h)], fill=(0xC0, 0x94, 0x3C)), d.line([(9, 2), (10, h)], fill=(0xC0, 0x94, 0x3C)))),
        "cottage": (24, 20, lambda d, w, h: house(d, w, h, white, (0x9C, 0x74, 0x4C))), "casa": (24, 20, lambda d, w, h: house(d, w, h, (0xF8, 0xE4, 0xC4), (0xCC, 0x64, 0x44))),
        "chalet": (26, 21, lambda d, w, h: house(d, w, h, (0xB0, 0x78, 0x4C), (0x74, 0x48, 0x38))), "redhouse": (22, 20, lambda d, w, h: house(d, w, h, (0xC4, 0x48, 0x40), (0x54, 0x50, 0x60), white)),
        "izba": (24, 20, lambda d, w, h: house(d, w, h, (0x9C, 0x6C, 0x48), (0xEC, 0xF2, 0xFA))), "barn": (26, 24, lambda d, w, h: house(d, w, h, (0xB8, 0x40, 0x3C), (0x64, 0x5C, 0x68), white, 3)),
        "hut": (18, 16, lambda d, w, h: (d.rectangle([3, 8, 14, h - 1], fill=(0xC8, 0x8C, 0x5C)), d.polygon([(0, 9), (17, 9), (9, 1)], fill=(0xE4, 0xBC, 0x6C)), d.rectangle([8, 11, 10, h - 1], fill=(0x5C, 0x3C, 0x34)))),
        "mill": (22, 30, lambda d, w, h: (d.polygon([(7, h), (15, h), (13, 10), (9, 10)], fill=white), d.polygon([(8, 10), (14, 10), (11, 6)], fill=(0x9C, 0x54, 0x4C)), d.line([(3, 3), (19, 17)], fill=trunk, width=2), d.line([(19, 3), (3, 17)], fill=trunk, width=2))),
        "windpump": (14, 28, lambda d, w, h: (d.line([(3, h), (6, 8)], fill=stone), d.line([(10, h), (7, 8)], fill=stone), d.line([(4, 18), (9, 18)], fill=stone), d.ellipse([2, 1, 11, 10], outline=(0xE0, 0xE0, 0xE8)), d.line([(2, 5), (11, 5)], fill=white), d.line([(6, 1), (6, 10)], fill=white))),
        "column": (12, 18, lambda d, w, h: (d.rectangle([3, 3, 8, h - 1], fill=white), d.line([(5, 4), (5, h)], fill=(0xD0, 0xC8, 0xBC)), d.rectangle([1, 1, 10, 2], fill=white))),
        "well": (14, 15, lambda d, w, h: (d.rectangle([3, 9, 10, h - 1], fill=stone), d.line([(3, 4), (3, 9)], fill=trunk), d.line([(10, 4), (10, 9)], fill=trunk), d.polygon([(0, 5), (13, 5), (7, 1)], fill=(0xB0, 0x5C, 0x44)))),
        "bull": (16, 14, lambda d, w, h: (d.rectangle([3, 4, 12, 9], fill=(0x44, 0x3C, 0x4C)), d.rectangle([11, 2, 14, 6], fill=(0x44, 0x3C, 0x4C)), [d.line([(x, 9), (x, h)], fill=(0x44, 0x3C, 0x4C), width=2) for x in (4, 11)], d.point([(11, 1), (14, 1)], fill=white))),
        "stupa": (18, 24, lambda d, w, h: (d.rectangle([1, h - 5, 16, h - 1], fill=white), d.ellipse([3, 9, 14, 23], fill=white), d.rectangle([7, 6, 10, 9], fill=(0xF0, 0xC0, 0x4C)), d.polygon([(6, 6), (11, 6), (8.5, 0)], fill=(0xF0, 0xA0, 0x3C)))),
        "flags": (26, 14, lambda d, w, h: (d.line([(1, 1), (1, h)], fill=trunk), d.line([(24, 1), (24, h)], fill=trunk), [d.rectangle([x, 2 + (2 if 6 < x < 18 else 1), x + 2, 5 + (2 if 6 < x < 18 else 1)], fill=c) for x, c in zip(range(3, 23, 4), ((0x4C, 0x84, 0xD8), white, (0xD8, 0x4C, 0x4C), (0x5C, 0xB0, 0x64), (0xF0, 0xC8, 0x4C)))])),
        "torii": (22, 21, lambda d, w, h: (d.rectangle([1, 1, 20, 3], fill=(0xD8, 0x4C, 0x3C)), d.rectangle([3, 7, 18, 8], fill=(0xD8, 0x4C, 0x3C)), d.rectangle([4, 3, 6, h - 1], fill=(0xD8, 0x4C, 0x3C)), d.rectangle([15, 3, 17, h - 1], fill=(0xD8, 0x4C, 0x3C)))),
        "pagoda": (22, 30, lambda d, w, h: [(d.rectangle([5 + i, y + 3, 16 - i, y + 8], fill=(0xE8, 0xD4, 0xB4)), d.polygon([(1 + i, y + 4), (20 - i, y + 4), (16 - i, y), (5 + i, y)], fill=(0x5C, 0x6C, 0x7C))) for i, y in ((0, 21), (1, 12), (2, 3))]),
    }
    w, h, fn = P[kind]
    return outlined(fn, w, h + 1).crop((0, 0, w, h))


def near_strip(spec, seed):
    _, _, _, ground, path, leaf, props = spec
    w, h, top = 160, 46, 28
    im, d = canvas(w, h)
    g, p, r = rgb(ground), rgb(path), random.Random(seed)
    items = [prop(k, leaf) for k in props.split()]
    gap = (w - sum(i.width for i in items)) / len(items)
    x = 0.0
    for it in items:
        jx = int(x + max(gap, 0) / 2)
        for ox in (jx, jx - w):
            im.alpha_composite(it.crop((max(0, -ox), 0, min(it.width, w - ox), it.height)), (max(ox, 0), top + 1 - it.height)) if -it.width < ox < w else None
        x += it.width + gap
    d.rectangle([0, top, w, h], fill=g)
    d.line([(0, top), (w, top)], fill=mix(g, (255, 255, 230), 0.3))
    d.rectangle([0, top + 7, w, top + 14], fill=p)
    d.line([(0, top + 7), (w, top + 7)], fill=mix(p, INK, 0.25))
    d.line([(0, top + 14), (w, top + 14)], fill=mix(p, (255, 255, 255), 0.3))
    for _ in range(46):
        x, y = r.randrange(w), r.choice([top + 2, top + 4, top + 5, top + 16, top + 17])
        d.point([(x, y)], fill=mix(g, INK if r.random() < 0.6 else (255, 255, 200), 0.24))
    for _ in range(22):
        d.point([(r.randrange(w), r.randrange(top + 9, top + 14))], fill=mix(p, INK, 0.18))
    return im


def save(im, *path):
    out = os.path.join(RES, *path)
    im.quantize(64, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE).save(out) if im.mode == "RGBA" else im.save(out)


ICONS = {
    "fetch": ["...yyyy....", ".yyyyywyy..", ".yyyywyyyy.", "yyyywyyyyyy", "wwwwyyyyyyw", "yyyyyyyywwy", "yyyyyyywyyy", ".yyyyywyyy.", "..yyywyyy..", "....yyy...."],
    "treat": [".ww.....ww.", "wwww...wwww", "wwwww.wwwww", ".wwwwwwwww.", "..wwwwwww..", "..ccccccc..", ".ccccccccc.", "ccccc.ccccc", "cccc...cccc", ".cc.....cc."],
    "trick": [".....g.....", "....ggg....", "....ggg....", "ggggggggggg", ".ggggggggg.", "..ggggggg..", "..ggggggg..", ".ggggggggg.", ".gggg.gggg.", ".gg.....gg."],
    "book": ["bbbbb.bbbbb", "bwwwwbwwwwb", "bwggwbwggwb", "bwwwwbwwwwb", "bwggwbwggwb", "bwwwwbwwwwb", "bwggwbwggwb", "bwwwwbwwwwb", "bbbbbbbbbbb", ".....b....."],
    "map": ["...rrrr....", "..rrrrrr...", "..rrwwrr...", "..rrwwrr...", "..rrrrrr...", "...rrrr....", "...rrrr....", "....rr.....", ".nnnrrnnnn.", "..nnnnnnn.."],
    "pack": ["...rrrrr...", "..rr...rr..", ".rr.....rr.", ".rr.....rr.", ".rr.....rr.", "..rr...rr..", "...rrrrr...", "....yyy....", "...yywyy...", "....yyy...."],
}
ICONS.update({
    "outing": ["....nnn....", "...n...n...", "..rrrrrrr..", ".rrrrrrrrr.", ".rrrwwwrrr.", ".rrrrrrrrr.", ".rrcccccrr.", ".rrcgggcrr.", ".rrcccccrr.", "..rrrrrrr.."],
    "agility": ["w.........w", "w.........w", "wrrwwrrwwrw", "wrrwwrrwwrw", "w.........w", "w.........w", "wyywwyywwyw", "wyywwyywwyw", "w.........w", "ww.......ww"],
    "goals": [".bbbbbbbbb.", ".bwwwwwwwb.", ".bwnwbbbwb.", ".bwwwwwwwb.", ".bwnwbbbwb.", ".bwwwwwwwb.", ".bwnwbbbwb.", ".bwwwwwwwb.", ".bbbbbbbbb.", "..........."],
    "bone": ["...........", "ww.......ww", "www.....www", ".wwwwwwwww.", "..wwwwwww..", "..wwwwwww..", ".wwwwwwwww.", "www.....www", "ww.......ww", "..........."],
})
ICONS.update({
    "zoom": ["......yyy..", ".....yyy...", "....yyy....", "...yyyyyy..", "..yyyyyyy..", ".....yyy...", "....yyy....", "...yyy.....", "..yyy......", "..y........"],
    "giant": ["rr.......rr", "rrr.....rrr", "rrrrrrrrrrr", ".rrrrrrrrr.", ".rwnrrrwnr.", ".rrrrnrrrr.", ".rrrnnnrrr.", ".rrwwwwwrr.", "..rwnwnwr..", "...rrrrr..."],
})
KEY = dict(y=0xD4E44C, w=0xFFFFFF, c=0xE8C89C, g=0xFFC84C, b=0x5C9CE0, r=0xF07058, n=0x6CB07C)


def icons():
    for name, rows in ICONS.items():
        im, d = canvas(11, 10)
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch != ".":
                    d.point([(x, y)], fill=rgb(KEY[ch]))
        im.resize((44, 40), Image.NEAREST).save(os.path.join(RES, "drawables", "ui", name + ".png"))
    corgi = next(i for i, x in enumerate(DOGS) if x["name"] == "Pembroke Welsh Corgi")
    dog = Image.open(os.path.join(RES, "drawables", "dogs", "dog_%03d.png" % corgi)).convert("RGBA").crop((56, 0, 84, 24))
    im, d = canvas(35, 35)
    d.ellipse([0, 0, 34, 34], fill=(0x4C, 0xA0, 0x74))
    d.pieslice([0, 0, 34, 34], 20, 160, fill=(0xF4, 0xD0, 0x7C))
    im.alpha_composite(dog, (4, 7))
    im.resize((70, 70), Image.NEAREST).save(os.path.join(RES, "drawables", "launcher_icon.png"))


def font(name, size):
    f = ImageFont.truetype(os.path.join(ROOT, "tools", "fonts", "BarlowCondensed-SemiBold.ttf"), size)
    asc, desc = f.getmetrics()
    chars, x, y, rowh, W = [], 1, 1, 0, 256
    glyphs = []
    for c in range(32, 127):
        b = f.getbbox(chr(c))
        w, h = max(1, b[2] - b[0]), max(1, b[3] - b[1])
        if x + w + 1 > W:
            x, y, rowh = 1, y + rowh + 1, 0
        glyphs.append((c, b, x, y, w, h))
        chars.append("char id=%d x=%d y=%d width=%d height=%d xoffset=%d yoffset=%d xadvance=%d page=0 chnl=15" % (
            c, x, y, w, h, b[0], b[1], round(f.getlength(chr(c)))))
        x, rowh = x + w + 1, max(rowh, h)
    H = y + rowh + 1
    im = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(im)
    for c, b, x, y, w, h in glyphs:
        d.text((x - b[0], y - b[1]), chr(c), font=f, fill=255)
    im.save(os.path.join(RES, "fonts", name + ".png"))
    with open(os.path.join(RES, "fonts", name + ".fnt"), "w", newline="\n") as o:
        o.write('info face="Barlow Condensed" size=%d bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0\n' % size)
        o.write('common lineHeight=%d base=%d scaleW=%d scaleH=%d pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4\npage id=0 file="%s.png"\nchars count=%d\n' % (
            asc + desc, asc, W, H, name, len(chars)))
        o.write("\n".join(chars) + "\n")


def data():
    n = len(REGIONS)
    first = [next(i for i, x in enumerate(DOGS) if x["region"] == r) for r in range(n)] + [len(DOGS)]
    for r in range(n):
        part = DOGS[first[r]:first[r + 1]]
        json.dump(dict(n=[x["name"] for x in part], t=[x["type"] for x in part], r=[x["rarity"] for x in part], f=[int(x["fci"] or 0) for x in part]),
                  open(os.path.join(RES, "data", "r%02d.json" % r), "w"), separators=(",", ":"))
    with open(os.path.join(RES, "data", "data.xml"), "w", newline="\n") as o:
        o.write("<resources>\n" + "".join('    <jsonData id="R%02d" filename="r%02d.json" />\n' % (r, r) for r in range(n)) + "</resources>\n")
    with open(os.path.join(RES, "drawables", "drawables.xml"), "w", newline="\n") as o:
        o.write('<drawables>\n    <bitmap id="LauncherIcon" filename="launcher_icon.png" />\n')
        for k in ICONS:
            o.write('    <bitmap id="Ic_%s" filename="ui/%s.png" dithering="none" automaticPalette="false" />\n' % (k, k))
        for r in range(n):
            o.write('    <bitmap id="Far%02d" filename="world/far_%02d.png" dithering="none" automaticPalette="false" />\n    <bitmap id="Near%02d" filename="world/near_%02d.png" dithering="none" automaticPalette="false" />\n' % (r, r, r, r))
        for i in range(len(DOGS)):
            o.write('    <bitmap id="Dog%03d" filename="dogs/dog_%03d.png" dithering="none" automaticPalette="false" compress="true" />\n' % (i, i))
        o.write("</drawables>\n")
    with open(os.path.join(ROOT, "source", "Data.mc"), "w", newline="\n") as o:
        o.write("import Toybox.Lang;\nimport Toybox.WatchUi;\n\n// Generated by tools/world/gen_world.py. Dogs are numbered region by region.\nmodule Data {\n")
        o.write("    const DOGS = %d;\n    const REGIONS = %d;\n    const FIRST = [%s];\n\n" % (len(DOGS), n, ", ".join(map(str, first))))
        o.write("    const STARTER = %d; // Labrador Retriever\n\n" % next(i for i, x in enumerate(DOGS) if x["name"] == "Labrador Retriever"))
        o.write("    function regionJson(r as Number) as ResourceId {\n        return [%s][r];\n    }\n\n" % ", ".join("Rez.JsonData.R%02d" % r for r in range(n)))
        o.write("    // one digit per dog: its type\n    const KINDS = \"%s\";\n\n" % "".join(str(x["type"]) for x in DOGS))
        for k in ("Far", "Near"):
            o.write("    function %s(r as Number) as ResourceId {\n        return [%s][r];\n    }\n\n" % (k.lower(), ", ".join("Rez.Drawables.%s%02d" % (k, r) for r in range(n))))
        o.write("    function sheet(id as Number) as ResourceId {\n        var i = id % 40;\n        switch (id / 40) {\n")
        blocks = list(range(0, len(DOGS), 40))
        o.write("".join("            case %d: return s%d(i);\n" % (b // 40, b // 40) for b in blocks[1:]) + "            default: return s0(i);\n        }\n    }\n")
        for b in blocks:
            ids = ["Rez.Drawables.Dog%03d" % i for i in range(b, min(b + 40, len(DOGS)))]
            rows = ",\n            ".join(", ".join(ids[k:k + 6]) for k in range(0, len(ids), 6))
            o.write("\n    function s%d(i as Number) as ResourceId {\n        return [\n            %s\n        ][i];\n    }\n" % (b // 40, rows))
        o.write("}\n")


def main():
    os.makedirs(os.path.join(ROOT, "source"), exist_ok=True)
    for r, code in enumerate(REGIONS):
        spec = WORLD[code]
        save(far_strip(spec[0], spec[1], spec[2], r + 11), "drawables", "world", "far_%02d.png" % r)
        save(near_strip(spec, r + 40), "drawables", "world", "near_%02d.png" % r)
    icons()
    for name, size in (("BarkS", 24), ("BarkM", 31), ("BarkL", 42)):
        font(name, size)
    with open(os.path.join(RES, "fonts", "fonts.xml"), "w", newline="\n") as o:
        o.write("<fonts>\n" + "".join('    <font id="%s" filename="%s.fnt" antialias="true" />\n' % (k, k) for k in ("BarkS", "BarkM", "BarkL")) + "</fonts>\n")
    data()


if __name__ == "__main__":
    main()
