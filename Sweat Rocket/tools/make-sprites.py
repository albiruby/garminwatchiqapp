# Turns the ASCII pixel art below into source/Data/SpriteData.mc (RLE strings) and the
# launcher icon. Usage: python -I tools/make-sprites.py      Requires: pip install pillow
#
# RLE: two characters per run, colour index ('A' + n, '.' = transparent) then run length
# ('0' + n). Runs never cross a row, so Sprite.mc can draw each one as a rectangle.
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# B body, D body shade, A accent, S accent shade, H helmet ring, G visor glass, N nozzle
ROCKET_KEYS = "BDASHGN"
ROCKET = """
...........AA...........
..........AAAS..........
.........AAAASS.........
.........AAAASS.........
........AAAAAASS........
........BBBBBBDD........
.......BBBBBBBBDD.......
.......BBBBBBBBDD.......
......BBHHHHHHHHDD......
......BHHGGGGGGHHD......
......BHGGGGGGGGHD......
......BHGGGGGGGGHD......
......BHGGGGGGGGHD......
......BHGGGGGGGGHD......
......BHGGGGGGGGHD......
......BHGGGGGGGGHD......
......BHGGGGGGGGHD......
......BHHGGGGGGHHD......
......BBHHHHHHHHDD......
......BBBBBBBBBBDD......
.....ABBBBBBBBBBDDS.....
....AABBAAAAAAAABDSS....
...AAABBBBBBBBBBDDSSS...
..AAAABBBBBBBBBBDDSSSS..
..AAAA.BBBBBBBBDD.SSSS..
..AAA...NNNNNNNN...SSS..
..AA....NNNNNNNN....SS..
.........NNNNNN.........
"""

# Shared palette for crew and souvenirs; order matches Sprite.COLORS in source/UI/Sprite.mc
KEYS = "roygGcbBpPwsdnNtk"
RGB = [0xE5383B, 0xFF9F1C, 0xFFE66D, 0x4ADE80, 0x2E7D4F, 0x4CC9F0, 0x3A86FF, 0x24427A, 0xFF8FB8,
       0x9D4EDD, 0xFFFFFF, 0xC0C8D4, 0x6B7585, 0x9C6644, 0x5E3B24, 0xE6B980, 0x141A2A]

CREW = ["""
o......o
oo....oo
oooooooo
oonoonoo
okooooko
ooowwooo
oowppwoo
.owwwwo.
""", """
.t....t.
ttt..ttt
tttttttt
twttttwt
tkttttkt
twwwwwwt
wwwkkwww
.wwppww.
"""]

