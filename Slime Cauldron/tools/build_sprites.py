#!/usr/bin/env python3
"""Sumber tunggal sprite Slime Cauldron.

Edit seni piksel di file ini, lalu jalankan:  python3 tools/build_sprites.py
Keluaran: resources/jsonData/*.json (dipakai jam) dan docs/img/*.png (pratinjau katalog).

Semua komponen hidup di kanvas logis 32x32, dasar slime di baris 31, sumbu tengah di antara
kolom 15 dan 16. Tiap kotak dikemas 24 bit: x5 | y5 | (w-1)5 | (h-1)5 | warna4.
"""
import itertools
import json
import pathlib

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
N, CX, BASE = 32, 16, 31

# ------------------------------------------------------------------ 6 bentuk (setengah lebar per baris)
SHAPES = ["Classic Blob", "Flat Mochi", "Cat-Eared", "Tall Pudgy", "Star-Base", "Jelly Cube"]


def sym(widths):
    return [[(-w, w - 1)] for w in widths]


def legs(rows):
    """(setengah lebar, setengah celah) -> dua kaki."""
    return [[(-w, w - 1)] if g == 0 else [(-w, -g - 1), (g, w - 1)] for w, g in rows]


def ears(rows):
    return [[(a, b), (-b - 1, -a - 1)] for a, b in rows]


BODY = [
    # 0 Classic Blob
    (sym([4, 6, 8, 9, 9, 10, 10, 10, 11, 11, 11, 11, 11, 11, 11, 10, 9]),
     sym([5, 8, 9, 10, 11, 11, 12, 12, 12, 12, 12, 12, 12, 11, 10])),
    # 1 Flat Mochi
    (sym([7, 10, 12, 13, 14, 14, 14, 14, 14, 14, 13, 11]),
     sym([8, 12, 13, 14, 15, 15, 15, 15, 14, 12])),
    # 2 Cat-Eared
    (ears([(-9, -9), (-10, -8), (-10, -7), (-10, -6)]) + sym([10, 10, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 10, 9]),
     ears([(-10, -10), (-11, -9), (-11, -7)]) + sym([11, 11, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 11, 10])),
    # 3 Tall Pudgy
    (sym([4, 6, 7, 8, 8, 8, 8, 8, 8, 8, 9, 9, 9, 9, 9, 9, 9, 9, 9, 8, 7]),
     sym([5, 7, 8, 9, 9, 9, 9, 9, 9, 10, 10, 10, 10, 10, 10, 10, 10, 9, 8])),
    # 4 Star-Base
    (sym([4, 6, 7, 8, 8, 8, 9, 10]) + sym([15, 15, 14, 12, 11, 10]) + legs([(11, 0), (12, 1), (12, 3), (12, 5)]),
     sym([5, 7, 8, 9, 9, 10, 11]) + sym([16, 16, 14, 12, 11]) + legs([(12, 0), (13, 2), (13, 5)])),
    # 5 Jelly Cube
    (sym([9, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 9]),
     sym([10, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 10])),
]

# Per bentuk, per frame: kepala(x,y) = titik duduk topping, mata(x,y) = pojok kiri-atas wajah 14x6,
# sayap(x,y) = pojok kiri-atas sayap kiri (kanan dicerminkan), lalu slot pola A 4x4 dan B 2x2.
ANCHOR = [
    dict(head=[(16, 15), (16, 17)], eyes=[(9, 20), (9, 21)], wing=[(1, 14), (0, 16)],
         a=[[(8, 26), (20, 26)], [(7, 26), (21, 26)]], b=[[(14, 28), (17, 17), (13, 17)], [(14, 28), (18, 19), (12, 19)]]),
    dict(head=[(16, 20), (16, 21)], eyes=[(9, 22), (9, 23)], wing=[(1, 15), (0, 16)],
         a=[[(4, 24), (24, 24)], [(3, 25), (25, 25)]], b=[[(11, 29), (15, 29), (19, 29)], [(10, 29), (15, 29), (20, 29)]]),
    dict(head=[(16, 17), (16, 18)], eyes=[(9, 20), (9, 21)], wing=[(0, 15), (0, 17)],
         a=[[(8, 26), (20, 26)], [(7, 26), (21, 26)]], b=[[(14, 28), (17, 18), (13, 18)], [(14, 28), (18, 19), (12, 19)]]),
    dict(head=[(16, 11), (16, 13)], eyes=[(9, 15), (9, 17)], wing=[(2, 12), (1, 14)],
         a=[[(9, 23), (18, 25)], [(8, 24), (20, 25)]], b=[[(14, 28), (15, 23), (15, 13)], [(14, 28), (15, 24), (15, 15)]]),
    dict(head=[(16, 14), (16, 16)], eyes=[(9, 18), (9, 19)], wing=[(2, 11), (1, 13)],
         a=[[(9, 25), (19, 25)], [(8, 26), (20, 26)]], b=[[(5, 23), (25, 23), (15, 25)], [(5, 24), (25, 24), (15, 26)]]),
    dict(head=[(16, 14), (16, 16)], eyes=[(9, 19), (9, 20)], wing=[(0, 14), (0, 16)],
         a=[[(8, 25), (20, 25)], [(7, 26), (21, 26)]], b=[[(15, 27), (19, 16), (22, 16)], [(15, 28), (19, 18), (22, 18)]]),
]

