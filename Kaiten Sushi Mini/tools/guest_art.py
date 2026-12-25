"""Pixel art 16 tamu hewan (24x24, dua ekspresi), 6 dekorasi (24x24), dan ikon (12x12)."""
from sushi_art import (C, INK, WHITE, PINK, PINK_L, GREEN, GREEN_L, GREEN_D, RED, ORANGE, EGG, EGG_L, EGG_D, BROWN,
                       BROWN_L, BROWN_D, CREAM, NORI, NORI_H, RICE, RICE_S, SALMON, SALMON_L, TUNA, TUNA_L, GOLD, GOLD_L, GOLD_D)

EYE = (36, 24, 30)
CHEEK = (255, 150, 150)


def mir(c, col, *pts):
    """Titik simetris kiri-kanan pada kanvas 24 px."""
    for x, y in pts:
        c.p(col, (x, y), (23 - x, y))


def mr(c, col, x0, y0, x1, y1):
    c.r(col, x0, y0, x1, y1)
    c.r(col, 23 - x1, y0, 23 - x0, y1)


def ears(c, kind, col, inner):
    if kind == "round":
        for cx in (4.5, 18.5):
            c.e(col, cx, 5, 2.8, 2.8); c.e(inner, cx, 5.3, 1.3, 1.3)
    elif kind == "small":
        for cx in (5, 18):
            c.e(col, cx, 5, 1.8, 1.8); c.p(inner, (int(cx), 5))
    elif kind == "point":
        for i, (a, b) in enumerate([(4, 4), (3, 5), (3, 6), (3, 7), (3, 8)]):
            mr(c, col, a, 1 + i, b, 1 + i)
        mir(c, inner, (4, 3), (4, 4), (5, 4), (4, 5), (5, 5), (6, 5))
    elif kind == "long":
        mr(c, col, 6, 0, 8, 7); mr(c, inner, 7, 1, 7, 6); mir(c, col, (5, 2), (5, 3), (5, 4), (5, 5))
    elif kind == "fluff":
        for cx in (3.5, 19.5):
            c.e(col, cx, 7.5, 3.4, 3.4); c.e(inner, cx, 7.8, 1.8, 1.8)


def face(c, happy, ey=12, ex=7, big=False):
    if happy:
        mir(c, EYE, (ex - 1, ey + 1), (ex, ey), (ex + 1, ey + 1))
    else:
        mr(c, EYE, ex, ey - 1, ex + 1, ey + 1)
        mir(c, WHITE, (ex, ey - 1)) if not big else mr(c, WHITE, ex, ey - 1, ex, ey - 1)


def mouth(c, happy, y):
    if happy:
        c.r(EYE, 10, y, 13, y); c.r(RED, 11, y + 1, 12, y + 1); c.p(EYE, (10, y + 1), (13, y + 1), (11, y + 2), (12, y + 2))
    else:
        c.p(EYE, (10, y), (13, y), (11, y + 1), (12, y + 1))


def head(c, col, shade, rx=8.5, ry=7, cy=12):
    c.r(shade, 6, 19, 17, 23); c.r(col, 6, 19, 15, 23)
    c.e(shade, 11.5, cy + .4, rx, ry); c.e(col, 11.3, cy - .2, rx - .3, ry - .3)


def base(ear, col, shade, inner, happy, rx=8.5, cheeks=True):
    c = C(24, 24)
    ears(c, ear, col, inner)
    head(c, col, shade, rx)
    if cheeks:
        mir(c, CHEEK, (4, 14), (5, 14))
    return c


def bear(h):
    c = base("round", BROWN, BROWN_D, BROWN_L, h); c.e(CREAM, 11.5, 15.2, 3.4, 2.4); c.r(EYE, 10, 13, 13, 13); c.r(EYE, 11, 14, 12, 14); face(c, h); mouth(c, h, 15); return c


def cat(h):
    o, d = (255, 176, 84), (226, 132, 52)
    c = base("point", o, d, PINK, h); c.p(d, (11, 5), (12, 5), (11, 6), (12, 6), (9, 6), (14, 6), (9, 7), (14, 7), (11, 7), (12, 7)); c.e(CREAM, 11.5, 15.5, 3, 1.9); c.p(PINK, (11, 14), (12, 14)); mir(c, WHITE, (1, 13), (2, 13), (1, 15), (2, 15)); face(c, h); mouth(c, h, 15); return c


