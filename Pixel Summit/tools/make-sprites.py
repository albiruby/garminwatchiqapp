# Draws every sprite of Pixel Summit on a small pixel grid and writes it, run-length
# encoded, to resources/sprites/*.json plus sprites.xml. Needs only Python 3.
#
# Climbers and gear share one 24 x 24 grid, so any hat, jacket or pole fits any animal.
# Format: [width, height, xOffset, yOffset, colorCount, color..., run...]
#         run = colorIndex * 64 + length, index 0 = transparent, rows never share a run.
# Usage: python -I tools/make-sprites.py
import json
import os

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "resources", "sprites")
INK = 0x1B1426


class Grid:
    def __init__(self, w=24, h=24):
        self.w, self.h = w, h
        self.p = {}

    def dot(self, c, *points):
        for x, y in points:
            if 0 <= x < self.w and 0 <= y < self.h:
                self.p[(x, y)] = c
        return self

    def rect(self, c, x, y, w, h):
        return self.dot(c, *[(i, j) for j in range(y, y + h) for i in range(x, x + w)])

    # rectangle without its four corner pixels
    def soft(self, c, x, y, w, h):
        corners = {(x, y), (x + w - 1, y), (x, y + h - 1), (x + w - 1, y + h - 1)}
        return self.dot(c, *[(i, j) for j in range(y, y + h) for i in range(x, x + w) if (i, j) not in corners])

    def rows(self, colors, x, y, *lines):
        for j, line in enumerate(lines):
            for i, ch in enumerate(line):
                if ch != ".":
                    self.dot(colors[ch], (x + i, y + j))
        return self

    def outline(self, c=INK):
        edge = {(x + dx, y + dy) for x, y in self.p for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))}
        return self.dot(c, *[q for q in edge if q not in self.p])

    def over(self, other):
        self.p.update(other.p)
        return self

    def encode(self):
        xs, ys = [x for x, _ in self.p], [y for _, y in self.p]
        x0, y0, w, h = min(xs), min(ys), max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
        colors = sorted(set(self.p.values()))
        runs = []
        for y in range(y0, y0 + h):
            last, n = None, 0
            for x in range(x0, x0 + w):
                k = colors.index(self.p[(x, y)]) + 1 if (x, y) in self.p else 0
                if k != last and n:
                    runs.append(last * 64 + n)
                    n = 0
                last = k
                n += 1
            runs.append(last * 64 + n)
        return [w, h, x0, y0, len(colors)] + colors + runs


# ---- climbers -------------------------------------------------------------
def body(fur, belly, foot, step):
    g = Grid()
    g.soft(fur, 7, 14, 10, 8).rect(belly, 10, 16, 4, 5)
    g.rect(fur, 5, 15, 2, 4).rect(fur, 17, 15, 2, 4)          # arms
    g.rect(foot, 8, 22 - step, 3, 1 + step if step else 1)    # feet: one lifted per frame
    g.rect(foot, 13, 21 + step, 3, 1)
    return g


def face(g, eye_y=9, nose_y=11, nose=INK, eye=INK):
    g.rect(eye, 8, eye_y, 2, 2).rect(eye, 14, eye_y, 2, 2)
    g.dot(0xFFFFFF, (8, eye_y), (14, eye_y))
    return g.rect(nose, 11, nose_y, 2, 1)


def fox(step):
    o, d, w = 0xF0802A, 0xB4501A, 0xFFF1DC
    g = Grid()
    g.soft(o, 1, 15, 5, 5).rect(w, 1, 14, 2, 3)               # tail
    g.over(body(o, w, 0x5A2A18, step))
    g.rows({"o": o, "d": d}, 5, 2, "oo..........oo", "odo........odo", "oddo......oddo")
    g.soft(o, 5, 5, 14, 9)
    g.rect(w, 5, 10, 4, 3).rect(w, 15, 10, 4, 3).rect(w, 9, 11, 6, 3)
    return face(g).outline()


def capybara(step):
    b, d, l = 0xA9743F, 0x7A4E28, 0xC99A62
    g = body(b, l, 0x55341B, step)
    g.rect(d, 5, 3, 3, 2).rect(d, 16, 3, 3, 2)
    g.soft(b, 5, 4, 14, 10).soft(d, 8, 10, 8, 4).rect(l, 9, 12, 6, 1)
    g.rect(INK, 7, 8, 2, 1).rect(INK, 15, 8, 2, 1)            # sleepy eyes
    return g.dot(INK, (10, 11), (13, 11)).outline()