# ------------------------------------------------------------------ 12 elemen
# palet: outline, shade, main, light, specular | pola 1..5 | wajah, pipi, kilau mata
ELEMENTS = [
    ("Water",  "154A8C 1E7FD0 3DB8F5 8FE4FF FFFFFF", "D9F7FF FFFFFF", "0F2440 2F95DC FFFFFF"),
    ("Fire",   "8A240A DB4A10 FF7D1C FFB64A FFF3B0", "FFE75C C92A0A", "4A0F04 E8420F FFFFFF"),
    ("Matcha", "35591A 64932F 98C64E C9E68C F6FFDC", "3F6E1C DFF2B4", "1F330D 6FA035 FFFFFF"),
    ("Berry",  "6B1242 B8266E EE4E97 FF96C5 FFE6F1", "8F1650 FFC7E0", "3D0824 C92C78 FFFFFF"),
    ("Galaxy", "3A2C94 2B1E70 4D38AE 7F63E6 EBE2FF", "FFE680 FFFFFF", "FFFFFF 9A6BFF 2B1E70"),
    ("Honey",  "85500A D48E14 F9BD2C FFE070 FFF9DB", "B56A08 FFF0A8", "4A2A04 E89A1A FFFFFF"),
    ("Ice",    "4A93B3 8FD3EA C5F2FC EAFDFF FFFFFF", "5FAECF FFFFFF", "1C4456 86C9E6 FFFFFF"),
    ("Coffee", "4F2F1A 5F3B22 8C5C38 BC8659 F3DFC4", "F3E2C6 DDBB90", "FFF1DC B06B45 4F2F1A"),
    ("Sakura", "B34F74 F08FB2 FFBFD5 FFE2EC FFFFFF", "E4588A FFF2F6", "5C1F36 F27FA8 FFFFFF"),
    ("Ghost",  "8087AD C6CBE2 EFF1FB FFFFFF FFFFFF", "A4ABCF D3D7EC", "343954 C9BEE8 FFFFFF"),
    ("Lava",   "B32A17 2A181D 4B2A2F 7C3C37 FFC68E", "FF4A20 FFB02E", "FFE08A C2391F 2A181D"),
    ("Prism",  "6A58A0 AD90E4 DCCBFF F5EEFF FFFFFF", "FF6B6B FFC145 6FDD62 45BDF5 B06CFF", "33245C C79BFF FFFFFF"),
]

# (A 4x4, B 2x2); angka = indeks warna pola
STAMPS = [
    (".11.|12.1|1..1|.11.", "12|11"),   # gelembung
    (".2..|.22.|2112|.11.", "1.|21"),   # bara
    ("..11|.121|1211|11..", ".1|11"),   # daun
    ("11..|11..|..11|..11", "11|11"),   # bintik
    (".1..|111.|.1.2|2...", "2.|.."),   # bintang kelip
    (".1..|.1..|121.|111.", "1.|1."),   # tetesan
    ("1..1|.22.|.22.|1..1", "21|12"),   # kristal
    (".11.|1111|2112|.22.", "11|12"),   # buih
    ("1.1.|111.|121.|.1..", "11|.1"),   # kelopak
    (".11.|1..1|..1.|.1..", "11|.."),   # sapuan lembut
    ("1...|.12.|..1.|.1.2", "1.|.1"),   # retakan
    ("1234|2345|3451|4512", "13|54"),   # pelangi
]

