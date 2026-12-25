"""48 sky-object sprites, 32x32, drawn from code so they can be edited and rebuilt."""
import math
from PIL import Image, ImageDraw

W = 32
INK = (24, 20, 48)
BLUSH = (255, 140, 160)


def hx(c):
    return c if isinstance(c, tuple) else tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))


class Spr:
    def __init__(self):
        self.im = Image.new("RGBA", (W, W), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)
        self.d.fontmode = "1"

    def px(self, pts, c):
        for x, y in pts:
            if 0 <= x < W and 0 <= y < W:
                self.im.putpixel((x, y), hx(c) + (255,))

    def el(self, x0, y0, x1, y1, c):
        self.d.ellipse((x0, y0, x1, y1), fill=hx(c) + (255,))

    def rc(self, x0, y0, x1, y1, c):
        self.d.rectangle((x0, y0, x1, y1), fill=hx(c) + (255,))

    def pg(self, pts, c):
        self.d.polygon(pts, fill=hx(c) + (255,))

    def ln(self, pts, c, w=1):
        self.d.line(pts, fill=hx(c) + (255,), width=w)

    def arc(self, box, a, b, c, w=1):
        self.d.arc(box, a, b, fill=hx(c) + (255,), width=w)

    def cut(self, x0, y0, x1, y1):
        self.d.ellipse((x0, y0, x1, y1), fill=(0, 0, 0, 0))

    def ball(self, cx, cy, r, light, mid, dark, sy=1.0):
        """Shaded sphere lit from the top left."""
        for y in range(W):
            for x in range(W):
                dx, dy = (x - cx) / r, (y - cy) / (r * sy)
                if dx * dx + dy * dy <= 1.0:
                    t = dx * 0.6 + dy * 0.8
                    self.px([(x, y)], light if t < -0.42 else dark if t > 0.45 else mid)

    def face(self, cx, cy, kind="smile", ink=INK, gap=3, blush=True):
        l, r = cx - gap, cx + gap
        if kind == "sleep":
            for e in (l, r):
                self.px([(e - 1, cy), (e, cy + 1), (e + 1, cy)], ink)
            self.px([(cx, cy + 3)], ink)
        elif kind == "happy":
            for e in (l, r):
                self.px([(e - 1, cy + 1), (e, cy), (e + 1, cy + 1)], ink)
            self.px([(cx - 1, cy + 3), (cx, cy + 4), (cx + 1, cy + 3)], ink)
        elif kind == "wow":
            for e in (l, r):
                self.px([(e, cy), (e, cy + 1)], ink)
            self.px([(cx, cy + 3), (cx, cy + 4)], ink)
        else:
            for e in (l, r):
                self.px([(e, cy), (e, cy + 1)], ink)
            self.px([(cx - 1, cy + 3), (cx, cy + 4), (cx + 1, cy + 3)], ink)
        if blush:
            self.px([(l - 2, cy + 2), (r + 2, cy + 2)], BLUSH)

    def spark(self, x, y, c="FFFFFF", n=1):
        self.px([(x, y)], c)
        for i in range(1, n + 1):
            self.px([(x - i, y), (x + i, y), (x, y - i), (x, y + i)], c)

    def star(self, cx, cy, r, c, inner=0.45, rot=-90, n=5):
        pts = []
        for i in range(n * 2):
            q = r if i % 2 == 0 else r * inner
            a = math.radians(rot + i * 180 / n)
            pts.append((cx + q * math.cos(a), cy + q * math.sin(a)))
        self.pg(pts, c)

    def constellation(self, body, pts, edges, line, node="FFFFFF", glow="FFE48A"):
        if body:
            for shape, c in body:
                getattr(self, shape[0])(*shape[1:], c)
        for a, b in edges:
            self.ln([pts[a], pts[b]], line)
        for i, (x, y) in enumerate(pts):
            self.px([(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], glow)
            self.px([(x, y)], node)


def _night_sky():
    out = []
    s = Spr()  # 01 Sleepy Moon
    s.ball(15, 16, 12.6, "FFF6C8", "FFE07A", "E8B84C"); s.cut(15, 0, 35, 20)
    s.face(9, 17, "sleep", gap=3); s.px([(19, 8), (20, 8), (21, 8), (20, 9), (19, 10), (20, 10), (21, 10)], "BFD0FF")
    s.px([(24, 3), (25, 3), (26, 3), (27, 3), (26, 4), (25, 5), (24, 6), (25, 6), (26, 6), (27, 6)], "BFD0FF"); out.append(s)
    s = Spr()  # 02 Shooting Star
    for i, c in enumerate(["3F6BD9", "58A6FF", "9BE1FF"]):
        s.ln([(1 + i * 2, 3 + i * 3), (17, 17 + i)], c, 2); s.ln([(9 + i * 3, 1 + i), (19, 14)], c, 2)
    s.star(20, 20, 11, "FFD84D"); s.star(19, 19, 6, "FFEFA0"); s.face(20, 19, "happy", gap=2, blush=False); out.append(s)
    s = Spr()  # 03 Cat Constellation
    p = [(5, 5), (11, 11), (20, 11), (26, 5), (27, 19), (21, 27), (10, 27), (4, 19)]
    s.constellation([(("pg", p), "26346E")], p, [(i, (i + 1) % 8) for i in range(8)], "7FA0FF")
    s.px([(11, 18), (11, 19), (20, 18), (20, 19)], "FFE48A"); s.px([(15, 22), (16, 22)], "FF9DB5")
    s.px([(14, 24), (15, 23), (16, 23), (17, 24)], "BFD0FF"); out.append(s)
    s = Spr()  # 04 Firefly Cloud
    for b in [(2, 13, 14, 24), (9, 7, 22, 22), (17, 12, 29, 24)]:
        s.el(*b, "5B6AA8")
    for b in [(4, 14, 13, 21), (11, 8, 20, 18), (19, 13, 27, 20)]:
        s.el(*b, "8493D1")
    s.rc(6, 20, 25, 24, "5B6AA8"); s.face(15, 15, "smile")
    for x, y in [(5, 5), (26, 7), (4, 28), (15, 29), (27, 28), (21, 3)]:
        s.spark(x, y, "9BE85A"); s.px([(x, y)], "F6FFB0")
    out.append(s)
    s = Spr()  # 05 Evening Star
    s.star(16, 16, 15.5, "FF9A5C", 0.3, -90, 4); s.star(16, 16, 11, "FFC36B", 0.55, -45, 4)
    s.ball(16, 16, 7, "FFF3C4", "FFE08A", "FFC36B"); s.face(16, 15, "smile", gap=2); out.append(s)
    s = Spr()  # 06 Bunny Constellation
    p = [(9, 2), (12, 13), (19, 13), (23, 2), (25, 20), (20, 28), (11, 28), (6, 20)]
    s.constellation([(("pg", [(7, 3), (11, 3), (14, 14), (8, 15)]), "4A2C66"), (("pg", [(21, 3), (25, 3), (24, 15), (17, 14)]), "4A2C66"), (("el", 6, 12, 25, 28), "4A2C66")],
                    p, [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 7), (7, 0)], "D59BFF")
    s.px([(12, 19), (12, 20), (19, 19), (19, 20)], "FFFFFF"); s.px([(15, 22), (16, 22)], "FF9DB5"); s.px([(15, 24), (16, 24)], "FFFFFF"); out.append(s)
    s = Spr()  # 07 Owl Cloud
    s.el(5, 6, 26, 28, "8E9BD6"); s.pg([(6, 4), (12, 8), (6, 13)], "8E9BD6"); s.pg([(25, 4), (19, 8), (25, 13)], "8E9BD6")
    s.el(1, 20, 12, 29, "B9C3F0"); s.el(9, 22, 22, 31, "B9C3F0"); s.el(19, 20, 30, 29, "B9C3F0")
    s.el(7, 10, 15, 18, "FFFFFF"); s.el(16, 10, 24, 18, "FFFFFF"); s.el(10, 12, 13, 16, INK); s.el(18, 12, 21, 16, INK)
    s.px([(11, 13), (19, 13)], "FFFFFF"); s.pg([(14, 17), (17, 17), (15, 20)], "FFB347"); out.append(s)
    s = Spr()  # 08 Twin Stars
    s.star(10, 12, 10.5, "FFD84D"); s.star(10, 12, 7, "FFE98A"); s.star(22, 20, 10.5, "6FD6FF"); s.star(22, 20, 7, "B5ECFF")
    s.face(10, 11, "happy", gap=2, blush=False); s.face(22, 19, "smile", gap=2, blush=False)
    s.px([(15, 17), (17, 17), (15, 18), (16, 18), (17, 18), (16, 19)], "FF6F91"); s.spark(26, 5); s.spark(5, 27); out.append(s)
    s = Spr()  # 09 Paper Lantern
    s.el(6, 5, 25, 25, "E8553D"); s.el(9, 6, 22, 25, "FF8A4A"); s.el(12, 7, 19, 24, "FFC25C")
    s.rc(11, 3, 20, 5, "7A3B2E"); s.rc(11, 25, 20, 26, "7A3B2E"); s.ln([(15, 0), (15, 3)], "7A3B2E")
    s.face(16, 14, "smile"); s.ln([(13, 27), (13, 30)], "FFD84D"); s.ln([(16, 27), (16, 31)], "FFD84D"); s.ln([(19, 27), (19, 30)], "FFD84D"); out.append(s)
    s = Spr()  # 10 Moon Moth
    for m in (0, 1):
        f = (lambda x: 31 - x) if m else (lambda x: x)
        s.pg([(f(15), 12), (f(3), 4), (f(1), 12), (f(8), 19), (f(15), 18)], "A6F0C6")
        s.pg([(f(14), 18), (f(6), 19), (f(5), 30), (f(9), 27), (f(14), 21)], "6CCB9F")
        s.px([(f(6), 10), (f(7), 10), (f(6), 11), (f(7), 11)], "FFF6C8"); s.px([(f(5), 9), (f(8), 12)], "3E8E6E")
        s.ln([(f(14), 8), (f(11), 4)], "FFF6C8")
    s.el(13, 8, 18, 13, "FFF6C8"); s.rc(14, 13, 17, 23, "EAD9A0"); s.px([(14, 10), (17, 10)], INK); s.px([(13, 12), (18, 12)], BLUSH); out.append(s)
    s = Spr()  # 11 Little Dipper
    p = [(3, 5), (9, 8), (14, 13), (17, 19), (15, 27), (26, 29), (28, 20)]
    s.constellation([(("pg", [(17, 19), (15, 27), (26, 29), (28, 20)]), "1F4B73")], p, [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 3)], "6FD6FF")
    s.px([(20, 23), (24, 23)], "FFFFFF"); s.px([(21, 25), (22, 26), (23, 25)], "FFFFFF"); s.spark(24, 8, "FFE48A"); s.spark(6, 22, "FFE48A"); out.append(s)
    s = Spr()  # 12 Night Rainbow
    for i, c in enumerate(["FF6F91", "FFB347", "FFE66D", "7BE495", "6FB7FF", "B58CFF"]):
        s.arc((2 + i * 2, 6 + i * 2, 29 - i * 2, 40 - i * 2), 180, 360, c, 2)
    s.rc(0, 24, 31, 31, (0, 0, 0)); s.im.paste((0, 0, 0, 0), (0, 24, 32, 32))
    for b in [(0, 20, 11, 28), (20, 20, 31, 28)]:
        s.el(*b, "DCE4FF")
    s.face(5, 23, "sleep", gap=2, blush=False); s.face(26, 23, "smile", gap=2, blush=False); s.spark(16, 2, "FFFFFF"); s.spark(27, 4, "FFE48A"); out.append(s)
    return out


