"""A small stand-in for Toybox.Graphics.Dc, plus ports of Theme, Hud and Icons.

Draws with the app's own bitmap fonts (resources*/fonts/*.fnt) at the real
screen size, and records every text it draws, so render_screens.py can find
clipped, cut or overlapping text. This is an approximation of the watch, not
the Connect IQ simulator: anti-aliasing, the system menu frame and the system
glance font are not reproduced.
"""
import math
import os
import re

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FONT_DIRS = {390: "resources/fonts", 416: "resources-round-416x416/fonts", 454: "resources-round-454x454/fonts"}

JUSTIFY_RIGHT, JUSTIFY_CENTER, JUSTIFY_LEFT, JUSTIFY_VCENTER = 0, 1, 2, 4
ARC_CCW, ARC_CW = 0, 1


def rgb(c):
    return ((c >> 16) & 255, (c >> 8) & 255, c & 255)


def idiv(a, b):
    """Monkey C integer division (truncates toward zero)."""
    q = abs(a) // abs(b)
    return q if (a >= 0) == (b >= 0) else -q


def num(v):
    """Monkey C toNumber(): truncation toward zero."""
    return int(v)


class Font:
    def __init__(self, path):
        txt = open(path, encoding="utf-8").read()
        self.name = os.path.basename(path)[3:-4]
        self.line_h = int(re.search(r"lineHeight=(\d+)", txt).group(1))
        self.base = int(re.search(r"base=(\d+)", txt).group(1))
        self.chars = {}
        for m in re.finditer(r"char id=(\d+)\s+x=(-?\d+)\s+y=(-?\d+)\s+width=(\d+)\s+height=(\d+)\s+"
                             r"xoffset=(-?\d+)\s+yoffset=(-?\d+)\s+xadvance=(\d+)", txt):
            v = [int(g) for g in m.groups()]
            self.chars[v[0]] = v[1:]
        page = re.search(r'page id=0 file="([^"]+)"', txt).group(1)
        im = Image.open(os.path.join(os.path.dirname(path), page)).convert("RGBA")
        self.mask = np.array(im)[:, :, 3]
        self.kern = {}
        for m in re.finditer(r"kerning first=(\d+)\s+second=(\d+)\s+amount=(-?\d+)", txt):
            self.kern[(int(m.group(1)), int(m.group(2)))] = int(m.group(3))

    def width(self, s):
        w = 0
        prev = None
        for ch in s:
            c = self.chars.get(ord(ch))
            if c:
                w += c[6]
            if prev is not None:
                w += self.kern.get((prev, ord(ch)), 0)
            prev = ord(ch)
        return w

    def missing(self, s):
        return sorted({ch for ch in s if ord(ch) not in self.chars})


_FONTS = {}


def fonts(res):
    if res not in _FONTS:
        d = os.path.join(ROOT, FONT_DIRS[res])
        _FONTS[res] = {k: Font(os.path.join(d, "rc_%s.fnt" % k)) for k in ("label", "small", "body", "title", "num", "hero")}
    return _FONTS[res]


class TextRec:
    def __init__(self, s, font, color, ink, where):
        self.s, self.font, self.color, self.ink, self.where = s, font, color, ink, where


class Canvas:
    """One screen image plus everything drawn into it."""

    def __init__(self, size):
        self.size = size
        self.img = Image.new("RGB", (size, size), (0, 0, 0))
        self.texts = []      # TextRec
        self.events = []     # (kind, detail) from Theme: cut text, smaller font
        self.marks = []      # (kind, (x0, y0, x1, y1)) non-text boxes worth checking

    def event(self, kind, **kw):
        self.events.append((kind, kw))