# ------------------------------------------------------------------ 12 topping
# jangkar: head = duduk di kepala, eyes = di mata, wing = kiri + cermin, dx/dy = geser dari jangkar
TOPPINGS = [
    ("Plain", "head", 0, 0, {}, []),
    ("Sprout", "head", 0, 1, dict(G="2C7A1E", L="7FDB45", W="D2FFAE", D="3F9A2A"), [
        ".GGG..GGG.", "GLLLGGLLLG", "GLWLGGLWLG", ".GLLGGLLG.", "..GGDDGG..", "....DD....", "....DD...."]),
    ("Yuzu", "head", 0, 1, dict(O="A85E00", Y="FFC531", S="F09A14", W="FFF4C2", D="2C7A1E", L="7FD040"), [
        "....DLL.", "...DLLD.", "..OOOO..", ".OYYYYO.", "OYWWYYYO", "OYWYYYSO", "OYYYYSSO", ".OSSSSO.", "..OOOO.."]),
    ("Latte Foam", "head", 0, 2, dict(W="C9A47C", F="FFF8EC", C="B8733A"), [
        "....WWWWWW....", "..WWFFFFFFWW..", ".WFFFCFFCFFFW.", "WFFFFCCCCFFFFW", "WFFFFFCCFFFFFW", "WFWWFFFFFFWWFW", ".W..WWWWWW..W."]),
    ("Gold Crown", "head", 0, 1, dict(K="7D5200", G="FFD23F", R="FF3B5C", W="FFF8C4"), [
        "K....KK....K", "KK..KGGK..KK", "KGK.KGGK.KGK", "KGGKGWWGKGGK", "KGGGGRRGGGGK", "KGWGGRRGGWGK", "KKKKKKKKKKKK"]),
    ("Witch Hat", "head", 0, 2, dict(P="35206B", V="7A4BDB", L="A880FF", Y="FFC83D"), [
        ".........PPP....", ".......PPVVP....", "......PLVVP.....", "......PLVVP.....", ".....PLVVVVP....",
        ".....PLVVVVP....", "....PYYYYYYYP...", ".PPPPYYYYYYYPPP.", "PLVVVVVVVVVVVVVP", ".PPPPPPPPPPPPPP."]),
    ("Sakura Bloom", "head", 6, 2, dict(P="CC3F79", L="FFC9DD", Y="FFE16B"), [
        "...PPP...", "..PLLLP..", "PPPLLLPPP", "PLLPYPLLP", "PLLYYYLLP", ".PLPYPLP.", ".PLLPLLP.", "PLLLPLLLP", ".PPP.PPP."]),
    ("Mini Mushroom", "head", 0, 1, dict(K="7A1420", R="F0393F", W="FFFFFF", C="F7E6CB", D="C9A884"), [
        "...KKKK...", ".KKRRRRKK.", "KRWWRRRRRK", "KRWWRRWWRK", "KRRRRRWWRK", ".KKKKKKKK.", "...DCCD...", "...DCCD...", "...DDDD..."]),
    ("Red Bow", "head", 0, 2, dict(K="7A0F1E", R="FF3348", W="FF9FAA"), [
        ".KK......KK.", "KRRK....KRRK", "KRWRKKKKRWRK", "KRRRKRRKRRRK", "KRRRKKKKRRRK", "KRRK....KRRK", ".KK......KK."]),
    ("Shades", "eyes", 0, 0, dict(K="08080D", B="2A2A48", W="B9C8FF"), [
        "KKKKKKKKKKKKKK", "KBWBBKKKKBWBBK", "KWBBBK..KWBBBK", ".KKKK....KKKK."]),
    ("Tiny Wings", "wing", 0, 0, dict(K="8297D6", W="FFFFFF", S="CFDBFF"), [
        ".KK....", "KWWKK..", "KWWWWK.", ".KWWWWK", ".KWSWWK", "..KSSWK", "...KKK."]),
    ("Angel Halo", "head", 0, -2, dict(O="B88400", Y="FFD84A", L="FFF9CF"), [
        "..OOOOOOOO..", "OOYLLYYYYYOO", "OYYO....OYYO", "OOYYYYYYYYOO", "..OOOOOOOO.."]),
]