def frog(h):
    c = C(24, 24)
    for cx in (6, 17):
        c.e(GREEN, cx, 6, 3.4, 3.4); c.e(WHITE, cx, 6, 2, 2)
    head(c, GREEN, GREEN_D, 9.5, 6, 13.5); c.r(GREEN_L, 7, 20, 16, 23); mir(c, CHEEK, (4, 15), (5, 15))
    for cx in (6, 17):
        c.e(WHITE, cx, 6, 2, 2)
    if h:
        for x in (5, 16):
            c.p(EYE, (x, 7), (x + 1, 6), (x + 2, 7))
        c.r(EYE, 7, 14, 16, 14); c.r(RED, 8, 15, 15, 16); c.r(PINK, 10, 16, 13, 17)
    else:
        for x in (6, 17):
            c.r(EYE, x - 1, 5, x, 7); c.p(WHITE, (x - 1, 5))
        c.p(EYE, (6, 14), (17, 14)); c.r(EYE, 7, 15, 16, 15)
    return c


def rabbit(h):
    c = base("long", (250, 244, 244), (214, 200, 210), PINK, h, 7.5); c.p(PINK, (11, 14), (12, 14)); face(c, h); mouth(c, h, 15); return c


def fox(h):
    o, d = (240, 124, 52), (196, 86, 34)
    c = base("point", o, d, NORI, h)
    for i in range(5):
        mr(c, WHITE, 4 + i, 14 + i, 9 + min(i, 2), 14 + i)
    c.r(WHITE, 9, 16, 14, 18); c.r(o, 10, 13, 13, 15); c.r(EYE, 11, 15, 12, 16); face(c, h)
    if h:
        c.r(RED, 11, 17, 12, 18)
    return c


def tanuki(h):
    c = base("round", (158, 126, 96), (116, 88, 66), (70, 50, 42), h, cheeks=False)
    mr(c, (72, 52, 46), 4, 10, 9, 14); mr(c, (72, 52, 46), 3, 12, 7, 15); c.e(CREAM, 11.5, 15.5, 3, 2.2); c.r(EYE, 11, 14, 12, 14)
    if h:
        mir(c, WHITE, (6, 13), (7, 12), (8, 13))
    else:
        mr(c, WHITE, 7, 11, 8, 13); mr(c, EYE, 7, 12, 8, 13)
    mouth(c, h, 15); c.p(GREEN, (11, 3), (12, 3), (12, 2), (13, 2), (10, 4), (11, 4), (12, 4)); return c


def capybara(h):
    k, d = (186, 134, 88), (142, 96, 62)
    c = base("small", k, d, BROWN_D, h, 8.5); c.r(k, 6, 12, 17, 18); c.r(d, 7, 14, 16, 18); c.r(EYE, 9, 14, 10, 15); c.r(EYE, 13, 14, 14, 15)
    if h:
        mir(c, EYE, (5, 11), (6, 10), (7, 11)); c.r(RED, 11, 17, 12, 17)
    else:
        mr(c, EYE, 5, 11, 7, 11)
    c.e(ORANGE, 11.5, 3, 2.4, 2); c.p(GREEN, (11, 0), (12, 1)); c.p(EGG_L, (10, 2)); return c


def panda(h):
    b = (44, 40, 54)
    c = base("round", (250, 248, 246), (208, 206, 214), b, h)
    for cx in (4.5, 18.5):
        c.e(b, cx, 5, 2.6, 2.6)
    head(c, (250, 248, 246), (208, 206, 214)); c.r(b, 6, 20, 17, 23); mir(c, CHEEK, (4, 15), (5, 15))
    for cx in (7.5, 15.5):
        c.e(b, cx, 12, 2.2, 2.4)
    if h:
        mir(c, WHITE, (6, 13), (7, 12), (8, 13))
    else:
        mr(c, WHITE, 7, 11, 8, 12); mir(c, b, (8, 12))
    c.r(EYE, 11, 14, 12, 14); mouth(c, h, 15); return c


def shiba(h):
    o, d = (232, 156, 80), (192, 114, 48)
    c = base("point", o, d, CREAM, h, 8.8); c.e(CREAM, 11.5, 16, 5.5, 2.6); mr(c, CREAM, 4, 14, 7, 16); mir(c, CREAM, (7, 9), (8, 9)); c.r(EYE, 11, 14, 12, 14); face(c, h); mouth(c, h, 15); mir(c, CHEEK, (4, 14), (5, 14)); return c


def hamster(h):
    c = base("small", (248, 206, 140), (214, 160, 92), PINK, h, 9); c.e(WHITE, 5.5, 15.5, 3, 2.6); c.e(WHITE, 17.5, 15.5, 3, 2.6); c.r(WHITE, 9, 14, 14, 18); c.r(WHITE, 11, 6, 12, 10); mir(c, CHEEK, (4, 15), (5, 15)); c.p(PINK, (11, 14), (12, 14)); face(c, h); mouth(c, h, 15); return c


