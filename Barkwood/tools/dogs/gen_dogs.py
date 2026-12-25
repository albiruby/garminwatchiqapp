"""Barkwood sprite generator.

One shared dog rig draws every breed listed in dogs.py, so all frames of a breed agree on build,
muzzle, ears, tail and coat.

    python tools/dogs/gen_dogs.py                   write resources/drawables/dogs/dog_NNN.png
    python tools/dogs/gen_dogs.py --sheet out.png   also write a 2x preview, one dog per row
    python tools/dogs/gen_dogs.py --only 0,8        render a subset

Each breed is one sheet of 28x24 art pixels per cell, four to a row, in SHEET order. Dogs face right and
their paws touch the bottom row; the watch scales the sheet up.
"""
import math
import os
import sys
from concurrent.futures import ProcessPoolExecutor

from PIL import Image, ImageChops, ImageDraw

from dogs import DOGS

CUTE = 1.1  # heads are a little larger than life
S = 8  # supersampling factor for shape rasterising
CELL = 2  # screen pixels per art pixel
OUTLINE = (0x1A, 0x10, 0x08)
INK = (0x1C, 0x16, 0x34)  # night blue that outlines are pulled towards
NOSE = (0x24, 0x1C, 0x20)
TONGUE = (0xF0, 0x70, 0x84)
PINK = (0xE8, 0x8A, 0x96)
INNER_EAR = (0xD9, 0x9C, 0x92)


# ----------------------------------------------------------------- colour

def rgb(h):
    return ((h >> 16) & 255, (h >> 8) & 255, h & 255)


def mix(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def ramp(h):
    """[shade, base, light] with a warm-purple shadow and a cream highlight."""
    c = rgb(h)
    return [mix(c, (0x3A, 0x1E, 0x34), 0.30), c, mix(c, (0xFF, 0xF6, 0xE4), 0.30)]


def hsh(a, b, seed=0):
    n = (a * 374761393 + b * 668265263 + seed * 1442695041) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def vnoise(x, y, seed):
    ix, iy = math.floor(x), math.floor(y)
    fx, fy = x - ix, y - iy
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    a, b = hsh(ix, iy, seed), hsh(ix + 1, iy, seed)
    c, d = hsh(ix, iy + 1, seed), hsh(ix + 1, iy + 1, seed)
    return (a + (b - a) * fx) * (1 - fy) + (c + (d - c) * fx) * fy


# ----------------------------------------------------------------- build

BUILD = {  # body rx, body ry, leg length, head rx, head ry, leg radius
    "toy":     (8.4, 4.8, 7.0, 6.2, 5.8, 1.4),
    "small":   (10.6, 5.6, 7.6, 6.2, 5.6, 1.8),
    "terrier": (10.4, 5.6, 9.4, 6.0, 5.4, 1.7),
    "medium":  (12.0, 6.2, 10.6, 6.2, 5.6, 1.9),
    "large":   (13.0, 6.8, 11.6, 6.6, 5.9, 2.2),
    "giant":   (13.6, 7.4, 13.6, 6.9, 6.0, 2.5),
    "heavy":   (11.6, 7.6, 7.2, 7.6, 6.8, 2.5),
    "mastiff": (13.6, 8.0, 10.4, 7.6, 6.7, 2.8),
    "sight":   (12.4, 5.0, 14.6, 5.2, 4.6, 1.5),
    "low":     (15.0, 5.2, 4.6, 6.0, 5.4, 2.0),
    "corgi":   (13.2, 6.2, 5.2, 6.4, 5.8, 2.0),
    "spitz":   (11.2, 6.6, 9.4, 6.5, 6.0, 1.9),
}
SNOUT = {"flat": (0.8, 2.7), "short": (2.6, 2.7), "mid": (4.2, 2.4), "long": (5.6, 2.1)}  # length past the skull, radius
TAIL_R = {"sabre": (1.9, 1.3), "whip": (1.4, 0.9), "otter": (2.7, 1.7), "flag": (2.2, 3.1), "brush": (2.3, 2.8),
          "curl": (2.3, 2.4), "curlthin": (1.7, 1.5), "plume": (3.0, 3.6), "up": (1.8, 1.7)}
DEEP = {"sight": 2.4, "giant": 1.6, "large": 1.0, "medium": 0.8}  # how far the chest drops below the belly
HANGING = ("button", "rose", "drop", "long", "feather")


for _d in DOGS:
    _d["eye"] = rgb(_d["eye"])


# ----------------------------------------------------------------- rig

class Part:
    def __init__(self, name, group, z, mask, local, mat=None):
        self.name, self.group, self.z, self.mask, self.local, self.mat = name, group, z, mask, local, mat


class Rig:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.parts = []
        self.dy = 0.0  # vertical shift applied to everything (jump)

    def _canvas(self):
        im = Image.new("L", (self.w * S, self.h * S), 0)
        return im, ImageDraw.Draw(im)

    def _raster(self, im, thr=118):
        small = im.resize((self.w, self.h), Image.BOX)
        px = small.load()
        return {(x, y) for y in range(self.h) for x in range(self.w) if px[x, y] >= thr}

    def ellipse(self, name, group, z, cx, cy, rx, ry, anchor=None, mat=None):
        cy += self.dy
        im, d = self._canvas()
        d.ellipse([(cx - rx) * S, (cy - ry) * S, (cx + rx) * S, (cy + ry) * S], fill=255)
        ax, ay = anchor if anchor else (cx, cy - self.dy)
        ax_, ay_ = ax, ay + self.dy
        self.parts.append(Part(name, group, z, self._raster(im),
                               lambda x, y: (x + 0.5 - ax_, y + 0.5 - ay_, 0.0), mat))

    def poly(self, name, group, z, pts, anchor, mat=None):
        im, d = self._canvas()
        d.polygon([(x * S, (y + self.dy) * S) for x, y in pts], fill=255)
        ax, ay = anchor[0], anchor[1] + self.dy
        self.parts.append(Part(name, group, z, self._raster(im, 128),
                               lambda x, y: (x + 0.5 - ax, y + 0.5 - ay, 0.0), mat))

    def tube(self, name, group, z, pts, r0, r1, t0=0.0, t1=1.0, mat=None):
        """Smooth tapered stroke through pts; local t runs t0..t1 along it."""
        pts = [(x, y + self.dy) for x, y in pts]
        samples = catmull(pts, 14)
        lens = [0.0]
        for i in range(1, len(samples)):
            lens.append(lens[-1] + math.dist(samples[i - 1], samples[i]))
        total = lens[-1] or 1.0
        im, d = self._canvas()
        sam = []
        for (x, y), l in zip(samples, lens):
            f = l / total
            r = r0 + (r1 - r0) * f
            d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], fill=255)
            sam.append((x, y, t0 + (t1 - t0) * f))

        def local(px, py):
            best = min(sam, key=lambda s: (s[0] - px - 0.5) ** 2 + (s[1] - py - 0.5) ** 2)
            return (0.0, best[2] * total, best[2])
        p = Part(name, group, z, self._raster(im), local, mat)
        p.length = total
        self.parts.append(p)

    def resolve(self):
        owner = {}
        for p in sorted(self.parts, key=lambda p: p.z):
            for xy in p.mask:
                owner[xy] = p
        return owner


def catmull(pts, n):
    if len(pts) < 3:
        (x0, y0), (x1, y1) = pts
        return [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) for i in range(n + 1)]
    p = [pts[0]] + pts + [pts[-1]]
    out = []
    for i in range(1, len(p) - 2):
        for k in range(n):
            t = k / n
            t2, t3 = t * t, t * t * t
            out.append(tuple(0.5 * ((2 * p[i][j]) + (-p[i - 1][j] + p[i + 1][j]) * t +
                                    (2 * p[i - 1][j] - 5 * p[i][j] + 4 * p[i + 1][j] - p[i + 2][j]) * t2 +
                                    (-p[i - 1][j] + 3 * p[i][j] - 3 * p[i + 1][j] + p[i + 2][j]) * t3)
                             for j in range(2)))
    out.append(pts[-1])
    return out


# ----------------------------------------------------------------- poses