class Dc:
    """dc of w x h placed at (ox, oy) on the canvas (a menu row is its own dc)."""

    def __init__(self, canvas, res, w=None, h=None, ox=0, oy=0, clip=None):
        self.cv = canvas
        self.res = res
        self.w = w if w is not None else canvas.size
        self.h = h if h is not None else canvas.size
        self.ox, self.oy = ox, oy
        self.clip = clip
        self.fg, self.bg = (255, 255, 255), (0, 0, 0)
        self.pen = 1
        self.F = fonts(res)
        self.where = ""

    # -- Dc API
    def getWidth(self):
        return self.w

    def getHeight(self):
        return self.h

    def setColor(self, fg, bg=None):
        self.fg = rgb(fg)
        if bg is not None and bg >= 0:
            self.bg = rgb(bg)

    def setPenWidth(self, p):
        self.pen = max(1, int(p))

    def _draw(self):
        return ImageDraw.Draw(self.cv.img)

    def _xy(self, x, y):
        return (self.ox + x, self.oy + y)

    def clear(self):
        self._draw().rectangle([self.ox, self.oy, self.ox + self.w - 1, self.oy + self.h - 1], fill=self.bg)

    def getFontHeight(self, f):
        return f.line_h

    def getTextWidthInPixels(self, s, f):
        return f.width(s)

    def drawText(self, x, y, f, s, just):
        s = str(s)
        w = f.width(s)
        if just & JUSTIFY_VCENTER:
            y -= f.line_h // 2
        j = just & 3
        if j == JUSTIFY_CENTER:
            x0 = x - w // 2
        elif j == JUSTIFY_RIGHT:
            x0 = x - w
        else:
            x0 = x
        X0, Y0 = self._xy(x0, y)
        S = self.cv.size
        # glyph boxes first, then blend inside their union only
        boxes = []
        pen = X0
        prev = None
        for ch in s:
            c = f.chars.get(ord(ch))
            if prev is not None:
                pen += f.kern.get((prev, ord(ch)), 0)
            prev = ord(ch)
            if not c:
                continue
            gx, gy, gw, gh, xo, yo, adv = c
            if gw and gh:
                boxes.append((pen + xo, Y0 + yo, gx, gy, gw, gh))
            pen += adv
        if not boxes:
            return
        bx0 = min(b[0] for b in boxes)
        by0 = min(b[1] for b in boxes)
        bx1 = max(b[0] + b[4] for b in boxes)
        by1 = max(b[1] + b[5] for b in boxes)
        alpha = np.zeros((by1 - by0, bx1 - bx0), dtype=np.float32)
        for dx, dy, gx, gy, gw, gh in boxes:
            m = f.mask[gy:gy + gh, gx:gx + gw].astype(np.float32) / 255.0
            sl = alpha[dy - by0:dy - by0 + gh, dx - bx0:dx - bx0 + gw]
            np.maximum(sl, m, out=sl)
        off = bx0 < 0 or by0 < 0 or bx1 > S or by1 > S
        if off:
            self.cv.event("offcanvas", text=s, where=self.where)
        if self.clip is not None:
            cx0, cy0, cx1, cy1 = self.clip
        else:
            cx0, cy0, cx1, cy1 = 0, 0, S, S
        vx0, vy0 = max(bx0, cx0, 0), max(by0, cy0, 0)
        vx1, vy1 = min(bx1, cx1, S), min(by1, cy1, S)
        if vx1 <= vx0 or vy1 <= vy0:
            self.cv.texts.append(TextRec(s, f.name, self.fg, None, self.where))
            return
        a = alpha[vy0 - by0:vy1 - by0, vx0 - bx0:vx1 - bx0]
        crop = self.cv.img.crop((vx0, vy0, vx1, vy1))
        reg = np.array(crop).astype(np.float32)
        col = np.array(self.fg, dtype=np.float32)
        reg = reg * (1 - a[..., None]) + col * a[..., None]
        self.cv.img.paste(Image.fromarray(reg.astype(np.uint8)), (vx0, vy0))
        self.cv.texts.append(TextRec(s, f.name, self.fg, (vx0, vy0, a > 0.35), self.where))

    def fillRectangle(self, x, y, w, h):
        if w <= 0 or h <= 0:
            return
        X, Y = self._xy(x, y)
        self._draw().rectangle([X, Y, X + w - 1, Y + h - 1], fill=self.fg)

    def fillRoundedRectangle(self, x, y, w, h, r):
        if w <= 0 or h <= 0:
            return
        X, Y = self._xy(x, y)
        self._draw().rounded_rectangle([X, Y, X + w - 1, Y + h - 1], radius=max(0, min(r, w // 2, h // 2)), fill=self.fg)

    def drawRoundedRectangle(self, x, y, w, h, r):
        X, Y = self._xy(x, y)
        self._draw().rounded_rectangle([X, Y, X + w - 1, Y + h - 1], radius=max(0, min(r, w // 2, h // 2)),
                                       outline=self.fg, width=self.pen)

    def fillCircle(self, x, y, r):
        X, Y = self._xy(x, y)
        self._draw().ellipse([X - r, Y - r, X + r, Y + r], fill=self.fg)

    def drawCircle(self, x, y, r):
        X, Y = self._xy(x, y)
        p = self.pen
        ro = r + p / 2.0
        self._draw().ellipse([X - ro, Y - ro, X + ro, Y + ro], outline=self.fg, width=p)

    def drawEllipse(self, x, y, rx, ry):
        X, Y = self._xy(x, y)
        self._draw().ellipse([X - rx, Y - ry, X + rx, Y + ry], outline=self.fg, width=self.pen)

    def drawLine(self, x0, y0, x1, y1):
        self._draw().line([self._xy(x0, y0), self._xy(x1, y1)], fill=self.fg, width=self.pen)

    def fillPolygon(self, pts):
        self._draw().polygon([self._xy(p[0], p[1]) for p in pts], fill=self.fg)

    def drawArc(self, x, y, r, direction, a0, a1):
        X, Y = self._xy(x, y)
        p = self.pen
        ro = r + p / 2.0
        if direction == ARC_CCW:
            s, e = -a1, -a0
        else:
            s, e = -a0, -a1
        self._draw().arc([X - ro, Y - ro, X + ro, Y + ro], s % 360, e % 360, fill=self.fg, width=p)

    def drawBitmap(self, x, y, im):
        X, Y = self._xy(x, y)
        self.cv.img.paste(im, (X, Y), im)


# ---------------------------------------------------------------- Theme
BG, SURFACE, TRACK, LINE = 0x000000, 0x17211B, 0x26302A, 0x2A322D
GREEN, GREEN_DIM, WHITE, SOFT, GREY, AMBER, RED = 0x4FC97A, 0x2C6B45, 0xF2F3EF, 0xC9CEC9, 0x8A918C, 0xE2A93B, 0xE06C61
SP_XS, SP_S, SP_M, SP_L, SP_XL, SP_XXL, SP_XXXL = 2, 4, 8, 12, 16, 24, 32
SAFE_HUD, SAFE_PAGE, SAFE_MENU = 160, 170, 164


class Theme:
    def __init__(self, res):
        self.res = res
        self.F = fonts(res)

    def label(self): return self.F["label"]
    def small(self): return self.F["small"]
    def body(self): return self.F["body"]
    def title(self): return self.F["title"]
    def num(self): return self.F["num"]
    def hero(self): return self.F["hero"]

    def px(self, dc, v):
        return num(v * self.res / 390) if isinstance(v, float) else idiv(v * self.res, 390)

    def cx(self, dc): return dc.getWidth() // 2
    def cy(self, dc): return dc.getHeight() // 2

    def safeHalf(self, dc, yy, r):
        rr = self.px(dc, r)
        d = yy - self.cy(dc)
        sq = rr * rr - d * d
        return num(math.sqrt(sq)) if sq > 0 else 0

    def lineWidth(self, dc, top, h, r):
        a = self.safeHalf(dc, top, r)
        b = self.safeHalf(dc, top + h, r)
        return 2 * min(a, b)

    def text(self, dc, x, yy, font, color, s, just):
        dc.setColor(color, -1)
        dc.drawText(x, yy, font, s, just)

    def centerText(self, dc, yy, font, color, s):
        self.text(dc, self.cx(dc), yy, font, color, s, JUSTIFY_CENTER)

    def fit(self, dc, s, font, maxWidth):
        if font.width(s) <= maxWidth:
            return s
        n = len(s)
        while n > 1 and font.width(s[:n] + ".") > maxWidth:
            n -= 1
        dc.cv.event("cut", text=s, shown=s[:n] + ".", font=font.name, where=dc.where,
                    over=font.width(s) - maxWidth)
        return s[:n] + "."

    def wrap(self, dc, s, font, maxWidth, maxLines):
        lines = []
        rest = s
        while len(rest) > 0 and len(lines) < maxLines:
            if len(lines) == maxLines - 1 or font.width(rest) <= maxWidth:
                lines.append(self.fit(dc, rest, font, maxWidth))
                break
            cut = len(rest)
            best = -1
            while cut > 0:
                sp = rest.rfind(" ", 0, cut)
                if sp <= 0:
                    break
                if font.width(rest[:sp]) <= maxWidth:
                    best = sp
                    break
                cut = sp
            if best <= 0:
                lines.append(self.fit(dc, rest, font, maxWidth))
                break
            lines.append(rest[:best])
            rest = rest[best + 1:]
        return lines

    def fitLine(self, dc, yy, s, font, smaller, r, color):
        w = self.lineWidth(dc, yy, font.line_h, r) - self.px(dc, SP_M)
        f = font
        if smaller is not None and font.width(s) > w:
            f = smaller
            dc.cv.event("smaller", text=s, font=font.name, to=smaller.name, where=dc.where)
        self.centerText(dc, yy, f, color, self.fit(dc, s, f, w))

    def divider(self, dc, yy, r, inset):
        half = self.safeHalf(dc, yy, r) - inset
        if half <= 0:
            return
        dc.setPenWidth(1)
        dc.setColor(LINE, -1)
        dc.drawLine(self.cx(dc) - half, yy, self.cx(dc) + half, yy)

    def pill(self, dc, y, label, color=GREEN):
        h = self.px(dc, 30)
        w = max(self.px(dc, 120), self.title().width(label) + self.px(dc, 24))
        yy = self.px(dc, y)
        dc.setColor(SURFACE, -1)
        dc.fillRoundedRectangle(self.cx(dc) - w // 2, yy, w, h, h // 2)
        lw = self.title().width(label)
        if lw > w - self.px(dc, SP_L):
            dc.cv.event("pill", text=label, width=lw, pill=w, where=dc.where)
        self.centerText(dc, yy + self.px(dc, 1), self.title(), color, label)

    def wrapAll(self, dc, s, font, maxWidth, maxLines):
        """Like wrap, but None when s does not fit whole (no cut event)."""
        ev = list(dc.cv.events)
        lines = self.wrap(dc, s, font, maxWidth, maxLines)
        dc.cv.events[:] = ev
        return lines if " ".join(lines) == s else None

    def wrapWidths(self, dc, s, font, widths):
        lines, rest = [], s
        for w in widths:
            if not rest:
                break
            if font.width(rest) <= w:
                lines.append(rest)
                return lines
            cut, best = len(rest), -1
            while cut > 0:
                sp = rest.rfind(" ", 0, cut)
                if sp <= 0:
                    break
                if font.width(rest[:sp]) <= w:
                    best = sp
                    break
                cut = sp
            if best <= 0:
                return None
            lines.append(rest[:best])
            rest = rest[best + 1:]
        return lines if not rest else None

    def ringChord(self, dc, yy, font, ringCy):
        rin = self.px(dc, RING_R) - self.px(dc, RING_PEN) // 2
        yb = yy + font.base
        d = yb - ringCy
        sq = rin * rin - d * d
        w = int(2 * (sq ** 0.5)) if sq > 0 else 0
        return w - self.px(dc, SP_M)

    def ringLabel(self, dc, yy, font, color, ringCy, options):
        w = self.ringChord(dc, yy, font, ringCy)
        for o in options:
            if font.width(o) <= w:
                self.centerText(dc, yy, font, color, o)
                return o
        o = self.fit(dc, options[-1], font, w)
        self.centerText(dc, yy, font, color, o)
        return o

    def startHint(self, dc, color=GREEN):
        r = dc.getWidth() // 2 - 4
        dc.setPenWidth(6)
        dc.setColor(color, -1)
        dc.drawArc(self.cx(dc), self.cy(dc), r, ARC_CCW, 22, 38)
        dc.setPenWidth(1)


# ---------------------------------------------------------------- Hud
RING_CY, RING_R, RING_PEN, GAP_DEG = 186, 88, 8, 2


def hud_deg(d):
    v = num(d) % 360
    return v + 360 if v < 0 else v


def segmentRing(T, dc, cy, weights, active, permille, radius, pen, activeColor):
    cx = T.cx(dc)
    r = T.px(dc, radius)
    dc.setPenWidth(T.px(dc, pen))
    ws = [w for w in weights if w > 0]
    total, count = sum(ws), len(ws)
    if total <= 0:
        dc.setPenWidth(1)
        return
    if count == 1:
        dc.setColor(TRACK, -1)
        dc.drawCircle(cx, cy, r)
        dc.setColor(activeColor, -1)
        if permille >= 1000 or active > 0:
            dc.drawCircle(cx, cy, r)
        elif permille > 0:
            end = 90 - 360.0 * permille / 1000
            if 90 - end >= 1:
                dc.drawArc(cx, cy, r, ARC_CW, 90, hud_deg(end))
        dc.setPenWidth(1)
        return
    start = 90.0
    for i, w in enumerate(weights):
        if w <= 0:
            continue
        sweep = 360.0 * w / total
        s = start - GAP_DEG
        e = start - sweep + GAP_DEG
        if s - e >= 1:
            dc.setColor(GREEN if i < active else TRACK, -1)
            dc.drawArc(cx, cy, r, ARC_CW, hud_deg(s), hud_deg(e))
            if i == active and permille > 0:
                fe = s - (s - e) * permille / 1000.0
                if s - fe >= 1:
                    dc.setColor(activeColor, -1)
                    dc.drawArc(cx, cy, r, ARC_CW, hud_deg(s), hud_deg(fe))
        start -= sweep
    dc.setPenWidth(1)


def segmentBar(T, dc, y, half, weights, active, permille):
    total = sum(weights)
    if total <= 0:
        return
    width = 2 * half
    hgt = T.px(dc, 4)
    x = T.cx(dc) - half
    for i, w in enumerate(weights):
        sw = idiv(width * w, total)
        seg = sw - 2
        if seg > 0:
            dc.setColor(GREEN if i < active else TRACK, -1)
            dc.fillRectangle(x, y, seg, hgt)
            if i == active and permille > 0:
                dc.setColor(GREEN, -1)
                dc.fillRectangle(x, y, idiv(seg * permille, 1000), hgt)
        x += sw


def mmss(s):
    s = max(0, s)
    return "%02d:%02d" % (s // 60, s % 60)


def mss(s):
    s = max(0, s)
    return "%d:%02d" % (s // 60, s % 60)


# ---------------------------------------------------------------- Icons
PLAY, HISTORY, SETTINGS, LUNGS, CLOCK, HEART, CHECK, CHEVRON = 40, 41, 42, 20, 21, 22, 23, 24
UP, DOWN, SPARK, TARGET, LIST, TROPHY, DUMBBELL, PLUS = 25, 26, 27, 28, 29, 30, 31, 32


def _n(v):
    return int(round(v))


def _line(dc, x0, y0, x1, y1):
    dc.drawLine(_n(x0), _n(y0), _n(x1), _n(y1))


def _poly(dc, pts):
    for i in range(1, len(pts)):
        _line(dc, pts[i - 1][0], pts[i - 1][1], pts[i][0], pts[i][1])


def _rel(dc, x, y, h, deg, pts):
    a = math.radians(deg)
    c, sn = math.cos(a), math.sin(a)
    prev = None
    for u0, v0 in pts:
        u, v = u0 * h, v0 * h
        q = (x + u * c - v * sn, y + u * sn + v * c)
        if prev:
            _line(dc, prev[0], prev[1], q[0], q[1])
        prev = q


def icon(dc, id, x, y, s, color):
    dc.setColor(color, -1)
    dc.setPenWidth(2)
    h = s / 2.0
    n = _n
    if id == 0:  # breathe
        for i in range(3):
            ly = y - h / 2 + i * h / 2
            ln = h if i == 1 else h * 2 / 3
            _line(dc, x - h, ly, x - h + ln + h / 3, ly)
            dc.drawArc(n(x - h + ln + h / 3), n(ly - h / 6), n(h / 6), ARC_CCW, 270, 180)
    elif id == 1:
        dc.drawCircle(x, y, n(h)); dc.drawCircle(x, y, n(h * 3 / 5)); dc.fillCircle(x, y, n(h / 4))
    elif id == 2:
        for k in range(3):
            oy = y - h / 2 + k * h / 2
            px_, py_ = x - h, oy
            for j in range(1, 13):
                nx = x - h + j * s / 12.0
                ny = oy + math.sin(j * math.pi / 6) * h / 5
                _line(dc, px_, py_, nx, ny)
                px_, py_ = nx, ny
    elif id == 3:
        dc.fillCircle(n(x + h * 0.3), n(y - h * 0.72), n(h * 0.2))
        _line(dc, x + h * 0.15, y - h * 0.42, x - h * 0.1, y + h * 0.1)
        _poly(dc, [[x - h * 0.55, y - h * 0.15], [x, y - h * 0.38], [x + h * 0.55, y - h * 0.1]])
        _poly(dc, [[x - h * 0.1, y + h * 0.1], [x + h * 0.35, y + h * 0.42], [x + h * 0.3, y + h * 0.95]])
        _poly(dc, [[x - h * 0.1, y + h * 0.1], [x - h * 0.35, y + h * 0.5], [x - h * 0.85, y + h * 0.55]])
    elif id == 4:
        dc.fillCircle(x, y, n(h * 4 / 5))
        dc.setColor(BG, -1)
        dc.fillCircle(n(x + h * 2 / 5), n(y - h / 4), n(h * 2 / 3))
    elif id == 5:
        a, c = h * 3 / 4, h * 2 / 5
        r = math.sqrt(2 * a * a + 2 * c * c)
        t = int(math.degrees(math.atan2(a + c, a - c)))
        dc.drawArc(n(x + c), n(y + c), n(r), ARC_CCW, t, 270 - t)
        dc.drawArc(n(x - c), n(y - c), n(r), ARC_CCW, t + 180, (450 - t) % 360)
        _line(dc, x - a, y + a, x + a, y - a)
    elif id == 6:
        _rel(dc, x, y, h, 0, [[0.0, -1.0], [0.28, -0.55], [0.58, -0.1], [0.62, 0.32], [0.42, 0.74], [0.0, 0.95],
                              [-0.42, 0.74], [-0.62, 0.32], [-0.5, -0.04], [-0.3, 0.14], [-0.24, -0.32], [0.0, -1.0]])
        _rel(dc, x, y, h, 0, [[0.0, 0.08], [0.2, 0.44], [0.16, 0.7], [0.0, 0.8], [-0.16, 0.7], [-0.2, 0.44], [0.0, 0.08]])
    elif id in (7, DUMBBELL):
        _line(dc, x - h * 0.55, y, x + h * 0.55, y)
        dc.fillRoundedRectangle(n(x - h * 0.78), n(y - h * 0.55), n(h * 0.24), n(h * 1.1), 2)
        dc.fillRoundedRectangle(n(x + h * 0.54), n(y - h * 0.55), n(h * 0.24), n(h * 1.1), 2)
        dc.fillRoundedRectangle(n(x - h * 0.98), n(y - h * 0.32), n(h * 0.16), n(h * 0.64), 2)
        dc.fillRoundedRectangle(n(x + h * 0.82), n(y - h * 0.32), n(h * 0.16), n(h * 0.64), 2)
    elif id == 8:
        _rel(dc, x, y, h, 45, [[0.0, -1.0], [0.12, -0.8], [0.12, -0.25], [0.9, 0.15], [0.9, 0.28], [0.12, 0.12],
                               [0.12, 0.6], [0.35, 0.8], [0.35, 0.92], [0.0, 0.82], [-0.35, 0.92], [-0.35, 0.8],
                               [-0.12, 0.6], [-0.12, 0.12], [-0.9, 0.28], [-0.9, 0.15], [-0.12, -0.25], [-0.12, -0.8],
                               [0.0, -1.0]])
    elif id == 9:
        _line(dc, x - h * 0.75, y + h * 0.95, x - h * 0.35, y - h * 0.95)
        _line(dc, x + h * 0.75, y + h * 0.95, x + h * 0.35, y - h * 0.95)
        for r2 in range(4):
            f = 0.95 - r2 * 0.6
            w = 0.75 - (0.95 - f) * 0.4 / 1.9
            _line(dc, x - h * w, y + h * f, x + h * w, y + h * f)
    elif id == 10:
        dc.drawRoundedRectangle(n(x - h * 0.55), n(y - h * 0.9), n(h * 1.1), n(h * 1.8), n(h * 0.35))
        _line(dc, x, y - h * 0.55, x, y + h * 0.65)
        _line(dc, x - h * 0.4, y - h * 0.2, x + h * 0.4, y - h * 0.2)
        _line(dc, x - h * 0.4, y + h * 0.2, x + h * 0.4, y + h * 0.2)
    elif id == 11:
        dc.drawRoundedRectangle(n(x - h * 0.7), n(y - h * 0.75), n(h * 1.4), n(h * 1.05), 2)
        _poly(dc, [[x - h * 0.7, y + h * 0.3], [x - h, y + h * 0.7], [x + h, y + h * 0.7], [x + h * 0.7, y + h * 0.3]])
    elif id == 12:
        dc.fillCircle(x, n(y - h * 0.6), n(h * 0.2))
        _line(dc, x, y - h * 0.6, x - h * 0.85, y + h * 0.75)
        _line(dc, x, y - h * 0.6, x + h * 0.85, y + h * 0.75)
        dc.drawArc(x, n(y - h * 0.6), n(h * 0.9), ARC_CCW, 238, 302)
    elif id == 13:
        _line(dc, x - h, y + h * 0.45, x + h, y + h * 0.45)
        dc.drawArc(x, n(y + h * 0.45), n(h * 0.5), ARC_CCW, 0, 180)
        _line(dc, x, y - h * 0.3, x, y - h * 0.75)
        _line(dc, x - h * 0.55, y - h * 0.05, x - h * 0.85, y - h * 0.35)
        _line(dc, x + h * 0.55, y - h * 0.05, x + h * 0.85, y - h * 0.35)
    elif id == PLAY:
        dc.fillPolygon([[n(x - h / 2), n(y - h * 2 / 3)], [n(x + h * 2 / 3), y], [n(x - h / 2), n(y + h * 2 / 3)]])
    elif id == HISTORY:
        bw = n(s / 6.0)
        hs = [h / 2, h, h * 3 / 4, h * 3 / 2]
        for b in range(4):
            dc.fillRectangle(n(x - h + b * (bw + 2)), n(y + h * 3 / 4 - hs[b]), bw, n(hs[b]))
    elif id == SETTINGS:
        dc.drawCircle(x, y, n(h * 2 / 3)); dc.fillCircle(x, y, n(h / 4))
        _line(dc, x - h, y, x - h * 2 / 3, y); _line(dc, x + h * 2 / 3, y, x + h, y)
        _line(dc, x, y - h, x, y - h * 2 / 3); _line(dc, x, y + h * 2 / 3, x, y + h)
    elif id == LUNGS:
        _line(dc, x, y - h, x, y - h * 0.25)
        _poly(dc, [[x - h * 0.35, y], [x, y - h * 0.3], [x + h * 0.35, y]])
        dc.drawEllipse(n(x - h * 0.55), n(y + h * 0.2), n(h * 0.4), n(h * 0.72))
        dc.drawEllipse(n(x + h * 0.55), n(y + h * 0.2), n(h * 0.4), n(h * 0.72))
    elif id == CLOCK:
        dc.drawCircle(x, y, n(h))
        _poly(dc, [[x, y - h * 0.6], [x, y], [x + h * 0.45, y + h * 0.3]])
    elif id == HEART:
        pts = []
        for j in range(25):
            t2 = j * math.pi * 2 / 24
            st = math.sin(t2)
            pts.append([x + h * st ** 3, y - h * 0.06 * (13 * math.cos(t2) - 5 * math.cos(2 * t2) - 2 * math.cos(3 * t2)
                                                         - math.cos(4 * t2)) - h * 0.1])
        _poly(dc, pts)
    elif id == CHECK:
        dc.setPenWidth(3)
        dc.drawCircle(x, y, n(h))
        _poly(dc, [[x - h * 0.42, y + h * 0.02], [x - h * 0.1, y + h * 0.34], [x + h * 0.45, y - h * 0.3]])
    elif id == CHEVRON:
        _poly(dc, [[x - h * 0.3, y - h], [x + h * 0.3, y], [x - h * 0.3, y + h]])
    elif id == UP:
        dc.fillPolygon([[x, n(y - h)], [n(x + h), n(y + h * 0.8)], [n(x - h), n(y + h * 0.8)]])
    elif id == DOWN:
        dc.fillPolygon([[x, n(y + h)], [n(x + h), n(y - h * 0.8)], [n(x - h), n(y - h * 0.8)]])
    elif id == SPARK:
        b = x - h * 0.15
        dc.fillPolygon([[n(b), n(y - h * 0.05)], [n(b + h * 0.16), n(y - h * 0.21)], [n(b), n(y - h * 0.95)],
                        [n(b - h * 0.16), n(y - h * 0.21)], [n(x - h * 0.95), n(y - h * 0.05)],
                        [n(b - h * 0.16), n(y + h * 0.11)], [n(b), n(y + h * 0.85)], [n(b + h * 0.16), n(y + h * 0.11)],
                        [n(x + h * 0.65), n(y - h * 0.05)]])
        _line(dc, x + h * 0.62, y - h * 0.95, x + h * 0.62, y - h * 0.45)
        _line(dc, x + h * 0.37, y - h * 0.7, x + h * 0.87, y - h * 0.7)
    elif id == TARGET:
        dc.drawCircle(x, y, n(h * 0.9)); dc.drawCircle(x, y, n(h * 0.5)); dc.fillCircle(x, y, n(h * 0.18))
        _line(dc, x, y - h, x, y - h * 0.65); _line(dc, x, y + h * 0.65, x, y + h)
        _line(dc, x - h, y, x - h * 0.65, y); _line(dc, x + h * 0.65, y, x + h, y)
    elif id == LIST:
        for r in range(3):
            ry = y - h * 0.6 + r * h * 0.6
            dc.fillCircle(n(x - h * 0.75), n(ry), n(h * 0.13 + 1))
            _line(dc, x - h * 0.4, ry, x + h * 0.9, ry)
    elif id == TROPHY:
        _poly(dc, [[x - h * 0.55, y - h * 0.85], [x + h * 0.55, y - h * 0.85], [x + h * 0.45, y - h * 0.15],
                   [x, y + h * 0.15], [x - h * 0.45, y - h * 0.15], [x - h * 0.55, y - h * 0.85]])
        _poly(dc, [[x - h * 0.55, y - h * 0.7], [x - h * 0.9, y - h * 0.7], [x - h * 0.8, y - h * 0.3], [x - h * 0.47, y - h * 0.25]])
        _poly(dc, [[x + h * 0.55, y - h * 0.7], [x + h * 0.9, y - h * 0.7], [x + h * 0.8, y - h * 0.3], [x + h * 0.47, y - h * 0.25]])
        _line(dc, x, y + h * 0.15, x, y + h * 0.6)
        _line(dc, x - h * 0.45, y + h * 0.85, x + h * 0.45, y + h * 0.85)
        _line(dc, x - h * 0.3, y + h * 0.6, x + h * 0.3, y + h * 0.6)
    elif id == PLUS:
        _line(dc, x - h * 0.7, y, x + h * 0.7, y)
        _line(dc, x, y - h * 0.7, x, y + h * 0.7)
    dc.setPenWidth(1)