def otter(h):
    k, d = (140, 100, 78), (102, 70, 56)
    c = base("small", k, d, d, h, 8.8, cheeks=False); c.e(CREAM, 11.5, 16, 5, 2.8); c.r(EYE, 10, 13, 13, 14); mir(c, CREAM, (3, 15), (2, 16), (3, 17)); face(c, h, 11, 6); mouth(c, h, 15); return c


def redpanda(h):
    o, d = (206, 84, 44), (150, 52, 34)
    c = base("round", o, d, WHITE, h, cheeks=False); mr(c, WHITE, 5, 9, 7, 9); mr(c, WHITE, 3, 13, 6, 16); mir(c, d, (7, 14), (7, 15), (7, 16)); c.e(WHITE, 11.5, 15.6, 2.8, 2.2); c.r(EYE, 11, 14, 12, 14); face(c, h, 12, 7); mouth(c, h, 15); c.r(NORI, 6, 21, 17, 23); return c


def owl(h):
    k, d = (150, 108, 82), (108, 74, 60)
    c = C(24, 24); mir(c, d, (3, 2), (4, 3), (5, 4), (4, 4), (3, 3), (6, 5), (5, 5), (4, 5)); head(c, k, d, 9, 8, 12.5)
    for cx in (7, 16):
        c.e(CREAM, cx, 11, 4, 4)
    if h:
        mir(c, EYE, (5, 12), (6, 11), (7, 11), (8, 12))
    else:
        for cx in (7, 16):
            c.e(EGG, cx, 11, 2.4, 2.4); c.r(EYE, cx - 1, 10, cx + 1, 12); c.p(WHITE, (cx - 1, 10))
    c.r(ORANGE, 11, 12, 12, 14); c.r(CREAM, 8, 18, 15, 23)
    for x, y in ((9, 19), (12, 19), (14, 21), (11, 21), (9, 23), (13, 23)):
        c.p(k, (x, y))
    if h:
        c.r(RED, 11, 15, 12, 15)
    return c


def koala(h):
    g, d = (168, 174, 190), (126, 132, 152)
    c = base("fluff", g, d, PINK_L, h, 7.5); c.r((60, 56, 72), 10, 12, 13, 15); c.p((110, 108, 128), (10, 12)); face(c, h, 11, 6); mouth(c, h, 16); return c


def penguin(h):
    n, d = (58, 72, 112), (38, 48, 82)
    c = C(24, 24); head(c, n, d, 8.5, 8, 12); c.r(WHITE, 7, 19, 16, 23); c.e(WHITE, 8, 13, 3.4, 4); c.e(WHITE, 15, 13, 3.4, 4); c.r(WHITE, 8, 14, 15, 18)
    mir(c, CHEEK, (5, 15), (6, 15)); face(c, h, 12, 7); c.r(ORANGE, 10, 14, 13, 14); c.r(ORANGE if not h else RED, 11, 15, 12, 15); c.r(RED, 6, 19, 17, 20); return c


def axolotl(h):
    p, d = (255, 178, 196), (232, 132, 162)
    c = C(24, 24)
    for x, y in ((1, 7), (2, 8), (3, 9), (0, 11), (1, 11), (2, 12), (3, 12), (1, 16), (2, 15), (3, 15), (1, 6), (0, 10), (0, 16)):
        mir(c, (214, 84, 128), (x, y)); mir(c, (214, 84, 128), (x, y + 1))
    head(c, p, d, 8.2, 6.6, 12.5); mir(c, CHEEK, (5, 15), (6, 15)); face(c, h, 12, 6); mouth(c, h, 15); c.r(PINK_L, 8, 21, 14, 23); return c


GUESTS = [bear, cat, frog, rabbit, fox, tanuki, capybara, panda, shiba, hamster, otter, redpanda, owl, koala, penguin, axolotl]


def guest(i, happy):
    return GUESTS[i](happy).outline().im


# ---------- 6 dekorasi ----------
def noren():
    c = C(24, 24); c.r(BROWN_D, 1, 2, 22, 3); c.r((200, 50, 56), 2, 4, 21, 13)
    for x in (6, 12, 17):
        c.r(INK, x, 6, x, 13)
    c.r(WHITE, 8, 6, 10, 10); c.r(WHITE, 14, 6, 15, 10); c.r((200, 50, 56), 9, 7, 9, 9)
    for x in (3, 19):
        c.r(ORANGE, x - 1, 15, x + 2, 20); c.r(EGG_L, x, 16, x + 1, 19); c.r(INK, x, 14, x + 1, 14)
    return c