def dims(br):
    brx, bry, leg, hrx, hry, lr = BUILD[br["build"]]
    hrx, hry = hrx * CUTE, hry * CUTE
    if br["fur"] in ("long", "corded"):
        bry += 0.7
        hrx += 0.7
        lr += 0.3
    if br["fur"] == "corded":
        bry, leg = bry + 1.4, leg - 2.6
    if br["fur"] == "curly":
        lr += 0.5
    return brx, bry, leg, hrx, hry, lr


def ears_side(rig, br, hx, hy, hrx, hry, tilt=0.0, z=40):
    """Far and near ear seen from the side. Hanging ears lie over the cheek."""
    kind = br["ears"]
    for ox, grp, zz in ((-0.6, "earF", z - 25), (-3.0, "earN", z + 4)):
        bx, by = hx + ox, hy - hry * 0.62
        if kind in ("prick", "bat", "small", "semi"):
            w, h = {"prick": (5.6, 7.0), "bat": (7.0, 8.6), "small": (5.0, 4.8), "semi": (5.2, 5.4)}[kind]
            tip = (bx - 0.4 - tilt, by - h)
            rig.poly("ear", grp, zz, [(bx - w / 2, by + 1.6), (bx + w / 2, by + 0.8), (tip[0] + 0.8, tip[1]), (tip[0] - 0.8, tip[1])], (bx, by))
            if kind == "semi":
                rig.tube("tip", grp, zz + 1, [tip, (tip[0] + 2.0, tip[1] + 0.8), (tip[0] + 3.0, tip[1] + 2.8)], 1.3, 1.0)
            elif grp == "earN":
                rig.poly("inner", grp, zz + 1, [(bx - w / 2 + 1.9, by + 0.6), (bx + w / 2 - 1.3, by + 0.4), (tip[0] + 0.2, tip[1] + 2.4)],
                         (bx, by), mat="inner")
        elif kind == "wing":
            rig.ellipse("ear", grp, zz, bx - 1.8, by - 2.4, 3.8, 4.8)
            if grp == "earN":
                rig.ellipse("inner", grp, zz + 1, bx - 1.0, by - 2.2, 1.6, 2.4, mat="inner")
        elif kind == "rose":
            rig.tube("ear", grp, zz, [(bx, by + 0.8), (bx - 2.6, by + 0.8), (bx - 4.6, by + 2.4)], 1.7, 1.2)
        elif kind == "button":
            rig.poly("ear", grp, zz, [(bx - 2.6, by - 0.8), (bx + 2.8, by - 1.2), (bx + 1.6, by + 4.4)], (bx, by))
        else:
            n, r0, r1 = {"drop": (7.0, 2.0, 2.4), "long": (11.0, 2.0, 2.9), "feather": (9.4, 2.4, 3.3)}[kind]
            rig.tube("ear", grp, zz, [(bx + 0.4, by + 0.4), (bx - 1.6, by + n * 0.4), (bx - 1.4, by + n)], r0, r1)


def head_side(rig, br, hx, hy, hrx, hry, z=50, sleep=False):
    rig.ellipse("head", "head", z, hx, hy, hrx, hry)
    n, r = SNOUT[br["snout"]]
    if "beard" in br["extra"]:
        rig.ellipse("muzzle", "head", z, hx + hrx + n * 0.3, hy + 3.4, 3.4, 3.2, anchor=(hx, hy))
    rig.tube("muzzle", "head", z + 1, [(hx + hrx * 0.45, hy + 1.8), (hx + hrx + n - r, hy + 2.2)], r + 0.6, r)
    rig.parts[-1].local = lambda x, y: (x + 0.5 - hx, y + 0.5 - hy - rig.dy, 0.0)
    if br["fur"] in ("long", "corded"):
        rig.ellipse("cheek", "head", z - 1, hx - 1.8, hy + 2.4, hrx * 0.86, hry * 0.86, anchor=(hx, hy))
    if "topknot" in br["extra"]:
        rig.ellipse("topknot", "head", z + 1, hx - 0.8, hy - hry * 0.9, 5.0, 3.8, anchor=(hx, hy))
    ears_side(rig, br, hx, hy, hrx, hry, tilt=1.4 if sleep else 0.0, z=z + 10)


def tail_side(rig, br, root, pts, z):
    t = br["tail"]
    if t == "none":
        return
    x, y = root
    if t == "bob":
        rig.ellipse("tail", "tail", z, x - 1.2, y - 0.4, 2.4, 2.2)
        return
    w = max(0.0, min(2.0, pts[-1][0] - x + 1.0))  # wag phase from the walk cycle
    r0, r1 = TAIL_R[t]
    path = {
        "sabre": [(-4.0, -0.6), (-7.4, -3.4 - w), (-8.8 + w * 0.5, -8.0 - w)],
        "whip": [(-3.0, 1.8), (-5.4, 6.4), (-8.4 - w * 0.5, 8.6 - w)],
        "otter": [(-4.0, -0.2), (-9.4, -1.0 - w * 1.4)],
        "flag": [(-4.0, -0.6), (-8.4, -2.4 - w * 0.8), (-10.6, -5.4 - w * 1.4)],
        "brush": [(-3.4, 1.6), (-5.6, 6.0), (-8.0 - w * 0.6, 9.4 - w)],
        "curl": [(-2.4, -4.4), (0.6, -8.0 - w * 0.3), (4.6, -7.0), (5.2, -3.8)],
        "curlthin": [(-2.0, -3.2), (0.4, -6.2 - w * 0.3), (3.4, -4.6), (2.0, -2.4)],
        "plume": [(-2.4, -4.6), (0.8, -8.4 - w * 0.3), (5.0, -6.8)],
        "up": [(-1.6, -4.0), (-1.0 - w * 0.7, -8.4)],
    }[t]
    rig.tube("tail", "tail", 26 if t in ("curl", "curlthin", "plume") else z,
             [root] + [(max(x + dx, r1 + 1.6), y + dy) for dx, dy in path], r0, r1)
    if t == "up" and br["fur"] == "curly":
        rig.ellipse("pom", "tail", z + 1, x - 1.0 - w * 0.7, y - 9.8, 3.8, 3.8)


def leg(rig, grp, z, joint, paw, knee, r, lift=0.0, hind=False):
    gy = paw[1]
    pts = [joint, knee, (paw[0], gy - 2.2)]
    rig.tube("leg", grp, z, pts, r + (0.9 if hind else 0.3), r, 0.0, 0.9)
    rig.ellipse("paw", grp, z + 1, paw[0] + 0.7, gy - 0.95, r + 0.8, 1.15, anchor=(0, 0))
    rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)


