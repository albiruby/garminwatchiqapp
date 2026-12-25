"""Pixel art 48 menu sushi. Kanvas 16x16, digambar dengan primitif kecil."""
from PIL import Image

W = 16
INK = (43, 27, 34)
RICE, RICE_S = (255, 250, 238), (222, 208, 196)
NORI, NORI_H = (30, 52, 46), (58, 92, 76)
SALMON, SALMON_L, SALMON_D = (255, 138, 84), (255, 196, 158), (224, 96, 60)
TUNA, TUNA_L, TUNA_D = (218, 52, 66), (244, 112, 112), (166, 30, 54)
TORO, TORO_L = (255, 158, 160), (255, 218, 212)
EGG, EGG_L, EGG_D = (255, 206, 64), (255, 232, 134), (226, 158, 36)
GREEN, GREEN_L, GREEN_D = (124, 190, 72), (184, 226, 116), (70, 132, 58)
GOLD, GOLD_L, GOLD_D = (238, 172, 70), (255, 216, 124), (194, 118, 44)
BROWN, BROWN_L, BROWN_D = (156, 88, 44), (206, 136, 72), (106, 56, 34)
PINK, PINK_L, PINK_D = (255, 160, 190), (255, 208, 222), (226, 108, 150)
RED, ORANGE, WHITE = (230, 62, 60), (255, 144, 40), (255, 255, 255)
PURPLE, PURPLE_D = (130, 74, 150), (88, 46, 110)
CREAM = (255, 238, 206)


class C:
    def __init__(self, w=W, h=W):
        self.im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.w, self.h = w, h

    def p(self, c, *pts):
        for x, y in pts:
            if 0 <= x < self.w and 0 <= y < self.h:
                self.im.putpixel((x, y), c + (255,))

    def r(self, c, x0, y0, x1, y1):
        self.p(c, *[(x, y) for y in range(y0, y1 + 1) for x in range(x0, x1 + 1)])

    def e(self, c, cx, cy, rx, ry):
        """Elips terisi; pusat boleh .5 supaya simetris."""
        for y in range(self.h):
            for x in range(self.w):
                if ((x - cx) / (rx + .25)) ** 2 + ((y - cy) / (ry + .25)) ** 2 <= 1:
                    self.p(c, (x, y))

    def rows(self, c, y, spans):
        for i, s in enumerate(spans):
            if s:
                self.r(c, s[0], y + i, s[1], y + i)

    def outline(self, c=INK):
        src = self.im.copy()
        for y in range(self.h):
            for x in range(self.w):
                if src.getpixel((x, y))[3]:
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < self.w and 0 <= ny < self.h and src.getpixel((nx, ny))[3]:
                        self.p(c, (x, y))
                        break
        return self


# ---------- templat per kategori ----------
def nigiri(top, light, dark, pattern="stripe", strap=False, tail=None):
    c = C()
    c.rows(RICE, 8, [(2, 13), (2, 13), (2, 13), (3, 12)])
    c.rows(RICE_S, 10, [(2, 13), (3, 12)])
    c.p(RICE, (4, 10), (7, 10), (10, 10))
    c.rows(top, 4, [(3, 12), (2, 13), (1, 14), (1, 14), (1, 2)])
    c.r(top, 13, 8, 14, 8)
    c.r(dark, 1, 8, 2, 8); c.r(dark, 13, 8, 14, 8); c.r(dark, 3, 7, 12, 7)
    c.r(light, 4, 4, 10, 4)
    if pattern == "stripe":
        for x in (4, 7, 10, 13):
            c.p(light, (x, 5), (x - 1, 6), (x - 2, 7))
    elif pattern == "marble":
        c.p(light, (4, 5), (5, 6), (6, 5), (8, 6), (9, 5), (10, 6), (12, 5), (3, 7), (7, 7), (11, 7))
    elif pattern == "score":
        c.p(dark, (4, 5), (5, 6), (7, 5), (8, 6), (10, 5), (11, 6))
    if tail:
        c.p(tail, (14, 4), (14, 5), (15, 3), (15, 5), (13, 5))
    if strap:
        c.r(NORI, 7, 4, 8, 11); c.r(NORI_H, 7, 4, 7, 6)
    return c


