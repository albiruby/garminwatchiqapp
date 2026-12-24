"""All Hamster Knight sprites. Weapons 16x16, shields 12x12, helms 16x12, bosses 32x32."""
from pixel import *

# ---------------------------------------------------------------- hamster 24x24
# Anchor per walk frame: weapon hand, shield arm, top of head (sprite pixels).
ANCHORS = [
    # wx  wy  sx  sy  hx  hy
    [21, 17,  4, 18, 12,  6],
    [22, 16,  4, 17, 12,  5],
    [21, 17,  5, 18, 12,  6],
    [20, 16,  5, 17, 12,  5],
]
# Pivot inside each gear sprite that lands on the anchor.
PIVOT = {"weapon": (4, 11), "shield": (6, 6), "helm": (8, 9)}


def hamster(f):
    a = Px(24, 24)
    b = 0 if f % 2 == 0 else -1
    # feet
    feet = [((6, 21), (14, 21)), ((8, 21), (13, 21)), ((8, 21), (12, 21)), ((7, 21), (14, 21))][f]
    lift = [(0, -1), (0, 0), (-1, 0), (0, 0)][f]
    for (x, y), up in zip(feet, lift):
        a.r(PINK, x, y + up, 4, 2)
    # tail nub, round ears low on the sides so they peek out under every helm
    a.r(PEACH, 1, 17 + b, 2, 2)
    for x in (2, 18):
        a.r(DFUR, x + 1, 4 + b, 2, 1).r(DFUR, x, 5 + b, 4, 3).r(PINK, x + 1, 5 + b, 2, 2)
    # chubby body, cheeks wider than the head, cream muzzle + belly
    a.e(FUR, 3, 5 + b, 18, 12).e(FUR, 2, 8 + b, 20, 14)
    a.on(DFUR, *[(x, y + b) for x in range(2, 7) for y in range(17, 22) if x + 21 - y < 8])
    a.e(WHITE, 9, 10 + b, 12, 7).e(CREAM, 9, 14 + b, 11, 7)
    a.r(FUR, 9, 8 + b, 11, 3)
    a.on(DFUR, (11, 6 + b), (12, 6 + b), (13, 6 + b), (12, 7 + b))
    # face
    a.r(BLACK, 10, 9 + b, 2, 3).p(WHITE, (10, 9 + b))
    a.r(BLACK, 17, 9 + b, 2, 3).p(WHITE, (17, 9 + b))
    a.r(PINK, 8, 12 + b, 2, 2).r(PINK, 19, 12 + b, 2, 2)
    a.r(DRED, 14, 11 + b, 2, 1).p(DBROWN, (13, 12 + b), (14, 13 + b), (15, 13 + b), (16, 12 + b))
    a.r(PEACH, 14, 12 + b, 2, 1)
    a.outline()
    # paws sit on the weapon / shield anchors
    wx, wy, sx, sy, _, _ = ANCHORS[f]
    a.r(PEACH, wx - 2, wy, 3, 2)
    a.r(PEACH, sx, sy, 2, 2)
    return a


# ------------------------------------------------------------------ weapons 16x16
# Held at grip pixel (4,11); blade points up-right.
def W():
    return Px(16, 16)


def carrot_sword():
    a = W().l(GREEN, 2, 13, 4, 11, 2).p(DGREEN, (1, 13), (2, 15), (3, 11))
    a.l(ORANGE, 5, 9, 11, 3, 3).l(ORANGE, 12, 3, 13, 2, 1)
    return a.on(DORANGE, (6, 11), (7, 10), (9, 8), (10, 7), (12, 5)).on(YELLOW, (6, 9), (8, 7), (10, 5)).outline()


def baguette():
    a = W().l(TAN, 2, 11, 11, 2, 3)
    a.on(BROWN, *[(x + 2, 15 - x) for x in range(2, 13)])
    return a.on(CREAM, (4, 10), (5, 11), (7, 7), (8, 8), (10, 4), (11, 5)).outline()


def soup_spoon():
    a = W().l(SILVER, 2, 13, 9, 6, 1).l(GREY, 3, 13, 9, 7, 1)
    a.e(SILVER, 8, 1, 7, 7)
    return a.e(ORANGE, 9, 2, 5, 4).p(YELLOW, (10, 3), (12, 4)).outline()


def wooden_fork():
    a = W().l(TAN, 2, 13, 9, 6, 2)
    a.l(TAN, 8, 5, 11, 2).l(TAN, 10, 7, 13, 4).l(TAN, 9, 6, 12, 3).r(TAN, 8, 5, 3, 3)
    return a.on(BROWN, (3, 14), (5, 12), (7, 10), (9, 8)).p(CREAM, (11, 1), (13, 3), (13, 5)).outline()


def celery():
    a = W().l(LIME, 2, 12, 9, 5, 3).on(GREEN, *[(x + 2, 16 - x) for x in range(2, 11)])
    a.r(GREEN, 9, 2, 3, 3).r(GREEN, 12, 4, 3, 3).r(DGREEN, 11, 3, 2, 3).p(LIME, (10, 2), (13, 4))
    return a.outline()