def pose_walk(br, frame, sniff=False, bark=False):
    """Side view facing right. frame 0/2 = opposite strides, 1 = passing. sniff puts the nose to the ground."""
    rig = Rig(56, 48)
    brx, bry, legl, hrx, hry, lr = dims(br)
    G = 48.0
    bob = 0.5 if frame == 1 else 0.0
    cx = min(25.0, 53.6 - brx - 2.4 - hrx - SNOUT[br["snout"]][0])
    cy = G - legl - bry - bob
    # stride offsets: near front, far front, near hind, far hind  (paw x, lift)
    strides = [
        ((4.0, 0), (-3.0, 0), (-4.0, 0), (3.0, 0)),
        ((0.5, 0), (0.5, 2.2), (0.0, 2.4), (0.5, 0)),
        ((-3.0, 0), (4.0, 0), (3.0, 0), (-4.0, 0)),
    ][frame]
    sx, sy = cx + brx * 0.58, cy + 1.5
    hx_, hy_ = cx - brx * 0.58, cy + 0.5
    for i, (grp, z, jx, jy, hind, far) in enumerate((
            ("legNF", 60, sx, sy, False, False), ("legFF", 5, sx + 1.4, sy, False, True),
            ("legNH", 60, hx_, hy_, True, False), ("legFH", 5, hx_ + 1.4, hy_, True, True))):
        dx, lift = strides[i]
        paw = (jx + dx, G - lift)
        if hind:
            rig.ellipse("thigh", grp, z, jx, jy + 0.5, 3.0 + lr * (0.8 if br["fur"] != "long" else 1.1), 5.2,
                        anchor=(0, 0))
            rig.parts[-1].local = lambda x, y: (0.0, 0.0, 0.05)
            knee = (jx + 1.2 + dx * 0.35, jy + legl * 0.42 - lift * 0.3)
            hock = (jx - 1.6 + dx * 0.65, G - 3.6 - lift * 0.7)
            rig.tube("leg", grp, z, [knee, hock, (paw[0], G - lift - 2.0)], lr + 0.4, lr, 0.3, 0.9)
            rig.ellipse("paw", grp, z + 1, paw[0] + 0.8, G - lift - 0.95, lr + 0.9, 1.15, anchor=(0, 0))
            rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)
        else:
            knee = (jx + dx * 0.4 - 0.4, jy + legl * 0.5 - lift * 0.6)
            leg(rig, grp, z, (jx, jy), paw, knee, lr, lift)
    rig.ellipse("body", "body", 20, cx, cy, brx, bry)
    rig.ellipse("chest", "body", 21, cx + brx * 0.55, cy - 0.4, brx * 0.48, bry + DEEP.get(br["build"], 0.5), anchor=(cx, cy))
    rig.ellipse("rump", "body", 21, cx - brx * 0.55, cy - 0.2, brx * 0.45, bry + 0.4, anchor=(cx, cy))
    hx, hy = cx + brx + 2.4, cy - bry - 1.8
    if sniff:
        hy = max(hy, 48.0 - hry - 3.4)
        rig.tube("neck", "body", 22, [(cx + brx * 0.7, cy), (hx - 2.0, hy)], bry * 0.8, min(hry * 0.8, 5.0))
        rig.parts[-1].local = lambda x, y: (x + 0.5 - cx, y + 0.5 - cy, 0.0)
    else:
        rig.ellipse("neck", "body", 22, cx + brx * 0.82, cy - bry * 0.55, 4.6, 5.4, anchor=(cx, cy))
    if br["fur"] in ("long", "corded"):
        rig.ellipse("ruff", "body", 23, cx + brx * 0.9, cy - 0.5, 4.4, 5.6, anchor=(cx, cy))
    head_side(rig, br, hx, hy, hrx, hry)
    sway = (0.0, 1.0, 2.0)[frame]
    rx, ry = cx - brx + 1.0, cy - bry * 0.45
    tail_side(rig, br, (rx, ry), [(rx - 4.0, ry - 3.0), (rx - 5.8 + sway * 0.3, ry - 10.0),
                                  (rx - 3.8 + sway, ry - 16.0), (rx - 1.0 + sway, ry - 18.5)], 10)
    return rig, dict(hx=hx, hy=hy, hrx=hrx, hry=hry, bark=bark, edge=[("head", "earN")] if sniff else [])


def hind_leg(rig, br, grp, z, jx, jy, legl, lr):
    G = 48.0
    rig.ellipse("thigh", grp, z, jx, jy + 0.5, 3.0 + lr * (0.8 if br["fur"] != "long" else 1.1), 5.2, anchor=(0, 0))
    rig.parts[-1].local = lambda x, y: (0.0, 0.0, 0.05)
    rig.tube("leg", grp, z, [(jx + 1.2, jy + legl * 0.42), (jx - 1.6, G - 3.6), (jx, G - 2.0)], lr + 0.4, lr, 0.3, 0.9)
    rig.ellipse("paw", grp, z + 1, jx + 0.8, G - 0.95, lr + 0.9, 1.15, anchor=(0, 0))
    rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)


def pose_stand(br, act):
    """Side view facing right. act: eat1 (nose in the bowl), eat2 (chewing), paw or stretch (play bow)."""
    rig = Rig(56, 48)
    brx, bry, legl, hrx, hry, lr = dims(br)
    G = 48.0
    cx, cy = 20.0 if act in ("paw",) else 24.0, G - legl - bry
    drop = {"eat1": 2.6, "eat2": 1.6, "paw": 0.0, "stretch": max(legl * 0.72, 3.0)}[act]  # how far the chest is lowered
    sx, sy = cx + brx * 0.58, cy + 1.5 + drop
    hx_, hy_ = cx - brx * 0.58, cy + 0.5
    for grp, z, ox in (("legNH", 60, 0.0), ("legFH", 5, 1.8)):
        hind_leg(rig, br, grp, z, hx_ + ox, hy_, legl, lr)
    if act == "stretch":
        for grp, z, ox, dy in (("legNF", 60, 0.0, 0.0), ("legFF", 5, 2.4, -0.8)):
            tip = min(sx + 14.0 + ox, 51.5)
            rig.tube("leg", grp, z, [(sx, min(sy + 1.0, G - 4.0)), (sx + 5.0, G - 2.6 + dy), (tip, G - 2.0 + dy)], lr + 0.5, lr, 0.0, 0.9)
            rig.ellipse("paw", grp, z + 1, tip + 0.8, G - 1.5 + dy, lr + 0.9, 1.4, anchor=(0, 0))
            rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)
    else:
        leg(rig, "legFF", 5, (sx + 1.6, sy), (sx + 1.8, G), (sx + 1.2, (sy + G) / 2), lr)
        if act in ("paw",):
            tip = (min(cx + brx + 10.0, 49.0), min(sy - 0.4, G - 7.0) + 5.0) if act == "paw" else (min(cx + brx + 13.0, 51.0), min(sy - 0.4, G - 7.0) - 3.0)
            rig.tube("leg", "legNF", 75, [(sx, sy + 0.6), ((sx + tip[0]) / 2, sy + 2.6), tip], lr + 0.5, max(lr, 1.9), 0.0, 0.9)
            rig.ellipse("paw", "legNF", 76, tip[0] + 0.4, tip[1] - 0.8, max(lr, 1.9) + 0.9, max(lr, 1.9) + 0.6, anchor=(0, 0))
            rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)
        else:
            leg(rig, "legNF", 60, (sx, sy), (sx - 0.4, G), (sx - 0.6, (sy + G) / 2), lr)
    # the back slopes from the hips to the lowered chest
    rig.tube("body", "body", 20, [(hx_, cy), (cx, cy + drop * 0.45), (sx, cy + drop)], bry, bry, 0.0, 1.0)
    rig.parts[-1].local = lambda x, y: (x + 0.5 - cx, y + 0.5 - cy - drop * 0.5, 0.0)
    rig.ellipse("chest", "body", 21, sx, cy + drop - 0.4, brx * 0.46, bry + 0.5, anchor=(cx, cy + drop))
    if act == "eat1" or act == "eat2":
        hx, hy = min(cx + brx + 3.4, 53.4 - hrx - SNOUT[br["snout"]][0]), G - hry - (6.0 if act == "eat1" else 8.4)
    elif act == "stretch":
        hx, hy = min(cx + brx + 1.0, 53.4 - hrx - SNOUT[br["snout"]][0]), min(cy + drop - bry * 0.4, G - hry - 3.6)
    else:
        hx, hy = min(cx + brx + 1.6, 53.4 - hrx - SNOUT[br["snout"]][0]), cy - bry - 0.8
    hy = min(hy, G - hry - 3.0)
    rig.tube("body", "body", 22, [(sx + 0.6, cy + drop - 0.6), (hx - 2.6, hy + 0.6)], bry * 0.86, min(hry * 0.8, 5.0))
    rig.parts[-1].local = lambda x, y: (x + 0.5 - cx, y + 0.5 - cy - drop, 0.0)
    head_side(rig, br, hx, hy, hrx, hry, z=64)
    rx, ry = cx - brx + 1.0, cy - bry * 0.45
    pts = [(rx - 4.0, ry - 3.0), (rx - 5.4, ry - 10.0), (rx - 2.2, ry - 16.0), (rx + 1.0, ry - 18.0)] if act in ("stretch", "paw") else \
          [(rx - 3.6, ry - 1.4), (rx - 7.0, ry - 4.0), (rx - 8.0, ry - 8.6), (rx - 6.0, ry - 11.6)]
    tail_side(rig, br, (rx, ry), [(max(x, 4.5), y) for x, y in pts], 10)
    face = {"eat1": "blink", "eat2": "", "paw": "", "stretch": "blink"}[act]
    return rig, dict(hx=hx, hy=hy, hrx=hrx, hry=hry, cx=cx, cy=cy + drop * 0.45, brx=brx, bry=bry, face=face,
                     edge=[("legNF",), ("head", "earN")] if act in ("paw",) else [("head", "earN")])


