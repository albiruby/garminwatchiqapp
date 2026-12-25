# Generates all pixel art: 40 birds (24x24, 3-bit palette, RLE), UI icons, decor, launcher icon.
# Run = x | y<<5 | length<<10 | colour<<15   (colour 1..7, 0 = transparent)
# Usage: python -I tools/make-art.py [preview.png]
import json, os, sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "resources", "birds")
N = 24
K, B, S, L, W, Y, A = 1, 2, 3, 4, 5, 6, 7   # outline body shade light wing beak accent


def dark(c, f=0.74):
    return int((c >> 16) * f) << 16 | int((c >> 8 & 255) * f) << 8 | int((c & 255) * f)


# body, light, wing, beak, accent, features
BIRDS = [
    (0xB98352, 0xF3E2C4, 0x7A4E2C, 0xE8A33A, 0x5B3A22, "cap bib"),            # House Sparrow
    (0x9A7B5C, 0xFFF1DC, 0x6E563F, 0xE8A33A, 0xF2682E, "breast"),             # Robin
    (0xFFD94A, 0xFFF6C0, 0xE6A91E, 0xFF8A3A, 0xFF9E8A, "cheek"),              # Canary
    (0xFFE066, 0xFFFFFF, 0x4A8FD8, 0x4A5568, 0x3F7FD0, "cap band"),           # Blue Tit
    (0xF6C83A, 0xFFF3C4, 0x2F2A2A, 0xFFB08A, 0xD8362F, "face"),               # Goldfinch
    (0x4C8FE8, 0xFFF0E0, 0x2F66B8, 0x4A4A5A, 0xF08A4A, "breast"),             # Bluebird
    (0xA8713F, 0xEBCFA0, 0x7C4E28, 0xD8A050, 0x6A4020, "stripes uptail"),     # Wren
    (0x3FC98A, 0xEFFFF4, 0x1F8F74, 0x3A3A48, 0xE83E7A, "bib longbeak"),       # Hummingbird
    (0x9FB0C4, 0xFFFFFF, 0x6F8198, 0xF0566A, 0x2E3442, "cap cheekw"),         # Java Sparrow
    (0xD2A27A, 0xFBE6B8, 0x8C6A5A, 0x4A4048, 0x3A2C34, "band crest"),         # Waxwing
    (0xA8D65A, 0xF6FFD8, 0x6FA838, 0x4A5040, 0xFFFFFF, "ring"),               # White-eye
    (0xFFB3CB, 0xFFF3F7, 0xF07FA6, 0xE8903A, 0xFF5F95, "cheek flower"),       # Sakura Finch *
    (0xC2B09A, 0xFFFDF4, 0x8A745C, 0x4A4048, 0x3E3A40, "crest band spots"),   # Crested Tit *
    (0xE85A6E, 0xFFE0DC, 0xA83A50, 0xE8B070, 0xFF9AA4, "cheek stripes"),      # Rosefinch *
    (0xD8DCE4, 0xFFFFFF, 0xA0A8B8, 0x8A8478, 0xFF9A3C, "crestY cheek"),       # Cockatiel
    (0x7ED957, 0xFFF27A, 0x3F9C3A, 0xF0B040, 0x4A7BE0, "cheek stripes capY"), # Budgie
    (0x5CCB6A, 0xFFE9A0, 0x2F9A58, 0xF04A3A, 0xFF7A4A, "face ring2"),         # Lovebird
    (0xE23A3A, 0xFF9A8A, 0xA82430, 0xFFA03A, 0x2E1C22, "crestB face"),        # Cardinal
    (0x5AA0F0, 0xFFFFFF, 0x2F62C8, 0x3A4050, 0x23356A, "crestB band spots"),  # Blue Jay
    (0x7F9CC0, 0xFFD9A8, 0x56749C, 0x4A5060, 0x2A3040, "band"),               # Nuthatch
    (0xF4F0E6, 0xFFFFFF, 0x2C2A34, 0x6A6A70, 0xE03434, "cap longbeak spots"), # Woodpecker
    (0xFFC933, 0xFFF0A0, 0x6A7A3A, 0x3A3040, 0x5A35A8, "bib longbeak"),       # Sunbird
    (0xFFC21F, 0xFFF0A8, 0x2A2830, 0xF0705A, 0x2A2830, "band"),               # Oriole
    (0xA68A6C, 0xFFF6E8, 0x6E5844, 0x3A3438, 0x2C2830, "cap crest"),          # Bulbul
    (0x343A4C, 0xFFFFFF, 0x3F6CB0, 0x8A8A94, 0x5FA0E0, "uptail"),             # Magpie
    (0xD8E88A, 0xFFF8E8, 0xF59CBC, 0x5A5048, 0xFF7FAE, "ring3 cheek flower"), # Sakura White-eye *
    (0x28B4D8, 0xFFB060, 0x1A78B8, 0x3A3A48, 0xFFFFFF, "longbeak cheek spots"), # Kingfisher *
    (0x3FBF5A, 0xFFD23F, 0x2A8F4A, 0xF0503A, 0x4A5CF0, "cap breastL"),        # Rainbow Lorikeet *
    (0xA87C54, 0xF2DDB8, 0x7A5636, 0xE8A84A, 0xFFD84A, "owl ears"),           # Mini Owl
    (0x8A7664, 0xD8C4A4, 0x5E4C40, 0x5A4C48, 0x4A3A34, "stripes sleepy"),     # Nightjar
    (0x4A4FA8, 0xC8D0FF, 0x32367C, 0xF0C050, 0xFFE46A, "starry star"),        # Star Bird
    (0xB0805A, 0xF6E6CC, 0x84583A, 0xD8A060, 0xD86A4A, "cheek uptail"),       # Nightingale
    (0xF2F6FC, 0xFFFFFF, 0xC4D0E0, 0x5A6070, 0xFFD23F, "owl spots"),          # Snowy Owl
    (0xE0AE66, 0xFFF8EC, 0xB07F40, 0xF0C8A0, 0x3A2C2A, "owl heart"),          # Barn Owl
    (0x9A948C, 0xD4CEC2, 0x6C665F, 0xB8A870, 0xF0B030, "widebeak ring stripes"), # Frogmouth
    (0xC4CEDC, 0xFFFFFF, 0x7C8CA4, 0x4A4A58, 0x26344E, "cap longbeak"),       # Night Heron
    (0x7C86C8, 0xF4F0FF, 0x525AA0, 0xF0C878, 0xFFF0A8, "cheek moon"),         # Moon Finch
    (0x5C5470, 0xE8C8D0, 0x3E3852, 0x9A8AA0, 0xF08A6A, "bib uptail"),         # Dusk Swift
    (0xD8703A, 0xFFE2A0, 0xA04A24, 0xFFD060, 0xFFC02E, "owl ears glow"),      # Lantern Owl *
    (0x3FD0B8, 0xE6FFF4, 0x7A5CE0, 0xFFC878, 0xF07AE0, "starry crest cheek"), # Aurora Bird *
]