def _solar():
    out = []
    s = Spr()  # 13 Mini Ringed Planet
    s.arc((0, 11, 31, 22), 180, 360, "C9A2FF", 2); s.ball(16, 15, 9.6, "FFE0A8", "FFB866", "E08A45")
    s.rc(8, 12, 23, 12, "FFD08A"); s.arc((0, 11, 31, 22), 0, 180, "E5D0FF", 2); s.face(16, 14, "smile"); s.spark(27, 4); s.spark(4, 27, "FFE48A"); out.append(s)
    s = Spr()  # 14 Ice Comet
    for i, c in enumerate(["2E5FA8", "4C9BE8", "9BE1FF"]):
        s.pg([(30 - i, 1 + i), (9 + i, 13 + i * 2), (20 - i * 2, 24 - i)], c)
    s.ball(11, 21, 9, "FFFFFF", "BDEBFF", "7CC4F2"); s.face(11, 20, "wow"); s.px([(27, 12), (23, 5), (19, 8)], "FFFFFF"); out.append(s)
    s = Spr()  # 15 Duck Satellite
    s.rc(0, 14, 8, 21, "3F6BD9"); s.rc(23, 14, 31, 21, "3F6BD9")
    for x in (2, 5, 25, 28):
        s.ln([(x, 14), (x, 21)], "9BC4FF")
    s.ln([(0, 17), (8, 17)], "9BC4FF"); s.ln([(23, 17), (31, 17)], "9BC4FF")
    s.el(8, 14, 23, 28, "FFD84D"); s.el(9, 4, 22, 17, "FFE66D"); s.px([(12, 9), (12, 10), (19, 9), (19, 10)], INK)
    s.el(12, 11, 19, 14, "FF9A3C"); s.ln([(13, 13), (18, 13)], "D9731F"); s.ln([(16, 0), (16, 4)], "C7CEDB"); s.px([(15, 0), (16, 0), (17, 0)], "FF6F6F"); s.px([(10, 12), (21, 12)], BLUSH); out.append(s)
    s = Spr()  # 16 Cheese Asteroid
    s.pg([(5, 11), (13, 4), (24, 5), (29, 14), (26, 25), (15, 29), (5, 23), (2, 17)], "FFCB45"); s.pg([(5, 11), (13, 4), (24, 5), (27, 9), (14, 9), (4, 17)], "FFE58A")
    for b in [(6, 18, 10, 22), (22, 18, 26, 23), (19, 6, 22, 9), (12, 24, 16, 27), (8, 8, 10, 10)]:
        s.el(*b, "D9952B")
    s.face(16, 14, "happy"); out.append(s)
    s = Spr()  # 17 Smiling Planet
    s.ball(16, 16, 13, "8DF0B8", "4CCB8A", "2D9C74"); s.pg([(6, 11), (12, 7), (14, 10), (9, 14)], "4AA8FF"); s.pg([(20, 24), (26, 20), (24, 25), (20, 27)], "2F7ED1")
    s.pg([(20, 5), (25, 9), (22, 10)], "4AA8FF"); s.face(16, 15, "happy", gap=4); out.append(s)
    s = Spr()  # 18 Sunny Sun
    for a in range(0, 360, 45):
        q = math.radians(a); x, y = 16 + 13.5 * math.cos(q), 16 + 13.5 * math.sin(q); n = (-math.sin(q) * 3, math.cos(q) * 3)
        s.pg([(x + 2 * math.cos(q), y + 2 * math.sin(q)), (16 + 9 * math.cos(q) + n[0], 16 + 9 * math.sin(q) + n[1]), (16 + 9 * math.cos(q) - n[0], 16 + 9 * math.sin(q) - n[1])], "FF9A3C")
    s.ball(16, 16, 9.6, "FFF3A8", "FFD84D", "FFB83C"); s.face(16, 15, "happy"); out.append(s)
    s = Spr()  # 19 Red Planet Sprout
    s.ball(16, 20, 11, "FF9A78", "E8603F", "B8402F"); s.el(20, 23, 23, 25, "A83A2A"); s.el(7, 21, 9, 23, "A83A2A")
    s.ln([(16, 9), (16, 4)], "4CCB6A", 2); s.el(8, 1, 15, 5, "7BE495"); s.el(17, 0, 24, 4, "7BE495"); s.face(16, 18, "smile"); out.append(s)
    s = Spr()  # 20 Storm Giant
    s.ball(16, 16, 13.5, "FFE0B8", "E8AE7A", "C07F55")
    for y, c in [(7, "C98A5E"), (8, "C98A5E"), (22, "A9633F"), (23, "A9633F"), (26, "F2C79B")]:
        w = int(math.sqrt(max(0, 13.5 ** 2 - (y - 16) ** 2))); s.ln([(16 - w, y), (16 + w, y)], c)
    s.el(19, 17, 26, 21, "D9482F"); s.el(21, 18, 24, 20, "FF9A78"); s.face(13, 13, "wow"); out.append(s)
    s = Spr()  # 21 Rover Snail
    s.ball(19, 14, 9.5, "D9E2F2", "A9B6D3", "7886AB"); s.arc((13, 8, 25, 20), 0, 300, "5B688F", 2); s.px([(19, 14), (20, 14)], "5B688F")
    s.el(1, 14, 11, 26, "FFC9A3"); s.rc(5, 21, 28, 26, "FFC9A3"); s.ln([(3, 15), (1, 9)], "FFC9A3"); s.ln([(8, 15), (9, 9)], "FFC9A3"); s.px([(1, 8), (9, 8)], "FF6F6F")
    s.px([(4, 18), (4, 19), (8, 18), (8, 19)], INK); s.px([(5, 22), (6, 22), (7, 22)], INK)
    for x in (8, 16, 24):
        s.el(x - 2, 25, x + 2, 29, "4A5478"); s.px([(x, 27)], "D9E2F2")
    out.append(s)
    s = Spr()  # 22 Sock Meteor
    s.pg([(31, 0), (17, 4), (27, 15)], "FF6B3C"); s.pg([(29, 2), (18, 6), (25, 13)], "FFC25C")
    s.pg([(13, 3), (24, 12), (17, 21), (13, 28), (5, 29), (2, 23), (7, 17)], "F2F4FF"); s.pg([(13, 3), (24, 12), (22, 15), (11, 6)], "FF6F91")
    s.pg([(9, 11), (18, 19), (17, 21), (7, 14)], "FF6F91"); s.pg([(2, 23), (5, 20), (9, 28), (5, 29)], "FF6F91"); s.face(11, 21, "smile", gap=2, blush=False); out.append(s)
    s = Spr()  # 23 Toy Rocket
    s.pg([(10, 18), (3, 26), (10, 25)], "FF5C5C"); s.pg([(21, 18), (28, 26), (21, 25)], "FF5C5C"); s.el(9, 4, 22, 28, "F2F4FF"); s.rc(9, 24, 22, 28, (0, 0, 0)); s.im.paste((0, 0, 0, 0), (9, 25, 23, 29))
    s.pg([(11, 8), (15, 0), (16, 0), (20, 8)], "FF5C5C"); s.el(11, 10, 20, 19, "4AA8FF"); s.el(12, 11, 19, 18, "BDEBFF"); s.px([(14, 14), (17, 14)], INK); s.px([(15, 16), (16, 16)], INK)
    s.pg([(12, 25), (19, 25), (16, 31)], "FFB347"); s.pg([(14, 25), (17, 25), (16, 28)], "FFF3A8"); out.append(s)
    s = Spr()  # 24 Eclipse Donut
    s.ball(16, 16, 13.5, "FFC36B", "E89A4A", "B86F34"); s.el(4, 4, 27, 26, "6A3FA8"); s.el(6, 5, 24, 23, "8A5FD0")
    s.cut(12, 12, 20, 20); s.px([(8, 9), (15, 6), (22, 8), (25, 14), (7, 17), (22, 22), (13, 24)], "FFE66D"); s.px([(11, 7), (24, 11), (6, 13), (18, 24), (9, 21), (19, 7)], "7BE495"); s.px([(9, 12), (22, 12)], "FFFFFF"); out.append(s)
    return out