# ------------------------------------------------------------------ 4 ekspresi (14x6; F wajah, W kilau mata, C pipi, T lidah, B air liur)
EXPRESSIONS = ["Happy", "Sleepy", "Wink", "Surprised"]
FACES = [
    ["..WF......WF..", "..FF......FF..", "..FF......FF..", "CC..........CC", "....F....F....", ".....FFFF....."],
    ["..............", ".F..F....F..F.", "..FF......FF..", "CC..........CC", ".....FFFF.....", "........B....."],
    ["..WF..........", "..FF.....FFF..", "..FF....F...F.", "CC..........CC", "....FFFFFF....", ".......TT....."],
    [".FFF......FFF.", ".FWF......FWF.", ".FFF......FFF.", "CC....FF....CC", ".....F..F.....", "......FF......"],
]
FACE_FIXED = dict(T="FF5C7A", B="8FE4FF")


# ------------------------------------------------------------------ ikon UI
ICONS = [
    ("coin", dict(O="9A5E00", Y="FFC83D", W="FFF3C0", S="E08F12"), [
        "..OOOOO..", ".OYYYYYO.", "OYWYYYYSO", "OYWYOYYSO", "OYYYOYYSO", "OYYYOYYSO", "OYYYYYYSO", ".OSSSSSO.", "..OOOOO.."]),
    ("flask", dict(K="8FA0D8", W="263052", P="FF5FA2", L="FFC1DB"), [
        "..KKKKK..", "...KWK...", "...KWK...", "..KWWWK..", ".KWWWWWK.", "KPPPPPPPK", "KPPLPPLPK", "KPPPPPPPK", ".KKKKKKK."]),
    ("charm", dict(K="1E5B24", G="4FD05A", L="C6FFB8", S="2F8A38"), [
        "..KKK.KKK...", ".KGGGKGGGK..", ".KGLGKGLGK..", ".KGGGGGGGK..", "..KKGGGKK...", ".KGGGGGGGK..", ".KGLGKGLGK..",
        ".KGGGKGGGK..", "..KKKSKKK...", ".....SS.....", "......SS....", ".......SS..."]),
    ("star", dict(Y="FFE16B"), ["...Y...", "...Y...", "YYYYYYY", ".YYYYY.", "..YYY..", ".YY.YY.", ".Y...Y."]),
    ("check", dict(G="7CF06A"), [".......G", "......GG", "G....GG.", "GG..GG..", ".GGGG...", "..GG...."]),
]
POT = dict(K="14151D", D="2A2D3B", M="434860", L="6E7694", R="8C95B8", G="3DB8F5", W="D9F7FF")
POT_ART = [
    "..RRRRRRRRRRRRRRRRRRRRRRRRRRR..", ".RLLLLLLLLLLLLLLLLLLLLLLLLLLLR.", "RLKKKKKKKKKKKKKKKKKKKKKKKKKKKLR", "RLLLLLLLLLLLLLLLLLLLLLLLLLLLLLR",
    ".DMMMMMMMMMMMMMMMMMMMMMMMMMMMD.", "..DMLLMMMMMMMMMMMMMMMMMMMMMMD..", ".DMLLMMMMMMMMMMMMMMMMMMMMMMDDD.", ".DMLLMMMMMMMMMMMMMMMMMMMMMDDDD.",
    ".DMLMMMMMMMMMMMMMMMMMMMMMMDDDD.", ".DMMMMMMMMMMMMMMMMMMMMMMMDDDDD.", "..DMMMMMMMMMMMMMMMMMMMMMDDDDD..", "...DDMMMMMMMMMMMMMMMMMDDDDDD...",
    "....DDDDDDDDDDDDDDDDDDDDDDD....", "...DDD...................DDD...", "...DD.....................DD...",
]


# ------------------------------------------------------------------ pengolah
def hexs(s):
    return [int(c, 16) for c in s.split()]


def pack(x, y, w, h, c):
    assert 0 <= x < 32 and 0 <= y < 32 and 1 <= w <= 32 and 1 <= h <= 32 and 0 <= c < 16, (x, y, w, h, c)
    return x | y << 5 | (w - 1) << 10 | (h - 1) << 15 | c << 20