def goat(step):
    w, s, h = 0xEDE9E2, 0xC2BBB2, 0x9A7B55
    g = body(w, 0xFFFFFF, 0x4A4350, step)
    g.rows({"h": h}, 6, 1, "hh........hh", ".hh......hh.", ".hh......hh.")
    g.rect(s, 3, 7, 3, 2).rect(s, 18, 7, 3, 2)                # ears
    g.soft(w, 6, 4, 12, 10).rect(0xF3B7B0, 9, 11, 6, 2)
    face(g, 8, 11, 0x7A4A50)
    return g.rect(s, 11, 14, 2, 2).outline()                  # beard


def panda(step):
    w, k = 0xF7F5F0, 0x2C2836
    g = body(k, w, k, step)
    g.soft(k, 4, 2, 5, 5).soft(k, 15, 2, 5, 5)
    g.soft(w, 5, 4, 14, 10)
    g.soft(k, 7, 8, 4, 4).soft(k, 13, 8, 4, 4)
    g.dot(0xFFFFFF, (9, 9), (14, 9))
    return g.rect(k, 11, 12, 2, 1).outline()


# ---- jackets: cover the body and arms, never the head ----------------------
def jacket(main, trim, *extra, sleeves=True):
    g = Grid()
    g.soft(main, 7, 14, 10, 7)
    if sleeves:
        g.rect(main, 5, 15, 2, 3).rect(main, 17, 15, 2, 3)
    g.rect(trim, 9, 14, 6, 1)                                 # collar
    for c, x, y, w, h in extra:
        g.rect(c, x, y, w, h)
    return g


JACKETS = [
    jacket(0x58B04A, 0x8FDC6A, (0x3B8436, 11, 15, 1, 6), (0x8FDC6A, 12, 16, 3, 1), (0x8FDC6A, 8, 18, 3, 1)),
    jacket(0xE0413C, 0xFF7A66, (0xFFFFFF, 7, 17, 10, 1), (0x8E2028, 11, 15, 1, 6)),
    jacket(0x3E6FB5, 0xD9B45A, (0xD9B45A, 11, 16, 1, 1), (0xD9B45A, 11, 18, 1, 1), (0x2A4E86, 8, 17, 2, 1), (0x2A4E86, 14, 17, 2, 1)),
    jacket(0xF2B430, 0xFFE08A, (0xB97A14, 7, 16, 10, 1), (0xB97A14, 7, 19, 10, 1), (0xFFE08A, 11, 15, 1, 6), sleeves=False),
    jacket(0xC9463E, 0xF7EBD5, (0xF7EBD5, 7, 16, 10, 1), (0x2F7A5A, 7, 17, 10, 1), (0xF7EBD5, 7, 18, 10, 1), (0xF7EBD5, 5, 17, 2, 1), (0xF7EBD5, 17, 17, 2, 1)),
    jacket(0x2F9BE0, 0x9ADCFF, (0x1D6CA8, 7, 16, 10, 1), (0x1D6CA8, 7, 18, 10, 1), (0x9ADCFF, 8, 15, 2, 1), (0x9ADCFF, 8, 17, 2, 1)),
    jacket(0xF2F6FA, 0xC8A27A, (0xC8A27A, 7, 14, 10, 1), (0xC8A27A, 5, 17, 2, 1), (0xC8A27A, 17, 17, 2, 1), (0x9FB4C6, 11, 15, 1, 6), (0xC8A27A, 8, 20, 8, 1)),
    jacket(0x5B3FA8, 0xFFE27A, (0xFFE27A, 9, 17, 1, 1), (0xFFE27A, 13, 16, 1, 1), (0xFFE27A, 12, 19, 1, 1), (0xFFE27A, 5, 16, 1, 1), (0xFFE27A, 18, 17, 1, 1), (0x8D6BE0, 7, 20, 10, 1)),
]


# ---- hats: rows 0-7, between and above the ears ----------------------------
def hat(colors, x, y, *lines):
    return Grid().rows(colors, x, y, *lines).outline()