SOUVENIRS = [
"""
............
....ssss....
..sswwsssd..
.sswwsssssd.
.sswsssddsd.
sssssssddssd
sddsssssssdd
sddssdssssdd
.ssssssssdd.
.dsssddssdd.
..ddssssdd..
....dddd....
""", """
............
..dd....dd..
.dssd..dssd.
.dssd..dssd.
d.dd.dd.dd.d
sd..ssss..ds
sd.ssssss.ds
.d.ssssss.d.
...ssssss...
....ssss....
............
............
""", """
............
........yy..
......yyyyo.
....yyyyyyo.
..yyyyoyyyo.
.yyyyyyyyyo.
ooooooooooo.
yyyoyyyyyyo.
yyyyyyooyyo.
yoyyyyooyyo.
yyyyyyyyyyo.
ooooooooooo.
""",
"""
............
....rrrr....
...rorrrr...
..roorrrrr..
.rroorrrrrN.
.rrorrrrrrN.
rrrrrrNrrrrN
rrrrrNNrrrrN
rrNrrrrrrrNN
.rNrrrrrrNN.
.NNNrrNNNN..
...NNNN.....
""", """
............
.....ccc....
.....ckc....
......s.....
.bbb..s.....
.bbbsssssss.
...swwwwwws.
..ssssssssss
..dddddddddd
.kskkskkskk.
.kskkskkskk.
..k..k..k...
""", """
......g.....
.....gGg....
......G.....
....nnnn....
..nnntnnnn..
.nntnnnnnnN.
.nnnnnkknnN.
nntnnnnnnnnN
nnnnntnnnnnN
.nnkknnntnN.
..nnnnnnNN..
....NNNN....
""",
"""
............
............
.....sss....
...sswwsd...
..sswwsssd..
.sswssssdsd.
.sssssddsdd.
.ssdssssssdd
.sddssssddd.
..dssssddd..
...dddddd...
............
""", """
.....cc.....
....cwwc....
...cwwccb...
...cwcccb...
.c.cwcccb...
cwbcwcccb.c.
cwbcwcccbcwb
cwbcccccbcwb
cwbcccccbcwb
ccbcccccbccb
.bbbbbbbbbb.
..dddddddd..
""", """
....nnnn....
....NNNN....
....swws....
...sw..ws...
..sw.y..ws..
.sw....y.ws.
.swPy.PPyws.
.swPPyPPPws.
.swyPPPyPws.
.swPPyPPPws.
..swwwwwws..
...ssssss...
""",
"""
....nnnn....
....NNNN....
....swws....
...swdbws...
..swbbddws..
.swdddbbbws.
.swbbyyddws.
.swddybbbws.
.swbyyyddws.
.swdddybbws.
..swwwwwws..
...ssssss...
""", """
............
............
w....rr....w
rw.rrrrrr.wr
wrrrwwrrrrrw
rwrwwrrrrrwr
wrrrrrrrrrrw
rwrrrrrrwrwr
wr.rrrrrr.rw
w....rr....w
............
............
""", """
............
.cccccccccc.
cwwwwwwwwccb
cwccccccccbb
cwcwwcccccbb
cwcwcccnccbb
cwcccccnncbb
cwccnccccccb
cwcnncccwcbb
cwccccccccbb
ccccccccccbb
.bbbbbbbbbb.
""",
"""
............
............
.........yy.
.......yyto.
.....yyttoo.
....ytttoo..
..yyttnoo...
.yttnnoo....
yttnooo.....
ytooo.......
.oo.........
............
""", """
............
............
....oooo....
...oyyooo...
..oyyooooo..
.ooyoooonoo.
.oooooonnoo.
ooonoooooonn
oonnoooooonn
.ooooonooon.
..nnnnnnnn..
............
""", """
............
...pppppp...
..pwpppypp..
.ppppppppbp.
pppypttppppp
ppppt..tpppp
pbppt..tpypp
pppppttppppp
.pypppppwpp.
.tppbppppt..
..ttttttt...
............
""",
"""
............
..cccccccc..
.cwwcwwcwwc.
cwwccwwccwwc
cccccccccccb
.cwcwwwwcbb.
..cwcwwcbb..
...cwwwcb...
....cwcb....
.....cb.....
............
............
""", """
.....d......
...dcccc....
..dcwwccg...
.d.wwccggc..
dccwccgggcc.
.ccccggggcd.
.cccccggcd..
..ccgccccd..
...ggccdd...
.....dd.....
...dddddd...
..dddddddd..
""", """
............
............
....ggg.....
...gwwgg.gg.
..gwwggggwgg
.gwggggggggg
gwggggggggGg
ggggggggggGG
.GGGGGGGGGG.
...c..c..c..
..c..c..c...
............
""",
"""
............
....bbbb....
..bbwwbbbb..
.bbwwbbbbbB.
.bwwbbbbbbB.
bbwbbbbbbbbB
bbbbbbbbbbbB
bbbbbbbbbbBB
.bbbbbbbbBB.
.BbbbbbbBBB.
..BBBBBBBB..
....BBBB....
""", """
.....dd.....
..nnnnnnnn..
..NNNNNNNN..
...d.d.d.d..
...s.s.s.s..
...s.s.s.s..
...s.s.s.s..
...s.s...s..
...s.....s..
...s........
.....c......
....ccc.....
""", """
.....ww.....
...w.cc.w...
..w.wcwc.w..
....cwcw....
.....cc.....
.....wc.....
.....cw.....
....cwcc....
..ssscwsss..
.sswsssssss.
sssssddsssdd
.dddddddddd.
""",
"""
............
..ccc..ccc..
.cwwwccwwwc.
cwwccccccwwb
cwccccccccwb
cwccccccccbb
ccccccccccbb
.cccccccccb.
..cccccccb..
...ccccbb...
....ccbb....
.....bb.....
""", """
..s.........
..srrrr.....
..srrrrrrrr.
..swwwrrrrr.
..swwwwwwww.
..srrrwwwww.
..srrrrrrrr.
..s...rrrrr.
..s.........
..s.........
.sss........
sssssss.....
""", """
............
....cccc....
..ccw..wcc..
.cw..w...wc.
.c.....w..c.
cw.w..g...wc
c....ggg...c
c...ggggg..c
.cwwwwNwwwc.
.ccwwwwwwcc.
..nnnnnnnn..
.NNNNNNNNNN.
"""]