def candy_cane():
    a = W().l(WHITE, 2, 13, 9, 6, 2)
    a.r(WHITE, 9, 3, 2, 4).r(WHITE, 10, 2, 4, 2).r(WHITE, 13, 3, 2, 3)
    a.on(RED, (3, 13), (4, 13), (5, 11), (6, 11), (7, 9), (8, 9), (9, 6), (10, 6), (9, 3), (10, 3), (12, 2), (12, 3), (13, 5), (14, 5))
    return a.outline()


def rolling_pin():
    a = W().l(BROWN, 2, 13, 13, 2, 2)
    a.l(TAN, 4, 9, 9, 4, 4)
    return a.on(CREAM, (5, 9), (6, 8), (7, 7), (8, 6), (9, 5)).on(BROWN, (8, 11), (10, 9), (12, 7)).outline()


def corn_mace():
    a = W().l(BROWN, 2, 13, 6, 9, 2)
    a.r(GREEN, 5, 7, 3, 4).r(GREEN, 6, 9, 4, 2)
    a.l(YELLOW, 7, 6, 11, 2, 4)
    return a.on(GOLD, (8, 7), (10, 7), (9, 5), (11, 5), (10, 3), (12, 3), (9, 8), (13, 4), (8, 9), (11, 8)).outline()


def spatula():
    a = W().l(RED, 2, 13, 5, 10, 2).l(GREY, 6, 9, 8, 7, 1)
    a.l(SILVER, 7, 5, 10, 2, 4)
    return a.on(DGREY, (9, 7), (10, 6), (11, 5), (10, 4), (9, 5)).on(WHITE, (8, 5), (10, 2)).outline()


def fish_sword():
    a = W().p(BLUE, (1, 11), (2, 12), (2, 11), (3, 13), (4, 14)).l(BLUE, 3, 12, 5, 10, 2)
    a.l(BLUE, 5, 8, 10, 3, 4).l(SKY, 7, 11, 13, 5, 1).l(SKY, 7, 10, 12, 5, 1)
    a.r(DBLUE, 6, 5, 2, 2)
    return a.r(WHITE, 11, 3, 2, 2).p(BLACK, (12, 3)).on(CYAN, (7, 8), (9, 7), (9, 5)).outline()


def lollipop_hammer():
    a = W().l(WHITE, 2, 13, 8, 7, 1).l(CREAM, 3, 13, 8, 8, 1)
    a.e(PINK, 6, 1, 9, 9)
    a.p(WHITE, (10, 5), (11, 5), (11, 4), (10, 3), (9, 3), (8, 4), (8, 6), (9, 7), (11, 7), (12, 6), (13, 4), (12, 2))
    return a.on(MAGENTA, (7, 6), (8, 8), (10, 8), (13, 6), (13, 3), (10, 1)).outline()


def chili_dagger():
    a = W().l(GREEN, 2, 13, 4, 11, 2).r(DGREEN, 4, 8, 2, 5).r(DGREEN, 5, 11, 3, 2)
    a.l(RED, 6, 8, 10, 4, 3).l(RED, 11, 4, 12, 2, 2).p(RED, (13, 1))
    return a.on(DRED, (8, 10), (9, 9), (10, 8), (11, 7), (12, 6)).on(PINK, (7, 8), (8, 7), (9, 6)).outline()


def pineapple_star():
    a = W().l(BROWN, 2, 13, 6, 9, 2)
    a.e(GOLD, 5, 3, 8, 8)
    a.on(ORANGE, (6, 5), (8, 5), (10, 5), (7, 7), (9, 7), (11, 7), (8, 9), (10, 9), (6, 7), (9, 3))
    a.on(YELLOW, (7, 4), (9, 4), (8, 6), (10, 6), (7, 8), (9, 8))
    a.r(GREEN, 11, 2, 2, 2).p(GREEN, (13, 1), (14, 2), (12, 1), (14, 4), (13, 3)).p(LIME, (13, 2), (11, 1))
    return a.outline()


def star_whisk():
    a = W().l(PURPLE, 2, 13, 6, 9, 2)
    a.p(YELLOW, (10, 1), (10, 2)).r(YELLOW, 9, 3, 3, 1).r(YELLOW, 6, 4, 9, 1).r(YELLOW, 7, 5, 7, 1)
    a.r(YELLOW, 8, 6, 5, 1).r(YELLOW, 7, 7, 7, 1).r(YELLOW, 7, 8, 2, 1).r(YELLOW, 12, 8, 2, 1)
    return a.p(WHITE, (9, 5), (10, 4), (9, 4)).p(GOLD, (12, 7), (11, 6), (12, 8), (13, 5)).outline()


def carrotcalibur():
    a = W().l(BLUE, 2, 13, 3, 12, 2)
    a.l(GOLD, 3, 8, 7, 12, 1).l(GOLD, 3, 9, 6, 12, 1).p(RED, (5, 10), (5, 11), (4, 10))
    a.l(YELLOW, 6, 8, 11, 3, 3).l(YELLOW, 12, 3, 14, 1, 1).p(YELLOW, (13, 3))
    a.on(WHITE, (6, 8), (7, 7), (8, 6), (9, 5), (10, 4), (11, 3), (12, 2))
    return a.on(ORANGE, (8, 10), (9, 9), (10, 8), (11, 7), (12, 6), (13, 5)).outline(DBROWN)