HATS = [
    hat({"g": 0x58B04A, "l": 0x8FDC6A, "s": 0x7A5230}, 7, 1, ".....s....", "...ggsgg..", ".gglllllg.", "gggggggggg"),
    hat({"r": 0xE0413C, "l": 0xFF7A66, "d": 0x8E2028}, 7, 1, "..rrrrrr..", ".rrlllrrr.", ".rrrrrrrr.", "dddddddddddd"),
    hat({"y": 0xF0CB6A, "d": 0xC99B3C, "r": 0xC9463E}, 5, 1, "....yyyyyy....", "....yyyyyy....", "....rrrrrr....", "yydyydyydyydyy"),
    hat({"r": 0xD93A3A, "w": 0xFFF4E4, "c": 0xF2DFC0}, 6, 1, "...rrrrrr...", ".rrwwrrrrrr.", "rrrwwrrrwwrr", "rrrrrrrrwwrr", "..cccccccc.."),
    hat({"b": 0x3B7DC4, "w": 0xFFFFFF, "l": 0x7FB6EA}, 7, 1, "....ww....", "..bbwwbb..", ".blblblbl.", ".blblblbl.", "wwwwwwwwww"),
    Grid().rows({"d": 0x5C5870, "p": 0xFF8FB3, "l": 0xFFC2D6}, 3, 3,
                "....dddddddddd....", "..dd..........dd..", "..d............d..", ".ppp..........ppp.", "plpp..........pplp", "pppp..........pppp", ".ppp..........ppp.").outline(),
    hat({"o": 0xF58A1F, "l": 0xFFC06A, "g": 0x5C5870, "y": 0xFFF3A0}, 7, 1, "..oooooo..", ".ollooooo.", ".oooyyooo.", "ooooyyoooo", "gggggggggg"),
    hat({"y": 0xFFD23E, "l": 0xFFF3A0, "r": 0xE0413C}, 7, 1, "y...yy...y", "yy.yyyy.yy", "ylyylyylyy", "yryylryyry"),
]


# ---- poles: held in the paw at the right ------------------------------------
def pole(colors, x, y, *lines):
    return Grid().rows(colors, x, y, *lines).outline()


POLES = [
    pole({"b": 0x8A5A33, "g": 0x58B04A}, 19, 9, ".bg", ".b.", "bb.", ".b.") .over(Grid().rect(0x8A5A33, 20, 12, 1, 11)).outline(),
    pole({"g": 0x7CC04B, "d": 0x4B8A2E}, 20, 8, "g", "g", "d", "g", "g", "g", "d", "g", "g", "g", "d", "g", "g", "g", "d"),
    pole({"o": 0xF58A1F, "d": 0xC9641A, "g": 0x58B04A}, 19, 7, "g.g", ".g.", "ooo", "ood", "ooo", "doo", "ooo", "ood", "ooo", ".o.", ".o.", ".d.", ".o.", ".o.", ".o.", ".o."),
    pole({"r": 0xE0413C, "w": 0xFFFFFF}, 19, 8, "rww", "w.r", "r.r", "..w", "..w", "..r", "..r", "..w", "..w", "..r", "..r", "..w", "..w", "..r", "..r"),
    pole({"k": 0x4A4560, "s": 0xB9C4D0, "r": 0xE0413C}, 19, 9, ".k.", ".k.", ".k.", ".s.", ".s.", ".s.", ".r.", ".s.", ".s.", ".s.", ".s.", ".s.", "sss", ".s."),
    pole({"s": 0xD5E2EC, "d": 0x8FA3B5, "b": 0x2F6FB0}, 18, 8, "ssssd", "s.d..", "..b..", "..b..", "..b..", "..b..", "..b..", "..b..", "..b..", "..b..", "..b..", "..b..", "..b..", "..b..", "..d.."),
    pole({"b": 0x8A5A33, "k": 0x4A4560, "y": 0xFFE27A, "l": 0xFFFBD6}, 19, 5, ".k.", "kkk", "yly", "yly", "kkk", ".b.", ".b.", ".b.", ".b.", ".b.", ".b.", ".b.", ".b.", ".b.", ".b.", ".b.", ".b.", ".b."),
    pole({"y": 0xFFD23E, "l": 0xFFF3A0, "v": 0x7B5CD0}, 18, 5, "..y..", ".yly.", "yylyy", ".yyy.", ".y.y.", "..v..", "..v..", "..v..", "..v..", "..v..", "..v..", "..v..", "..v..", "..v..", "..v..", "..v..", "..v..", "..v.."),
]


