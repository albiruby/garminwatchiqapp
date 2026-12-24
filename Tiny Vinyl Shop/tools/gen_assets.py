#!/usr/bin/env python3
"""Membuat label album 24x24, sprite DJ 20x20 (2 frame), ikon, font, dan strings.
Jalankan: python3 tools/gen_assets.py   (butuh Pillow)"""
import os, math
from xml.sax.saxutils import escape
from PIL import Image, ImageDraw, ImageFont
from catalog import GENRES, TITLES, UI

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
RES = os.path.join(ROOT, "resources")
def rgb(h): return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)

HEADS = {
 "cat": (["c...........c", "cc.........cc", "cpc.......cpc", "ccccccccccccc", "ccccccccccccc", "ccccccccccccc",
          "ccccccccccccc", "cccccwnwccccc", ".cccwwwwwccc.", "..ccwmmmwcc..", "...ccccccc..."],
         {"c": "4A4F78", "p": "E58FA8", "w": "D9DCF2", "n": "FF8FA8", "m": "8A8FB8"}, (3, 9, 5)),
 "frog": ([".ggg.......ggg.", "ggggg.....ggggg", "ggggg.....ggggg", "ggggggggggggggg", "ggggggggggggggg",
           "gpgggggggggggpg", "gggmgggggggmggg", "ggggmmmmmmmgggg", ".ggggggggggggg.", "..lllllllllll.."],
          {"g": "5DBB63", "p": "F2A0A0", "m": "2B6B38", "l": "A8E08A"}, (2, 12, 1)),
 "duck": (["......y......", "....yyyyy....", "..yyyyyyyyy..", ".yyyyyyyyyyy.", ".yyyyyyyyyyy.", ".yyyyyyyyyyy.",
           ".ypyyoooyypy.", "..yooooooooy..", "...yoddddoy...", "...yyyoyyy...", "....yyyyy...."],
          {"y": "FFD84A", "o": "FF8A2B", "d": "C75A12", "p": "FFB04A"}, (3, 9, 4)),
 "ghost": (["....wwwww....", "..wwwwwwwww..", ".wwwwwwwwwww.", ".wwwwwwwwwww.", "wwwwwwwwwwwww", "wwwwwwwwwwwww",
            "wpwwwwmwwwwpw", "wwwwwwmwwwwww", "wwwwwwwwwwwww", "wwwwwwwwwwwww", "ww.wwwwwww.ww", "w...wwwww...w"],
           {"w": "F2F0FF", "p": "FFB3DA", "m": "4B3B8F"}, (3, 9, 4)),
 "fox": (["k...........k", "ok.........ko", "oro.......oro", "ooooooooooooo", "ooooooooooooo", "ooooooooooooo",
          "wooooooooooow", "wwwooooooowww", ".wwwwokowwww.", "..wwwwwwwww..", "....wwwww...."],
         {"o": "F07A2E", "k": "2B2030", "r": "FFC9A8", "w": "FFF3E4"}, (3, 9, 5)),
 "capy": ([".bb.......bb.", ".bbb.....bbb.", ".bbbbbbbbbbb.", "bbbbbbbbbbbbb", "bbbbbbbbbbbbb", "bbbdddddddbbb",
           "bbdddddddddbb", "bbddkdddkddbb", "bbdddddddddbb", ".bbdddmdddbb.", "..bbbbbbbbb.."],
          {"b": "B07A48", "d": "8A5A34", "k": "2E1C10", "m": "5A371E"}, (3, 9, 4)),
}
ORDER = ["cat", "frog", "duck", "ghost", "fox", "capy"]