def bird(spec, wings):
    body, light, wing, beak, acc, feat = spec
    f = set(feat.split())
    g = [[0] * N for _ in range(N)]

    def put(x, y, c):
        if 0 <= x < N and 0 <= y < N:
            g[y][x] = c

    def on(x, y):
        return 0 <= x < N and 0 <= y < N and g[y][x] in (B, S, L, W, A)

    def ell(cx, cy, rx, ry, c, only=False):
        for y in range(N):
            for x in range(N):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1 and (not only or on(x, y)):
                    g[y][x] = c
    # tail
    if "uptail" in f:
        for i in range(5):
            put(3 - i // 2, 12 - i, W); put(4 - i // 2, 12 - i, W)
    else:
        for i in range(4):
            put(3 - i, 15 + i // 2, W); put(3 - i, 16 + i // 2, W)
    ell(12, 13, 9.3, 8.3, B)
    for y in range(N):                       # underside shade
        for x in range(N):
            if g[y][x] == B and ((x - 13) / 9.3) ** 2 + ((y - 11.5) / 8.3) ** 2 > 1:
                g[y][x] = S
    ell(14, 18, 6, 4.4, L, True)
    if "breast" in f: ell(14, 16.5, 6.3, 4, A, True); ell(14, 20, 5, 2, L, True)
    if "breastL" in f: ell(14, 16.5, 6.3, 3.4, Y, True)
    if "cap" in f:
        for y in range(0, 8):
            for x in range(N):
                if on(x, y): g[y][x] = A
    if "capY" in f:
        for y in range(0, 9):
            for x in range(N):
                if on(x, y): g[y][x] = L
    if "face" in f: ell(14, 11.5, 5.2, 3.6, A, True)
    if "bib" in f: ell(14, 15.5, 3.4, 2.2, A, True)
    if "band" in f:
        for x in range(4, 23):
            if on(x, 10): g[10][x] = A
            if on(x, 11): g[11][x] = A
    if "spots" in f:
        for x, y in ((6, 9), (9, 7), (5, 12), (12, 19), (16, 19), (14, 17)):
            if on(x, y): g[y][x] = W if g[y][x] != W else L
    if "stripes" in f:
        for x, y in ((8, 6), (9, 6), (12, 6), (13, 6), (6, 8), (7, 8), (11, 18), (12, 18), (15, 18), (16, 18), (13, 20), (14, 20)):
            if on(x, y): g[y][x] = W
    if "starry" in f:
        for x, y in ((7, 8), (10, 6), (17, 7), (12, 19), (16, 18), (5, 11)):
            if on(x, y): g[y][x] = A
    if "heart" in f or "owl" in f:
        ell(11, 11.5, 3.6, 3.6, L, True); ell(17, 11.5, 3.6, 3.6, L, True)
    # wing
    if wings:
        for i in range(6):
            for x in range(0, 6 - i // 2):
                put(x + i // 2, 8 + i, W)
    else:
        ell(6, 15, 3, 3.6, W, True)
    # crests
    top = 4
    if "crest" in f or "crestB" in f or "crestY" in f:
        c = {True: A}.get("crest" in f, B if "crestB" in f else L)
        if "crestY" in f: c = Y
        for x, y in ((11, 4), (12, 4), (13, 4), (10, 3), (11, 3), (12, 3), (9, 2), (10, 2), (11, 2), (9, 1), (10, 1)):
            put(x, y, c)
    if "ears" in f:
        for x, y in ((6, 5), (7, 5), (6, 4), (7, 4), (6, 3), (18, 5), (19, 5), (18, 4), (19, 4), (19, 3)):
            put(x, y, W)
    # outline
    o = [r[:] for r in g]
    for y in range(N):
        for x in range(N):
            if not g[y][x] and any(on(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                o[y][x] = K
    g[:] = o
    # face
    eye = []
    ex = (11, 17)
    if "ring" in f or "ring2" in f or "ring3" in f:
        c = L if ("ring2" in f or "ring3" in f) else A
        for e in ex: ell(e + .5, 11, 2.3, 2.3, c)
    if "owl" in f and "heart" not in f:
        for e in ex: ell(e + .5, 11.5, 2.3, 2.3, A)
    under = [r[:] for r in g]
    for e in ex:
        if "sleepy" in f:
            for x in range(e - 1, e + 2): put(x, 11, K)
        else:
            for x in (e, e + 1):
                for y in (10, 11, 12): put(x, y, K)
            put(e + 1, 10, L)
    for e in ex:                                # blink patch: restore, then a closed line
        for y in (10, 11, 12):
            for x in (e, e + 1): eye.append((x, y, under[y][x] if y != 12 else K))
    if "cheek" in f or "cheekw" in f:
        c = L if "cheekw" in f else A
        for x in (8, 9, 19, 20): put(x, 14, c)
        if "cheekw" in f:
            for x in (8, 9, 19, 20): put(x, 13, c)
    if "longbeak" in f:
        for x in range(14, 17): put(x, 13, Y)
        for x in range(15, 23): put(x, 14, Y)
    elif "widebeak" in f:
        for x in range(12, 18): put(x, 13, Y)
        for x in range(13, 17): put(x, 14, K)
    else:
        for x in (14, 15): put(x, 13, Y); put(x, 14, Y)
        put(13, 13, Y); put(16, 13, Y)
    for x in (10, 11, 15, 16): put(x, 22, Y)
    for x in (10, 15): put(x, 23, Y)
    if "flower" in f:
        for x, y in ((7, 3), (6, 4), (8, 4), (7, 5)): put(x, y, A)
        put(7, 4, L)
    if "star" in f:
        for x, y in ((12, 1), (11, 2), (12, 2), (13, 2), (12, 3)): put(x, y, A)
    if "moon" in f:
        for x, y in ((9, 5), (10, 6), (11, 6), (12, 5), (9, 4)): put(x, y, A)
    if "glow" in f:
        for x, y in ((13, 17), (14, 16), (14, 17), (14, 18), (15, 17), (13, 18), (15, 18)): put(x, y, A)
    return g, eye


def rle(g):
    r = []
    for y, row in enumerate(g):
        x = 0
        while x < len(row):
            c = row[x]; n = 1
            while x + n < len(row) and row[x + n] == c: n += 1
            if c: r.append(x | y << 5 | n << 10 | c << 15)
            x += n
    return r


def pal(s):
    return [0, dark(s[0], .24), s[0], dark(s[0]), s[1], s[2], s[3], s[4]]


ICONS = {  # 12x12 or larger char grids; letters index the palette
 "feed": ("k8A5A2B wFFD98A gC98A3A", ["............","....kkkk....","...kwwwwk...","..kwgwwgwk..","..kwwwwwwk..","...kwgwwk...","....kkkk....",".kkkkkkkkkk.",".kggggggggk.","..kggggggk..","...kkkkkk...","............"]),
 "book": ("k3A2618 wFFF4DC g5CB878 r2F8A54", ["............",".kkkkkkkkk..",".kgggggggrk.",".kgwwwwwgrk.",".kgwwkwwgrk.",".kgwkkkwgrk.",".kgwwwwwgrk.",".kgggggggrk.",".kgggggggrk.",".kwwwwwwwwk.",".kkkkkkkkkk.","............"]),
 "shop": ("k3A2618 rE8604A wFFF4DC gB07A45", ["............",".kkkkkkkkkk.",".krrwwrrwwk.",".krrwwrrwwk.",".kkkkkkkkkk.",".kwwwwwwwwk.",".kwkkwwkkwk.",".kwkkwwkkwk.",".kwwwwwkkwk.",".kwwwwwkkwk.",".kkkkkkkkkk.","............"]),
 "gear": ("k3A3A48 gC8D0DC", ["............","....kkkk....",".kk.kggk.kk.",".kgkggggkgk.","..kggkkggk..","kkggk..kggkk","kkggk..kggkk","..kggkkggk..",".kgkggggkgk.",".kk.kggk.kk.","....kkkk....","............"]),
 "coin": ("kA86A12 yFFD23F wFFF6C0", ["..kkkk..",".kyyyyk.","kywwkyyk","kywkyyyk","kykyyyyk","kyyyyyyk",".kyyyyk.","..kkkk.."]),
 "note": ("kFFFFFF", ["...kkkkk","...kkkkk","...k...k","...k...k","...k...k",".kkk.kkk","kkkkkkkk",".kk..kk."]),
 "seed0": ("k2E2A2A wF4EEDC gB0A48C", ["....kk....","...kwwk...","...kwgk...","..kwkgwk..","..kwkgwk..",".kwkkgkwk.",".kwkkgkwk.",".kwwggwwk.","..kwwwwk..","...kkkk..."]),
 "seed1": ("k5A1230 rE03A5E wFFA8B8 g4FA84A", ["....gg....","...g..gg..","..g.....g.",".kkk..kkk.","krwrkkrwrk","krrrkkrrrk",".kkkkkkkk.","...krwrk..","...krrrk..","....kkk..."]),
 "seed2": ("k4E2E16 rB8763E wE8B478", ["...kkkk...","..krrrrk..",".krwwrrrk.",".krwrrrrk.","..krrrrk..","..krrrrk..",".krwrrrrk.",".krrrrrrk.","..krrrrk..","...kkkk..."]),
 "seed3": ("k7A4A0C yFFB82E wFFE9A0 pFF8AB4", ["..p....p..",".ppp..ppp.","..p.kk.p..","....ww....","...kyyk...","..kywyyk..","..kywyyk..","..kyyyyk..","...kyyk...","....kk...."]),
 "decor0": ("b7A5236 pFFB3CB rF06A9A yFFE9A0", ["..pp....pp......pp..",".pprp..pprp....pprp.",".prpp..prpp.pp.prpp.","..pp.b..pp.pprp.pp..","....bbb...bprpp...b.","bbbbb.bbbbbbppbbbbbb","..b....pp...b..pp...",".pp...pprp.....prpp.","pprp..prpp....pprp..",".pp....pp......pp..."]),
 "decor1": ("kD8C08A gA8E0E8 wFFFFFF rE8604A", [".....k.....",".....k.....","..kkkkkkk..","..k..k..k..","..g..g..g..","..g..g..g..","..w..g..w..",".....w.....",".....k.....","....rrr....","....rrr....",".....r....."]),
 "decor2": ("k4A2A1A yFFD84A wFFF8D0 rD8502E", [".....k.....","....kkk....","..kkkkkkk..",".krryyyrrk.",".krywwwyrk.",".krywwwyrk.",".krywwwyrk.",".krryyyrrk.","..kkkkkkk..","....rrr....",".....r....."]),
 "decor3": ("k4E3A20 g6FA84A lA4D468 bA07A48 wE8F4FF", ["......ww..ww......",".l...wwwwwwww...l.","glgl.wwwwwwww.lglg",".bglgbgbbgbbglgbb.","bgbbglbbglbbgbbglb",".bbgbbbgbbbgbbgbb.","..bbbgbbbgbbbgbb..","....kkkkkkkkkk...."]),
 "decor4": ("g3F8A4A l78C060 rE03A4E yFFD23F", [".....rr.....","...glrrlg...","..glg..glg..",".gr......lg.",".lg......rg.","gl........gl","gr........lg",".lg......gl.",".gl......rg.","..glr..glg..","...lgyygl...","....yyyy....","...yy..yy..."]),
 "decor5": ("k4A5A70 gA8B8CC b4FB4E8 wD8F4FF", ["....w.......w...","..gggggggggggg..",".gbbwwbbbbwbbbg.","gbbbbbbwwbbbbbbg",".kggggggggggggk.","..kkggggggggkk..","....kkkkkkkk....","......kggk......","....kkggggkk...."]),
}


def icon(spec):
    p, rows = spec
    cols = p.split(); idx = {c[0]: i + 1 for i, c in enumerate(cols)}
    return {"w": len(rows[0]), "h": len(rows), "p": [0] + [int(c[1:], 16) for c in cols],
            "r": rle([[idx.get(ch, 0) for ch in row] for row in rows])}


def paint(im, runs, p, ox, oy, s):
    for r in runs:
        x, y, n, c = r & 31, r >> 5 & 31, r >> 10 & 31, r >> 15
        im.paste((p[c] >> 16, p[c] >> 8 & 255, p[c] & 255), (ox + x * s, oy + y * s, ox + (x + n) * s, oy + (y + 1) * s))


os.makedirs(OUT, exist_ok=True)
assert len(BIRDS) == 40
xml = ["<resources>"]
data = []
for i, s in enumerate(BIRDS):
    idle, eye = bird(s, False)
    hop, _ = bird(s, True)
    b = {"p": pal(s), "i": rle(idle), "h": rle(hop), "b": [x | y << 5 | 1 << 10 | c << 15 for x, y, c in eye if c]}
    data.append(b)
    json.dump(b, open(os.path.join(OUT, f"b{i:02d}.json"), "w"), separators=(",", ":"))
    xml.append(f'    <jsonData id="Bird{i:02d}" filename="b{i:02d}.json"/>')
ui = {k: icon(v) for k, v in ICONS.items()}
json.dump(ui, open(os.path.join(OUT, "ui.json"), "w"), separators=(",", ":"))
xml += ['    <jsonData id="Ui" filename="ui.json"/>', "</resources>", ""]
open(os.path.join(OUT, "birds.xml"), "w", newline="\n").write("\n".join(xml))

ic = Image.new("RGBA", (54, 54), (0, 0, 0, 0))
from PIL import ImageDraw
d = ImageDraw.Draw(ic)
d.ellipse([0, 0, 53, 53], fill=(122, 78, 44, 255)); d.ellipse([5, 5, 48, 48], fill=(126, 200, 236, 255))
rgb = ic.convert("RGB"); paint(rgb, data[11]["i"], data[11]["p"], 3, 3, 2)
rgb.putalpha(ic.getchannel("A")); rgb.save(os.path.join(ROOT, "resources", "drawables", "launcher_icon.png"))

if len(sys.argv) > 1:
    im = Image.new("RGB", (8 * 104, 6 * 104), (120, 170, 200))
    for i, b in enumerate(data): paint(im, b["i"], b["p"], i % 8 * 104 + 4, i // 8 * 104 + 4, 4)
    paint(im, data[1]["h"], data[1]["p"], 4, 524, 4)
    x = 108
    for k, v in ui.items(): paint(im, v["r"], v["p"], x, 530, 2); x += v["w"] * 2 + 8
    im.save(sys.argv[1])