WEAPONS = [carrot_sword, baguette, soup_spoon, wooden_fork, celery, candy_cane, rolling_pin,
           corn_mace, spatula, fish_sword, lollipop_hammer, chili_dagger,
           pineapple_star, star_whisk, carrotcalibur]


# ------------------------------------------------------------------ shields 12x12
def S():
    return Px(12, 12)


def waffle():
    a = S().r(TAN, 1, 1, 10, 9).r(TAN, 2, 10, 8, 1)
    a.on(BROWN, *[(x, y) for x in (3, 6, 9) for y in range(1, 11)], *[(x, y) for y in (3, 6, 9) for x in range(1, 11)])
    return a.r(YELLOW, 4, 4, 4, 3).p(CREAM, (4, 4)).p(YELLOW, (7, 7), (7, 8)).outline()


def pot_lid():
    a = S().e(SILVER, 1, 1, 10, 10).on(GREY, *[(x, y) for x in range(12) for y in range(12) if x + y > 14])
    return a.on(WHITE, (3, 3), (4, 2), (3, 4), (2, 4)).r(DGREY, 5, 5, 2, 2).p(BLACK, (6, 6)).outline()


def biscuit():
    a = S().r(CREAM, 2, 1, 8, 10).r(CREAM, 1, 2, 10, 8)
    a.on(TAN, (1, 3), (1, 5), (1, 7), (1, 9), (10, 3), (10, 5), (10, 7), (10, 9), (3, 1), (5, 1), (7, 1), (9, 1), (3, 10), (5, 10), (7, 10), (9, 10))
    return a.p(BROWN, (4, 4), (7, 4), (4, 6), (7, 6), (5, 7), (6, 7)).outline()


def toast():
    a = S().r(BROWN, 1, 1, 10, 5).r(BROWN, 2, 5, 8, 6)
    a.r(CREAM, 2, 2, 8, 3).r(CREAM, 3, 5, 6, 5).r(YELLOW, 5, 4, 3, 3)
    return a.p(WHITE, (5, 4)).p(TAN, (3, 3), (8, 8), (4, 8)).outline()


def lettuce():
    a = S().e(GREEN, 1, 1, 10, 10).on(LIME, *[(x, y) for x in range(12) for y in range(12) if (x * 3 + y * 5) % 7 == 0])
    a.l(LIME, 5, 2, 5, 10, 1).l(LIME, 6, 2, 6, 10, 1).p(LIME, (3, 4), (4, 5), (8, 4), (7, 5), (3, 7), (4, 8), (8, 7), (7, 8))
    return a.outline(DGREEN)


def paper_plate():
    a = S().e(WHITE, 1, 1, 10, 10).e(SILVER, 3, 3, 6, 6).e(WHITE, 4, 4, 4, 4)
    return a.on(SKY, (5, 1), (10, 5), (6, 10), (1, 6), (2, 3), (9, 8)).outline()


def pancake():
    a = S().e(TAN, 1, 1, 10, 10).e(GOLD, 2, 2, 8, 8)
    return a.r(YELLOW, 5, 4, 3, 3).p(WHITE, (5, 4)).on(BROWN, (3, 8), (4, 9), (6, 9), (7, 8), (8, 6), (3, 5)).outline()


def donut():
    a = S().e(TAN, 1, 1, 10, 10).e(PINK, 1, 1, 10, 9)
    a.r(DBROWN, 5, 5, 2, 2).p(BROWN, (4, 5), (7, 6))
    return a.p(WHITE, (3, 3)).p(YELLOW, (6, 2), (3, 7)).p(CYAN, (8, 4), (5, 8)).p(LIME, (2, 5), (8, 7)).outline()


def pizza():
    a = S().e(BROWN, 1, 1, 10, 10).e(YELLOW, 2, 2, 8, 8)
    return a.r(RED, 3, 3, 2, 2).r(RED, 7, 4, 2, 2).r(RED, 4, 7, 2, 2).p(GREEN, (6, 3), (7, 7), (3, 6)).outline()


def cheese_wheel():
    a = S().e(YELLOW, 1, 1, 10, 10).on(GOLD, *[(x, y) for x in range(12) for y in range(12) if x + y > 15])
    a.r(GOLD, 3, 3, 2, 2).r(GOLD, 7, 4, 2, 1).r(GOLD, 5, 7, 2, 2).p(GOLD, (8, 7), (3, 6))
    return a.p(WHITE, (5, 2), (6, 2)).outline()


def watermelon():
    a = S().e(DGREEN, 1, 1, 10, 10).e(LIME, 2, 2, 8, 8).e(RED, 3, 3, 6, 6)
    return a.p(BLACK, (4, 5), (6, 4), (7, 6), (5, 7)).outline()


def sunny_egg():
    a = S().e(WHITE, 1, 1, 8, 8).e(WHITE, 3, 3, 8, 8).r(WHITE, 2, 6, 5, 4)
    a.e(YELLOW, 4, 4, 5, 5).on(GOLD, (8, 6), (7, 7), (6, 8), (8, 7), (7, 8))
    return a.p(WHITE, (5, 5)).outline()