def roll(fill, outer=NORI, inner=RICE, dots=None):
    c = C()
    c.e(outer, 8.5, 9.5, 5.5, 4.5)          # sisi belakang
    c.r(outer, 2, 6, 14, 9)
    c.e(outer, 7.5, 6.5, 6, 4.5)
    c.e(inner, 7.5, 6.5, 5, 3.5)
    if outer == NORI:
        c.p(NORI_H, (3, 10), (4, 11), (6, 12), (12, 11))
    else:
        c.r(RICE_S, 4, 12, 12, 12); c.r(RICE_S, 3, 11, 3, 11)
    fill(c)
    if dots:
        c.p(dots, (3, 9), (5, 11), (8, 12), (11, 11), (13, 9), (2, 7), (4, 3), (11, 3), (13, 6), (7, 2))
    return c


def gunkan(balls, light, extra=None):
    c = C()
    c.rows(NORI, 7, [(1, 14), (1, 14), (1, 14), (2, 13), (3, 12)])
    c.p(NORI_H, (3, 8), (3, 9), (7, 9), (7, 10), (11, 8), (11, 9))
    c.rows(balls, 4, [(4, 11), (2, 13), (2, 13), (3, 12)])
    c.p(light, (4, 5), (7, 4), (9, 6), (12, 5), (6, 6), (10, 4))
    if extra:
        extra(c)
    return c


def onigiri(rice=RICE, shade=RICE_S, nori=True, deco=None):
    c = C()
    c.rows(rice, 2, [(7, 8), (6, 9), (5, 10), (4, 11), (4, 11), (3, 12), (3, 12), (2, 13), (2, 13), (2, 13), (3, 12)])
    c.rows(shade, 10, [(11, 13), (10, 13), (3, 12)])
    c.p(shade, (5, 7), (10, 6), (4, 9))
    if nori:
        c.r(NORI, 6, 8, 9, 12); c.p(NORI_H, (6, 8), (6, 9), (7, 11))
    if deco:
        deco(c)
    return c


def batter(c, spans, y0):
    """Selimut tempura: emas dengan tekstur remah."""
    c.rows(GOLD, y0, spans)
    for i, s in enumerate(spans):
        if not s:
            continue
        y = y0 + i
        for x in range(s[0], s[1] + 1):
            k = (x * 7 + y * 5) % 11
            if k in (0, 4):
                c.p(GOLD_L, (x, y))
            elif k == 7:
                c.p(GOLD_D, (x, y))


# ---------- 48 menu ----------
def _tamago():
    c = nigiri(EGG, EGG_L, EGG_D, None, strap=True)
    return c


def _hotate():
    c = nigiri(CREAM, WHITE, (232, 204, 164), None)
    c.p((232, 204, 164), (5, 5), (8, 5), (11, 5), (4, 6), (7, 6), (10, 6))
    return c


def _ika():
    c = nigiri((240, 240, 250), WHITE, (200, 204, 226), "score")
    c.p(GREEN, (6, 7), (7, 7), (8, 7), (9, 7), (7, 6), (8, 6))
    return c


def _f(col, light=None):
    def g(c):
        c.r(col, 6, 5, 9, 8)
        c.p(light or col, (6, 5), (7, 5))
    return g


def _salavo(c):
    c.r(SALMON, 5, 5, 7, 8); c.r(GREEN, 8, 5, 10, 8); c.p(SALMON_L, (5, 5), (6, 6)); c.p(GREEN_L, (9, 5), (8, 6))


def _natto(c):
    c.r(BROWN, 5, 5, 10, 8); c.p(BROWN_L, (5, 5), (7, 6), (9, 5), (6, 8), (10, 7), (8, 8)); c.p(BROWN_D, (6, 6), (8, 7), (10, 5))


def _cali(c):
    c.e(NORI, 7.5, 6.5, 3.5, 2.5); c.r(RED, 6, 5, 7, 7); c.r(GREEN, 8, 5, 9, 7); c.p(WHITE, (6, 6))


def _futo(c):
    c.r(EGG, 4, 5, 6, 7); c.r(PINK, 7, 4, 9, 5); c.r(GREEN, 10, 5, 11, 7); c.r(BROWN, 7, 6, 9, 7); c.r(ORANGE, 6, 8, 9, 9)