def layered(grid, order):
    """Pecah grid jadi kotak; lapisan bawah boleh menutup piksel yang nanti ditimpa."""
    out = []
    h, w = len(grid), len(grid[0])
    for i, c in enumerate(order):
        later = set(order[i:])
        runs = {}
        for y in range(h):
            x = 0
            while x < w:
                if grid[y][x] in later:
                    x0 = x
                    while x < w and grid[y][x] in later:
                        x += 1
                    hit = [k for k in range(x0, x) if grid[y][k] == c]
                    if hit:
                        # pangkas ujung yang tidak perlu
                        runs.setdefault(y, []).append((hit[0], hit[-1]))
                else:
                    x += 1
        done = set()
        for y in sorted(runs):
            for r in runs[y]:
                if (y, r) in done:
                    continue
                y1 = y
                while r in runs.get(y1 + 1, []):
                    y1 += 1
                    done.add((y1, r))
                out.append((r[0], y, r[1] - r[0] + 1, y1 - y + 1, c))
    return out


def best(grid):
    if not grid:
        return []
    cols = sorted({c for row in grid for c in row if c is not None})
    return min((layered(grid, p) for p in itertools.permutations(cols)), key=len, default=[])


def body_grid(shape, frame):
    rows = BODY[shape][frame]
    top = BASE - len(rows) + 1
    mask = [[False] * N for _ in range(N)]
    for i, spans in enumerate(rows):
        for a, b in spans:
            for x in range(CX + a, CX + b + 1):
                mask[top + i][x] = True
    at = lambda m, x, y: 0 <= x < N and 0 <= y < N and m[y][x]
    inner = [[mask[y][x] and all(at(mask, x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
              for x in range(N)] for y in range(N)]
    # baris paling bawah selalu outline
    g = [[None] * N for _ in range(N)]
    for y in range(N):
        for x in range(N):
            if not mask[y][x]:
                continue
            if not inner[y][x]:
                g[y][x] = 0
            elif not (at(inner, x + 2, y + 2) and at(inner, x + 1, y + 1)):
                g[y][x] = 1
            elif not at(inner, x - 1, y - 1):
                g[y][x] = 3
            else:
                g[y][x] = 2
    # specular jeli: 3x2 + 1 titik di kiri atas badan
    hy = ANCHOR[shape]["head"][frame][1]
    row = next(y for y in range(hy + 1, N) if sum(inner[y]) >= 8)
    xs = [x for x in range(N) if inner[row + 1][x]]
    sx = xs[0] + (2 if shape != 3 else 1)
    for dx, dy in ((0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (0, 2)):
        if at(inner, sx + dx, row + dy):
            g[row + dy][sx + dx] = 4
    return g, inner, mask


def art(rows, pal):
    keys = list(pal)
    w = max(map(len, rows), default=0)
    return [[None if ch == "." else keys.index(ch) for ch in r.ljust(w, ".")] for r in rows]


def build():
    data, errors = {}, []
    bodies, inners = [], []
    for s in range(len(SHAPES)):
        fr = [body_grid(s, f) for f in (0, 1)]
        bodies.append([[pack(*r) for r in layered(g, [0, 2, 1, 3, 4])] for g, _, _ in fr])
        inners.append([i for _, i, _ in fr])
        for f, (g, inner, mask) in enumerate(fr):
            ex, ey = ANCHOR[s]["eyes"][f]
            face = {(ex + x, ey + y) for e in FACES for y, r in enumerate(e) for x, ch in enumerate(r) if ch != "."}
            for x, y in face:
                if not inner[y][x]:
                    errors.append(f"wajah keluar badan: {SHAPES[s]} f{f} ({x},{y})")
            for kind, size in (("a", 4), ("b", 2)):
                for (sx, sy) in ANCHOR[s][kind][f]:
                    for e, st in enumerate(STAMPS):
                        for y, r in enumerate(st[0 if kind == "a" else 1].split("|")):
                            for x, ch in enumerate(r):
                                if ch == ".":
                                    continue
                                p = (sx + x, sy + y)
                                if not inner[p[1]][p[0]]:
                                    errors.append(f"pola keluar badan: {SHAPES[s]} f{f} slot {kind}{(sx, sy)} elemen {ELEMENTS[e][0]} {p}")
                                if p in face:
                                    errors.append(f"pola menimpa wajah: {SHAPES[s]} f{f} slot {kind}{(sx, sy)} elemen {ELEMENTS[e][0]} {p}")
    data["bodies"] = bodies
    data["anchors"] = [[[*ANCHOR[s]["head"][f], *ANCHOR[s]["eyes"][f], *ANCHOR[s]["wing"][f]] for f in (0, 1)] for s in range(len(SHAPES))]
    data["slots"] = [[[x | y << 5 for x, y in ANCHOR[s]["a"][f]] + [x | y << 5 | 1 << 10 for x, y in ANCHOR[s]["b"][f]]
                      for f in (0, 1)] for s in range(len(SHAPES))]

    def stamp(txt):
        g = [[None if c == "." else int(c) - 1 for c in r] for r in txt.split("|")]
        return [pack(*r) for r in best(g)]
    data["stamps"] = [[stamp(a), stamp(b)] for a, b in STAMPS]
    data["palettes"] = [hexs(p) + hexs(f) + hexs(q) for _, p, q, f in ELEMENTS]   # 0-4 badan, 5 wajah, 6 pipi, 7 kilau mata, 8.. pola

    kinds = {"head": 0, "eyes": 1, "wing": 2}
    tops = []
    for name, kind, dx, dy, pal, rows in TOPPINGS:
        g = art(rows, pal)
        w, h = (len(g[0]), len(g)) if g else (0, 0)
        ox, oy = {"head": (-(w // 2) + dx, -h + dy), "eyes": (dx, dy), "wing": (dx, dy)}[kind]
        tops.append([kinds[kind], ox, oy, w, [int(c, 16) for c in pal.values()], [pack(*r) for r in best(g)], h])
        for s in range(len(SHAPES)):
            for f in (0, 1):
                a = data["anchors"][s][f]
                ax, ay = a[kinds[kind] * 2], a[kinds[kind] * 2 + 1]
                hop = 2 if f == 0 else 0
                if g and (ax + ox < 0 or ax + ox + w > N or ay + oy - hop < 0 or ay + oy + h > N):
                    errors.append(f"topping keluar kotak: {name} di {SHAPES[s]} f{f} x={ax + ox}..{ax + ox + w - 1} y={ay + oy - hop}..{ay + oy + h - 1}")
                if kind != "eyes":
                    ex, ey = a[2], a[3]
                    face = {(ex + x, ey + y) for e in FACES for y, r in enumerate(e) for x, ch in enumerate(r) if ch != "."}
                    hit = {(ax + ox + x, ay + oy + y) for y, r in enumerate(g) for x, c in enumerate(r) if c is not None}
                    if kind == "wing":
                        hit |= {(N - 1 - x, y) for x, y in hit}
                    if hit & face:
                        errors.append(f"topping menimpa wajah: {name} di {SHAPES[s]} f{f} {sorted(hit & face)[:4]}")
    data["toppings"] = tops

    data["icons"] = [[len(rows[0]), len(rows), [int(c, 16) for c in pal.values()], [pack(*r) for r in best(art(rows, pal))]]
                     for _, pal, rows in ICONS]
    fk = "FCWTB"
    data["faces"] = [[pack(*r) for r in best([[None if c == "." else fk.index(c) for c in row] for row in f])] for f in FACES]
    data["faceColors"] = [int(FACE_FIXED[k], 16) for k in "TB"]
    return data, errors


# ------------------------------------------------------------------ pratinjau (memakai data yang sama dengan jam)
STEPS = [(0, 0), (1, 0), (0, 0), (0, 2)]
SPARK = [[(3, 8), (27, 13), (5, 25)], [(26, 6), (2, 17), (28, 24)], [(4, 11), (28, 18), (7, 4)], [(25, 9), (3, 21), (29, 27)]]


def slime(d, e, s, t, x, shiny=False, step=0):
    im = Image.new("RGBA", (N, N))
    px = ImageDraw.Draw(im)
    f, hop = STEPS[step]
    pal = list(d["palettes"][e])
    if shiny:
        pal[0], pal[3] = 0xFFC93C, 0xFFF6C8

    def rects(rs, ox, oy, cols, mirror=0):
        for r in rs:
            rx, ry, w, h, c = r & 31, r >> 5 & 31, (r >> 10 & 31) + 1, (r >> 15 & 31) + 1, r >> 20 & 15
            if mirror:
                rx = mirror - rx - w
            c = cols[c]
            px.rectangle([ox + rx, oy + ry, ox + rx + w - 1, oy + ry + h - 1], fill=(c >> 16, c >> 8 & 255, c & 255, 255))
    a = d["anchors"][s][f]
    rects(d["bodies"][s][f], 0, -hop, pal)
    for sl in d["slots"][s][f]:
        rects(d["stamps"][e][sl >> 10], sl & 31, (sl >> 5 & 31) - hop, pal[8:])
    rects(d["faces"][x], a[2], a[3] - hop, pal[5:8] + d["faceColors"])
    kind, ox, oy, w, cols, rs, _ = d["toppings"][t]
    ax, ay = a[kind * 2], a[kind * 2 + 1] - hop
    rects(rs, ax + ox, ay + oy, cols)
    if kind == 2:
        rects(rs, N - ax - w, ay + oy, cols, mirror=w)
    if shiny:
        for i, (sx, sy) in enumerate(SPARK[step]):
            col = (255, 255, 255, 255) if i % 2 else (255, 233, 130, 255)
            px.line([sx - 1, sy, sx + 1, sy], fill=col)
            px.line([sx, sy - 1, sx, sy + 1], fill=col)
    return im


def launcher(d, path, scale=2, size=35):
    """Slime Water + kecambah melompat dari kuali."""
    im = Image.new("RGBA", (size, size))
    sl = slime(d, 0, 0, 1, 0)
    pot = Image.new("RGBA", (31, len(POT_ART)))
    for y, r in enumerate(POT_ART):
        for x, ch in enumerate(r):
            if ch != ".":
                c = int(POT[ch], 16)
                pot.putpixel((x, y), (c >> 16, c >> 8 & 255, c & 255, 255))
    im.paste(sl, (2, -8), sl)
    im.paste(pot, (2, 20), pot)
    im.resize((size * scale, size * scale), Image.NEAREST).save(path)


def sheet(cells, cols, path, scale=3, pad=6, bg=(14, 12, 22)):
    w = N * scale + pad
    rows = -(-len(cells) // cols)
    im = Image.new("RGB", (cols * w + pad, rows * w + pad), bg)
    for i, c in enumerate(cells):
        c = c.resize((N * scale, N * scale), Image.NEAREST)
        im.paste(c, (pad + i % cols * w, pad + i // cols * w), c)
    im.save(path)


if __name__ == "__main__":
    data, errors = build()
    for e in errors[:40]:
        print("GALAT", e)
    if errors:
        print(len(errors), "galat")
    out = ROOT / "resources/jsonData"
    out.mkdir(parents=True, exist_ok=True)
    img = ROOT / "docs/img"
    img.mkdir(parents=True, exist_ok=True)
    for k, v in data.items():
        (out / f"{k}.json").write_text(json.dumps(v, separators=(",", ":")) + "\n")
    n = lambda x: 1 if isinstance(x, int) else sum(map(n, x))
    print({k: n(v) for k, v in data.items()}, "total angka:", sum(n(v) for v in data.values()))
    (ROOT / "resources/drawables").mkdir(parents=True, exist_ok=True)
    launcher(data, ROOT / "resources/drawables/launcher_icon.png")
    sheet([slime(data, s * 2 % 12, s, 0, 0, step=st) for st in (0, 1) for s in range(6)], 6, img / "bentuk.png", 5)
    sheet([slime(data, e, 0, 0, 0) for e in range(12)] + [slime(data, e, 5, 0, 0) for e in range(12)], 6, img / "elemen.png", 4)
    sheet([slime(data, 0 if t != 9 else 4, s, t, 0) for s in range(6) for t in range(12)], 12, img / "topping.png", 3)
    sheet([slime(data, 4, s, t, x) for s, t in ((0, 0), (0, 9)) for x in range(4)], 4, img / "ekspresi.png", 6)
    sheet([slime(data, e, e % 6, (e * 5 + 1) % 12, e % 4, shiny=True, step=e % 4) for e in range(12)], 6, img / "shiny.png", 4)
    raise SystemExit(bool(errors))