def teapot():
    c = C(24, 24); g, d, l = (74, 134, 108), (48, 96, 80), (126, 184, 150)
    c.e(d, 11, 15.5, 7, 5.5); c.e(g, 10.6, 15, 6.4, 5); c.r(g, 17, 12, 20, 13); c.r(g, 19, 10, 21, 11); c.r(BROWN_L, 4, 4, 18, 5); c.r(BROWN_L, 4, 6, 5, 10); c.r(BROWN_L, 17, 6, 18, 10); c.r(d, 8, 9, 14, 9); c.e(l, 11, 8, 1.2, 1.2); c.r(l, 6, 13, 7, 16); return c


def hinoki():
    c = C(24, 24); c.r(GOLD_L, 1, 6, 22, 14); c.r(GOLD, 1, 11, 22, 11); c.r(GOLD_D, 1, 14, 22, 15); c.r(GOLD, 4, 8, 12, 8); c.r(GOLD, 14, 9, 20, 9); c.r(BROWN, 4, 16, 6, 20); c.r(BROWN, 17, 16, 19, 20); c.r(NORI, 8, 4, 10, 7); c.r(RICE, 11, 3, 15, 5); c.r(SALMON, 11, 2, 15, 3); return c


def maneki():
    c = C(24, 24); w, s = (252, 248, 240), (214, 200, 196)
    c.r(w, 3, 2, 6, 10); c.r(PINK, 4, 3, 5, 4); c.e(s, 12, 17, 6.5, 5.5); c.e(w, 11.7, 16.7, 6, 5); c.e(w, 12, 9, 6, 4.8)
    c.rows(w, 2, [(7, 7), (7, 8), (7, 9)]); c.rows(w, 2, [(17, 17), (16, 17), (15, 17)]); c.p(RED, (8, 4), (16, 4)); c.p(EYE, (9, 9), (10, 8), (11, 9), (13, 9), (14, 8), (15, 9), (12, 11)); c.r(RED, 8, 13, 16, 13); c.r(EGG, 11, 14, 13, 19); c.r(EGG_D, 12, 15, 12, 18); return c


def bonsai():
    c = C(24, 24); c.r((70, 110, 170), 5, 18, 18, 21); c.r((110, 150, 206), 6, 18, 12, 18); c.r(BROWN, 11, 10, 13, 17); c.r(BROWN, 8, 13, 11, 14); c.p(BROWN_L, (11, 11), (11, 12), (11, 15))
    for x, y, a, b in ((7, 11, 4, 2.4), (15, 8, 5, 3), (10, 5, 4.5, 2.8)):
        c.e(GREEN_D, x, y + .6, a, b); c.e(GREEN, x, y, a - .6, b - .6); c.p(GREEN_L, (x - 1, y - 1), (x + 1, y - 1), (x - 2, y))
    return c


def koi():
    c = C(24, 24); c.r(BROWN_D, 2, 1, 3, 22); c.e(EGG, 3, 2, 1.3, 1.3)
    for y, a, b in ((4, (222, 66, 60), (255, 150, 130)), (13, (66, 118, 190), (150, 190, 240))):
        c.r(a, 5, y, 18, y + 5); c.r(WHITE, 5, y, 7, y + 5); c.p(EYE, (6, y + 2)); c.r(a, 19, y, 21, y + 1); c.r(a, 19, y + 4, 21, y + 5)
        for x in (9, 12, 15):
            c.p(b, (x, y + 1), (x + 1, y + 2), (x, y + 3), (x + 1, y + 4))
    return c


DECOR = [noren, teapot, hinoki, maneki, bonsai, koi]


def decor(i):
    return DECOR[i]().outline().im


# ---------- ikon 12x12 ----------
def i_rice():
    c = C(12, 12); c.rows(RICE, 1, [(4, 7), (2, 9), (1, 10), (1, 10)]); c.p(RICE_S, (4, 3), (7, 2), (8, 4)); c.rows((70, 120, 190), 5, [(0, 11), (1, 10), (1, 10), (2, 9), (3, 8)]); c.r((150, 190, 236), 2, 6, 4, 6); return c


def i_fish():
    c = C(12, 12); c.rows(SALMON, 3, [(2, 6), (1, 8), (0, 9), (1, 8), (2, 6)]); c.p(SALMON, (10, 3), (11, 2), (10, 4), (10, 6), (10, 7), (11, 8), (9, 5)); c.p(SALMON_L, (3, 3), (4, 4), (4, 6)); c.p(EYE, (2, 5)); return c


