"""48 original 24x24 pixel-art dishes, max 7 colours + transparent (3-bit)."""
import math
from content import KEYS

N = 24
INK = 0x3A2218
WHITE, CREAM, SHADE = 0xFFFFFF, 0xFFF3D6, 0xDCCBB0
NORI = 0x24413A
BLUSH = 0xFF9BA8


class Sprite:
    def __init__(self):
        self.g = [[None] * N for _ in range(N)]

    def px(self, c, *pts):
        for x, y in pts:
            if 0 <= x < N and 0 <= y < N:
                self.g[y][x] = c
        return self

    def on(self, c, *pts):
        """Paint only on top of existing pixels."""
        return self.px(c, *[(x, y) for x, y in pts if 0 <= x < N and 0 <= y < N and self.g[y][x] is not None])

    def rect(self, x, y, w, h, c, clip=False):
        pts = [(i, j) for i in range(x, x + w) for j in range(y, y + h)]
        return self.on(c, *pts) if clip else self.px(c, *pts)

    def ell(self, cx, cy, rx, ry, c, clip=False):
        # Big ellipses drop the thin extreme rows so round food has no nubs.
        lim = 0.90 if min(rx, ry) >= 5 else 1.0
        pts = [(x, y) for x in range(N) for y in range(N)
               if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0
               and ((x - cx) / rx) ** 2 <= lim and ((y - cy) / ry) ** 2 <= lim]
        return self.on(c, *pts) if clip else self.px(c, *pts)

    def poly(self, v, c, clip=False):
        pts = []
        for y in range(N):
            for x in range(N):
                inside, j = False, len(v) - 1
                for i in range(len(v)):
                    xi, yi, xj, yj = *v[i], *v[j]
                    if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
                        inside = not inside
                    j = i
                if inside:
                    pts.append((x, y))
        return self.on(c, *pts) if clip else self.px(c, *pts)

    def line(self, x0, y0, x1, y1, c, clip=False):
        n = math.ceil(max(abs(x1 - x0), abs(y1 - y0), 1))
        pts = [(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)) for i in range(n + 1)]
        return self.on(c, *pts) if clip else self.px(c, *pts)

    def out(self, c=INK):
        add = [(x, y) for y in range(N) for x in range(N) if self.g[y][x] is None and any(
            0 <= x + a < N and 0 <= y + b < N and self.g[y + b][x + a] is not None
            for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
        return self.px(c, *add)

    def face(self, y, l=8, r=15, c=INK, blush=BLUSH, mouth=True):
        self.px(c, (l, y), (l, y + 1), (r, y), (r, y + 1))
        if mouth:
            self.px(c, (11, y + 2), (12, y + 2))
        if blush is not None:
            self.px(blush, (l - 2, y + 2), (l - 1, y + 2), (r + 1, y + 2), (r + 2, y + 2))
        return self


def sp():
    return Sprite()


# ---------------------------------------------------------------- carbs
def bear_rice():
    b, d, m = 0xC98A4B, 0xA66A34, 0xF6DDB4
    s = sp().ell(5.5, 6.5, 3.4, 3.4, b).ell(17.5, 6.5, 3.4, 3.4, b)
    s.ell(5.5, 6.5, 1.6, 1.6, BLUSH).ell(17.5, 6.5, 1.6, 1.6, BLUSH)
    s.ell(11.5, 13, 9.6, 8.6, b)
    s.on(d, *[(x, y) for x in range(N) for y in range(N)
              if ((x - 11.5) / 9.6) ** 2 + ((y - 13) / 8.6) ** 2 <= 1 and ((x - 11.5) / 9.8) ** 2 + ((y - 11) / 8.6) ** 2 > 1])
    s.ell(11.5, 15.5, 3.8, 2.9, m).px(INK, (11, 14), (12, 14), (10, 16), (11, 15), (12, 15), (13, 16))
    s.px(INK, (7, 11), (7, 12), (16, 11), (16, 12)).px(BLUSH, (4, 14), (5, 14), (18, 14), (19, 14))
    return s.out()


def onigiri_body(c=WHITE, d=SHADE):
    s = sp().poly([(11.5, 1.5), (13.5, 2), (21.8, 17), (21, 21.2), (2.5, 21.2), (1.5, 17), (9.8, 2)], c)
    s.px(c, (2, 18), (2, 19), (21, 18), (21, 19))
    s.rect(3, 20, 18, 1, d, clip=True).on(d, (20, 17), (21, 18), (21, 19), (20, 18), (20, 19))
    return s


def panda_onigiri():
    s = onigiri_body()
    k = 0x2B2B33
    s.ell(5.5, 6.5, 2.6, 2.6, k).ell(17.5, 6.5, 2.6, 2.6, k)
    s.ell(8, 12.5, 2.2, 2.6, k).ell(15, 12.5, 2.2, 2.6, k)
    s.px(WHITE, (8, 12), (15, 12)).px(k, (11, 15), (12, 15), (10, 17), (11, 16), (12, 16), (13, 17))
    s.px(BLUSH, (5, 17), (6, 17), (17, 17), (18, 17))
    return s.out()


def cat_rice():
    c, o, d = 0xFFF8EC, 0xF4A340, SHADE
    s = sp().poly([(3, 2), (4.2, 2), (10, 7), (3, 12)], o).poly([(19, 2), (20.5, 2), (20.5, 12), (13, 7)], o)
    s.px(BLUSH, (5, 5), (5, 6), (6, 6), (18, 5), (18, 6), (17, 6))
    s.ell(11.5, 13.5, 9.6, 8, c).rect(3, 20, 18, 2, d, clip=True)
    s.rect(9, 6, 2, 4, o, clip=True).rect(12, 6, 2, 4, o, clip=True)
    s.px(INK, (7, 12), (7, 13), (16, 12), (16, 13), (10, 16), (11, 15), (12, 15), (13, 16))
    s.px(BLUSH, (4, 15), (5, 15), (18, 15), (19, 15))
    s.px(INK, (3, 13), (2, 12), (20, 13), (21, 12))
    return s.out()


def bowl(rim, body, dark):
    s = sp().poly([(1, 12), (22.5, 12), (19, 20), (16, 22), (7.5, 22), (4.5, 20)], body)
    s.rect(1, 11, 22, 2, rim).rect(7, 21, 10, 1, dark, clip=True)
    s.line(18, 19, 21, 14, dark, clip=True).line(17, 20, 20, 15, dark, clip=True)
    return s


def mini_udon():
    n, d, red, g = 0xFFF0C2, 0xE0BE7C, 0xD8433B, 0x5BB450
    s = bowl(0xF5F0E6, red, 0xA82E2C)
    s.ell(11.5, 10, 9, 5, n)
    s.rect(1, 12, 22, 2, 0xF5F0E6)
    for x in (4, 8, 12, 16):
        s.line(x, 11, x + 3, 7, d, clip=True)
    s.ell(16, 7.5, 3, 2.6, WHITE).px(BLUSH, (16, 7), (15, 7), (15, 8), (17, 8))
    s.px(g, (6, 7), (7, 7), (7, 6), (10, 9), (11, 8), (11, 9))
    s.px(WHITE, (6, 17), (7, 17), (8, 16), (9, 17), (10, 17))
    return s.out()


def sando():
    b, crust, egg, g = 0xFFF1D0, 0xD9974E, 0xFFD24A, 0x6CC24A
    s = sp().poly([(3, 3), (20.5, 3), (20.5, 7), (3, 7)], crust)
    s.rect(2, 4, 20, 5, crust).rect(3, 4, 18, 4, b)
    s.rect(2, 9, 20, 2, g).px(g, (3, 11), (6, 11), (7, 11), (11, 11), (15, 11), (16, 11), (20, 11))
    s.rect(2, 11, 20, 1, 0xF2675B).px(g, (4, 11), (5, 11), (12, 11), (17, 11))
    s.rect(2, 12, 20, 3, egg).px(WHITE, (5, 13), (6, 13), (12, 13), (13, 13), (18, 13))
    s.rect(2, 15, 20, 5, crust).rect(3, 15, 18, 4, b)
    s.px(INK, (8, 16), (15, 16), (11, 17), (12, 17))
    return s.out()


def bunny_rice():
    c = WHITE
    s = sp().ell(7.5, 6, 2.6, 5.4, c).ell(15.5, 6, 2.6, 5.4, c)
    s.ell(7.5, 6, 1.1, 3.6, BLUSH).ell(15.5, 6, 1.1, 3.6, BLUSH)
    s.ell(11.5, 15, 9.2, 7, c).rect(4, 20, 16, 2, SHADE, clip=True)
    s.px(INK, (7, 14), (7, 15), (16, 14), (16, 15), (11, 16), (12, 16), (10, 17), (13, 17))
    s.px(BLUSH, (4, 17), (5, 17), (18, 17), (19, 17))
    return s.out()


def sesame_onigiri():
    s = onigiri_body()
    s.rect(7, 14, 10, 7, NORI).rect(8, 15, 1, 5, 0x3F6A5C)
    s.px(INK, (11, 5), (8, 9), (14, 8), (12, 10), (6, 13), (16, 12), (9, 12))
    s.px(0xF2C14E, (13, 5), (10, 8), (15, 10), (7, 11), (17, 14))
    return s.out()


def omurice():
    e, d, r, h = 0xFFD23F, 0xE8A723, 0xE23D32, 0xFFEFA0
    s = sp().ell(11.5, 16.5, 10.4, 4.6, WHITE).rect(2, 19, 20, 3, SHADE, clip=True)
    s.ell(11.5, 12, 8.6, 6.8, e)
    s.on(d, *[(x, y) for x in range(N) for y in range(N)
              if ((x - 11.5) / 8.6) ** 2 + ((y - 12) / 6.8) ** 2 <= 1 and ((x - 11.5) / 8.8) ** 2 + ((y - 10) / 6.8) ** 2 > 1])
    s.px(h, (6, 8), (7, 7), (8, 7), (5, 9))
    s.px(r, (9, 9), (10, 9), (13, 9), (14, 9), (8, 10), (9, 10), (10, 10), (11, 10), (12, 10), (13, 10), (14, 10), (15, 10),
         (9, 11), (10, 11), (11, 11), (12, 11), (13, 11), (14, 11), (10, 12), (11, 12), (12, 12), (13, 12), (11, 13), (12, 13))
    return s.out()


def inari():
    b, d, l = 0xD88F3C, 0xAE6826, 0xF0B765
    s = sp().ell(11.5, 13.5, 10, 7.6, b).rect(2, 13, 20, 8, b, clip=True)
    s.ell(11.5, 8.5, 8, 4.4, WHITE)
    s.px(INK, (8, 7), (12, 6), (15, 8)).px(0x6CC24A, (10, 8), (13, 9), (6, 8), (17, 7))
    s.line(3, 11, 20, 11, l, clip=True).rect(4, 19, 16, 2, d, clip=True)
    s.line(5, 13, 6, 17, l, clip=True).line(17, 13, 16, 17, d, clip=True).line(11, 14, 11, 17, d, clip=True)
    return s.out()


def maki():
    s = sp()
    for cx, cy, r in ((7, 8, 5.6), (16.4, 8, 5.6), (11.6, 16, 5.8)):
        s.ell(cx, cy, r, r, NORI).ell(cx, cy, r - 1.4, r - 1.4, WHITE)
    s.px(0xF4813F, (6, 8), (7, 8), (6, 7), (7, 7)).px(0x6CC24A, (8, 8), (8, 9), (7, 9))
    s.px(0xFFD23F, (16, 7), (17, 7), (16, 8), (17, 8)).px(0xF4813F, (15, 8), (15, 9), (16, 9))
    s.px(0x6CC24A, (11, 15), (12, 15), (11, 16)).px(0xFFD23F, (12, 16), (12, 17), (11, 17), (13, 16))
    return s.out()


def soba():
    n, d, wood, wd, red = 0xCDAE8C, 0x8E6A4C, 0xE2A85C, 0xA96F32, 0xB8332C
    s = sp().rect(1, 14, 22, 6, wood).rect(1, 18, 22, 2, wd).rect(3, 20, 3, 2, wd).rect(18, 20, 3, 2, wd)
    s.rect(1, 14, 22, 1, red).rect(1, 17, 22, 1, red)
    s.ell(11.5, 11, 9.4, 7.4, n).rect(1, 14, 22, 1, red).rect(1, 15, 22, 2, wood).rect(1, 17, 22, 1, red).rect(1, 18, 22, 2, wd)
    for y in range(5, 14, 2):
        for x in range(N):
            s.on(d, (x, y + (1 if (x + y) % 6 < 3 else 0)))
    s.rect(1, 14, 22, 1, red)
    s.rect(9, 3, 6, 2, NORI).px(NORI, (8, 5), (10, 5), (13, 5), (15, 5), (7, 6), (12, 6))
    return s.out()


def yakisoba_bun():
    b, d, n, r = 0xE9A552, 0xB9722E, 0xA8672F, 0xE8403A
    s = sp().ell(11.5, 15, 10.2, 6.2, b).rect(2, 18, 20, 4, d, clip=True)
    s.ell(11.5, 10.5, 8.8, 4.4, n)
    for x in (5, 9, 13, 17):
        s.line(x, 8, x + 1, 12, 0xD79A55, clip=True)
    s.px(r, (10, 7), (11, 7), (11, 8), (12, 8), (13, 7), (12, 6), (14, 8))
    s.px(0x4FA548, (6, 9), (8, 7), (16, 7), (17, 10), (7, 12))
    s.line(4, 15, 8, 16, 0xFFD594, clip=True)
    return s.out()


def flower(s, cx, cy, c, mid):
    s.px(c, (cx, cy - 1), (cx, cy + 1), (cx - 1, cy), (cx + 1, cy)).px(mid, (cx, cy))


def sakura_rice():
    p, d = 0xFFC9D6, 0xEFA2B6
    s = sp().ell(11.5, 13, 9.8, 8.6, p).rect(2, 19, 20, 3, d, clip=True)
    s.ell(11.5, 11.5, 4.2, 4.2, 0xFF7FA3)
    s.px(p, (11, 7), (12, 7), (7, 10), (16, 10), (9, 15), (14, 15))
    s.ell(11.5, 11.5, 1.6, 1.6, 0xFFE27A)
    s.px(WHITE, (5, 11), (6, 9), (17, 8), (18, 13), (6, 16), (14, 18), (9, 6))
    s.px(0x5FA35A, (18, 16), (19, 15), (17, 17), (4, 14))
    return s.out()


def curry_rice():
    c, d = 0xC9782C, 0x99541A
    s = sp().ell(11.5, 14, 10.4, 7.4, 0xE8EEF5).rect(2, 18, 20, 4, 0xB9C6D6, clip=True)
    s.ell(14.2, 13, 6.6, 4.8, c).ell(7.6, 11.6, 5, 5, WHITE)
    s.px(0xF4813F, (14, 11), (15, 11), (14, 12), (15, 12), (18, 14), (17, 14))
    s.px(0xFFE08A, (17, 11), (18, 11), (13, 15), (14, 15), (13, 14))
    s.px(d, (16, 13), (19, 12), (15, 16), (12, 13))
    s.px(INK, (6, 11), (9, 11)).px(INK, (7, 12), (8, 12))
    return s.out()


def frog_onigiri():
    g, d = 0x8ED651, 0x5FA838
    s = sp().ell(6, 6.5, 3.8, 3.8, g).ell(17, 6.5, 3.8, 3.8, g).ell(11.5, 14, 10, 7.6, g)
    s.rect(2, 19, 20, 3, d, clip=True)
    s.ell(6, 6.3, 2.2, 2.2, WHITE).ell(17, 6.3, 2.2, 2.2, WHITE)
    s.px(INK, (6, 6), (6, 7), (17, 6), (17, 7), (7, 6), (16, 6), (7, 7), (16, 7))
    s.line(7, 14, 9, 16, INK).line(9, 16, 14, 16, INK).line(14, 16, 16, 14, INK)
    s.px(BLUSH, (4, 14), (5, 14), (4, 15), (5, 15), (18, 14), (19, 14), (18, 15), (19, 15))
    return s.out()


def fried_rice():
    r, d = 0xD98B3A, 0xAD6322
    s = sp().ell(11.5, 17.5, 10.4, 4, WHITE).rect(2, 20, 20, 2, SHADE, clip=True)
    s.ell(11.5, 13.5, 8.6, 5.6, r).rect(3, 17, 18, 2, d, clip=True)
    s.ell(11.5, 7.5, 6.6, 3.8, WHITE).ell(11.5, 7, 2.6, 2.2, 0xFFC928)
    s.px(0x55B047, (5, 14), (9, 15), (15, 13), (18, 15), (13, 17), (7, 12))
    s.px(0xE8403A, (7, 15), (12, 13), (17, 13), (16, 17), (4, 16))
    return s.out()


# ---------------------------------------------------------------- mains
def octopus_sausage():
    r, d, h = 0xF0564A, 0xB8322F, 0xFF9A8A
    s = sp().ell(11.5, 9, 7.6, 7.6, r).rect(4, 9, 16, 6, r)
    for x, y in ((2, 19), (6, 20), (10, 21), (13, 21), (17, 20), (21, 19)):
        s.line(round(11.5 + (x - 11.5) * .7), 14, x, y, r).line(round(11.5 + (x - 11.5) * .7) + (1 if x < 12 else -1), 14, x + (1 if x < 12 else -1), y, r)
    s.px(d, (2, 19), (6, 20), (10, 21), (13, 21), (17, 20), (21, 19)).line(5, 15, 18, 15, d, clip=True)
    s.px(h, (7, 4), (8, 3), (9, 3), (6, 5), (6, 6))
    s.face(9, 8, 15, blush=h, mouth=False).ell(11.5, 12, 1.2, 1.2, INK)
    return s.out()


def tamago():
    y, d, h = 0xFFD84D, 0xE59F22, 0xFFF0A6
    s = sp().ell(7, 12, 5.8, 8.4, y).rect(7, 4, 13, 17, y).ell(19, 12, 2.8, 8.4, y)
    s.rect(8, 19, 13, 2, d, clip=True).rect(9, 4, 12, 2, h, clip=True)
    s.ell(7, 12, 4.2, 6.6, h).ell(7, 12, 3, 5.2, d).ell(7.2, 12, 2, 4, y).px(d, (7, 12), (7, 11), (7, 13), (8, 13))
    s.px(d, (14, 9), (15, 9), (17, 13), (18, 13), (13, 15), (14, 15))
    return s.out()


def tempura():
    b, d, h, r = 0xF2B544, 0xC9812A, 0xFFE08F, 0xF0564A
    s = sp().poly([(5, 21), (2.5, 17), (13, 5), (17.5, 5), (19, 9), (9, 20)], b)
    s.ell(5.6, 18, 3.6, 3.2, b).ell(10, 13.5, 3.8, 3.8, b).ell(14.5, 9, 4, 3.8, b)
    s.px(h, (5, 16), (8, 13), (9, 11), (12, 9), (13, 7), (10, 14), (15, 7), (6, 18))
    s.px(d, (7, 20), (8, 18), (11, 16), (13, 14), (15, 12), (17, 10), (12, 12), (9, 16), (16, 9), (5, 19))
    s.poly([(16, 6), (19, 1), (22.5, 1.5), (20, 5.5)], r).poly([(17, 7), (22.5, 5.5), (22.5, 9), (19, 9)], r)
    s.px(0xFF9A8A, (19, 3), (20, 2), (20, 7), (21, 7))
    return s.out()


def karaage():
    b, d, h, l = 0xD9862F, 0x8F4A16, 0xF7C06A, 0xB9661F
    s = sp()
    for cx, cy, rx, ry in ((8, 7.6, 6, 5.4), (16.4, 13, 5.8, 5.6), (7.6, 16, 6, 5.4)):
        s.ell(cx, cy, rx + .6, ry + .6, d).ell(cx, cy, rx - .4, ry - .4, l).ell(cx - .8, cy - .8, rx - 1.6, ry - 1.6, b)
        X, Y = round(cx), round(cy)
        s.px(h, (X - 3, Y - 2), (X - 2, Y - 3), (X - 1, Y - 3), (X + 1, Y - 1), (X - 1, Y), (X - 3, Y + 1))
        s.px(l, (X + 1, Y + 1), (X - 1, Y + 2), (X, Y - 2), (X - 2, Y))
    s.px(0x6CC24A, (18, 4), (19, 4), (18, 3), (20, 3), (17, 5), (19, 5), (20, 5), (18, 6), (16, 4))
    return s.out()


def salmon():
    o, l, d, sk = 0xFA8A52, 0xFFC7A1, 0xC9552B, 0x8E9AA6
    s = sp().poly([(2, 8), (7, 4), (17, 4), (22.5, 9), (21, 17), (14, 20.5), (6, 19), (2, 14)], o)
    s.poly([(2, 14), (6, 18), (14, 19.4), (21, 16), (21, 19), (14, 22), (6, 21), (2, 17)], sk)
    for x in (4, 9, 14):
        s.line(x, 7, x + 3, 10, l, clip=True).line(x + 3, 10, x + 1, 15, l, clip=True)
    for x in (6, 12, 18):
        s.line(x + 1, 5, x - 1, 8, d, clip=True)
    return s.out()


def crab_sausage():
    r, d, h = 0xEF4B3E, 0xAF2B2A, 0xFF9484
    s = sp().ell(11.5, 14, 7.8, 5.6, r)
    s.ell(4, 6.5, 3, 3, r).ell(19, 6.5, 3, 3, r).line(4, 9, 6, 12, r).line(5, 9, 7, 12, r).line(19, 9, 17, 12, r).line(18, 9, 16, 12, r)
    for a, b in ((4, 3), (4, 4), (4, 5), (19, 3), (19, 4), (19, 5)):
        s.g[b][a] = None
    for y in (15, 18):
        s.line(3, y + 1, 1, y + 2, r).line(20, y + 1, 22, y + 2, r).line(3, y + 1, 5, y, r).line(20, y + 1, 18, y, r)
    s.rect(6, 18, 12, 2, d, clip=True).px(h, (7, 11), (8, 10), (9, 10))
    s.px(WHITE, (8, 13), (15, 13)).px(INK, (8, 14), (15, 14), (8, 13), (15, 13), (11, 15), (12, 15)).px(h, (6, 15), (7, 15), (16, 15), (17, 15))
    return s.out()


def hambagu():
    b, d, c, y = 0x8A4B28, 0x5E2F17, 0xC46A35, 0xFFD23F
    s = sp().ell(11.5, 14, 10, 7, b).rect(2, 18, 20, 4, d, clip=True)
    s.poly([(4, 8), (19, 7), (21, 13), (13, 17), (3, 14)], y).px(0xFFEE9A, (7, 9), (8, 9), (9, 9), (6, 10))
    s.ell(11.5, 9, 5, 3, c).px(0xE8A070, (9, 8), (10, 7), (11, 7))
    s.px(c, (5, 16), (17, 17), (9, 19))
    s.px(0x55B047, (13, 6), (14, 5), (15, 5), (14, 6), (13, 7))
    return s.out()


def tonkatsu():
    b, d, m, h = 0xD9953F, 0xA8621F, 0xF7DDB8, 0xF6C878
    s = sp()
    for x in (2, 8, 14):
        s.poly([(x + 2, 3), (x + 6, 3), (x + 8, 6), (x + 5.5, 20), (x + 2, 20.6), (x, 17)], b)
        s.poly([(x + 1.5, 7), (x + 4.5, 5), (x + 4.5, 17), (x + 1.5, 18)], m)
        s.px(h, (x + 5, 4), (x + 6, 7), (x + 5, 10)).px(d, (x + 5, 13), (x + 5, 17), (x + 6, 10), (x + 6, 5))
    for x in (4, 10, 16):
        s.px(0x7A3515, (x - 1, 11), (x, 11), (x + 1, 11), (x, 12), (x + 1, 12), (x + 1, 13))
    return s.out()


def naruto():
    p, d = 0xFF6F9F, 0xF0E4E8
    s = sp()
    for i in range(12):
        a = i * math.pi / 6
        s.ell(11.5 + 8.6 * math.cos(a), 11.5 + 8.6 * math.sin(a), 2.2, 2.2, WHITE)
    s.ell(11.5, 11.5, 9, 9, WHITE)
    s.on(d, *[(x, y) for x in range(N) for y in range(N) if (x - 11.5) ** 2 + (y - 11.5) ** 2 > 81 and x + y > 24])
    pts = []
    for i in range(0, 260):
        t = i / 260 * 2.15 * 2 * math.pi
        r = 0.6 + t * 0.47
        pts += [(round(11.5 + r * math.cos(t)), round(11.5 + r * math.sin(t)))]
    s.px(p, *pts)
    return s.out()


def meatballs():
    b, d, h, sa = 0xA4552B, 0x75341A, 0xE8A268, 0xD9402F
    s = sp()
    for cx, cy in ((6.6, 14.6), (16.4, 14.6), (11.5, 8.4)):
        s.ell(cx, cy, 5.4, 5.4, b)
        s.ell(cx, cy - 1.6, 4.4, 3.2, sa, clip=True).px(h, (round(cx - 2), round(cy - 3)), (round(cx - 1), round(cy - 3)))
        s.px(d, (round(cx + 2), round(cy + 3)), (round(cx + 1), round(cy + 4)), (round(cx), round(cy + 4)), (round(cx + 3), round(cy + 2)))
    s.line(11, 1, 11, 3, 0xF3D9A4).px(0x55B047, (11, 6), (13, 7), (5, 13), (17, 13), (8, 12))
    return s.out()


def gyoza():
    w, d, b = 0xFFF0CF, 0xE3C48C, 0xCB8437
    s = sp().ell(11.5, 15, 10.4, 7.4, w).rect(0, 20, 24, 3, None)
    s.rect(2, 17, 20, 3, b, clip=True).rect(3, 16, 18, 1, d, clip=True)
    for x, y in ((3, 11), (6, 8), (10, 7), (14, 7), (18, 9)):
        s.line(x, y, x + 1, y + 4, d, clip=True)
    for x, y in ((4, 9), (8, 7), (12, 6), (16, 7), (19, 10)):
        s.ell(x, y, 1.6, 1.6, w)
    s.px(INK, (9, 14), (14, 14), (11, 15), (12, 15)).px(BLUSH, (7, 15), (16, 15))
    return s.out()


def takoyaki():
    b, d, sa, g = 0xE0913C, 0xA95E1F, 0x6B2E16, 0x55B047
    s = sp()
    for cx, cy in ((6.6, 15), (16.6, 15), (11.6, 8)):
        s.ell(cx, cy, 5.6, 5.4, b).ell(cx, cy - 1.8, 4.6, 3, sa, clip=True)
        s.line(round(cx - 3), round(cy - 2), round(cx), round(cy - 3), CREAM, clip=True).line(round(cx), round(cy - 1), round(cx + 3), round(cy - 2), CREAM, clip=True)
        s.px(g, (round(cx + 1), round(cy - 3)), (round(cx - 2), round(cy - 1))).px(d, (round(cx + 2), round(cy + 3)), (round(cx + 1), round(cy + 4)), (round(cx), round(cy + 4)))
    return s.out()


def heart_tamago():
    y, d, h = 0xFFD84D, 0xE59F22, 0xFFF3B0
    s = sp().ell(6.8, 8, 5.4, 5.4, y).ell(16.2, 8, 5.4, 5.4, y).poly([(1.6, 10), (21.6, 10), (11.8, 22)], y)
    s.poly([(18, 13), (21.6, 10), (11.8, 22), (10, 20)], d, clip=True)
    s.ell(7.6, 8.6, 3, 3, h).ell(15.4, 8.6, 3, 3, h).poly([(4.6, 10), (18.4, 10), (11.6, 18)], h)
    s.ell(8.4, 9.2, 1.7, 1.7, y).ell(14.6, 9.2, 1.7, 1.7, y).poly([(6.8, 10), (16.2, 10), (11.5, 15.4)], y)
    return s.out()


def teriyaki():
    b, d, h, w = 0xA85424, 0x6E2E12, 0xE99A50, 0xFFF1D0
    s = sp().line(3, 20, 20, 3, w).line(4, 20, 21, 3, w).line(2, 21, 3, 20, w)
    for cx, cy in ((7, 16), (11.6, 11.4), (16.4, 6.8)):
        s.ell(cx, cy, 4, 4, b).px(h, (round(cx - 2), round(cy - 1)), (round(cx - 1), round(cy - 2)), (round(cx), round(cy - 2)))
        s.px(d, (round(cx + 2), round(cy + 1)), (round(cx + 1), round(cy + 2)), (round(cx), round(cy + 3)), (round(cx + 1), round(cy + 1)))
        s.px(w, (round(cx), round(cy)), (round(cx + 1), round(cy - 1)))
    for x, y in ((9, 13), (10, 14), (13, 9), (14, 10)):
        s.px(0x55B047, (x, y))
    return s.out()


def croquette():
    b, d, h = 0xE0A045, 0xAB6A22, 0xF8D58A
    s = sp().ell(11.5, 12, 10, 6.8, b).rect(2, 16, 20, 4, d, clip=True)
    for i in range(26):
        x, y = (i * 7 + 3) % 19 + 2, (i * 5) % 11 + 6
        s.on(h if i % 2 else d, (x, y))
    s.ell(16.4, 12, 3.6, 4.4, 0xFFF0B8).px(0xF4813F, (16, 10), (17, 13)).px(0x6CC24A, (15, 13), (18, 11))
    return s.out()


def whale_nugget():
    b, d, w = 0x4C9FE0, 0x2F6FB0, 0xE8F6FF
    s = sp().ell(10, 14, 8.6, 7, b).poly([(15, 14), (18, 9), (20.5, 9), (18.5, 19), (13, 19)], b)
    s.ell(17.4, 7.4, 2.4, 1.9, b).ell(21, 7.2, 1.9, 1.9, b)
    s.ell(9, 18, 6.8, 3.2, w, clip=True).on(d, (4, 19), (7, 18), (7, 19), (10, 18), (10, 19), (13, 18), (13, 19))
    s.px(INK, (5, 12), (5, 13)).px(BLUSH, (6, 15), (7, 15)).px(WHITE, (7, 9), (8, 8), (9, 8))
    s.px(w, (9, 5), (9, 4), (7, 3), (8, 3), (10, 3), (11, 3))
    return s.out()


# ---------------------------------------------------------------- sides
def broccoli():
    g, d, h, st = 0x4DB33D, 0x2C7A2B, 0x93DE68, 0xCDE88F
    s = sp().rect(9, 13, 6, 9, st).rect(13, 13, 2, 9, 0x9CC55E)
    s.line(6, 13, 9, 17, st).line(17, 13, 14, 17, st)
    for cx, cy, r in ((6, 10.5, 4.6), (17, 10.5, 4.6), (11.5, 6.6, 5), (11.5, 11.5, 4)):
        s.ell(cx, cy, r, r, g)
    s.px(d, (4, 13), (5, 14), (6, 14), (9, 12), (10, 14), (11, 14), (12, 14), (14, 12), (17, 14), (18, 14), (19, 13), (8, 9), (15, 9), (11, 10), (12, 10))
    s.px(h, (4, 8), (5, 7), (10, 3), (11, 3), (9, 4), (16, 7), (17, 7), (13, 6), (7, 11), (11, 12))
    s.px(INK, (10, 17), (13, 17), (11, 18), (12, 18))
    return s.out()


def cherry_tomato():
    r, d, h, g = 0xEE3B32, 0xB02226, 0xFF9A8E, 0x4FA83C
    s = sp().ell(11.5, 13.5, 9.4, 8.2, r)
    s.on(d, *[(x, y) for x in range(N) for y in range(N) if ((x - 10) / 9.4) ** 2 + ((y - 11.6) / 8.4) ** 2 > 1])
    s.px(h, (5, 10), (5, 11), (6, 9), (7, 9), (6, 10))
    s.line(11, 6, 6, 8, g).line(12, 6, 17, 8, g).line(11, 6, 9, 10, g).line(12, 6, 14, 10, g).rect(10, 5, 4, 2, g).line(12, 2, 11, 5, g).px(g, (13, 2))
    s.face(13, 8, 15, blush=h)
    return s.out()


def strawberry():
    r, d, h, g = 0xF23B4C, 0xB92036, 0xFF8A94, 0x57B544
    s = sp().poly([(2.5, 8), (6, 5), (17.5, 5), (21.4, 8), (20.5, 14), (13, 22), (10.5, 22), (3, 14)], r)
    s.poly([(18, 6), (22, 8), (20.5, 14), (13, 22), (11, 22)], d, clip=True)
    s.px(0xFFE27A, (6, 11), (10, 10), (15, 11), (8, 15), (13, 15), (18, 12), (11, 19), (16, 16))
    s.px(h, (5, 8), (5, 9), (6, 8))
    s.poly([(4, 5), (8, 3), (11.5, 5), (15.5, 3), (19.5, 5), (16, 7), (14, 9.4), (11.6, 7), (9, 9.4), (7, 7)], g).line(11, 1, 11, 4, g).line(12, 1, 12, 4, g)
    return s.out()


def yuzu():
    y, d, h, p = 0xFFC62E, 0xE8951C, 0xFFEFA3, 0xFFF9E0
    s = sp().ell(11.5, 12.5, 9.8, 9.2, y)
    s.on(d, *[(x, y_) for x in range(N) for y_ in range(N) if ((x - 11.5) / 9.8) ** 2 + ((y_ - 11) / 9) ** 2 > 1])
    s.ell(11.5, 12.5, 7.6, 7.2, p).ell(11.5, 12.5, 6.4, 6, y)
    for i in range(8):
        a = i * math.pi / 4 + 0.39
        s.line(11.5 + 0.5 * math.cos(a), 12.5 + .5 * math.sin(a), 11.5 + 6 * math.cos(a), 12.5 + 5.6 * math.sin(a), p, clip=True)
    s.px(h, (8, 9), (14, 9), (8, 15), (14, 16)).px(0x57B544, (12, 2), (13, 2), (14, 1), (15, 1), (14, 2))
    return s.out()


def sakura_mochi():
    p, d, h, g, gd = 0xFFB3C9, 0xEE86A6, 0xFFE3EC, 0x6FA64A, 0x4B7A34
    s = sp().ell(11.5, 11, 8.6, 7.8, p).px(h, (7, 6), (8, 5), (9, 5), (6, 7), (14, 6), (10, 8), (5, 10))
    s.poly([(2, 13), (8, 12), (14, 16), (21.6, 12), (21, 18), (15, 21.6), (7, 21.6), (2, 18)], g)
    s.line(5, 15, 12, 20, gd, clip=True).line(18, 15, 12, 20, gd, clip=True).line(8, 15, 8, 17, gd, clip=True).line(16, 15, 16, 17, gd, clip=True)
    s.px(INK, (8, 9), (14, 9), (11, 10), (10, 10 + 0)).px(d, (6, 10), (16, 10), (17, 10))
    s.px(p, (10, 10)).px(INK, (11, 10))
    return s.out()


def dango():
    s = sp().rect(11, 1, 2, 22, 0xD9A760)
    for cy, c, d in ((5.4, 0xFFB0C6, 0xE985A4), (11.6, 0xFFF8EA, 0xDCCBB0), (17.8, 0xA8D468, 0x7DAE44)):
        s.ell(11.5, cy, 6, 3.4, c)
        s.on(d, *[(x, round(cy + 2.4)) for x in range(8, 16)])
    s.px(INK, (9, 11), (14, 11), (11, 12), (12, 12))
    return s.out()


def flower_carrot():
    o, d, h = 0xFF8A2B, 0xD35F14, 0xFFC27A
    s = sp()
    for i in range(5):
        a = -math.pi / 2 + i * 2 * math.pi / 5
        s.ell(11.5 + 5.8 * math.cos(a), 12 + 5.8 * math.sin(a), 4.4, 4.4, o)
    s.ell(11.5, 12, 5, 5, o)
    for i in range(5):
        a = -math.pi / 2 + i * 2 * math.pi / 5
        s.line(round(11.5 + 2.6 * math.cos(a)), round(12 + 2.6 * math.sin(a)), round(11.5 + 7 * math.cos(a)), round(12 + 7 * math.sin(a)), h)
        b = a + math.pi / 5
        s.line(round(11.5 + 3 * math.cos(b)), round(12 + 3 * math.sin(b)), round(11.5 + 5 * math.cos(b)), round(12 + 5 * math.sin(b)), d)
    s.ell(11.5, 12, 1.8, 1.8, 0xFFE27A)
    return s.out()


def edamame():
    g, d, h = 0x7CC64B, 0x4C8F2F, 0xC4F08E
    s = sp().poly([(1.5, 18), (3, 13), (8, 8), (15, 4), (21, 3), (22, 5), (20, 10), (14, 15), (7, 19), (3, 20)], g)
    s.poly([(3, 20), (7, 19), (14, 15), (20, 10), (22, 5), (20, 12), (14, 18), (7, 21)], d)
    for cx, cy in ((6.4, 15), (11.6, 11.4), (17, 7.4)):
        s.ell(cx, cy, 2.7, 2.5, h).px(WHITE, (round(cx - 1), round(cy - 1)))
        s.px(d, (round(cx + 1), round(cy + 2)), (round(cx), round(cy + 2)))
    s.px(d, (21, 2), (22, 1), (22, 2))
    return s.out()


def apple_bunny():
    r, d, f, fd = 0xEE3B3B, 0xB02226, 0xFFF6D2, 0xE8D59A
    s = sp().ell(12, 14, 9.8, 7, f).rect(2, 18, 20, 4, fd, clip=True)
    s.poly([(4, 13), (8, 9), (19, 1.5), (22, 3), (14, 11), (6, 15)], r).poly([(6, 15), (12, 11), (22, 8.5), (22.4, 11), (13, 14.5)], r)
    s.ell(5.5, 13.4, 3.4, 3, f)
    s.line(12, 9, 19, 4, 0xFF8C86, clip=True).line(12, 12, 19, 10, d, clip=True)
    s.px(INK, (5, 13), (5, 14), (3, 16)).px(BLUSH, (7, 16), (8, 16))
    return s.out()


def grapes():
    p, d, h, g = 0x9558D6, 0x54278C, 0xDDB9FB, 0x57B544
    s = sp()
    for cx, cy in ((5, 8.5), (18, 8.5), (11.5, 8.5), (8, 14), (15, 14), (11.5, 19)):
        s.ell(cx, cy, 3.9, 3.9, d).ell(cx, cy, 2.9, 2.9, p)
        X, Y = math.floor(cx), round(cy)
        s.px(h, (X - 1, Y - 1), (X, Y - 1), (X - 1, Y))
    s.rect(11, 2, 2, 3, 0x9A6A3A).ell(16, 3, 3, 1.6, g).px(g, (13, 4))
    return s.out()


def kiwi():
    br, g, l, w = 0x8A5A2E, 0x7DC93C, 0xB8E86A, 0xF7FBD8
    s = sp().ell(11.5, 12, 10, 9.4, br).ell(11.5, 12, 8.6, 8, g).ell(11.5, 12, 5.6, 5.2, l).ell(11.5, 12, 2.6, 2.4, w)
    for i in range(12):
        a = i * math.pi / 6
        s.px(INK, (round(11.5 + 4.6 * math.cos(a)), round(12 + 4.3 * math.sin(a))))
    s.px(w, (6, 7), (7, 6))
    return s.out()


def melon():
    g, l, f, fd = 0x4E9E48, 0xA9DB8A, 0xFFB35C, 0xF28C38
    s = sp().poly([(1, 7), (22.6, 7), (21, 13), (17, 18.4), (12, 20.6), (7, 18.4), (2.6, 13)], g)
    s.poly([(2.4, 7), (21.2, 7), (19.6, 12.4), (16, 16.8), (12, 18.6), (8, 16.8), (4, 12.4)], l)
    s.poly([(3.8, 7), (19.8, 7), (18.2, 12), (15, 15.6), (12, 17), (9, 15.6), (5.4, 12)], f)
    s.rect(4, 6, 16, 2, fd).rect(2, 6, 2, 2, l).rect(20, 6, 2, 2, l).rect(1, 6, 1, 2, g).rect(22, 6, 1, 2, g)
    s.px(CREAM, (8, 9), (12, 9), (15, 9), (10, 11), (14, 11)).px(INK, (9, 12), (14, 12), (11, 13), (12, 13))
    return s.out()


def blueberry():
    b, d, h = 0x4569D1, 0x2B4496, 0x9DB8FF
    s = sp()
    for cx, cy in ((7, 14.6), (16.6, 14.6), (11.6, 7.8)):
        s.ell(cx, cy, 5.4, 5.4, b)
        s.on(d, *[(x, y) for x in range(N) for y in range(N)
                  if (x - cx) ** 2 + (y - cy) ** 2 <= 29.2 and (x - cx + 1.4) ** 2 + (y - cy + 1.6) ** 2 > 27])
        X, Y = round(cx), round(cy - 2)
        s.px(d, (X - 1, Y), (X + 1, Y), (X, Y - 1), (X, Y + 1), (X, Y)).px(h, (X - 3, Y), (X - 3, Y + 1), (X - 2, Y - 1))
    s.px(0x57B544, (17, 4), (18, 3), (19, 3), (18, 4), (19, 4), (20, 3), (18, 5))
    return s.out()


def corn():
    y, d, h, g, gd = 0xFFD23F, 0xE89B1E, 0xFFF0A0, 0x6CC24A, 0x3F8A30
    s = sp().ell(11.5, 10, 5.6, 9, y)
    for yy in range(2, 19, 2):
        for x in range(6, 18, 3):
            s.on(d, (x + (yy // 2) % 2, yy))
    s.px(h, (9, 4), (9, 5), (8, 7), (8, 8), (11, 3))
    s.poly([(3, 8), (6, 11), (11, 21), (9, 22), (5, 19)], g).poly([(20.4, 8), (17, 11), (12, 21), (14, 22.4), (18, 19)], g)
    s.line(5, 12, 9, 20, gd, clip=True).line(18, 12, 14, 20, gd, clip=True).rect(10, 20, 4, 2, gd)
    return s.out()


def pudding():
    y, d, c, cd, h = 0xFFDD7A, 0xEDB548, 0x9C5423, 0x6E3514, 0xFFF3C4
    s = sp().ell(11.5, 19.5, 10.4, 2.6, 0xE8EEF5)
    s.poly([(6, 7), (17.5, 7), (20.6, 19), (18, 20.6), (5.4, 20.6), (3, 19)], y)
    s.poly([(16, 8), (17.5, 7), (20.6, 19), (18, 20.6), (15.4, 20.6)], d, clip=True)
    s.ell(11.5, 7, 6.2, 3, c).px(c, (5, 9), (6, 9), (6, 10), (9, 10), (10, 10), (9, 11), (14, 10), (15, 10), (17, 10), (17, 9), (18, 9), (10, 11))
    s.px(0xD28B4E, (8, 6), (9, 5), (10, 5))
    s.px(INK, (8, 14), (8, 15), (15, 14), (15, 15), (11, 16), (12, 16)).px(BLUSH, (6, 16), (7, 16), (16, 16), (17, 16))
    s.ell(11.5, 3.4, 1.8, 1.8, 0xF23B4C)
    return s.out()


def matcha_mochi():
    g, d, h = 0xA9CF6B, 0x7BA443, 0xD8F0A8
    s = sp().ell(11.5, 13.5, 10, 7.8, g).rect(1, 19, 22, 3, d, clip=True)
    s.on(d, *[(x, y) for x in range(N) for y in range(N) if ((x - 10.4) / 10) ** 2 + ((y - 12) / 7.8) ** 2 > 1])
    s.px(h, (5, 10), (6, 9), (7, 8), (8, 7), (5, 11), (13, 7), (16, 9))
    s.px(WHITE, (10, 7), (12, 8), (14, 9), (9, 9), (17, 11), (7, 11), (12, 6))
    s.face(13, 8, 15)
    return s.out()


# ---------------------------------------------------------------- UI icons
def ui_arrange():
    w, wd = 0xE2A85C, 0xA96F32
    s = sp().ell(11.5, 13, 10, 8.6, w).ell(11.5, 13, 8, 6.6, 0x7FC84A)
    s.rect(11, 6, 2, 7, w).line(11, 13, 4, 17, w).line(12, 13, 19, 17, w).line(11, 14, 5, 18, w).line(12, 14, 18, 18, w)
    s.ell(7, 11, 2, 2, 0xF23B4C).ell(16, 11, 2, 2, 0xFFD23F).ell(11.5, 17, 2.4, 1.6, WHITE)
    return s.out()


def ui_cook():
    p, d, h = 0xD9402F, 0x94241C, 0xFF9484
    s = sp().rect(4, 11, 16, 9, p).rect(5, 20, 14, 1, d).rect(4, 17, 16, 3, d).rect(1, 12, 3, 2, d).rect(20, 12, 3, 2, d)
    s.rect(3, 9, 18, 2, 0xE8EEF5).rect(10, 7, 4, 2, 0xE8EEF5).rect(6, 12, 2, 3, h)
    s.px(WHITE, (7, 5), (8, 4), (7, 3), (8, 2), (15, 5), (16, 4), (15, 3), (16, 2))
    return s.out()


def ui_dex():
    b, p, d = 0xF23B4C, 0xFFF8EA, 0xDCCBB0
    s = sp().poly([(1, 5), (22.6, 5), (22.6, 21), (1, 21)], b)
    s.rect(3, 4, 8, 15, p).rect(13, 4, 8, 15, p).rect(11, 5, 2, 15, d)
    for y in (13, 15, 17):
        s.rect(4, y, 6, 1, d).rect(14, y, 6, 1, d)
    s.ell(7, 8.4, 2.4, 2.4, 0x6CC24A).ell(17, 8.4, 2.4, 2.4, 0xFFC62E)
    return s.out()


def ui_settings():
    g, d = 0xC9D3DE, 0x8D9AA8
    s = sp()
    for i in range(8):
        a = i * math.pi / 4
        s.ell(11.5 + 8.2 * math.cos(a), 11.5 + 8.2 * math.sin(a), 2.2, 2.2, g)
    s.ell(11.5, 11.5, 7.8, 7.8, g).ell(11.5, 11.5, 4.4, 4.4, d).ell(11.5, 11.5, 2.8, 2.8, 0x4C9FE0)
    return s.out()


def ui_coin():
    y, d, h = 0xFFD23F, 0xD9901E, 0xFFF3B0
    s = sp().ell(11.5, 11.5, 10, 10, d).ell(11.2, 11, 8.6, 8.6, y)
    s.poly([(11.5, 5), (17, 15.5), (6, 15.5)], h).rect(10, 12, 3, 4, d)
    return s.out()


UI_KEYS = ["ui_arrange", "ui_cook", "ui_dex", "ui_settings", "ui_coin"]


def compile_sprite(key):
    """-> (palette list of ints, 24x24 grid of palette index, 0 = transparent)."""
    g = globals()[key]().g
    pal = []
    grid = []
    for row in g:
        r = []
        for c in row:
            if c is None:
                r.append(0)
            else:
                if c not in pal:
                    pal.append(c)
                r.append(pal.index(c) + 1)
        grid.append(r)
    return pal, grid


ALL = {k: compile_sprite(k) for k in KEYS + UI_KEYS}


def reduce_palettes():
    """Merge the rarest colours into the nearest one until each sprite is 3-bit."""
    for k, (pal, grid) in ALL.items():
        while len(pal) > 7:
            count = [sum(r.count(i + 1) for r in grid) for i in range(len(pal))]
            best = None
            for i in range(len(pal)):
                for j in range(len(pal)):
                    if i != j and count[i] <= count[j]:
                        dist = sum(((pal[i] >> s & 255) - (pal[j] >> s & 255)) ** 2 for s in (0, 8, 16))
                        cost = dist * count[i]
                        if best is None or cost < best[0]:
                            best = (cost, i, j)
            _, i, j = best
            for r in grid:
                for x in range(N):
                    if r[x] == i + 1:
                        r[x] = j + 1
                    if r[x] > i + 1:
                        r[x] -= 1
            # index of j may have shifted, but the loop above already handled it
            pal.pop(i)


reduce_palettes()