def pose_jump(br):
    rig = Rig(56, 48)
    brx, bry, legl, hrx, hry, lr = dims(br)
    rig.dy = 2.0
    cx, cy = min(27.0, 53.4 - brx - 3.4 - hrx - SNOUT[br["snout"]][0]), 27.0
    rig.ellipse("body", "body", 20, cx, cy, brx + 1.0, bry - 0.6)
    rig.ellipse("chest", "body", 21, cx + brx * 0.55, cy - 1.2, brx * 0.48, bry + 0.2, anchor=(cx, cy))
    rig.ellipse("rump", "body", 21, cx - brx * 0.6, cy + 0.6, brx * 0.45, bry, anchor=(cx, cy))
    hx, hy = cx + brx + 3.4, cy - bry - 3.0
    rig.ellipse("neck", "body", 22, cx + brx * 0.85, cy - bry * 0.7, 4.6, 5.2, anchor=(cx, cy))
    if br["fur"] in ("long", "corded"):
        rig.ellipse("ruff", "body", 23, cx + brx * 0.95, cy - 1.0, 4.2, 5.2, anchor=(cx, cy))
    head_side(rig, br, hx, hy, hrx, hry)
    # front legs reach forward, hind legs push back
    sx, sy = cx + brx * 0.6, cy + 1.5
    for grp, z, ox, reach in (("legNF", 60, 0.0, 0.0), ("legFF", 5, 1.6, -2.0)):
        pts = [(sx + ox, sy), (sx + ox + 5.0, sy + 3.6), (sx + ox + 10.5 + reach, sy + 2.6 + (1.5 if reach else 0))]
        rig.tube("leg", grp, z, pts, lr + 0.3, lr, 0.0, 0.95)
        px, py = pts[-1]
        rig.ellipse("paw", grp, z + 1, px + 0.6, py + 0.4, lr + 0.7, 1.2, anchor=(0, 0))
        rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)
    hx_, hy_ = cx - brx * 0.6, cy + 1.0
    for grp, z, ox, reach in (("legNH", 60, 0.0, 0.0), ("legFH", 5, 1.6, 2.5)):
        rig.ellipse("thigh", grp, z, hx_ + ox, hy_, 4.6, 5.0, anchor=(0, 0))
        rig.parts[-1].local = lambda x, y: (0.0, 0.0, 0.05)
        pts = [(hx_ + ox - 1.0, hy_ + 3.0), (hx_ + ox - 6.0, hy_ + 6.2 + reach * 0.4), (hx_ + ox - 12.0 + reach, hy_ + 8.0 + reach * 0.6)]
        rig.tube("leg", grp, z, pts, lr + 0.4, lr, 0.3, 0.95)
        px, py = pts[-1]
        rig.ellipse("paw", grp, z + 1, px - 0.6, py + 0.4, lr + 0.7, 1.2, anchor=(0, 0))
        rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)
    rx, ry = cx - brx, cy - bry * 0.5
    tail_side(rig, br, (rx + 0.5, ry), [(rx - 4.0, ry - 2.2), (rx - 9.0, ry - 4.0), (rx - 13.0, ry - 7.0)], 10)
    return rig, dict(hx=hx, hy=hy + rig.dy, hrx=hrx, hry=hry, cx=cx, cy=cy + rig.dy, brx=brx, bry=bry)


def pose_sit(br, face=""):
    """Sitting in profile: rump on the ground, back sloping up to the shoulders, front legs straight.
    face: blink, happy (tongue out, tail up) or shake (gives a paw)."""
    rig = Rig(56, 48)
    brx, bry, legl, hrx, hry, lr = dims(br)
    G = 48.0
    span = max(7.4, min(brx * 0.92, 10.6))
    chx, chy = 29.0, G - legl - bry * 0.95 - 1.2
    rr = min(bry + 0.8, 7.6)
    rx, ry = chx - span, G - rr - 0.2
    chy = min(chy, ry - 2.4)
    ln = math.dist((rx, ry), (chx, chy))
    ux, uy = (chx - rx) / ln, (chy - ry) / ln
    mx, my = (rx + chx) / 2, (ry + chy) / 2
    busy = br["kind"] in ("spots", "roan", "merle", "patch", "brindle")

    def along(x, y):  # coat coordinates follow the spine: x towards the chest, y towards the belly
        px, py = x + 0.5 - mx, y + 0.5 - my
        return (px * ux + py * uy) * brx * 1.24 / ln, -px * uy + py * ux, 0.0

    def hip(x, y):
        lx, ly, t = along(x, y)
        return lx, ly if busy else 1.5, t

    long_ = br["fur"] in ("long", "corded")
    rig.tube("body", "body", 20, [(rx, ry), (mx - uy * -0.8, my - 0.6), (chx, chy)], rr, bry * 0.92 + (0.4 if long_ else 0))
    rig.parts[-1].local = along
    rig.ellipse("chest", "body", 21, chx + 0.6, chy + 1.2, bry * 0.86, bry + 0.6)
    rig.parts[-1].local = along
    hr = 5.2 + min(max(bry - 6.0, -0.8), 1.6) * 0.6
    rig.ellipse("haunch", "haunch", 42, rx + 2.2, G - hr - 0.2, hr + 0.4, hr)
    rig.parts[-1].local = hip
    rig.ellipse("paw", "legNH", 43, rx + 2.2 + hr, G - 1.5, 3.6, 1.6)
    rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)
    fx = chx + 1.6
    leg(rig, "legFF", 5, (fx + 1.8, chy + 2.0), (fx + 2.4, G), (fx + 2.0, (chy + G) / 2), lr)
    if face == "shake":
        sy = min(chy + 2.4, G - 8.0)
        tip = (min(fx + 11.0, 50.0), sy + 0.6)
        rig.tube("leg", "legNF", 75, [(fx, sy), (fx + 5.6, sy + 3.0), tip], lr + 0.5, max(lr, 1.8), 0.0, 0.9)
        rig.ellipse("paw", "legNF", 76, tip[0] + 0.4, tip[1] - 0.6, max(lr, 1.8) + 0.8, max(lr, 1.8) + 0.4)
        rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)
    else:
        leg(rig, "legNF", 41, (fx, chy + 2.0), (fx, G), (fx - 0.2, (chy + G) / 2), lr)
    up = 2.0 if face in ("happy", "shake") else 0.0
    hx = min(chx + 3.2, 53.4 - hrx - SNOUT[br["snout"]][0])
    hy = max(chy - bry * 0.9 - hry * 0.62 - up, hry + 1.0)
    rig.tube("neck", "body", 22, [(chx + 0.2, chy - 0.6), (hx - 1.4, hy + 1.0)], bry * 0.84, min(hry * 0.82, 5.2))
    rig.parts[-1].local = along
    if long_:
        rig.ellipse("ruff", "body", 23, chx + 1.6, chy - 0.6, 5.0, 5.8)
        rig.parts[-1].local = along
    head_side(rig, br, hx, hy, hrx, hry, z=64)
    sit_tail(rig, br, rx - rr + 1.2, G, 1.6 if face in ("happy", "shake") else 0.0)
    return rig, dict(hx=hx, hy=hy, hrx=hrx, hry=hry, face="blink" if face == "blink" else "",
                     tongue=face in ("happy", "shake"), edge=[("haunch", "legNH")] + ([("legNF",)] if face == "shake" else []))


def sit_tail(rig, br, x, G, wag):
    t = br["tail"]
    if t in ("none", "bob", "curl", "curlthin", "plume", "up"):
        tail_side(rig, br, (x + 1.4, G - 7.4), [(x + wag, 0)], 10)
        return
    r0, r1 = TAIL_R[t]
    end = max(x - 7.4, r1 + 1.8)
    rig.tube("tail", "tail", 10, [(x + 1.6, G - 3.8), ((x + end) / 2, G - r1 - 1.0), (end, G - r1 - 1.4 - wag * 2.2)], r0, r1)