def _dragon():
    c = C()
    c.rows(GREEN, 4, [(4, 11), (2, 13), (1, 14), (1, 14)])
    for x in (3, 6, 9, 12):
        c.p(GREEN_D, (x, 5), (x, 6), (x, 7)); c.p(GREEN_L, (x + 1, 5), (x + 1, 4))
    c.rows(RICE, 8, [(1, 14), (1, 14), (2, 13)]); c.r(NORI, 1, 10, 14, 10); c.rows(RICE_S, 11, [(2, 13)])
    c.p(BROWN_D, (2, 6), (4, 5), (6, 6), (8, 5), (10, 6), (12, 5), (13, 6)); c.p(ORANGE, (5, 3), (8, 3), (11, 3))
    return c


def _dot(col, light):
    def g(c):
        c.r(col, 6, 5, 9, 6); c.p(light, (6, 5))
    return g


def _sesame(col):
    def g(c):
        c.p(col, (6, 4), (9, 5), (5, 6), (8, 7), (11, 8), (4, 8), (7, 3))
    return g


def _tenmusu(c):
    c.rows(GOLD, 0, [(7, 9), (6, 9), (6, 9), (6, 9)]); c.p(GOLD_L, (7, 1), (8, 2)); c.p(RED, (10, 0), (11, 1), (10, 1))


def _panda(c):
    c.r(NORI, 3, 2, 4, 3); c.r(NORI, 11, 2, 12, 3)
    c.r(NORI, 5, 6, 6, 7); c.r(NORI, 9, 6, 10, 7); c.p(NORI, (7, 9), (8, 9)); c.p(PINK, (4, 9), (11, 9)); c.p(WHITE, (6, 6), (9, 6))


def _ebiten():
    c = C()
    batter(c, [None, (8, 11), (6, 12), (4, 12), (3, 11), (2, 8), (2, 6), (2, 6), (2, 7), (3, 8), (4, 9), (6, 8)], 2)
    c.p(RED, (12, 3), (13, 2), (14, 1), (13, 4), (14, 4), (13, 3)); c.p(ORANGE, (14, 2), (12, 2))
    return c


def _disc(face, rim, face_l):
    c = C(); c.e(GOLD, 7.5, 7.5, 6, 5); c.e(rim, 7.5, 7, 5, 4); c.e(face, 7.5, 7, 4, 3)
    c.p(GOLD_L, (2, 6), (4, 11), (9, 12), (13, 8), (11, 3)); c.p(GOLD_D, (3, 10), (12, 10), (7, 12)); c.p(face_l, (5, 5), (6, 5), (9, 8))
    return c


def _renkon():
    c = _disc(CREAM, GOLD_L, WHITE)
    c.p(BROWN, (7, 7), (8, 7), (5, 7), (10, 7), (6, 5), (9, 5), (6, 9), (9, 9))
    return c


def _kabocha():
    c = C()
    batter(c, [(4, 11), (3, 12), (2, 13), (1, 14), (1, 14), (1, 4), ], 4)
    c.r(GOLD, 11, 9, 14, 9); c.r(GREEN_D, 4, 3, 11, 3); c.p(GREEN_D, (3, 4), (12, 4), (2, 5), (13, 5)); c.r(ORANGE, 5, 6, 10, 7); c.p(GOLD_L, (6, 6), (9, 7))
    c.p(GOLD_D, (1, 10), (14, 10), (2, 10), (13, 10))
    return c


def _shiitake():
    c = C()
    c.r(CREAM, 6, 9, 9, 12); c.r((220, 190, 150), 9, 9, 9, 12)
    c.rows(BROWN, 3, [(5, 10), (3, 12), (2, 13), (1, 14), (1, 14), (2, 13)])
    c.r(BROWN_L, 5, 3, 8, 3); c.p(CREAM, (7, 4), (8, 5), (7, 6), (8, 4), (6, 5), (9, 5), (7, 5), (8, 6)); c.r(GOLD, 2, 8, 13, 8); c.p(GOLD_L, (4, 8), (8, 8), (11, 8))
    return c


def _nasu():
    c = C()
    c.rows(PURPLE, 3, [(8, 9), (6, 10), (4, 11), (3, 12), (2, 13), (1, 14)])
    for x, y in ((8, 5), (6, 6), (10, 6), (5, 7), (8, 7), (11, 7), (4, 8), (7, 8), (12, 8)):
        c.p(CREAM, (x, y))
    batter(c, [(1, 14), (2, 13), (4, 11)], 9); c.r(GREEN_D, 7, 1, 10, 2); c.p(PURPLE_D, (12, 7), (13, 8), (11, 5))
    return c