def i_nori():
    c = C(12, 12); c.r(NORI, 1, 1, 10, 10); c.r(NORI_H, 2, 2, 3, 9); c.r(NORI_H, 6, 2, 6, 9); c.r(NORI_H, 9, 2, 9, 9); return c.outline((120, 170, 140))


def i_top():
    c = C(12, 12); c.e(GREEN_D, 5.5, 6, 4.4, 5); c.e(GREEN_L, 5.5, 6, 3.4, 4); c.e(BROWN, 5.5, 7, 1.5, 1.5); c.p(BROWN_L, (5, 6)); return c


def i_coin():
    c = C(12, 12); c.e(EGG_D, 5.5, 5.5, 5, 5); c.e(EGG, 5.2, 5.2, 4.3, 4.3); c.r(EGG_L, 3, 2, 5, 2); c.r(EGG_D, 4, 4, 7, 4); c.r(EGG_D, 4, 7, 7, 7); c.r(EGG_D, 5, 4, 6, 7); return c


def i_heart():
    c = C(12, 12); c.rows((255, 92, 120), 1, [None, (0, 11), (0, 11), (0, 11), (1, 10), (2, 9), (3, 8), (4, 7), (5, 6)]); c.r((255, 92, 120), 1, 1, 4, 1); c.r((255, 92, 120), 7, 1, 10, 1); c.p(WHITE, (2, 3), (2, 2), (3, 2)); return c


def i_cook():
    g, l, d = (150, 162, 184), (206, 216, 230), (104, 114, 138)
    c = C(12, 12); c.r(d, 1, 5, 10, 5); c.r(g, 1, 6, 10, 10); c.r(d, 2, 11, 9, 11); c.r(l, 2, 7, 3, 9); c.r(g, 0, 7, 11, 7); c.r(l, 2, 7, 3, 7); c.r(BROWN_L, 5, 4, 6, 4); c.p(WHITE, (4, 0), (3, 1), (4, 2), (8, 0), (7, 1), (8, 2)); return c


def i_dex():
    c = C(12, 12); c.r(RED, 1, 1, 10, 10); c.r(CREAM, 3, 2, 9, 9); c.r(SALMON, 4, 4, 8, 5); c.r(BROWN_L, 4, 7, 7, 7); return c


def i_shop():
    c = C(12, 12); c.r(CREAM, 1, 5, 10, 10); c.r(BROWN, 5, 7, 7, 10)
    for x in range(0, 12):
        c.r(RED if (x // 2) % 2 == 0 else WHITE, x, 1, x, 4)
    return c


def i_gear():
    c = C(12, 12); g = (180, 190, 206); c.r(g, 4, 0, 7, 11); c.r(g, 0, 4, 11, 7); c.r(g, 2, 2, 9, 9); c.r((60, 50, 56), 4, 4, 7, 7); return c


ICONS = {"ic_rice": i_rice, "ic_fish": i_fish, "ic_nori": i_nori, "ic_top": i_top, "ic_coin": i_coin, "ic_heart": i_heart,
         "ic_cook": i_cook, "ic_dex": i_dex, "ic_shop": i_shop, "ic_gear": i_gear}


def plate(kind):
    """Piring 20x20 tampak atas; warna bibir = kelangkaan."""
    rim, rl = {"c": ((92, 140, 206), (156, 194, 240)), "r": ((206, 76, 84), (250, 146, 140)), "s": ((214, 164, 52), (255, 226, 130)),
               "x": ((84, 76, 82), (118, 108, 114))}[kind]
    c = C(20, 20); c.e(rim, 9.5, 9.5, 9.4, 9.4)
    if kind == "x":
        c.e((58, 50, 56), 9.5, 9.5, 7.4, 7.4)
        c.rows((150, 138, 142), 5, [(8, 11), (7, 8), None, None, None, None, None, None]); c.r((150, 138, 142), 11, 6, 12, 8); c.r((150, 138, 142), 9, 9, 10, 11); c.r((150, 138, 142), 9, 13, 10, 14)
    else:
        c.e((246, 236, 222), 9.5, 9.5, 7.4, 7.4)
    c.p(rl, (5, 2), (6, 1), (7, 1), (4, 3), (3, 4), (2, 5), (2, 6), (8, 1))
    return c.im


def launcher():
    from sushi_art import sushi
    c = C(27, 27); c.e((74, 46, 36), 13, 13, 13, 13); c.e((206, 76, 84), 13, 13, 10.6, 10.6); c.e((250, 240, 226), 13, 13, 9, 9)
    s = sushi(0); c.im.alpha_composite(s, (5, 5)); return c.im