def acorn_aegis():
    a = S().r(BROWN, 1, 2, 10, 3).r(BROWN, 2, 1, 8, 1).r(DBROWN, 5, 0, 2, 1)
    a.r(GOLD, 2, 5, 8, 3).r(GOLD, 3, 8, 6, 2).r(GOLD, 5, 10, 2, 1)
    a.on(TAN, (2, 3), (4, 2), (6, 3), (8, 2), (9, 4), (4, 4))
    return a.on(YELLOW, (3, 5), (3, 6), (4, 5), (4, 7)).r(RED, 5, 6, 2, 2).p(PINK, (5, 6)).outline()


def honeycomb():
    a = S().r(GOLD, 3, 1, 6, 10).r(GOLD, 2, 2, 8, 8).r(GOLD, 1, 4, 10, 4)
    a.r(YELLOW, 5, 2, 2, 2).r(YELLOW, 3, 4, 2, 2).r(YELLOW, 7, 4, 2, 2).r(YELLOW, 5, 6, 2, 2).r(YELLOW, 3, 8, 2, 1).r(YELLOW, 7, 8, 2, 1)
    return a.p(WHITE, (5, 2), (3, 4), (7, 4)).p(BLACK, (6, 6)).p(ORANGE, (9, 9), (9, 10), (2, 7)).outline()


def starlight_pie():
    a = S().e(PURPLE, 1, 1, 10, 10).e(DPURPLE, 2, 2, 8, 8)
    a.on(TAN, (1, 4), (1, 6), (10, 4), (10, 6), (4, 1), (6, 1), (4, 10), (6, 10), (2, 2), (9, 2), (2, 9), (9, 9))
    a.p(YELLOW, (5, 3), (6, 3)).r(YELLOW, 3, 5, 6, 1).r(YELLOW, 4, 4, 4, 3).p(YELLOW, (4, 7), (7, 7), (3, 8), (8, 8))
    return a.p(WHITE, (5, 4), (5, 5)).p(CYAN, (8, 3), (3, 3)).outline()


SHIELDS = [waffle, pot_lid, biscuit, toast, lettuce, paper_plate, pancake,
           donut, pizza, cheese_wheel, watermelon, sunny_egg,
           acorn_aegis, honeycomb, starlight_pie]


# ------------------------------------------------------------------- helms 16x12
# Brim rests on row 9, centred on x = 8.
def H():
    return Px(16, 12)


def bucket():
    a = H().r(GREY, 3, 2, 10, 7).r(SILVER, 4, 2, 3, 7).r(DGREY, 2, 8, 12, 2).r(DGREY, 3, 4, 10, 1)
    return a.r(SILVER, 4, 1, 8, 1).p(WHITE, (5, 3), (5, 6)).outline()


def mushroom():
    a = H().e(RED, 1, 1, 14, 11).r(CREAM, 4, 9, 8, 2)
    for y in (10, 11):
        for x in list(range(0, 4)) + list(range(12, 16)):
            a.g[y][x] = None
    for x in range(16):
        a.g[11][x] = None
    a.r(CREAM, 4, 9, 8, 2)
    return a.r(WHITE, 4, 3, 2, 2).r(WHITE, 9, 2, 3, 2).r(WHITE, 7, 6, 2, 2).r(WHITE, 12, 6, 2, 1).p(WHITE, (2, 7)).outline()


def saucepan():
    a = H().r(DGREY, 3, 3, 9, 6).r(GREY, 4, 2, 7, 2).r(DGREY, 2, 8, 11, 2).r(BROWN, 12, 7, 3, 2)
    return a.on(SILVER, (4, 4), (4, 5), (4, 6), (5, 3)).on(GREY, (3, 8), (5, 8), (7, 8), (9, 8)).outline()


def walnut():
    a = H().e(TAN, 2, 2, 12, 13)
    for x in range(16):
        for y in (10, 11):
            a.g[y][x] = None
    a.on(BROWN, (4, 5), (5, 4), (6, 6), (5, 8), (3, 8), (10, 4), (11, 6), (10, 8), (12, 8), (9, 6), (7, 3), (8, 3), (7, 5), (8, 7), (7, 9), (8, 9))
    return a.on(CREAM, (5, 3), (4, 4), (9, 3)).outline()