def pose_lie(br, face="", inhale=False):
    """Lying in profile with the front legs stretched out. face: "" or pant (head up), sleep (chin on the paws)."""
    rig = Rig(56, 48)
    brx, bry, legl, hrx, hry, lr = dims(br)
    G = 48.0
    n = SNOUT[br["snout"]][0]
    asleep = face == "sleep"
    ry = min(bry, 7.4)
    ahead = brx + (4.6 if asleep else 2.4)
    cx, cy = min(24.0, 53.4 - n - hrx - ahead), G - ry - 0.6
    long_ = br["fur"] in ("long", "corded")
    top = 2.0 if inhale else 0.0  # the back rises one art pixel, the head stays put
    rig.ellipse("body", "body", 20, cx, cy - top / 2, brx + 0.6, ry + top / 2, anchor=(cx, cy))
    rig.ellipse("chest", "body", 21, cx + brx * 0.55, cy - 0.6, brx * 0.46, ry + 0.4, anchor=(cx, cy))
    hr = min(ry * 0.86, 5.6)
    rig.ellipse("haunch", "haunch", 42, cx - brx * 0.52, G - hr - 0.2, hr + 0.8, hr, anchor=(cx, cy))
    if br["kind"] not in ("spots", "roan", "merle", "patch", "brindle"):
        rig.parts[-1].local = lambda x, y: (x + 0.5 - cx, 1.5, 0.0)
    rig.ellipse("paw", "legNH", 43, cx - brx * 0.52 + hr + 1.0, G - 1.5, 3.4, 1.6)
    rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)
    hx = cx + ahead
    sx = cx + brx * 0.6
    tip = min(hx + hrx * 0.4 + 3.4, 51.4)
    for grp, z, ox, dy in (("legNF", 45, 0.0, 0.0), ("legFF", 5, 1.8, -0.8)):
        rig.tube("leg", grp, z, [(sx, G - 4.4), (sx + 4.0, G - 2.2 + dy), (tip + ox - 1.0, G - 2.0 + dy)], lr + 0.5, max(lr, 1.6), 0.0, 0.9)
        rig.ellipse("paw", grp, z + 1, tip + ox, G - 1.6 + dy, lr + 0.9, 1.5)
        rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)
    hy = G - hry - 3.4 if asleep else cy - ry - 1.8
    rig.tube("neck", "body", 22, [(sx + 0.4, cy - 0.6), (hx - 2.0, hy + 0.8)], ry * 0.84, min(hry * 0.8, 5.0))
    rig.parts[-1].local = lambda x, y: (x + 0.5 - cx, y + 0.5 - cy, 0.0)
    if long_:
        rig.ellipse("ruff", "body", 23, cx + brx * 0.9, cy - 0.8, 4.4, min(5.6, ry), anchor=(cx, cy))
    head_side(rig, br, hx, hy, hrx, hry, z=64)
    sit_tail(rig, br, cx - brx + 0.6, G, 0.0)
    return rig, dict(hx=hx, hy=hy, hrx=hrx, hry=hry, face="blink" if asleep else "", tongue=face == "pant",
                     edge=[("haunch", "legNH"), ("head", "earN")])


def limb(rig, grp, z, pts, r):
    """A leg that is off the ground: a tapered tube with a round paw at its end."""
    rig.tube("leg", grp, z, pts, r + 0.5, r, 0.0, 0.9)
    rig.ellipse("paw", grp, z + 1, pts[-1][0], pts[-1][1], r + 0.8, r + 0.5)
    rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)


def pose_run(br, frame):
    """Gallop: 0 legs gathered, 1 pushing off, 2 stretched out, 3 landing."""
    rig = Rig(56, 48)
    brx, bry, legl, hrx, hry, lr = dims(br)
    G = 48.0
    reach = min(legl, 12.0)
    cx = min(26.0, 53.6 - brx - 3.0 - hrx - SNOUT[br["snout"]][0])
    cy = G - legl - bry + (1.0, 0.0, -2.0, 0.0)[frame]
    sx, sy, qx, qy = cx + brx * 0.58, cy + 1.6, cx - brx * 0.58, cy + 1.0
    # paw offsets from the shoulder and the hip, height above the ground
    front, hind = [((-3.4, 1.0), (7.0, 0.0)), ((3.0, 3.4), (-1.0, 0.0)), ((9.5, 5.0), (-9.0, 4.4)), ((5.0, 0.0), (-6.0, 4.0))][frame]
    for near in (False, True):
        o, z = (0.0, 60) if near else (2.2, 5)
        fx, fy = sx + front[0] * reach / 11.0 + o, G - 1.8 - front[1]
        limb(rig, "legNF" if near else "legFF", z, [(sx + o * 0.4, sy), ((sx + fx) / 2 + 0.8, (sy + fy) / 2 - 0.6), (fx, fy)], lr)
        bx, by = qx + hind[0] * reach / 11.0 + o, G - 1.8 - hind[1]
        grp = "legNH" if near else "legFH"
        rig.ellipse("thigh", grp, z, qx + o * 0.4, qy, 3.0 + lr * 0.8, 5.0)
        rig.parts[-1].local = lambda x, y: (0.0, 0.0, 0.05)
        limb(rig, grp, z, [(qx + o * 0.4, qy + 2.0), ((qx + bx) / 2 + (1.6 if hind[0] < 0 else 2.4), (qy + by) / 2 + 1.0), (bx, by)], lr)
    tilt = (0.8, -1.0, -0.6, 1.0)[frame]
    rig.ellipse("body", "body", 20, cx, cy, brx + (0.0 if frame == 0 else 0.8), bry - 0.2)
    rig.ellipse("chest", "body", 21, cx + brx * 0.55, cy + tilt * 0.6, brx * 0.48, bry + DEEP.get(br["build"], 0.5) * 0.6, anchor=(cx, cy))
    rig.ellipse("rump", "body", 21, cx - brx * 0.55, cy - tilt * 0.6, brx * 0.45, bry + 0.2, anchor=(cx, cy))
    hx, hy = cx + brx + 3.0, cy - bry - 1.0 + tilt
    rig.ellipse("neck", "body", 22, cx + brx * 0.84, cy - bry * 0.5 + tilt * 0.6, 4.6, 5.2, anchor=(cx, cy))
    if br["fur"] in ("long", "corded"):
        rig.ellipse("ruff", "body", 23, cx + brx * 0.9, cy - 0.5, 4.4, 5.4, anchor=(cx, cy))
    head_side(rig, br, hx, hy, hrx, hry)
    rx = cx - brx + 1.0
    tail_side(rig, br, (rx, cy - bry * 0.45), [(rx + frame * 0.6, 0)], 10)
    return rig, dict(hx=hx, hy=hy, hrx=hrx, hry=hry, tongue=frame in (1, 2))


def pose_dig(br, swap):
    """Rump up, chest down, front paws taking turns at the ground."""
    rig, info = pose_stand(br, "stretch")
    rig.parts = [p for p in rig.parts if p.group not in ("legNF", "legFF")]
    brx, bry, legl, hrx, hry, lr = dims(br)
    G = 48.0
    sx = 24.0 + brx * 0.5
    a, b = ((sx + 7.0, G - 1.8), (sx + 1.6, G - 3.8)) if swap else ((sx + 1.0, G - 1.8), (sx + 8.0, G - 4.4))
    limb(rig, "legNF", 75, [(sx, G - 7.0), ((sx + a[0]) / 2 + 0.6, G - 4.4), a], max(lr, 1.7))
    limb(rig, "legFF", 5, [(sx + 2.0, G - 7.0), ((sx + b[0]) / 2 + 2.0, G - 5.0), (b[0] + 1.6, b[1])], max(lr, 1.7))
    info["face"] = ""
    return rig, info