def rows(art, w, h):
    out = art.strip("\n").split("\n")
    assert len(out) == h, (len(out), h, art)
    for i, r in enumerate(out):
        assert len(r) == w, (i, r, len(r), art)
    return out


def rle(art, w, h, keys):
    out = ""
    for row in rows(art, w, h):
        x = 0
        while x < w:
            n = 1
            while x + n < w and row[x + n] == row[x]:
                n += 1
            out += ("." if row[x] == "." else chr(65 + keys.index(row[x]))) + chr(48 + n)
            x += n
    assert '"' not in out and "\\" not in out
    return out


def main():
    lines = [
        "import Toybox.Lang;", "",
        "// Generated by tools/make-sprites.py - edit the pixel art there, not here.",
        "module SpriteData {",
        "    const ROCKET_W = 24;", "    const ROCKET_H = 28;",
        "    const CREW_W = 8;", "    const SOUVENIR_W = 12;", "",
        f'    const ROCKET = "{rle(ROCKET, 24, 28, ROCKET_KEYS)}";', "",
        "    const CREW = [",
        *[f'        "{rle(a, 8, 8, KEYS)}",' for a in CREW],
        "    ] as Array<String>;", "",
        "    const SOUVENIRS = [",
        *[f'        "{rle(a, 12, 12, KEYS)}",' for a in SOUVENIRS],
        "    ] as Array<String>;", "}",
    ]
    with open(os.path.join(ROOT, "source", "Data", "SpriteData.mc"), "w", newline="\n") as f:
        f.write("\n".join(lines) + "\n")

    # 54 px launcher icon (Forerunner 165): cat rocket, flame and a few stars
    icon = Image.new("RGB", (27, 27), (4, 6, 13))
    for x, y in ((3, 5), (23, 3), (24, 15), (2, 17), (6, 23), (21, 24)):
        icon.putpixel((x, y), (192, 200, 212))
    colours = dict(zip(ROCKET_KEYS, [0xFFFFFF, 0xC0C8D4, 0xE5383B, 0xA4262C, 0x4CC9F0, 0x24427A, 0x6B7585]))

    def put(x, y, c):
        if 0 <= x < 27 and 0 <= y < 27:
            icon.putpixel((x, y), (c >> 16, c >> 8 & 255, c & 255))
    art = rows(ROCKET, 24, 28)
    keep = [r for i, r in enumerate(art) if i not in (3, 7, 19, 22, 27)]   # 23 rows leave room for the flame
    for y, r in enumerate(keep):
        for x, k in enumerate(r):
            if k != ".":
                put(x + 1, y, colours[k])
    for y, r in enumerate(rows(CREW[0], 8, 8)):
        for x, k in enumerate(r):
            if k != ".":
                put(x + 9, y + 7, RGB[KEYS.index(k)])
    for i, (half, c) in enumerate(((3, 0xFF9F1C), (3, 0xFFE66D), (2, 0xFF9F1C), (1, 0xE5383B))):
        for x in range(13 - half, 13 + half):
            put(x, 23 + i, c)
    icon.resize((54, 54), Image.NEAREST).save(os.path.join(ROOT, "resources", "drawables", "launcher_icon.png"))
    print("wrote SpriteData.mc and launcher_icon.png")


main()