# ---- icons and scenery -------------------------------------------------------
def art(colors, *lines, edge=False):
    g = Grid(max(map(len, lines)) + 2, len(lines) + 2).rows(colors, 1, 1, *lines)
    return g.outline() if edge else g


W, Y, GR = 0xFFFFFF, 0xFFD23E, 0x9AA6C0
ICONS = {
    "IconPeaks": art({"w": W, "g": GR}, "....w.....", "...www....", "...www..w.", "..ggggwwww", ".gggggwggg", ".ggggggggg", "gggggggggg"),
    "IconFlag": art({"r": 0xFF5A50, "g": GR}, "grrrr....", "grrrrrrr.", "grrrrrrrr", "grrrrrrr.", "grrrr....", "g........", "g........", "g........"),
    "IconShop": art({"y": 0xF2B430, "d": 0xB97A14, "w": W}, "...ddd...", "..d...d..", ".yyyyyyy.", "yyyyyyyyy", "yyywwwyyy", "yyywwwyyy", "yyyyyyyyy", ".yyyyyyy."),
    "IconCoin": art({"y": Y, "d": 0xC98A1A, "l": 0xFFF3A0}, "..yyyy..", ".yllyyd.", "ylyyyyyd", "ylyddyyd", "ylyddyyd", "yyyyyyyd", ".yyyyyd.", "..dddd.."),
    "IconLock": art({"g": GR, "y": Y, "d": 0xC98A1A}, "..ggg..", ".g...g.", ".g...g.", "yyyyyyy", "yyydyyy", "yyydyyy", "yyyyyyy"),
    "IconCheck": art({"g": 0x6FE07A}, ".......gg", "......gg.", "gg...gg..", ".gg.gg...", "..ggg....", "...g....."),
    "IconHaptic": art({"w": W, "g": GR}, "g.wwwww.g", ".gwgggwg.", "g.wgggw.g", ".gwgggwg.", "g.wwwww.g"),
    "IconReset": art({"r": 0xFF7A66}, "..rrrr.r", ".r....rr", "r....rrr", "r.......", "r......r", ".r....r.", "..rrrr.."),
    "Tent": art({"o": 0xF58A1F, "l": 0xFFC06A, "d": 0x8E4A12, "y": 0xFFE27A}, "......oo......", ".....oool.....", "....ooooll....", "...ooodooll...", "..ooodyyooll..", ".ooodyyyyooll.", "ooodyyyyyyooll", edge=True),
    "Mug": art({"w": 0xF7EBD5, "r": 0xE0413C, "c": 0x7A4A28}, "wccccccw..", "wwwwwwwwww", "wrrrrrrw.w", "wwwwwwwwww", "wwwwwwww..", ".wwwwww...", edge=True),
}


def main():
    os.makedirs(OUT, exist_ok=True)
    sprites = {}
    for i, make in enumerate((fox, capybara, goat, panda)):
        sprites[f"Animal{i:02d}"] = [make(0).encode(), make(1).encode()]
    for i, g in enumerate(JACKETS + HATS + POLES):
        sprites[f"Gear{i:02d}"] = g.encode()
    for name, g in ICONS.items():
        sprites[name] = g.encode()
    xml = ["<jsonDataResources>"]
    for name, data in sprites.items():
        with open(os.path.join(OUT, name.lower() + ".json"), "w", newline="\n") as f:
            json.dump(data, f, separators=(",", ":"))
            f.write("\n")
        xml.append(f'    <jsonData id="{name}" filename="{name.lower()}.json"/>')
    with open(os.path.join(OUT, "sprites.xml"), "w", newline="\n") as f:
        f.write("\n".join(xml + ["</jsonDataResources>"]) + "\n")
    print(f"{len(sprites)} sprites, largest {max(len(json.dumps(s)) for s in sprites.values())} bytes")


main()