def _kakiage():
    c = C()
    batter(c, [(5, 9), (3, 12), (2, 13), (1, 13), (1, 14), (2, 14), (2, 13), (3, 12), (5, 10)], 3)
    c.p(ORANGE, (4, 5), (5, 6), (6, 6), (10, 8), (11, 7), (8, 10)); c.p(GREEN, (8, 4), (9, 5), (4, 9), (5, 9), (12, 9)); c.p(PINK, (7, 7), (8, 7), (8, 8)); c.p(WHITE, (10, 5), (6, 10))
    return c


def _kani():
    c = C()
    batter(c, [(2, 5), (1, 6), (1, 7), (2, 8), (3, 9), (4, 10)], 7)
    c.r(RED, 8, 4, 12, 9); c.r(RED, 9, 2, 10, 4); c.r(RED, 12, 2, 14, 5); c.p(RED, (13, 6), (7, 7)); c.p((255, 130, 110), (9, 4), (9, 5), (13, 3), (9, 3)); c.p(WHITE, (10, 2), (12, 2)); c.r(TUNA_D, 9, 9, 12, 9)
    return c


def _dango():
    c = C()
    for i in range(16):
        c.p(BROWN_L, (i, 15 - i))
    for cx, cy, col, l, d in ((4, 11, GREEN, GREEN_L, GREEN_D), (7.5, 7.5, RICE, WHITE, RICE_S), (11, 4, PINK, PINK_L, PINK_D)):
        c.e(d, cx, cy, 2.6, 2.6); c.e(col, cx - .3, cy - .3, 2.1, 2.1); c.p(l, (int(cx) - 1, int(cy) - 1))
    return c


def _dorayaki():
    c = C()
    c.rows(BROWN_L, 4, [(4, 11), (2, 13), (1, 14)]); c.r((236, 176, 108), 4, 4, 9, 4); c.r(BROWN, 1, 7, 14, 7)
    c.r(BROWN_D, 2, 8, 13, 8); c.rows(BROWN_L, 9, [(1, 14), (2, 13), (4, 11)]); c.r(BROWN, 4, 11, 11, 11); c.r(GOLD_L, 1, 9, 14, 9)
    return c


def _sakura():
    c = C()
    c.rows(PINK, 4, [(5, 10), (3, 12), (2, 13), (2, 13), (2, 13), (2, 13), (3, 12)]); c.p(PINK_L, (5, 5), (6, 5), (4, 6)); c.r(PINK_D, 3, 10, 12, 10)
    c.rows(GREEN_D, 7, [(9, 13), (6, 14), (3, 14), (2, 13), (3, 11)]); c.p(GREEN, (12, 8), (10, 8), (8, 9), (6, 10), (11, 9)); c.p(GREEN_L, (13, 8), (5, 10))
    return c


def _purin():
    c = C()
    c.rows(EGG, 4, [(4, 11), (4, 11), (3, 12), (3, 12), (2, 13), (2, 13), (2, 13)]); c.r(EGG_D, 2, 10, 13, 10); c.r(EGG_L, 4, 7, 4, 9)
    c.rows(BROWN, 3, [(4, 11), (4, 11), (3, 12)]); c.p(BROWN, (5, 6), (8, 6), (9, 6), (12, 6), (8, 7)); c.r(BROWN_L, 5, 3, 8, 3); c.r((214, 226, 240), 1, 11, 14, 11)
    c.p(RED, (7, 1), (8, 1), (7, 2), (8, 2))
    return c


def _ichigo():
    c = C()
    c.e(RICE, 7.5, 8, 6, 4.5); c.r(RICE_S, 4, 12, 11, 12); c.p(RICE_S, (12, 11), (3, 11), (13, 9))
    c.rows(RED, 3, [(5, 10), (5, 10), (6, 9), (6, 9), (7, 8)]); c.p(EGG_L, (6, 4), (9, 4), (7, 5)); c.r(GREEN, 5, 2, 10, 2); c.p(GREEN_L, (7, 1), (8, 1)); c.r(BROWN_D, 4, 8, 11, 8)
    return c