def party_cone():
    a = H()
    for y in range(2, 10):
        half = (y - 1) * 5 // 8 + 1
        a.r(BLUE if (y // 2) % 2 else YELLOW, 8 - half, y, half * 2, 1)
    return a.r(PINK, 7, 0, 2, 2).p(WHITE, (7, 0)).on(RED, (6, 6), (9, 8), (5, 9)).outline()


def leaf_cap():
    a = H().e(GREEN, 2, 3, 12, 11)
    for x in range(16):
        for y in (10, 11):
            a.g[y][x] = None
    a.l(LIME, 8, 3, 8, 9).l(LIME, 8, 6, 5, 4).l(LIME, 8, 6, 11, 4).l(LIME, 8, 9, 4, 6).l(LIME, 8, 9, 12, 6)
    return a.r(DGREEN, 8, 1, 1, 2).r(DGREEN, 9, 0, 2, 1).outline()


def chef_hat():
    a = H().e(WHITE, 1, 1, 6, 6).e(WHITE, 5, 0, 6, 6).e(WHITE, 9, 1, 6, 6).r(WHITE, 3, 4, 10, 6)
    return a.on(SILVER, (5, 6), (8, 5), (11, 6), (5, 7), (8, 7), (11, 7)).r(SKY, 3, 9, 10, 1).outline()


def strawberry():
    a = H().e(RED, 2, 1, 12, 14)
    for x in range(16):
        for y in (10, 11):
            a.g[y][x] = None
    a.r(GREEN, 5, 2, 6, 1).p(GREEN, (4, 3), (6, 3), (9, 3), (11, 3), (8, 1), (7, 1), (8, 0))
    return a.on(YELLOW, (5, 5), (8, 5), (11, 5), (4, 7), (7, 7), (10, 7), (12, 8), (5, 9), (9, 9)).outline()


def teacup():
    a = H().r(WHITE, 3, 2, 9, 7).r(WHITE, 4, 1, 7, 1).r(SKY, 2, 9, 11, 1).r(WHITE, 12, 4, 2, 1).r(WHITE, 14, 5, 1, 2).r(WHITE, 12, 7, 2, 1)
    return a.on(BLUE, *[(x, 3) for x in range(3, 12, 2)], *[(x, 7) for x in range(4, 12, 2)]).r(RED, 6, 5, 2, 1).r(GREEN, 8, 5, 1, 1).on(SILVER, (11, 4), (11, 5), (11, 6), (11, 8)).outline()


def cupcake():
    a = H().e(PINK, 2, 3, 12, 6).e(PINK, 4, 1, 8, 5).r(TAN, 3, 7, 10, 3)
    a.on(BROWN, (4, 8), (6, 8), (8, 8), (10, 8), (12, 8), (4, 9), (6, 9), (8, 9), (10, 9), (12, 9))
    return a.r(RED, 7, 0, 2, 2).p(WHITE, (5, 3), (9, 5)).p(CYAN, (4, 5), (10, 3)).p(YELLOW, (7, 4), (12, 6)).outline()


def pumpkin():
    a = H().e(ORANGE, 1, 2, 14, 12)
    for x in range(16):
        for y in (10, 11):
            a.g[y][x] = None
    a.on(DORANGE, *[(5, y) for y in range(3, 10)], *[(10, y) for y in range(3, 10)])
    return a.r(DGREEN, 7, 0, 2, 3).p(GREEN, (9, 1), (10, 1), (6, 2)).on(YELLOW, (3, 5), (7, 4), (12, 5)).outline()


def croissant():
    a = H().e(GREY, 3, 2, 10, 13)
    for x in range(16):
        for y in (10, 11):
            a.g[y][x] = None
    a.r(DGREY, 3, 8, 10, 2).r(DGREY, 7, 3, 2, 5).p(WHITE, (5, 4))
    a.p(TAN, (1, 1), (1, 2), (2, 1), (1, 3), (2, 3), (2, 4), (3, 4), (2, 5), (3, 5), (1, 4), (3, 6), (2, 2))
    a.p(TAN, (14, 1), (14, 2), (13, 1), (14, 3), (13, 3), (13, 4), (12, 4), (13, 5), (12, 5), (14, 4), (12, 6), (13, 2))
    return a.p(BROWN, (2, 3), (3, 5), (13, 3), (12, 5)).p(CREAM, (1, 2), (14, 2)).outline()


def cheese_crown():
    a = H().r(YELLOW, 2, 6, 12, 4)
    for x in (2, 7, 12):
        a.r(YELLOW, x, 3, 2, 3)
    a.p(YELLOW, (4, 5), (6, 5), (9, 5), (11, 5)).r(RED, 7, 2, 2, 1).r(CYAN, 2, 2, 2, 1).r(CYAN, 12, 2, 2, 1)
    return a.on(GOLD, (4, 7), (5, 7), (8, 8), (11, 7), (12, 8), (3, 9), (4, 8), (9, 9), (10, 9)).p(WHITE, (3, 6), (7, 6)).outline()


def wizard_hat():
    a = H()
    for y in range(1, 9):
        half = y * 5 // 9 + 1
        a.r(DPURPLE, 9 - half - (1 if y > 4 else 0), y, half * 2, 1)
    a.r(PURPLE, 1, 9, 14, 1).r(GOLD, 4, 8, 9, 1).p(DPURPLE, (11, 1), (12, 1), (10, 1), (12, 2))
    return a.p(YELLOW, (7, 5), (8, 4), (8, 5), (9, 5), (8, 6), (5, 7), (11, 6)).p(WHITE, (10, 3), (6, 7)).outline(BLACK)


def royal_acorn():
    a = H().r(GOLD, 2, 7, 12, 3)
    a.r(BROWN, 5, 2, 6, 2).r(DBROWN, 7, 0, 2, 2).r(TAN, 5, 4, 6, 3).p(YELLOW, (6, 4), (6, 5))
    a.r(GOLD, 2, 4, 2, 3).r(GOLD, 12, 4, 2, 3).p(RED, (2, 3), (3, 3), (12, 3), (13, 3))
    return a.on(YELLOW, (2, 7), (5, 7), (8, 7), (11, 7)).p(RED, (7, 8), (8, 8)).p(CYAN, (4, 8), (11, 8)).on(CREAM, (6, 2), (9, 3)).outline()


HELMS = [bucket, mushroom, saucepan, walnut, party_cone, leaf_cap, chef_hat,
         strawberry, teacup, cupcake, pumpkin, croissant,
         cheese_crown, wizard_hat, royal_acorn]


# ------------------------------------------------------------------- bosses 32x32
def B():
    return Px(32, 32)


def eyes(a, x1, x2, y, brow=INK):
    for x in (x1, x2):
        a.r(WHITE, x, y, 4, 4).r(BLACK, x, y + 1, 2, 3).p(WHITE, (x, y + 1))
    a.l(brow, x1 - 1, y - 2, x1 + 3, y).l(brow, x2 + 4, y - 2, x2, y)
    return a


def boss_broccoli():
    a = B().r(LIME, 11, 15, 11, 13).r(GREEN, 19, 15, 3, 13)
    a.r(LIME, 8, 27, 6, 3).r(LIME, 18, 27, 6, 3).r(LIME, 6, 18, 5, 3).r(LIME, 22, 18, 5, 3).r(LIME, 5, 15, 3, 4).r(LIME, 25, 15, 3, 4)
    for x, y, w in ((3, 6, 11), (9, 2, 13), (18, 6, 11), (8, 8, 9), (15, 8, 9)):
        a.e(GREEN, x, y, w, w - 1)
    a.on(DGREEN, *[(x, y) for x in range(32) for y in range(2, 16) if (x * 5 + y * 3) % 11 == 0 or (x + y * 7) % 13 == 0])
    a.on(LIME, (12, 4), (13, 4), (6, 8), (7, 8), (21, 8), (17, 3))
    a.r(LIME, 11, 15, 8, 2)
    eyes(a, 11, 17, 18).r(DRED, 13, 24, 6, 2).r(WHITE, 14, 24, 1, 1).r(WHITE, 17, 24, 1, 1)
    return a.outline()


def boss_cheese():
    a = B()
    for y in range(6, 27):
        a.r(YELLOW, max(2, 20 - (y - 6) * 2), y, 29 - max(2, 20 - (y - 6) * 2), 1)
    a.r(GOLD, 3, 24, 26, 3).r(GOLD, 26, 7, 3, 17)
    a.e(GOLD, 18, 9, 5, 5).e(GOLD, 23, 17, 4, 4).e(GOLD, 6, 19, 3, 3)
    a.r(DORANGE, 7, 27, 5, 3).r(DORANGE, 20, 27, 5, 3)
    eyes(a, 11, 17, 16).r(DRED, 12, 22, 7, 2).r(WHITE, 13, 22, 1, 1).r(WHITE, 17, 22, 1, 1)
    a.r(DBROWN, 21, 2, 6, 3).r(DBROWN, 19, 5, 10, 1).r(RED, 21, 4, 6, 1)
    return a.outline()


def boss_pillow():
    a = B().r(PINK, 4, 8, 24, 19).r(PINK, 2, 6, 5, 5).r(PINK, 25, 6, 5, 5).r(PINK, 2, 24, 5, 5).r(PINK, 25, 24, 5, 5)
    a.r(WHITE, 4, 11, 24, 2).r(MAGENTA, 4, 25, 24, 2).r(MAGENTA, 26, 10, 2, 15)
    a.r(BLUE, 9, 3, 14, 3).r(BLUE, 7, 6, 18, 3).r(BLUE, 23, 2, 4, 3).r(WHITE, 7, 8, 18, 2).r(WHITE, 26, 4, 3, 3)
    eyes(a, 10, 18, 15).r(DRED, 13, 22, 6, 2).r(WHITE, 14, 22, 1, 1).r(WHITE, 17, 22, 1, 1)
    return a.r(WHITE, 6, 19, 3, 2).r(WHITE, 23, 19, 3, 2).outline()


def boss_teapot():
    a = B().e(TEAL, 5, 9, 21, 19).r(TEAL, 1, 13, 4, 3).r(TEAL, 3, 15, 4, 4).r(TEAL, 5, 18, 3, 3)
    a.r(TEAL, 25, 13, 4, 2).r(TEAL, 28, 14, 2, 8).r(TEAL, 25, 21, 4, 2)
    a.r(MINT, 8, 9, 15, 2).r(MINT, 11, 6, 9, 3).e(RED, 13, 2, 5, 5)
    a.e(GREEN, 8, 9, 7, 7).e(GREEN, 17, 9, 7, 7)
    eyes(a, 10, 18, 11)
    a.r(DGREEN, 9, 20, 14, 1).p(DGREEN, (8, 19), (23, 19)).r(PINK, 14, 21, 4, 3)
    a.r(WHITE, 8, 24, 2, 1).on(MINT, (8, 17), (8, 18), (7, 17), (22, 24), (21, 25))
    return a.r(GREEN, 6, 27, 7, 3).r(GREEN, 18, 27, 7, 3).outline()


def boss_dragon():
    a = B().e(PURPLE, 6, 13, 20, 16).e(PURPLE, 3, 5, 18, 14)
    a.e(MINT, 9, 18, 11, 10).r(PURPLE, 24, 22, 5, 3).r(PURPLE, 28, 18, 2, 5).p(YELLOW, (28, 16), (29, 16), (27, 17), (30, 17), (28, 17), (29, 17))
    a.r(GOLD, 6, 2, 2, 4).r(GOLD, 15, 2, 2, 4).p(YELLOW, (6, 2), (15, 2))
    a.r(MAGENTA, 21, 8, 3, 6).r(MAGENTA, 23, 6, 4, 8).r(MAGENTA, 26, 9, 3, 5).p(PINK, (23, 7), (24, 7), (24, 8))
    eyes(a, 6, 13, 8).r(PINK, 4, 13, 3, 2).r(PINK, 17, 13, 3, 2)
    a.r(DRED, 9, 14, 5, 2).p(WHITE, (9, 14), (13, 14)).p(DPURPLE, (4, 11), (3, 11))
    a.r(PURPLE, 7, 28, 6, 2).r(PURPLE, 18, 28, 6, 2).p(YELLOW, (22, 17), (23, 20), (20, 15)).p(WHITE, (24, 18))
    return a.outline()


BOSSES = [boss_broccoli, boss_cheese, boss_pillow, boss_teapot, boss_dragon]


# --------------------------------------------------------------------- UI sprites
def chest_closed():
    a = Px(20, 16).r(BROWN, 1, 3, 18, 12).r(BROWN, 2, 2, 16, 1).r(DBROWN, 1, 13, 18, 2)
    a.r(GOLD, 1, 7, 18, 2).r(GOLD, 3, 2, 2, 13).r(GOLD, 15, 2, 2, 13).r(YELLOW, 8, 6, 4, 5).r(BLACK, 9, 8, 2, 2)
    return a.on(TAN, (6, 4), (7, 4), (8, 4), (12, 5), (6, 11), (13, 11)).outline()


def chest_open():
    a = Px(20, 20).r(DBROWN, 1, 2, 18, 6).r(BROWN, 2, 1, 16, 2).r(GOLD, 3, 1, 2, 7).r(GOLD, 15, 1, 2, 7)
    a.r(YELLOW, 2, 7, 16, 3).r(WHITE, 5, 6, 10, 2)
    a.r(BROWN, 1, 10, 18, 9).r(DBROWN, 1, 17, 18, 2).r(GOLD, 1, 10, 18, 2).r(GOLD, 3, 10, 2, 9).r(GOLD, 15, 10, 2, 9).r(YELLOW, 8, 10, 4, 4)
    return a.outline()


def coin():
    a = Px(10, 11).r(BROWN, 1, 3, 8, 2).r(BROWN, 2, 2, 6, 1).r(DBROWN, 4, 1, 2, 1)
    return a.r(GOLD, 2, 5, 6, 3).r(GOLD, 3, 8, 4, 1).r(GOLD, 4, 9, 2, 1).on(YELLOW, (3, 5), (3, 6), (3, 7)).on(TAN, (3, 3), (6, 3)).outline()


def lock():
    a = Px(10, 11).r(SILVER, 3, 1, 4, 1).r(SILVER, 2, 2, 1, 3).r(SILVER, 7, 2, 1, 3)
    return a.r(GOLD, 1, 5, 8, 5).r(BLACK, 4, 6, 2, 3).outline()


UI = {"ChestClosed": chest_closed, "ChestOpen": chest_open, "Coin": coin, "Lock": lock}


def knight(frame, weapon=None, shield=None, helm=None, ox=6, oy=8, w=40, h=33):
    """Compose exactly like SpriteRenderer.drawKnight (body, helm, weapon, shield)."""
    a = Px(w, h).paste(hamster(frame), ox, oy)
    wx, wy, sx, sy, hx, hy = ANCHORS[frame]
    for spr, (ax, ay), slot in ((helm, (hx, hy), "helm"), (weapon, (wx, wy), "weapon"), (shield, (sx, sy), "shield")):
        if spr:
            px, py = PIVOT[slot]
            a.paste(spr(), ox + ax - px, oy + ay - py)
    return a


# ---------------------------------------------------- biome props (far = silhouette)
def far_tree():
    return B().r(GREEN, 13, 18, 5, 14).r(GREEN, 6, 8, 19, 10).r(GREEN, 9, 4, 13, 4).r(GREEN, 3, 12, 25, 5)


def near_tree():
    a = B().r(BROWN, 14, 17, 5, 15).r(DBROWN, 17, 17, 2, 15).r(BROWN, 11, 20, 3, 2)
    a.e(DGREEN, 4, 2, 24, 17).e(GREEN, 5, 2, 20, 14)
    a.on(LIME, (9, 5), (10, 5), (9, 6), (14, 4), (15, 4), (19, 7), (8, 10), (13, 9), (14, 9))
    return a.r(RED, 11, 11, 2, 2).r(RED, 20, 10, 2, 2).r(RED, 16, 13, 2, 2).outline()


def far_cheese():
    a = B()
    for y in range(32):
        half = 2 + y * 12 // 32
        a.r(GOLD, 16 - half, y, half * 2, 1)
    for x, y, w in ((14, 10, 3), (10, 19, 4), (18, 23, 4)):
        for j in range(y, y + w):
            for i in range(x, x + w):
                a.g[j][i] = None
    return a


def torch():
    a = B().r(BROWN, 14, 16, 3, 16).r(DBROWN, 16, 16, 1, 16).r(GREY, 12, 13, 7, 3)
    a.r(RED, 13, 7, 5, 6).r(ORANGE, 13, 9, 5, 4).r(ORANGE, 14, 5, 3, 4).r(YELLOW, 14, 9, 3, 4).p(YELLOW, (15, 7), (15, 8)).p(WHITE, (15, 11), (15, 12))
    return a.outline()


def far_pillows():
    a = B()
    for x, y, w in ((2, 22, 28), (5, 13, 22), (8, 5, 16)):
        a.r(PURPLE, x, y + 1, w, 7).r(PURPLE, x + 1, y, w - 2, 9).r(PURPLE, x, y, 2, 2)
    return a


def near_pillows():
    a = B()
    for x, y, w, c, d in ((3, 23, 26, BLUE, DBLUE), (6, 15, 20, PINK, MAGENTA), (9, 8, 14, CREAM, TAN)):
        a.r(c, x, y + 1, w, 7).r(c, x + 1, y, w - 2, 8).r(d, x + 1, y + 6, w - 2, 2).r(WHITE, x + 2, y + 2, 3, 1)
    a.r(BROWN, 15, 1, 1, 7).r(YELLOW, 16, 1, 6, 1).r(YELLOW, 16, 2, 4, 2).r(YELLOW, 16, 4, 2, 1)
    return a.outline()


def far_cups():
    a = B().r(TEAL, 5, 14, 18, 14).r(TEAL, 7, 28, 14, 2).r(TEAL, 23, 17, 5, 2).r(TEAL, 26, 19, 2, 5).r(TEAL, 23, 23, 4, 2)
    return a.r(TEAL, 3, 30, 22, 2).r(TEAL, 10, 6, 2, 5).r(TEAL, 12, 3, 2, 4).r(TEAL, 17, 8, 2, 4)


def near_reeds():
    a = B().r(DGREEN, 6, 10, 2, 22).r(DGREEN, 13, 4, 2, 28).r(DGREEN, 22, 13, 2, 19).l(GREEN, 9, 31, 11, 18, 2).l(GREEN, 19, 31, 17, 16, 2).l(GREEN, 26, 31, 28, 21, 2)
    a.r(BROWN, 5, 5, 4, 7).r(BROWN, 12, 1, 4, 7).r(BROWN, 21, 8, 4, 7).p(TAN, (5, 6), (12, 2), (21, 9), (5, 7), (12, 3), (21, 10))
    return a.r(MINT, 1, 29, 8, 2).r(PINK, 3, 27, 3, 2).outline()


def far_castle():
    a = B().r(BLUE, 6, 10, 20, 22).r(BLUE, 4, 4, 7, 28).r(BLUE, 21, 4, 7, 28)
    for x in (4, 7, 10, 21, 24, 27):
        a.r(BLUE, x, 1, 1, 3)
    a.r(BLUE, 14, 5, 4, 5)
    for x, y, w, h in ((7, 9, 2, 3), (24, 9, 2, 3), (13, 15, 2, 3), (18, 15, 2, 3), (14, 25, 5, 7)):
        for j in range(y, y + h):
            for i in range(x, x + w):
                a.g[j][i] = None
    return a


def near_banner():
    a = B().r(GREY, 9, 4, 14, 28).r(SILVER, 10, 5, 3, 27).r(DGREY, 8, 2, 16, 3).r(DGREY, 8, 29, 16, 3)
    a.r(PURPLE, 12, 9, 8, 12).r(DPURPLE, 12, 21, 2, 2).r(DPURPLE, 18, 21, 2, 2).r(GOLD, 11, 8, 10, 1)
    return a.p(YELLOW, (15, 12), (16, 12)).r(YELLOW, 13, 13, 6, 1).r(YELLOW, 14, 14, 4, 2).p(YELLOW, (14, 16), (17, 16)).outline()


# (sky, far tint, floor light, floor dark, far prop, near prop)
BIOME_ART = [
    (0x0C1A12, 0x17351F, 0x7A6A52, 0x4E4436, far_tree, near_tree),
    (0x1E1405, 0x4A3208, 0xC98F2B, 0x8A5A18, far_cheese, torch),
    (0x1A1026, 0x3A2358, 0xB06A9A, 0x6E3F66, far_pillows, near_pillows),
    (0x071B1C, 0x123C3C, 0x3E8E7A, 0x1F5A52, far_cups, near_reeds),
    (0x080B20, 0x1C2755, 0x6D7594, 0x3F4666, far_castle, near_banner),
]