def pose_howl(br):
    """Sitting, nose to the sky."""
    rig, info = pose_sit(br)
    brx, bry, legl, hrx, hry, lr = dims(br)
    n, r = SNOUT[br["snout"]]
    rig.parts = [p for p in rig.parts if p.group not in ("head", "earN", "earF")]
    hx, hy = info["hx"] - 1.0, max(info["hy"] + 1.4, hry + n + 2.6)
    rig.ellipse("head", "head", 64, hx, hy, hrx, hry)
    if br["fur"] in ("long", "corded"):
        rig.ellipse("cheek", "head", 63, hx - 1.0, hy + 2.6, hrx * 0.86, hry * 0.8, anchor=(hx, hy))
    rig.tube("muzzle", "head", 65, [(hx + hrx * 0.3, hy - 1.0), (hx + hrx * 0.62 + n * 0.62, hy - hry * 0.62 - n * 0.72)], r + 0.4, r - 0.2)
    rig.parts[-1].local = lambda x, y: (5.0, 3.0, 0.0)
    ears_side(rig, br, hx - 2.4, hy + 1.2, hrx, hry, tilt=3.0, z=74)
    info.update(hx=hx - 1.0, hy=hy, face="blink", howl=True)
    return rig, info


def pose_beg(br, wave):
    """Up on the haunches with both front paws in the air."""
    rig = Rig(56, 48)
    brx, bry, legl, hrx, hry, lr = dims(br)
    G = 48.0
    tall = max(8.0, min(legl + bry * 0.9, 17.0))
    wide = min(bry + 0.4, 7.4)
    cx, base = 25.0, G - wide - 0.4
    top = max(base - tall, hry * 2 + 8.0)
    rig.tube("body", "body", 20, [(cx - 1.4, base), (cx + 0.6, (base + top) / 2), (cx + 1.8, top)], wide, wide * 0.8)
    rig.parts[-1].local = lambda x, y: ((base + top) / 2 - y - 0.5, (x + 0.5 - cx) * 0.9, 0.0)
    hr = min(wide, 6.0)
    rig.ellipse("haunch", "haunch", 42, cx + 0.6, G - hr - 0.2, hr + 0.4, hr)
    rig.parts[-1].local = lambda x, y: (-4.0, 1.5, 0.0)
    rig.ellipse("paw", "legNH", 43, cx + hr + 2.4, G - 1.5, 3.8, 1.6)
    rig.parts[-1].local = lambda x, y: (0.0, 99.0, 1.0)
    sy = top + 3.0
    for grp, z, ox, dy in (("legNF", 75, 0.0, 2.0 if wave else 0.0), ("legFF", 5, 1.6, -2.0 if wave else -1.0)):
        limb(rig, grp, z, [(cx + 2.4 + ox, sy), (cx + 6.6 + ox, sy + 2.6 + dy * 0.4), (cx + 9.4 + ox, sy - 0.6 + dy)], max(lr, 1.6))
    hx, hy = cx + 3.8, top - hry * 0.92
    head_side(rig, br, hx, hy, hrx, hry, z=64)
    sit_tail(rig, br, cx - wide - 0.4, G, 1.6 if wave else 0.0)
    return rig, dict(hx=hx, hy=hy, hrx=hrx, hry=hry, tongue=True, edge=[("haunch", "legNH"), ("legNF",)])


def pose_scratch(br, kick):
    """Sitting, a hind foot busy behind the ear."""
    rig, info = pose_sit(br)
    rig.parts = [p for p in rig.parts if p.group != "legNH"]
    lr = dims(br)[5]
    h = next(p for p in rig.parts if p.group == "haunch")
    qx = sum(x for x, y in h.mask) / len(h.mask)
    ear = (info["hx"] - info["hrx"] * (0.5 if kick else 0.9), info["hy"] + info["hry"] * (0.0 if kick else 0.8))
    limb(rig, "legNH", 78, [(qx + 2.0, 40.0), (qx + 7.0, 37.0), ear], max(lr, 1.7))
    info.update(face="blink", edge=[("haunch",), ("legNH",)])
    return rig, info


def pose_roll(br, kick):
    """On its back, all four paws waving. Drawn the right way up, then flipped by render."""
    rig = Rig(56, 48)
    brx, bry, legl, hrx, hry, lr = dims(br)
    top = 48.0 - min(bry, 7.4) * 2 - min(legl, 9.0)
    ry = min(bry, 7.4)
    cx, cy = min(23.0, 53.4 - SNOUT[br["snout"]][0] - 2 * hrx - brx + 1.0), 48.0 - (48.0 - ry - 0.6) + 0.0
    rig.ellipse("body", "body", 20, cx, cy, brx + 0.4, ry)
    n = min(legl, 9.0)
    lean = 2.0 if kick else -1.0
    for grp, z, x, dx in (("legNF", 60, 0.55, 2.0 + lean), ("legFF", 5, 0.8, 1.0 - lean), ("legNH", 60, -0.6, -1.4 - lean), ("legFH", 5, -0.3, lean)):
        jx = cx + brx * x
        limb(rig, grp, z, [(jx, cy + 1.0), (jx + dx * 0.3 + 1.2, cy + ry + n * 0.35), (jx + dx, cy + ry + n * 0.8)], max(lr, 1.6))
    hx, hy = cx + brx + hrx * 0.62, hry + 0.8
    head_side(rig, br, hx, hy, hrx, hry, z=64)
    sit = [p for p in rig.parts if p.group in ("earN", "earF")]
    if br["ears"] not in HANGING:  # upright ears would go through the floor
        rig.parts = [p for p in rig.parts if p not in sit]
        rig.tube("ear", "earN", 74, [(hx - hrx * 0.5, hy - 1.0), (hx - hrx * 1.1, hy + 1.6)], 2.2, 1.0)
    r0, r1 = TAIL_R.get(br["tail"], (0, 0))
    if r0:
        rig.tube("tail", "tail", 10, [(cx - brx + 1.0, cy - 1.0), (cx - brx - 3.0, cy + (1.6 if kick else -1.0)), (max(cx - brx - 7.0, r1 + 1.6), cy + (3.0 if kick else -0.6))], r0, min(r1, 2.6))
    return rig, dict(hx=hx, hy=hy, hrx=hrx, hry=hry, tongue=True, flip=True, edge=[("legNF",), ("legNH",), ("head", "earN")])


# ----------------------------------------------------------------- coat

def in_white(br, part, g, lx, ly, t):
    w = br["whites"]
    if not w:
        return False
    if g.startswith("leg"):
        return ("paws" in w and t > 0.72) or ("socks" in w and t > 0.40)
    if g == "tail":
        return "tailtip" in w and t > 0.74
    brx = dims(br)[0]
    if g == "head":
        return ("muzzle" in w and (part == "muzzle" or (lx > 1.0 and ly > 1.4))) or \
               ("blaze" in w and lx > hrx_of(br) * 0.62 and ly < 1.0) or \
               ("brows" in w and 1.0 < lx < 3.4 and -4.4 < ly < -2.0)
    if g in ("body", "haunch"):
        return ("bib" in w and lx > brx * 0.62 and ly > -2.0) or ("belly" in w and ly > 2.6) or \
               ("collar" in w and part in ("neck", "ruff"))
    return False


def hrx_of(br):
    return dims(br)[3]