class Px:
    """Kanvas pixel kecil dengan primitif sederhana."""
    def __init__(s, w, h, bg=None):
        s.im = Image.new("RGBA", (w, h), rgb(bg) if bg else (0, 0, 0, 0)); s.d = ImageDraw.Draw(s.im)
    def r(s, x, y, w, h, c): s.d.rectangle((x, y, x + w - 1, y + h - 1), fill=rgb(c)); return s
    def p(s, c, *pts):
        for x, y in pts:
            if 0 <= x < s.im.width and 0 <= y < s.im.height: s.im.putpixel((x, y), rgb(c))
        return s
    def e(s, x, y, w, h, c): s.d.ellipse((x, y, x + w - 1, y + h - 1), fill=rgb(c)); return s
    def l(s, x1, y1, x2, y2, c): s.d.line((x1, y1, x2, y2), fill=rgb(c)); return s
    def poly(s, c, *pts): s.d.polygon(pts, fill=rgb(c)); return s
    def art(s, x, y, rows, pal):
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch != "." and ch in pal: s.p(pal[ch], (x + i, y + j))
        return s
    def head(s, kind, x, y, eyes="open", tint=None):
        rows, pal, (lx, rx, ey) = HEADS[kind]
        pal = dict(pal, **(tint or {})); s.art(x, y, rows, pal)
        k = "15151C"; a, b, v = x + lx, x + rx, y + ey
        if eyes == "open":
            if kind == "frog":
                for q in (a, b): s.r(q - 1, v - 0, 3, 2, "FFFFFF").r(q, v, 1, 2, k)
            elif kind == "cat":
                for q in (a, b): s.r(q - 1, v - 1, 2, 2, "FFE066").p(k, (q, v - 1), (q, v))
            else:
                for q in (a, b): s.r(q, v - 1, 1, 2, k).p("FFFFFF", (q, v - 1)) if kind == "ghost" else s.r(q, v - 1, 1, 2, k)
                if kind == "ghost":
                    for q in (a, b): s.r(q - 1, v - 1, 2, 3, "4B3B8F").p("FFFFFF", (q - 1, v - 1))
        elif eyes == "sleep":
            for q in (a, b): s.r(q - 1, v, 3, 1, k)
        elif eyes == "happy":
            for q in (a, b): s.p(k, (q - 1, v), (q, v - 1), (q + 1, v))
        elif eyes == "shades":
            s.r(a - 2, v - 1, b - a + 5, 1, k).r(a - 2, v - 1, 5, 3, k).r(b - 2, v - 1, 5, 3, k).p("7FD8FF", (a - 1, v), (b - 1, v))
        elif eyes == "neon":
            s.r(a - 2, v - 1, b - a + 5, 3, "FF3FA4").r(a - 1, v, b - a + 3, 1, "5CF2FF")
        elif eyes == "star":
            for q in (a, b): s.p("FFF27A", (q, v - 1), (q - 1, v), (q, v), (q + 1, v), (q, v + 1))
        elif eyes == "heart":
            for q in (a, b): s.p("FF4F7B", (q - 1, v - 1), (q + 1, v - 1), (q - 1, v), (q, v), (q + 1, v), (q, v + 1))
        return s
    def stars(s, c, *pts): return s.p(c, *pts)
    def rain(s, c, *pts):
        for x, y in pts: s.p(c, (x, y), (x, y + 1))
        return s
    def phones(s, x, y, w, c):
        s.r(x + 1, y, w - 2, 1, c).r(x, y + 1, 1, 5, c).r(x + w - 1, y + 1, 1, 5, c)
        s.r(x - 1, y + 5, 2, 4, c).r(x + w - 1, y + 5, 2, 4, c); return s
    def tophat(s, x, y, band): return s.r(x + 2, y, 7, 4, "15151C").r(x + 2, y + 3, 7, 1, band).r(x, y + 4, 11, 1, "15151C")
    def moon(s, x, y, d, c, bg): return s.e(x, y, d, d, c).e(x + d // 3 + 1, y - 1, d - 1, d - 1, bg)
    def sky(s, c, lit, base=24):
        for x, h in ((0, 9), (4, 13), (8, 7), (15, 11), (19, 8)):
            s.r(x, base - h, 4, h, c)
            for yy in range(base - h + 1, base - 2, 3): s.p(lit, (x + 1, yy), (x + 2, yy + 1))
        return s

J, L, D, S, C, A = [], [], [], [], [], []
def lab(bg): return Px(24, 24, bg)
# --- Jazz / Kucing
J.append(lab("2F62D9").e(2, 2, 20, 20, "5C8CFF").head("cat", 5, 6))
J.append(lab("5B2A6E").r(0, 0, 6, 24, "3B1A4C").r(18, 0, 6, 24, "3B1A4C").head("cat", 5, 3, "happy")
         .art(8, 13, ["......gg", ".....gg.", "g...gg..", "gg.gg...", ".gggg...", "..gg...."], {"g": "FFC93C"}))
J.append(lab("1C2350").moon(13, 2, 9, "FFE9A0", "1C2350").stars("FFFFFF", (4, 5), (8, 3), (3, 12), (20, 14)).head("cat", 4, 10, "sleep"))
J.append(lab("F2B23A").r(0, 14, 24, 10, "D98B1E").head("cat", 5, 6, "shades"))
J.append(lab("8E1F3F").r(2, 0, 2, 24, "B53056").r(8, 0, 2, 24, "B53056").r(14, 0, 2, 24, "B53056").r(20, 0, 2, 24, "B53056")
         .head("cat", 5, 5, "sleep").poly("FF5C7A", (8, 17), (8, 21), (12, 19)).poly("FF5C7A", (15, 17), (15, 21), (11, 19)))
J.append(lab("35506B").r(0, 17, 24, 7, "6B3F24").r(0, 17, 24, 1, "A8683E").rain("A8D4F5", (2, 5), (6, 2), (11, 4), (16, 1), (20, 5), (22, 11), (1, 12))
         .head("cat", 4, 7).r(18, 13, 3, 4, "FFE9A0").r(19, 12, 3, 1, "FF7A7A"))
J.append(lab("1F7A6B").head("cat", 5, 9, "happy").tophat(6, 3, "E5405E"))
J.append(lab("E9E2C8").r(0, 18, 24, 6, "C24B4B").head("cat", 2, 7, "happy").r(16, 9, 5, 9, "FFFFFF").r(16, 9, 5, 2, "BFD9EE").l(19, 5, 18, 9, "E5405E"))
# --- Lo-Fi / Kodok
L.append(lab("3E9FA8").e(1, 14, 22, 8, "2F8F4E").poly("3E9FA8", (12, 18), (22, 15), (22, 18)).head("frog", 4, 6).p("FF9BC2", (3, 14), (2, 15), (4, 15), (3, 16)))
L.append(lab("E8C79A").head("frog", 4, 4, "happy").r(8, 15, 8, 6, "FFFFFF").r(16, 16, 2, 3, "FFFFFF").r(9, 15, 6, 1, "8A5A34").p("FFF6E8", (10, 13), (13, 12), (11, 1), (14, 2)))
L.append(lab("20284F").r(2, 4, 20, 15, "E2A63B").r(4, 6, 16, 9, "8FD0F0").r(2, 16, 20, 1, "9A6A18").e(4, 17, 4, 4, "15151C").e(16, 17, 4, 4, "15151C")
         .head("frog", 4, 6, "sleep").r(2, 16, 20, 3, "E2A63B").p("FFF6B0", (3, 17), (20, 17)))
L.append(lab("F0D9C2").e(2, 2, 20, 21, "8A6BBE").e(4, 4, 16, 17, "5F4690").head("frog", 4, 7, "sleep").r(9, 18, 1, 4, "FFFFFF").r(14, 18, 1, 4, "FFFFFF"))
L.append(lab("F2A65A").head("frog", 4, 2).r(3, 13, 18, 8, "2B2B38").r(5, 14, 14, 4, "F5F0DC").e(6, 14, 4, 4, "15151C").e(14, 14, 4, 4, "15151C").r(7, 19, 10, 1, "6B6B80"))
L.append(lab("8EC9F2").e(1, 13, 10, 8, "FFFFFF").e(8, 11, 10, 10, "FFFFFF").e(14, 14, 9, 7, "FFFFFF").head("frog", 4, 5, "sleep").r(4, 15, 16, 5, "FFFFFF")
         .art(17, 2, ["zzz", ".z.", "zzz"], {"z": "FFFFFF"}))
L.append(lab("53677D").r(2, 2, 20, 20, "7C97B0").head("frog", 4, 9).r(11, 2, 1, 20, "3A4A5C").r(2, 8, 20, 1, "3A4A5C").rain("DDF0FF", (4, 3), (8, 5), (14, 3), (18, 4), (20, 12), (3, 11)))
L.append(lab("1F5F57").head("frog", 4, 7, "happy").phones(4, 4, 16, "FF7AA8").l(1, 20, 22, 20, "4FB3A5").l(4, 22, 19, 22, "4FB3A5"))
# --- Disco / Bebek
D.append(lab("6A2BC2").l(12, 0, 12, 2, "FFFFFF").e(8, 1, 8, 8, "C9D4E8").p("FFFFFF", (10, 3), (12, 5), (13, 3)).p("7A8FB5", (11, 6), (14, 5), (9, 5))
         .poly("9A5CF0", (8, 6), (0, 16), (0, 10)).poly("9A5CF0", (15, 6), (23, 16), (23, 10)).head("duck", 5, 11, "happy"))
D.append(lab("B8860B").e(2, 2, 20, 20, "FFD84A").e(4, 4, 16, 16, "D9A21E").head("duck", 5, 5, "shades", {"y": "FFE98A"}))
D.append(lab("38BDB0").head("duck", 5, 2).r(6, 14, 7, 4, "FF5FA2").r(6, 17, 11, 3, "FF5FA2").r(6, 19, 11, 1, "FFFFFF").e(6, 20, 3, 3, "FFE066").e(13, 20, 3, 3, "FFE066"))
D.append(lab("FF8A3D").e(3, 0, 18, 15, "5A2A12").head("duck", 5, 7, "shades").p("FFD23C", (4, 19), (19, 19), (5, 20), (18, 20)))
D.append(lab("241046")
         .r(0, 16, 6, 4, "FF4F9A").r(6, 16, 6, 4, "4FD8FF").r(12, 16, 6, 4, "FFE04F").r(18, 16, 6, 4, "7CFF6B")
         .r(0, 20, 6, 4, "4FD8FF").r(6, 20, 6, 4, "FFE04F").r(12, 20, 6, 4, "7CFF6B").r(18, 20, 6, 4, "FF4F9A").head("duck", 5, 5, "star").stars("FFFFFF", (4, 4), (19, 3), (21, 10)))
D.append(lab("FF8FC4").e(-6, 4, 16, 16, "FF6FB0").e(14, 6, 16, 16, "FFB3DA").head("duck", 5, 6, "heart"))
D.append(lab("D6293E").poly("FF5A4A", (0, 24), (12, 2), (24, 24)).head("duck", 5, 5, "star").poly("FFF3C4", (1, 12), (5, 15), (2, 19)).poly("FFF3C4", (22, 12), (18, 15), (21, 19)))
D.append(lab("3558C9").e(6, 3, 12, 17, "FFF1D6").p("FF7AB8", (9, 7), (14, 9), (8, 12)).p("5CE0D8", (12, 5), (15, 12), (10, 16)).head("duck", 5, 11, "open").poly("FFF1D6", (5, 12), (8, 9), (11, 12), (14, 9), (18, 12), (18, 13), (5, 13)))
# --- Synth / Hantu
S.append(lab("1A0F3C").e(2, 2, 20, 20, "FF3FA4").e(4, 4, 16, 16, "1A0F3C").head("ghost", 5, 6, "open", {"w": "BFF6FF"}))
g = lab("240B4A").e(5, 1, 14, 14, "FF8A5C").r(0, 14, 24, 10, "12052B")
for x in (-6, 2, 9, 14, 21, 29): g.l(12 + (x - 12) // 3, 14, x, 23, "D13FFF")
for y in (15, 17, 20): g.l(0, y, 23, y, "D13FFF")
S.append(g.head("ghost", 5, 4))
S.append(lab("0E2A2A").l(0, 4, 23, 12, "FF3B5C").l(0, 16, 23, 5, "4BFF8A").l(0, 21, 23, 18, "FF3B5C").head("ghost", 5, 4, "neon").e(-3, 17, 14, 7, "3E6B6B").e(9, 18, 16, 7, "4F8080"))
g = lab("C8CCD8").head("ghost", 5, 2, "happy").r(2, 14, 20, 8, "2B2B38").r(3, 17, 18, 4, "FFFFFF")
for x in (5, 8, 11, 14, 17): g.r(x, 17, 1, 2, "15151C")
S.append(g.p("FF3B5C", (4, 15)).p("4BFF8A", (7, 15)).p("FFE04F", (10, 15)))
S.append(lab("2B3FBF").r(4, 3, 4, 2, "7FA0FF").r(17, 5, 3, 3, "7FA0FF").r(2, 17, 3, 3, "7FA0FF").r(19, 16, 2, 4, "7FA0FF").head("ghost", 5, 6, "heart"))
S.append(lab("07070F").e(3, 3, 18, 18, "2A145C").e(6, 6, 12, 12, "07070F").stars("9A8CFF", (2, 9), (20, 6), (18, 20), (5, 20)).head("ghost", 5, 6, "open", {"w": "8F7BFF", "p": "C05CFF"}))
S.append(lab("3A3F55").e(3, 1, 18, 18, "D5DBE8").e(6, 4, 4, 4, "A7B0C4").e(14, 3, 3, 3, "A7B0C4").r(3, 9, 18, 1, "FFFFFF").head("ghost", 5, 9, "sleep"))
S.append(lab("3B0F5E").r(0, 12, 24, 12, "1B0733").poly("2C2C3E", (9, 12), (14, 12), (23, 24), (0, 24)).l(12, 14, 12, 16, "FFE04F").head("ghost", 5, 3, "shades")
         .r(3, 14, 18, 6, "FF3F6E").r(6, 12, 12, 3, "FF3F6E").r(4, 16, 3, 2, "FFF6B0").r(17, 16, 3, 2, "FFF6B0").r(5, 20, 3, 2, "15151C").r(16, 20, 3, 2, "15151C"))
# --- City Pop / Rubah
g = lab("FF9A5C").r(0, 0, 24, 8, "FFC46B").e(5, 4, 14, 14, "FF4F6E")
for y in (11, 14, 17): g.r(0, y, 24, 1, "FF9A5C")
S_ = g.head("fox", 5, 8); C.append(S_)
C.append(lab("57B8E8").r(0, 16, 24, 8, "1F6FA8").l(2, 19, 7, 19, "8FD8FF").l(15, 21, 21, 21, "8FD8FF").poly("FFFFFF", (18, 3), (18, 14), (23, 14)).head("fox", 3, 6).r(5, 5, 9, 2, "FFFFFF").r(5, 6, 9, 1, "1F3F78"))
C.append(lab("FF8FB0").r(0, 17, 24, 7, "3C3F58").r(3, 7, 2, 11, "8A5A34").poly("2FA36B", (0, 6), (4, 3), (9, 6), (4, 6)).r(19, 7, 2, 11, "8A5A34").poly("2FA36B", (15, 6), (20, 3), (23, 6), (20, 6)).head("fox", 5, 8, "shades"))
C.append(lab("141B3D").sky("26306B", "FFE28A", 18).r(2, 14, 20, 7, "FFCC2E").r(6, 10, 12, 5, "FFCC2E").head("fox", 6, 4).r(2, 15, 20, 6, "FFCC2E")
         .r(5, 17, 2, 2, "15151C").r(9, 17, 2, 2, "15151C").r(13, 17, 2, 2, "15151C").r(17, 17, 2, 2, "15151C"))
C.append(lab("5CE0D0").head("fox", 2, 7, "happy").r(15, 9, 6, 11, "E5303E").r(15, 13, 6, 2, "FFFFFF").r(15, 8, 6, 1, "D5DBE8").l(18, 4, 18, 8, "FFFFFF").p("FFFFFF", (17, 11), (20, 17)))
C.append(lab("2A1550").sky("4A2A85", "FF5FD0").head("fox", 5, 9).poly("FF5FA2", (3, 9), (12, 2), (21, 9)).l(12, 2, 12, 9, "FFB3DA").rain("7FE8FF", (2, 2), (6, 1), (18, 2), (21, 5), (1, 13), (22, 14)))
C.append(lab("F2789F").r(0, 0, 24, 6, "7A5CC2").r(0, 6, 24, 5, "C26AB8").sky("5A3A78", "FFD98A", 26).r(0, 18, 24, 6, "3B2752").r(2, 15, 1, 3, "3B2752").r(21, 15, 1, 3, "3B2752").r(0, 15, 24, 1, "3B2752").head("fox", 5, 7, "sleep"))
C.append(lab("2456C8").poly("33405C", (8, 6), (15, 6), (24, 24), (-1, 24)).r(11, 8, 2, 3, "FFFFFF").r(11, 13, 2, 4, "FFFFFF").stars("CFE2FF", (3, 3), (19, 4), (5, 8)).head("fox", 5, 10, "shades"))
# --- Acoustic / Kapibara
A.append(lab("26314A").stars("FFF6C4", (4, 4), (18, 3), (20, 9)).head("capy", 5, 3, "happy").r(6, 20, 12, 2, "7A4A28").poly("FF7A2E", (7, 20), (12, 12), (17, 20)).poly("FFD84A", (10, 20), (12, 15), (14, 20)))
A.append(lab("BFE3E8").head("capy", 5, 6, "sleep").e(10, 2, 5, 5, "FF9A2E").p("3E9F4F", (12, 1), (13, 1)).r(0, 17, 24, 7, "5FB8D0").l(2, 18, 6, 18, "FFFFFF").l(17, 19, 21, 19, "FFFFFF").e(3, 18, 4, 4, "FF9A2E"))
A.append(lab("D9B37A").r(0, 5, 24, 1, "B88A50").r(0, 11, 24, 1, "B88A50").r(0, 17, 24, 1, "B88A50").head("capy", 5, 5).l(1, 3, 7, 3, "FFFFFF").l(16, 8, 22, 8, "FFFFFF").p("FFFFFF", (8, 2), (23, 7)).r(4, 19, 16, 2, "7A4A28").p("2E1C10", (7, 19), (10, 19), (13, 19), (16, 19)))
A.append(lab("7CC8A0").poly("4FA8E0", (14, 0), (20, 0), (24, 24), (8, 24)).head("capy", 2, 4, "happy").e(9, 14, 9, 8, "E0913A").e(12, 16, 3, 3, "3A2010").l(14, 17, 22, 8, "6B3F1E").r(20, 6, 3, 3, "6B3F1E"))
A.append(lab("9FD8F5").r(0, 14, 24, 10, "6BBF4A").head("capy", 5, 6).p("FFFFFF", (3, 17), (5, 17), (4, 16), (4, 18), (19, 19), (21, 19), (20, 18), (20, 20)).p("FFD84A", (4, 17), (20, 19)).l(2, 20, 2, 22, "3F8F2E").l(12, 19, 12, 22, "3F8F2E"))
A.append(lab("F2C48A").r(0, 0, 24, 4, "8A4A2E").r(2, 4, 2, 20, "FFFFFF").r(20, 4, 2, 20, "FFFFFF").r(0, 18, 24, 6, "A8683E").r(0, 18, 24, 1, "6B3F1E").head("capy", 5, 8, "sleep"))
A.append(lab("F5EBD0").r(3, 13, 18, 9, "FFFFFF").l(3, 13, 12, 19, "C9B68A").l(20, 13, 12, 19, "C9B68A").head("capy", 5, 2, "open").e(14, 12, 6, 5, "4FAF5A").l(13, 17, 18, 13, "2F7A3A").p("E5405E", (12, 18), (11, 18), (12, 19)))
A.append(lab("101A3E").stars("FFFFFF", (4, 4), (9, 2), (15, 4), (20, 7), (3, 9)).moon(17, 2, 5, "FFE9A0", "101A3E").head("capy", 5, 6, "sleep").r(2, 16, 20, 8, "4460C8").p("FFE98A", (5, 18), (10, 20), (15, 18), (19, 21), (7, 22)).r(2, 16, 20, 1, "7F98F0"))
LABELS = J + L + D + S + C + A
assert len(LABELS) == 48

def round_mask(im):
    w = im.width
    for y in range(w):
        for x in range(w):
            if (x - w / 2 + .5) ** 2 + (y - w / 2 + .5) ** 2 > (w / 2) ** 2: im.putpixel((x, y), (0, 0, 0, 0))
    return im

DJ_BODY = ["4A4F78", "5DBB63", "FFD84A", "F2F0FF", "F07A2E", "B07A48"]
DJ_SHIRT = ["E5405E", "8A6BBE", "FF5FA2", "8A5CFF", "3558C9", "3E9F4F"]
DJ_PHONE = ["FFC93C", "FF7AA8", "5CE0D8", "FF3FA4", "FFE04F", "E5405E"]
def dj(i):
    out = Image.new("RGBA", (40, 20), (0, 0, 0, 0)); kind = ORDER[i]; rows = HEADS[kind][0]; w = max(len(r) for r in rows)
    for f in range(2):
        p = Px(20, 20); x = (20 - w) // 2; y = 2 + f
        p.r(6, 13, 8, 7, DJ_SHIRT[i]).r(4, 15, 2, 4, DJ_BODY[i]).r(14, 15, 2, 4, DJ_BODY[i])
        p.head(kind, x, y, "open" if f == 0 else "happy").phones(x, y + (2 if kind == "frog" else 1) - 2 if y >= 2 else 0, w, DJ_PHONE[i])
        out.paste(p.im, (20 * f, 0), p.im)
    return out

def launcher():
    p = Px(18, 18); p.e(0, 0, 18, 18, "24262F").e(1, 1, 16, 16, "0B0B0E"); p.d.ellipse((3, 3, 14, 14), outline=rgb("3A3E4A"))
    p.e(5, 5, 8, 8, "FF5FA2").e(8, 8, 2, 2, "FFFFFF").p("8A90A0", (4, 3), (3, 4), (13, 14), (14, 13)).l(16, 1, 12, 6, "D5DBE8")
    return p.im.resize((54, 54), Image.NEAREST)

# Glyph bawaan yang saling mirip (5/S, 2/Z, B/C/G) digambar ulang agar terbaca di jam.
REDRAW = {"5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
          "2": [".###.", "#...#", "....#", "..##.", ".#...", "#....", "#####"],
          "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
          "C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
          "G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".###."]}

def font(name, scale):
    chars = sorted({c for g in GENRES for s in g[1:] for c in s} | {c for t in TITLES for s in t for c in s} | {c for u in UI for s in u[1:3] for c in s} | set("0123456789+/#%?!x:-& "))
    F = ImageFont.truetype(os.path.join(ROOT, "tools", "PixelifySans-Medium.ttf"), 1000); cx, cy = 90.2, 88.4
    glyphs = []
    for ch in chars:
        adv = max(3, round(F.getlength(ch) / cx)); cells = []
        if ch != " ":
            im = Image.new("L", (1400, 1500), 0); ImageDraw.Draw(im).text((200, 1100), ch, font=F, fill=255, anchor="ls")
            bb = im.getbbox(); x0 = bb[0]; n = max(1, round((bb[2] - bb[0] - 20) / cx))
            for r in range(10):
                yy = 1100 - (44 + cy * (7 - r))
                cells.append([im.getpixel((min(1399, int(x0 + 55 + cx * i)), int(yy))) > 127 for i in range(n)])
            xoff = max(0, round((x0 - 200) / cx))
        else: n, xoff = 0, 0
        if ch in REDRAW:
            n = 5; cells = [[False] * 5] + [[c == "#" for c in row] for row in REDRAW[ch]] + [[False] * 5] * 2
        glyphs.append((ch, n, xoff, adv, cells))
    W = 256; x = y = 0; pos = []; H = 10 * scale
    for g in glyphs:
        w = g[1] * scale
        if x + w + 1 > W: x, y = 0, y + H + 1
        pos.append((x, y)); x += w + 1
    sheet = Image.new("L", (W, y + H + 1), 0)
    lines = []
    for (ch, n, xo, adv, cells), (px, py) in zip(glyphs, pos):
        for r, row in enumerate(cells):
            for i, on in enumerate(row):
                if on: sheet.paste(255, (px + i * scale, py + r * scale, px + (i + 1) * scale, py + (r + 1) * scale))
        lines.append(f"char id={ord(ch)} x={px} y={py} width={n*scale} height={H if n else 0} xoffset={xo*scale} yoffset=0 xadvance={adv*scale} page=0 chnl=15")
    sheet.save(os.path.join(RES, "fonts", name + ".png"))
    with open(os.path.join(RES, "fonts", name + ".fnt"), "w") as f:
        f.write(f'info face="Pixelify Sans" size={H} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0\n')
        f.write(f"common lineHeight={H} base={8*scale} scaleW={W} scaleH={sheet.height} pages=1 packed=0 alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0\n")
        f.write(f'page id=0 file="{name}.png"\nchars count={len(lines)}\n' + "\n".join(lines) + "\n")

HDR = '<?xml version="1.0" encoding="UTF-8"?>\n<!-- Dibuat oleh tools/gen_assets.py -->\n'
def strings(lang, col):
    o = [HDR + "<resources>"]
    for u in UI: o.append(f'    <string id="{u[0]}"{" scope=%sglance%s" % (chr(34), chr(34)) if u[3] else ""}>{escape(u[1+col])}</string>')
    for i, g in enumerate(GENRES):
        o.append(f'    <string id="Genre{i}">{escape(g[1+col])}</string>'); o.append(f'    <string id="Dj{i}">{escape(g[3+col])}</string>')
    for i, t in enumerate(TITLES): o.append(f'    <string id="V{i:02d}" scope="glance">{escape(t[col])}</string>')
    with open(os.path.join(ROOT, lang, "strings", "strings.xml"), "w") as f: f.write("\n".join(o) + "\n</resources>\n")

if __name__ == "__main__":
    for i, p in enumerate(LABELS): round_mask(p.im).save(os.path.join(RES, "drawables", "labels", f"{i:02d}.png"))
    for i in range(6): dj(i).save(os.path.join(RES, "drawables", "djs", f"{i}.png"))
    launcher().save(os.path.join(RES, "drawables", "launcher_icon.png"))
    with open(os.path.join(RES, "drawables", "drawables.xml"), "w") as f:
        f.write(HDR + '<drawables>\n    <bitmap id="LauncherIcon" filename="launcher_icon.png" />\n')
        for i in range(48): f.write(f'    <bitmap id="L{i:02d}" filename="labels/{i:02d}.png" dithering="none" />\n')
        for i in range(6): f.write(f'    <bitmap id="D{i}" filename="djs/{i}.png" dithering="none" scope="glance" />\n')
        f.write("</drawables>\n")
    font("pixel_s", 3); font("pixel_m", 4)
    with open(os.path.join(RES, "fonts", "fonts.xml"), "w") as f:
        f.write(HDR + '<fonts>\n    <font id="PixelS" filename="pixel_s.fnt" />\n    <font id="PixelM" filename="pixel_m.fnt" />\n</fonts>\n')
    strings("resources", 0); strings("resources-ind", 1)