def _taiyaki():
    c = C()
    c.rows(BROWN_L, 4, [(4, 8), (2, 10), (1, 11), (1, 12), (1, 11), (2, 10), (4, 8)]); c.r(BROWN_L, 12, 4, 14, 5); c.r(BROWN_L, 12, 9, 14, 10); c.r(BROWN_L, 11, 6, 13, 8)
    c.p(BROWN_D, (3, 6), (6, 5), (6, 7), (6, 9), (8, 6), (8, 8), (10, 7), (13, 5), (13, 9)); c.p(GOLD_L, (4, 4), (5, 4), (3, 5), (12, 4)); c.r(BROWN, 4, 10, 8, 10)
    return c


def _matcha():
    c = C()
    c.e(GREEN, 7.5, 5.5, 4, 4); c.p(GREEN_L, (5, 3), (6, 3), (5, 4), (6, 2)); c.p(GREEN_D, (10, 7), (9, 8), (8, 4), (10, 5)); c.r(BROWN_D, 11, 1, 12, 5)
    c.rows((120, 166, 220), 8, [(2, 13), (3, 12), (4, 11), (5, 10)]); c.r((190, 220, 250), 3, 8, 7, 8); c.r((90, 130, 190), 5, 12, 10, 12)
    return c


def _anmitsu():
    c = C()
    c.rows(WHITE, 3, [(5, 7), (4, 8)]); c.e(BROWN_D, 5, 6, 2.2, 1.6); c.r(RED, 8, 3, 9, 4); c.r(GREEN_L, 9, 5, 11, 6); c.r(ORANGE, 11, 4, 12, 6); c.r(PINK, 7, 5, 8, 6)
    c.p(WHITE, (10, 4), (6, 7)); c.r((214, 236, 250), 1, 7, 14, 7); c.rows((230, 84, 92), 8, [(1, 14), (2, 13), (3, 12), (5, 10)]); c.r((255, 140, 140), 3, 8, 6, 8); c.r(EGG, 2, 9, 13, 9)
    return c


def _temaki():
    c = C()
    c.rows(NORI, 5, [(2, 12), (3, 12), (4, 11), (5, 10), (5, 9), (6, 9), (6, 8), (7, 8), (7, 7)]); c.p(NORI_H, (4, 6), (5, 7), (6, 9), (6, 10))
    c.rows(RICE, 3, [(3, 11), (2, 12)]); c.r(SALMON, 3, 1, 5, 3); c.r(GREEN, 6, 0, 7, 3); c.r(EGG, 8, 1, 9, 3); c.r(RED, 10, 2, 12, 3); c.p(SALMON_L, (3, 2), (5, 1)); c.p(ORANGE, (4, 4), (7, 4), (10, 4))
    return c


def _chirashi():
    c = C()
    c.r(RICE, 2, 5, 13, 6); c.r(SALMON, 2, 4, 4, 5); c.p(SALMON_L, (3, 4)); c.r(TUNA, 5, 3, 7, 5); c.p(TUNA_L, (5, 3)); c.r(EGG, 8, 4, 9, 6); c.r(GREEN, 10, 3, 11, 4); c.r(ORANGE, 11, 5, 13, 6); c.p(WHITE, (12, 4))
    c.r(NORI, 1, 7, 14, 7); c.rows((190, 44, 52), 8, [(1, 14), (1, 14), (2, 13), (3, 12), (5, 10)]); c.r((236, 98, 96), 3, 8, 5, 9); c.p(EGG, (8, 9), (9, 10), (10, 9), (11, 10))
    return c


def _rainbow():
    c = C()
    cols = [(TUNA, TUNA_L), (SALMON, SALMON_L), (EGG, EGG_L), (GREEN, GREEN_L), ((120, 176, 236), (190, 220, 250)), (PURPLE, (190, 140, 210))]
    c.rows(RICE, 4, [(4, 11), (2, 13), (1, 14), (1, 14), (1, 14), (1, 14), (2, 13), (2, 13)])
    for i, (a, b) in enumerate(cols):
        x = 2 + i * 2
        c.r(a, x, 4 if 0 < i < 5 else 5, x + 1, 7); c.p(b, (x, 5))
    c.r(NORI, 1, 9, 14, 9); c.r(RICE_S, 2, 11, 13, 11)
    return c