def _nebula():
    out = []
    s = Spr()  # 25 Cotton Nebula
    for b, c in [((2, 10, 15, 24), "FF9DC9"), ((8, 4, 23, 19), "FFC2E0"), ((16, 9, 30, 23), "D59BFF"), ((6, 15, 25, 28), "FFB3D5")]:
        s.el(*b, c)
    s.el(11, 6, 18, 11, "FFE4F2"); s.face(16, 17, "happy"); s.spark(5, 5, "FFFFFF"); s.spark(27, 27, "FFFFFF"); out.append(s)
    s = Spr()  # 26 Sleepy Black Hole
    s.el(0, 10, 31, 23, "FF7A3C"); s.el(3, 12, 28, 21, "FFC25C"); s.ball(16, 16, 10, "3A2A66", "1E1640", "120C2B")
    s.arc((0, 10, 31, 23), 10, 170, "FFE08A", 2); s.face(16, 13, "sleep", "FFFFFF"); s.px([(25, 2), (26, 2), (27, 2), (26, 3), (25, 4), (26, 4), (27, 4)], "BFD0FF"); out.append(s)
    s = Spr()  # 27 Whale Constellation
    p = [(3, 17), (8, 9), (17, 8), (24, 15), (30, 8), (27, 20), (17, 26), (7, 24)]
    s.constellation([(("pg", [(3, 17), (8, 9), (17, 8), (24, 15), (27, 20), (17, 26), (7, 24)]), "1E4470"), (("pg", [(24, 15), (30, 8), (27, 20)]), "1E4470")], p, [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 7), (7, 0)], "5CC8FF")
    s.px([(9, 16), (9, 17)], "FFFFFF"); s.px([(8, 20), (9, 21), (10, 21), (11, 20)], "BDEBFF"); s.px([(12, 5), (12, 4), (10, 2), (11, 3), (13, 3), (14, 2)], "9BE1FF"); out.append(s)
    s = Spr()  # 28 Candy Cluster
    for x, y, c, l in [(9, 9, "FF6F91", "FFC2D1"), (22, 8, "6FD6FF", "D5F5FF"), (16, 17, "FFD84D", "FFF6C8"), (8, 26, "9BE85A", "DDFFB8"), (24, 26, "C98AFF", "EBD5FF")]:
        s.pg([(x - 7, y - 3), (x - 7, y + 3), (x - 3, y)], c); s.pg([(x + 7, y - 3), (x + 7, y + 3), (x + 3, y)], c); s.el(x - 4, y - 4, x + 4, y + 4, c); s.px([(x - 2, y - 2), (x - 1, y - 3), (x - 2, y - 1)], l)
    s.face(16, 16, "smile", gap=2, blush=False); out.append(s)
    s = Spr()  # 29 Jellyfish Nebula
    s.el(5, 2, 26, 24, "B58CFF"); s.im.paste((0, 0, 0, 0), (0, 15, 32, 32)); s.el(8, 4, 17, 10, "DCC8FF"); s.rc(5, 14, 26, 15, "8A5FD0")
    for i, x in enumerate((7, 12, 19, 24)):
        s.ln([(x, 16), (x - 1, 20), (x + 1, 24), (x - 1, 29)], ["FF9DC9", "6FD6FF"][i % 2])
    s.ln([(16, 16), (15, 21), (17, 26), (16, 31)], "FFE48A"); s.face(16, 10, "smile"); out.append(s)
    s = Spr()  # 30 Heart Nebula
    s.el(2, 4, 17, 19, "FF5C8A"); s.el(14, 4, 29, 19, "FF5C8A"); s.pg([(3, 15), (28, 15), (16, 29)], "FF5C8A"); s.el(5, 6, 12, 12, "FF9DB9"); s.pg([(20, 24), (28, 14), (28, 11), (16, 27)], "C93A78")
    s.face(16, 14, "happy"); s.spark(28, 27, "FFC2D1"); s.spark(3, 26, "FFC2D1"); out.append(s)
    s = Spr()  # 31 Baby Star
    s.star(16, 17, 14.5, "FFE66D", 0.55); s.star(16, 17, 10, "FFF3A8", 0.6); s.face(16, 16, "wow", gap=3); s.el(14, 19, 18, 22, "6FD6FF"); s.px([(16, 20), (16, 21)], "FFFFFF")
    s.px([(16, 1), (17, 0), (18, 1), (17, 2)], "FFB347"); out.append(s)
    s = Spr()  # 32 Turtle Constellation
    p = [(5, 18), (9, 9), (17, 6), (24, 11), (26, 19), (30, 14), (21, 26), (9, 26)]
    s.constellation([(("pg", [(5, 18), (9, 9), (17, 6), (24, 11), (26, 19)]), "1D5B4A"), (("el", 24, 11, 31, 19), "2D7A5C"), (("rc", 8, 19, 12, 25), "2D7A5C"), (("rc", 19, 19, 23, 25), "2D7A5C")],
                    p, [(0, 1), (1, 2), (2, 3), (3, 4), (4, 0), (3, 5), (5, 4), (4, 6), (0, 7)], "7BE495")
    s.ln([(9, 9), (14, 18)], "3FA67A"); s.ln([(17, 6), (19, 18)], "3FA67A"); s.px([(28, 13), (28, 14)], "FFFFFF"); out.append(s)
    s = Spr()  # 33 Butterfly Nebula
    for m in (0, 1):
        f = (lambda x: 31 - x) if m else (lambda x: x)
        s.pg([(f(14), 15), (f(8), 3), (f(1), 5), (f(2), 15)], "FF8A4A"); s.pg([(f(13), 13), (f(8), 6), (f(4), 8), (f(5), 13)], "FFD08A")
        s.pg([(f(14), 16), (f(3), 18), (f(5), 28), (f(11), 26)], "D957A8"); s.pg([(f(12), 18), (f(6), 20), (f(7), 25), (f(10), 24)], "FF9DD6"); s.ln([(f(15), 9), (f(12), 4)], "FFFFFF")
    s.rc(14, 9, 17, 24, "5B2E7A"); s.el(13, 7, 18, 12, "7A45A0"); s.px([(14, 9), (17, 9)], "FFFFFF"); out.append(s)
    s = Spr()  # 34 Blinking Pulsar
    s.pg([(13, 12), (0, 1), (4, 0), (18, 12)], "3F8FD9"); s.pg([(13, 20), (27, 31), (31, 30), (18, 18)], "3F8FD9"); s.ln([(2, 1), (15, 14)], "BDEBFF"); s.ln([(17, 18), (30, 31)], "BDEBFF")
    s.arc((3, 3, 28, 28), 290, 360, "6FD6FF"); s.arc((3, 3, 28, 28), 110, 180, "6FD6FF"); s.ball(16, 16, 8, "FFFFFF", "C8F0FF", "8ACBF2")
    s.px([(13, 14), (13, 15), (18, 15), (19, 14), (20, 15)], INK); s.px([(15, 18), (16, 18), (17, 18)], INK); s.px([(11, 17), (21, 17)], BLUSH); out.append(s)
    s = Spr()  # 35 Mushroom Nebula
    s.el(3, 2, 28, 26, "E8456B"); s.im.paste((0, 0, 0, 0), (0, 15, 32, 32)); s.rc(3, 13, 28, 15, "B8305A"); s.rc(11, 16, 20, 28, "FFF0DC"); s.el(9, 24, 22, 30, "FFF0DC")
    for b in [(7, 6, 11, 10), (15, 4, 20, 9), (22, 8, 26, 12), (13, 10, 15, 12)]:
        s.el(*b, "FFE4F2")
    s.face(16, 19, "smile", gap=2); s.spark(4, 23, "9BE85A"); s.spark(27, 21, "9BE85A"); out.append(s)
    s = Spr()  # 36 Fox Constellation
    p = [(4, 4), (11, 9), (20, 9), (27, 4), (28, 16), (16, 28), (3, 16)]
    s.constellation([(("pg", p), "6E3418"), (("pg", [(16, 28), (8, 20), (12, 18), (16, 21), (20, 18), (23, 21)]), "C9A48A")], p, [(i, (i + 1) % 7) for i in range(7)], "FF9A5C")
    s.px([(10, 15), (10, 16), (21, 15), (21, 16)], "FFFFFF"); s.px([(15, 24), (16, 24), (17, 24), (16, 25)], INK); out.append(s)
    return out