def coat(br, part, g, lx, ly, t, length, x, y):
    """Return (material, tone delta)."""
    k, seed = br["kind"], br["seed"]
    gseed = {"body": 1, "haunch": 1, "head": 2, "tail": 3, "earN": 4, "earF": 4}.get(g, 5)
    leg, ear, trunk = g.startswith("leg"), g.startswith("ear"), g in ("body", "haunch")
    if leg:
        lx, ly = gseed * 3.0, t * 10.0
    qx, qy = math.floor(lx / 2), math.floor(ly / 2)
    brx = dims(br)[0]
    mat, dt = "base", 0

    if k == "tan":
        if leg:
            mat = "a" if t > 0.46 else "base"
        elif g == "head":
            if (part == "muzzle" and ly > 1.6) or (lx > 0 and ly > 2.6) or (1.0 < lx < 3.4 and -4.4 < ly < -2.0):
                mat = "a"
        elif g == "body":
            if lx > brx * 0.72 and 0.4 < ly < 3.6:
                mat = "a"
    elif k == "saddle":
        if trunk:
            if ly < 1.4 and lx < brx * 0.78:
                mat = "dark"
        elif g == "tail":
            mat = "dark" if t < 0.8 else "base"
    elif k == "sable":
        if (trunk and ly < 0.6 and hsh(qx, qy, seed) < 0.42) or (g == "tail" and (t > 0.76 or hsh(qx, qy, seed) < 0.3)):
            mat = "dark"
    elif k == "merle":
        if ear or vnoise(lx * 0.30 + gseed * 13.1, ly * 0.34 + gseed * 7.7, seed) < 0.40:
            mat = "dark"
        if "a" in br["col"] and ((leg and t > 0.40) or (g == "head" and ly > 2.2)):
            mat = "a"
    elif k == "brindle":
        u = t * length * 1.2 if (leg or g == "tail") else lx * 1.0 + ly * 0.5
        if (u + 40) % 6.0 < 2.0:
            mat = "dark"
    elif k == "spots":
        if leg:
            qx, qy = (int(x) // CELL) % 5, int(y) // CELL
        elif g == "tail" or ear:
            qx = int(x) // CELL
        face = g == "head" and lx > 0
        if not face and hsh(qx, qy, seed + gseed) < (0.42 if ear else 0.17):
            mat = "dark"
    elif k == "roan":
        if ear or g == "head":
            mat = "b"
        elif hsh(qx, qy, seed + gseed) < 0.36:
            mat = "dark"
    elif k == "patch":
        if ear or g == "head":
            mat = "a"
        elif trunk and vnoise(lx * 0.20 + gseed * 3.1, ly * 0.22 + 7.7, seed) < 0.44:
            mat = "a"
        elif g == "tail" and t < 0.4:
            mat = "a"
    elif k == "husky":
        if g == "head":
            mat = "white" if lx > -2.5 and ly > 0.6 else "base"
        elif trunk and ly > 1.8:
            mat = "white"
        elif leg and t > 0.3:
            mat = "white"

    if br["fur"] == "curly":
        r = hsh(qx, qy, seed + 31)
        dt = -1 if r < 0.22 else (1 if r > 0.84 else 0)
    elif br["fur"] == "corded":
        dt = -1 if (int(x) // CELL) % 2 else 1 if hsh(int(x) // CELL, int(y) // 6, seed) < 0.4 else 0
    elif br["fur"] == "wire" and hsh(qx, qy, seed + 31) < 0.16:
        dt = -1
    if in_white(br, part, g, lx, ly, t):
        mat = "white"
    if "ears" in br["mask"] and ear:
        mat = "mask_c"
    if "muzzle" in br["mask"] and g == "head" and \
            (part == "muzzle" or (lx > 2.0 and ly > 1.2)):
        mat = "mask_c"
    return mat, dt


# ----------------------------------------------------------------- render

FLUFFY_GROUPS = ("body", "haunch", "tail", "head", "earN")


def render(br, pose):
    if pose in ("sit", "blink", "happy", "shake"):
        rig, info = pose_sit(br, "" if pose == "sit" else pose)
    elif pose in ("sleep", "breath"):
        rig, info = pose_lie(br, "sleep", pose == "breath")
    elif pose in ("lie", "pant"):
        rig, info = pose_lie(br, pose)
    elif pose in ("eat1", "eat2", "paw", "stretch"):
        rig, info = pose_stand(br, pose)
    elif pose[:3] == "run":
        rig, info = pose_run(br, int(pose[3]) - 1)
    elif pose[:3] == "dig":
        rig, info = pose_dig(br, pose == "dig2")
    elif pose == "bark":
        rig, info = pose_walk(br, 1, bark=True)
    elif pose == "stand":
        rig, info = pose_walk(br, 1)
    elif pose == "sniff":
        rig, info = pose_walk(br, 2, sniff=True)
    elif pose == "howl":
        rig, info = pose_howl(br)
    elif pose[:3] == "beg":
        rig, info = pose_beg(br, pose == "beg2")
    elif pose[:7] == "scratch":
        rig, info = pose_scratch(br, pose == "scratch2")
    elif pose[:4] == "roll":
        rig, info = pose_roll(br, pose == "roll2")
    elif pose == "jump":
        rig, info = pose_jump(br)
    else:
        rig, info = pose_walk(br, int(pose[1]) - 1)
    W, H = rig.w, rig.h
    owner = rig.resolve()

    # long fur: break the silhouette into tufts
    if br["fur"] in ("long", "wire", "curly"):
        add = {}
        for y in range(H - 2):
            for x in range(1, W - 1):
                if (x, y) in owner:
                    continue
                nb = [owner.get(p) for p in ((x, y - 1), (x - 1, y), (x + 1, y), (x, y + 1))]
                nb = [p for p in nb if p is not None and p.group in FLUFFY_GROUPS]
                if len(nb) == 1 and hsh(x, y, 77) < (0.34 if br["fur"] == "long" else 0.18):
                    below = owner.get((x, y - 1))
                    add[(x, y)] = below if below in nb else nb[0]
        owner.update(add)

    grp = {xy: p.group for xy, p in owner.items()}
    zof = {xy: p.z for xy, p in owner.items()}
    col = br["col"]
    ramps = {k: ramp(v) for k, v in col.items()}
    for k in ("white", "dark", "a", "b", "mask_c"):
        ramps.setdefault(k, ramps["base"])
    ramps["tummy"] = ramps["white"] if br["whites"] else [mix(c, (0xFF, 0xF6, 0xE4), 0.42) for c in ramps["base"]]
    ramps["inner"] = [mix(INNER_EAR, (0x3A, 0x1E, 0x34), 0.25), INNER_EAR, INNER_EAR]

    img = {}
    for (x, y), p in owner.items():
        g = p.group
        lx, ly, t = p.local(x, y)
        length = getattr(p, "length", 10.0)
        if p.mat:
            mat, dt = p.mat, 0
        else:
            mat, dt = coat(br, p.name, g, lx, ly, t, length, x, y)
        tone = 1
        above, below = grp.get((x, y - 1)), grp.get((x, y + 1))
        right = grp.get((x + 1, y))
        far = g in ("legFF", "legFH", "earF")
        if far:
            tone = 0
        else:
            if below != g:
                tone = 0
            elif g in ("body", "haunch") and grp.get((x, y + 2)) is None:
                tone = 0
            if right is None and tone == 1 and g not in ("earN",):
                tone = 0
            if above is None and g in ("body", "head", "tail", "haunch", "earN") and below == g:
                tone = 2
            # contact shadow under anything drawn in front
            up = owner.get((x, y - 1))
            if up is not None and up.group != g and up.z > p.z and not up.group.startswith("ear"):
                tone = 0
        tone = max(0, min(2, tone + dt))
        c = ramps[mat][tone]
        # separate far limbs from near limbs and body overlap with a dark line
        if far and any(grp.get(q, "").startswith("leg") and not grp.get(q).startswith(("legFF", "legFH"))
                       for q in ((x - 1, y), (x + 1, y), (x, y - 1))):
            c = OUTLINE
        if g.startswith(("legN", "legF")) and not far:
            # outline the near leg where it crosses the body so it reads as a limb
            if any(grp.get(q) in ("body",) for q in ((x - 1, y), (x + 1, y))) and t > 0.2 and p.name == "leg":
                c = ramps[mat][0]
        if g == "tail" and above is not None and above != g:
            c = ramps[mat][0] if above == "head" else OUTLINE
        img[(x, y)] = c

    # collapse to the app-wide 2px pixel grid, then finish by hand at that size
    CW, CH = W // CELL, H // CELL
    cells = {}
    for cy in range(CH):
        for cx in range(CW):
            got = [img[q] for q in ((cx * CELL + i, cy * CELL + j) for j in range(CELL) for i in range(CELL)) if q in img]
            if len(got) < 2:
                continue
            body = [c for c in got if c != OUTLINE] or got
            cells[(cx, cy)] = max(body, key=lambda c: (body.count(c), -sum(c)))
    # drop lone cells that would read as dirt
    for q in list(cells):
        if not any((q[0] + i, q[1] + j) in cells for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            del cells[q]
    if br["fur"] == "short":  # no one-cell notches or bumps along the back
        def own(q):
            return grp.get((q[0] * CELL, q[1] * CELL)) or grp.get((q[0] * CELL + 1, q[1] * CELL + 1))
        for x, y in [(x, y - 1) for x, y in cells if (x, y - 1) not in cells and own((x, y)) == "body"]:
            if (x - 1, y) in cells and (x + 1, y) in cells:
                cells[(x, y)] = cells[(x, y + 1)]
        for x, y in list(cells):
            if own((x, y)) == "body" and not any(q in cells for q in ((x - 1, y), (x + 1, y), (x, y - 1))):
                del cells[(x, y)]
    if br["tail"] in ("curl", "curlthin", "plume"):  # lift the curl off the back
        tail = {q for q in cells if sum(grp.get((q[0] * CELL + i, q[1] * CELL + j)) == "tail" for j in range(CELL) for i in range(CELL)) >= 2}
        for x, y in list(cells):
            if (x, y) not in tail and any(q in tail for q in ((x + 1, y), (x - 1, y), (x, y - 1))):
                cells[(x, y)] = mix(cells[(x, y)], OUTLINE, 0.5)
    if br["ears"] in HANGING:  # a soft rim lifts a hanging ear off the cheek
        ear = {q for q in cells if sum(grp.get((q[0] * CELL + i, q[1] * CELL + j)) == "earN" for j in range(CELL) for i in range(CELL)) >= 2}
        for x, y in list(cells):
            if (x, y) not in ear and any(q in ear for q in ((x + 1, y), (x - 1, y), (x, y - 1))):
                cells[(x, y)] = mix(cells[(x, y)], OUTLINE, 0.34)
    for groups in info.get("edge", ()):
        inside = set()
        for q in cells:
            own = [grp.get((q[0] * CELL + i, q[1] * CELL + j)) for j in range(CELL) for i in range(CELL)]
            if sum(g in groups for g in own) >= 2:
                inside.add(q)
        for x, y in list(cells):
            if (x, y) not in inside and any(q in inside for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))):
                cells[(x, y)] = mix(cells[(x, y)], OUTLINE, 0.62)
    details(br, info, cells, owner)

    out = {}
    for (x, y) in list(cells):
        for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if q not in cells and 0 <= q[0] < CW and 0 <= q[1] < CH:
                out.setdefault(q, []).append(cells[(x, y)])
        if x in (0, CW - 1) or y == 0:
            out.setdefault((x, y), []).append(cells[(x, y)])
    for q, near in out.items():
        out[q] = mix(min(near, key=sum), INK, 0.76)
    cells.update(out)

    im = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
    for q, c in cells.items():
        im.putpixel(q, c + (255,))
    if info.get("flip"):
        im = im.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    low = im.getchannel("A").getbbox()[3]
    if low < CH and pose not in ("jump", "run3"):  # paws stay on the ground line
        im = ImageChops.offset(im, 0, CH - low)
    return im


def put(img, x, y, c):
    if (x, y) in img:
        img[(x, y)] = c


def details(br, info, img, owner):
    """Eyes, nose, mouth and tongue, placed in 2px cells."""
    face = info.get("face", "")
    hx, hy, hrx = info["hx"] / CELL, info["hy"] / CELL, info["hrx"] / CELL
    eye, mop, tongue = br["eye"], "mop" in br["extra"], "tongue" in br["extra"]
    snout = [(x // CELL, y // CELL) for (x, y), p in owner.items() if p.name == "muzzle" and (x // CELL, y // CELL) in img]
    nose = max(x for x, y in snout)
    ny = min(y for x, y in snout if x == nose)
    if info.get("howl"):
        nose, ny = max(snout, key=lambda q: (q[0] - q[1] * 1.6))
        put(img, nose, ny, NOSE)
        put(img, nose + 1, ny + 2, TONGUE)
    else:
        put(img, nose, ny, NOSE)
    if info.get("bark"):  # the jaw drops one cell
        low = max(y for x, y in snout if x == nose - 1)
        jaw = img.get((nose - 2, low), img[(nose - 1, low)])
        img[(nose - 1, low)] = img[(nose - 2, low)] = TONGUE
        for x in range(nose - 3, nose - 1):
            img[(x, low + 1)] = jaw
    if not info.get("howl") and br["snout"] != "flat" and (nose - 1, ny - 1) not in img:
        put(img, nose - 1, ny, NOSE)
    if (tongue or info.get("tongue")) and not face:
        low = max(y for x, y in snout if x == nose - 1)
        img[(nose - 1, low)] = TONGUE
    if mop:
        return
    ex, ey = int(round(hx + hrx * 0.22)), int(round(hy)) - 1
    if face:
        put(img, ex, ey + 1, OUTLINE)
        put(img, ex + 1, ey + 1, OUTLINE)
        return
    pale = sum(img.get((ex, ey), (0, 0, 0))) > 560  # a white glint would vanish on a light face
    put(img, ex, ey, OUTLINE if pale else (0xFF, 0xFF, 0xFF))
    put(img, ex, ey + 1, eye)
    put(img, ex + 1, ey, OUTLINE)
    put(img, ex + 1, ey + 1, OUTLINE)


# ----------------------------------------------------------------- main

# cell order in the sheet
SHEET = ["sit", "blink", "happy", "shake",
         "w1", "w2", "w3", "jump",
         "sleep", "breath", "lie", "pant",
         "eat1", "eat2", "paw", "stretch",
         "run1", "run2", "run3", "run4",
         "dig1", "dig2", "bark", "howl",
         "beg1", "beg2", "scratch1", "scratch2",
         "roll1", "roll2", "sniff", "stand"]
COLS, CELL_W, CELL_H = 4, 28, 24


def sheet_of(br):
    out = Image.new("RGBA", (COLS * CELL_W, len(SHEET) // COLS * CELL_H), (0, 0, 0, 0))
    for n, pose in enumerate(SHEET):
        im = render(br, pose)
        out.paste(im, ((n % COLS) * CELL_W + (CELL_W - im.width) // 2, (n // COLS) * CELL_H))
    return out


def indexed(im):
    """Lossless indexed PNG: every colour is kept."""
    data = list(im.get_flattened_data() if hasattr(im, "get_flattened_data") else im.getdata())
    pal = [(0, 0, 0)] + sorted({c[:3] for c in data if c[3]})
    assert len(pal) <= 256
    out = Image.new("P", im.size, 0)
    out.putpalette([v for c in pal for v in c] + [0] * (768 - 3 * len(pal)))
    idx = {c: i for i, c in enumerate(pal)}
    idx[(0, 0, 0)] = idx.get((0, 0, 0), 0)
    out.putdata([idx[c[:3]] if c[3] else 0 for c in data])
    return out


def job(args):
    i, outdir = args
    im = sheet_of(DOGS[i])
    indexed(im).save(os.path.join(outdir, "dog_%03d.png" % i), transparency=0)
    return i


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    outdir = os.path.normpath(os.path.join(here, "..", "..", "resources", "drawables", "dogs"))
    args = sys.argv[1:]
    only = range(len(DOGS))
    if "--only" in args:
        only = [int(v) for v in args[args.index("--only") + 1].split(",")]
    if "--out" in args:
        outdir = args[args.index("--out") + 1]
    os.makedirs(outdir, exist_ok=True)
    with ProcessPoolExecutor(max_workers=8) as pool:
        list(pool.map(job, [(i, outdir) for i in only], chunksize=4))
    if "--sheet" in args:
        z = 4
        sh = Image.new("RGB", (len(SHEET) * CELL_W * z, CELL_H * z * len(only)), (0x6A, 0x58, 0x50))
        d = ImageDraw.Draw(sh)
        for r, i in enumerate(only):
            im = Image.open(os.path.join(outdir, "dog_%03d.png" % i)).convert("RGBA")
            for n in range(len(SHEET)):
                x, y = (n % COLS) * CELL_W, (n // COLS) * CELL_H
                c = im.crop((x, y, x + CELL_W, y + CELL_H)).resize((CELL_W * z, CELL_H * z), Image.NEAREST)
                sh.paste(c, (n * CELL_W * z, r * CELL_H * z), c)
            d.text((4, r * CELL_H * z + 2), "%d %s" % (i, DOGS[i]["name"]), fill=(255, 255, 255))
        sh.save(args[args.index("--sheet") + 1])


if __name__ == "__main__":
    main()