def _rose():
    c = C()
    c.e(NORI, 7.5, 10, 5, 2.6); c.e(SALMON_D, 7.5, 6, 5.5, 4.6); c.e(SALMON, 7.5, 5.8, 4.8, 3.9)
    c.p(SALMON_L, (4, 4), (5, 3), (6, 3), (3, 6), (3, 7), (4, 8), (11, 4), (12, 6), (11, 8), (10, 9), (7, 9)); c.e(SALMON_D, 7.5, 5.8, 2.6, 2); c.e(SALMON_L, 7.5, 5.8, 1.4, 1); c.p(ORANGE, (7, 5), (8, 6)); c.p(GREEN, (1, 9), (2, 10), (13, 10), (14, 9))
    return c


def _aburi():
    c = nigiri(SALMON, SALMON_L, SALMON_D, "stripe"); c.p(BROWN_D, (4, 4), (5, 5), (8, 4), (9, 5), (12, 5), (11, 4), (6, 6), (10, 6)); c.p(GREEN, (7, 3), (8, 3)); return c


def _wagyu():
    c = nigiri((190, 66, 62), (248, 190, 180), (130, 40, 44), "marble"); c.p(BROWN_D, (3, 4), (6, 4), (9, 4), (12, 5)); c.r(NORI, 7, 4, 8, 11); c.p(GOLD_L, (5, 3), (10, 3)); return c


def _golden():
    c = nigiri(TORO, TORO_L, (232, 116, 128), "marble"); c.p(EGG, (4, 4), (5, 4), (5, 5), (8, 4), (9, 5), (8, 5), (12, 6), (11, 5), (3, 6)); c.p(WHITE, (4, 3), (9, 3), (13, 4), (2, 2), (13, 1)); c.p(EGG_L, (13, 2), (12, 1), (14, 1), (2, 1), (1, 2), (3, 2), (2, 3)); return c


SUSHI = [
    # Nigiri
    lambda: nigiri(SALMON, SALMON_L, SALMON_D), lambda: nigiri(TUNA, TUNA_L, TUNA_D, None), _tamago,
    lambda: nigiri((255, 168, 120), (255, 232, 214), (226, 110, 74), "stripe", tail=RED), _ika, _hotate,
    lambda: nigiri(BROWN, BROWN_L, BROWN_D, "score", strap=True), lambda: nigiri(TORO, TORO_L, (232, 116, 128), "marble"),
    # Maki
    lambda: roll(_f(GREEN, GREEN_L)), lambda: roll(_f(TUNA, TUNA_L)), lambda: roll(_natto), lambda: roll(_cali, RICE, RICE, ORANGE),
    lambda: roll(_salavo), lambda: roll(_futo), lambda: gunkan(ORANGE, (255, 206, 130)), _dragon,
    # Onigiri
    lambda: onigiri(deco=_dot(SALMON, SALMON_L)), lambda: onigiri(deco=_dot(RED, (255, 140, 130))), lambda: onigiri(deco=_dot(CREAM, TORO)),
    lambda: onigiri(deco=lambda c: (_dot(GREEN_D, NORI_H)(c), _sesame(NORI)(c))),
    lambda: onigiri((222, 156, 84), (176, 104, 50), True, _sesame(BROWN_D)), lambda: onigiri((246, 214, 148), (222, 176, 100), True, lambda c: c.p(ORANGE, (6, 5), (9, 6), (4, 9), (11, 9)) or c.p(GREEN, (8, 4), (5, 7), (10, 8))),
    lambda: onigiri(deco=_tenmusu), lambda: onigiri(nori=False, deco=_panda),
    # Tempura
    _ebiten, lambda: _disc(EGG_L, PURPLE, WHITE), _kabocha, _shiitake, _renkon, _nasu, _kakiage, _kani,
    # Dessert
    _dango, _dorayaki, _sakura, _purin, _ichigo, _taiyaki, _matcha, _anmitsu,
    # Special
    lambda: gunkan((244, 170, 48), (255, 214, 110), lambda c: c.p((206, 122, 30), (5, 5), (8, 6), (11, 6), (6, 7))), _temaki, _chirashi, _aburi, _rainbow, _wagyu, _rose, _golden,
]


def sushi(i):
    return SUSHI[i]().outline().im