def _secrets():
    out = []
    s = Spr()  # 37 Cat UFO
    s.pg([(9, 23), (22, 23), (28, 31), (3, 31)], "3E6E4A"); s.pg([(12, 23), (19, 23), (22, 31), (9, 31)], "6FBF6A"); s.el(7, 3, 24, 22, "9BD9FF")
    s.el(9, 7, 22, 19, "FFB866"); s.pg([(9, 11), (9, 4), (14, 8)], "FFB866"); s.pg([(22, 11), (22, 4), (17, 8)], "FFB866"); s.face(16, 11, "smile"); s.px([(16, 13)], "FF6F91")
    s.el(1, 15, 30, 25, "8E9BC6"); s.el(3, 15, 28, 21, "C7CEE8")
    for x, c in [(6, "FF6F6F"), (12, "FFE66D"), (19, "7BE495"), (25, "6FD6FF")]:
        s.el(x - 1, 20, x + 1, 22, c)
    out.append(s)
    s = Spr()  # 38 Space Tea Station
    s.arc((20, 11, 30, 21), 270, 90, "F2F4FF", 2); s.pg([(4, 10), (25, 10), (22, 24), (7, 24)], "F2F4FF"); s.el(3, 7, 26, 13, "C7CEE8"); s.el(5, 8, 24, 12, "C98A4A")
    s.el(1, 23, 28, 28, "6FD6FF"); s.el(4, 23, 25, 26, "BDEBFF"); s.face(15, 16, "happy"); s.ln([(10, 5), (11, 3), (10, 1)], "BFD0FF"); s.ln([(15, 5), (16, 3), (15, 0)], "BFD0FF"); s.ln([(20, 5), (21, 3), (20, 1)], "BFD0FF")
    s.px([(5, 29), (14, 30), (24, 29)], "FF6F6F"); out.append(s)
    s = Spr()  # 39 Golden Spiral Galaxy
    for arm in (0, 180):
        for i in range(120):
            t = i / 119; a = math.radians(arm + t * 400); r = 2 + t * 13; x, y = 16 + r * math.cos(a), 16 + r * math.sin(a) * 0.8
            c = "FFF3A8" if t < 0.35 else "FFD84D" if t < 0.7 else "D9952B"; s.px([(round(x), round(y))] + ([(round(x) + 1, round(y)), (round(x), round(y) + 1)] if t < 0.85 else []), c)
    s.el(10, 11, 22, 21, "FFF6C8"); s.face(16, 15, "smile", gap=3); s.spark(4, 4, "FFE48A"); s.spark(28, 28, "FFE48A"); out.append(s)
    s = Spr()  # 40 Star Dragon
    s.ln([(8, 27), (17, 29), (25, 25), (26, 18), (19, 14)], "3FA6A0", 5); s.ln([(8, 27), (3, 23)], "3FA6A0", 3); s.pg([(1, 19), (6, 21), (3, 25)], "FFD84D"); s.el(5, 4, 21, 18, "5CD6C8"); s.el(3, 10, 14, 18, "8DF0E0")
    s.pg([(10, 5), (8, 0), (13, 4)], "FFD84D"); s.pg([(17, 5), (20, 0), (20, 7)], "FFD84D"); s.px([(9, 9), (9, 10), (15, 9), (15, 10)], INK); s.px([(5, 13), (8, 13)], "2D7A7A"); s.px([(6, 16), (7, 16), (8, 16), (9, 15)], INK); s.px([(17, 12)], BLUSH)
    s.px([(24, 20), (22, 27), (15, 28), (26, 23)], "FFF6C8"); s.pg([(23, 16), (30, 9), (30, 18), (26, 20)], "C98AFF"); out.append(s)
    s = Spr()  # 41 Cosmic Egg
    s.ball(16, 17, 11.5, "8A7BE8", "5B4AC2", "3C2E8F", 1.2); s.ln([(5, 16), (9, 19), (12, 15), (16, 19), (20, 15), (24, 19), (27, 16)], "FFE66D"); s.ln([(5, 15), (9, 18), (12, 14), (16, 18), (20, 14), (24, 18), (27, 15)], "FFF6C8")
    s.px([(12, 8), (19, 6), (21, 11), (10, 12)], "FFFFFF"); s.face(16, 22, "sleep", "FFFFFF"); s.spark(3, 5, "FFE48A"); s.spark(28, 6, "FFE48A"); out.append(s)
    s = Spr()  # 42 Wormhole Door
    s.el(2, 0, 29, 31, "3C2E8F"); s.el(5, 3, 26, 29, "6A4FD9"); s.el(8, 5, 23, 27, "B58CFF"); s.rc(10, 9, 21, 27, "8A4B2E"); s.el(10, 4, 21, 14, "8A4B2E"); s.rc(12, 11, 19, 25, "B86F42"); s.el(12, 6, 19, 14, "B86F42")
    s.px([(19, 18), (19, 19)], "FFE66D"); s.px([(14, 12), (14, 13), (17, 12), (17, 13)], INK); s.px([(14, 16), (15, 17), (16, 17), (17, 16)], INK); s.px([(4, 8), (27, 22), (6, 25), (25, 6)], "FFFFFF"); out.append(s)
    s = Spr()  # 43 Space Octopus
    for x0, x1, x2 in [(8, 3, 2), (11, 8, 9), (21, 24, 23), (24, 29, 30)]:
        s.ln([(x0, 18), (x1, 23), (x2, 28)], "D9578A", 3)
    s.ln([(16, 20), (16, 29)], "D9578A", 3); s.ball(16, 13, 10.5, "FFB0CC", "FF7AA8", "D9578A"); s.arc((3, 0, 28, 25), 200, 340, "BDEBFF", 1); s.face(16, 13, "happy", gap=4); s.px([(3, 28), (9, 28), (16, 30), (23, 28), (29, 28)], "FFD5E4"); out.append(s)
    s = Spr()  # 44 Message Bottle
    s.pg([(3, 21), (10, 28), (23, 16), (16, 8)], "6FD6C8"); s.pg([(15, 9), (22, 16), (27, 9), (22, 4)], "6FD6C8"); s.pg([(5, 21), (10, 26), (21, 15), (16, 10)], "BDF5EC"); s.pg([(22, 5), (26, 9), (30, 5), (26, 1)], "C98A4A")
    s.pg([(8, 19), (12, 23), (19, 16), (15, 12)], "FFF0DC"); s.px([(12, 17), (13, 18), (15, 15), (16, 16)], "D9578A"); s.px([(11, 20), (14, 14)], INK); s.spark(5, 8, "FFE48A"); s.spark(25, 25, "FFE48A"); out.append(s)
    s = Spr()  # 45 Crystal Planet
    s.pg([(16, 1), (27, 9), (29, 20), (16, 31), (3, 20), (5, 9)], "5CC8FF"); s.pg([(16, 1), (5, 9), (12, 12)], "D5F5FF"); s.pg([(16, 1), (27, 9), (20, 12)], "9BE1FF"); s.pg([(5, 9), (3, 20), (12, 12)], "9BE1FF"); s.pg([(27, 9), (29, 20), (20, 12)], "3F8FD9")
    s.pg([(3, 20), (16, 31), (12, 22)], "3F8FD9"); s.pg([(29, 20), (16, 31), (20, 22)], "2E5FA8"); s.pg([(12, 12), (20, 12), (23, 17), (20, 22), (12, 22), (9, 17)], "BDEBFF"); s.face(16, 15, "smile"); out.append(s)
    s = Spr()  # 46 Tiny Robot
    s.ln([(16, 1), (16, 5)], "8E9BC6"); s.px([(15, 0), (16, 0), (17, 0), (16, 1)], "FF6F6F"); s.rc(6, 5, 25, 18, "C7CEE8"); s.rc(8, 7, 23, 16, "1E2A52"); s.px([(12, 10), (12, 11), (19, 10), (19, 11)], "6FFFE0"); s.px([(13, 13), (14, 14), (15, 14), (16, 14), (17, 14), (18, 13)], "6FFFE0")
    s.rc(4, 9, 5, 14, "8E9BC6"); s.rc(26, 9, 27, 14, "8E9BC6"); s.rc(9, 19, 22, 27, "8E9BC6"); s.rc(13, 21, 18, 25, "FFE66D"); s.rc(5, 20, 8, 24, "C7CEE8"); s.rc(23, 20, 26, 24, "C7CEE8"); s.rc(10, 28, 13, 30, "5B688F"); s.rc(18, 28, 21, 30, "5B688F"); out.append(s)
    s = Spr()  # 47 Cosmic Lighthouse
    s.pg([(14, 7), (0, 1), (0, 12)], "FFE48A"); s.pg([(18, 7), (31, 2), (31, 13)], "B89A4A"); s.pg([(12, 11), (19, 11), (22, 27), (9, 27)], "F2F4FF"); s.pg([(11, 15), (20, 15), (21, 19), (10, 19)], "FF5C5C"); s.rc(12, 5, 19, 10, "FFF6C8"); s.pg([(11, 5), (20, 5), (16, 0)], "FF5C5C")
    s.px([(14, 7), (17, 7)], INK); s.px([(15, 9), (16, 9)], INK); s.rc(14, 22, 17, 27, "5B3A8A"); s.el(3, 26, 28, 31, "5B688F"); s.el(6, 26, 25, 29, "8E9BC6"); out.append(s)
    s = Spr()  # 48 Crown of the Cosmos
    s.pg([(4, 25), (2, 9), (10, 16), (16, 4), (22, 16), (30, 9), (28, 25)], "FFD84D"); s.rc(4, 22, 28, 27, "E8A83C"); s.pg([(4, 21), (3, 12), (9, 18), (8, 21)], "FFF3A8")
    for x, y, c in [(2, 8, "FF6F91"), (16, 3, "6FD6FF"), (30, 8, "9BE85A")]:
        s.el(x - 2 if x > 2 else 0, y - 2, min(31, x + 2), y + 2, c)
    s.px([(8, 25), (12, 25), (20, 25), (24, 25)], "FFFFFF"); s.el(14, 23, 18, 26, "C98AFF"); s.face(16, 16, "happy"); s.spark(8, 3); s.spark(24, 3); out.append(s)
    return out


def all_sprites():
    return [s.im for s in _night_sky() + _solar() + _nebula() + _secrets()]
