#!/usr/bin/env python3
"""Draw Restora's main screens at every screen size it ships for (390, 416
and 454 px round) in English and Indonesian, and list text that is cut,
reaches the bezel or overlaps something.

These are our own renders from a Python port of the drawing code, with the
app's own bitmap fonts. They are not the Connect IQ simulator: the system
menu frame, the glance font and anti-aliasing differ on a real watch.

    python3 tools/screens/render_screens.py [out_dir]

Writes PNG screens, contact sheets and report.md into out_dir
(default build/screens). Exits 1 when it finds a problem.
"""
import html
import json
import math
import os
import re
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import watchdc as W  # noqa: E402
from watchdc import (GREEN, GREEN_DIM, WHITE, SOFT, GREY, AMBER, SURFACE, TRACK, LINE, BG,  # noqa: E402
                     SP_S, SP_M, SP_L, SP_XL, SP_XXL, SP_XXXL, SAFE_HUD, SAFE_PAGE, SAFE_MENU,
                     JUSTIFY_LEFT, JUSTIFY_RIGHT, JUSTIFY_CENTER, ARC_CCW, ARC_CW)

ROOT = W.ROOT
sys.path.insert(0, os.path.join(ROOT, "tools", "motion"))
import motion_model as mm  # noqa: E402

RESOLUTIONS = (390, 416, 454)
LANGS = ("en", "id")


def read(rel):
    with open(os.path.join(ROOT, rel), encoding="utf-8") as f:
        return f.read()


# ------------------------------------------------------------------ text data
def xml_strings(rel):
    out = {}
    for m in re.finditer(r'<string id="(\w+)"[^>]*>(.*?)</string>', read(rel), re.S):
        out[m.group(1)] = html.unescape(m.group(2))
    return out


EN = {**xml_strings("resources/strings/strings.xml"), **xml_strings("resources/strings/content.xml")}
ID = {**EN, **xml_strings("resources-ind/strings/strings.xml"), **xml_strings("resources-ind/strings/content.xml")}

TYPES = {"B": 0, "H": 1, "P": 2, "A": 3, "I": 4, "R": 5, "T": 6}
EXERCISES = {}
for m in re.finditer(r'"(\w+)" => \["([^"]+)", (\w), Models\.(\w+), "([^"]+)", (null|\[[^\]]*\])\]',
                     read("source/Content/ExerciseLibrary.mc")):
    pat = None if m.group(6) == "null" else [int(v) for v in re.findall(r"\d+", m.group(6))]
    EXERCISES[m.group(1)] = (m.group(2), TYPES.get(m.group(3), 1), m.group(4), m.group(5), pat)

CATS = {"BR": 0, "MI": 1, "CI": 2, "MO": 3, "SL": 4, "RE": 5, "WU": 6, "PR": 7, "TR": 8, "DR": 9, "CO": 10,
        "DE": 11, "HI": 12, "MW": 13}
_SL = read("source/Content/SessionLibrary.mc")
SAFETY = dict(re.findall(r'const (SAFETY_\w+) = "([^"]+)";', _SL))
SESSIONS = {}
for m in re.finditer(r'"(\w+)" => \["([^"]+)", (\w\w), \[((?:\["\w+", \d+\],?\s*)+)\],\s*"([^"]+)",\s*(SAFETY_\w+)\]', _SL):
    steps = [(a, int(b)) for a, b in re.findall(r'\["(\w+)", (\d+)\]', m.group(4))]
    SESSIONS[m.group(1)] = (m.group(2), CATS[m.group(3)], steps, m.group(5), m.group(6))
ORDER = [re.findall(r'"(\w+)"', row) for row in
         re.findall(r'\[((?:\s*"\w+",?)+)\s*\]', _SL[_SL.index("function idsFor"):_SL.index("const GROUP_COUNT")])]
GROUPS = []
_g = _SL[_SL.index("function groupIds"):]
for k in range(5):
    m = re.search(r'g == %d\)? *\{?\s*return \[([^\]]*)\]' % k, _g) or re.search(r'\[([^\[\]]*)\]', _g)
    GROUPS.append(re.findall(r'"(\w+)"', m.group(1)))
_ct = read("source/Content/ContentText.mc")
PHASE_KEY = dict(re.findall(r'"([^"]+)" => Rez\.Strings\.(PL_\w+)', _ct))
SAFETY_KEY = dict(re.findall(r'"([^"]+)" => Rez\.Strings\.(SF_\w+)', _ct))


def groups_from_source():
    """SessionLibrary.groupIds(g): one array per group, in order."""
    body = _SL[_SL.index("function groupIds"):_SL.index("function groupName")]
    arrs = re.findall(r'\[((?:\s*"\w+",?)+)\s*\]', body)
    return [re.findall(r'"(\w+)"', a) for a in arrs]


GROUPS = groups_from_source()


class Lang:
    def __init__(self, code):
        self.code = code
        self.S = ID if code == "id" else EN

    def s(self, key):
        return self.S[key]

    def f(self, key, args):
        v = self.s(key)
        for i, a in enumerate(args):
            v = v.replace("$%d$" % (i + 1), str(a))
        return v

    def ex(self, eid):
        n, t, tag, cue, pat = EXERCISES[eid]
        if self.code == "id":
            n = ID.get("XN_" + eid, n)
            cue = ID.get("XC_" + eid, cue)
        return n, t, cue, pat

    def ses(self, sid):
        if sid == "custom_breath":
            return (self.f("CustomSession", ["4-2-6-2"]), 0, [("custom", 300)], self.s("CustomDesc"),
                    self.safety("SAFETY_BREATH"))
        n, cat, steps, desc, saf = SESSIONS[sid]
        if self.code == "id":
            n = ID.get("SN_" + sid, n)
            desc = ID.get("SD_" + sid, desc)
        return n, cat, steps, desc, self.safety(saf)

    def safety(self, const):
        en = SAFETY[const]
        return ID.get(SAFETY_KEY.get(en, ""), en) if self.code == "id" else en

    def phase(self, label):
        if self.code != "id":
            return label
        return ID.get(PHASE_KEY.get(label, ""), WK["phases"].get(label, label))

    def cat(self, c):
        return self.s("Cat%d" % c)


def minutes(sec):
    return (sec + 30) // 60


def total_sec(steps):
    return sum(s for _, s in steps)


# ------------------------------------------------------------------ screens
class Screen:
    """One screen: a canvas plus what kind of checks apply."""

    def __init__(self, res, name, kind="page"):
        self.res = res
        self.name = name
        self.kind = kind          # page | hud | menu
        self.cv = W.Canvas(res)
        self.T = W.Theme(res)
        self.dc = W.Dc(self.cv, res)
        self.ring = None          # (cx, cy, r_in, r_out) for HUD screens
        self.skip_edge = set()    # text records (by index) that a menu mask hides on purpose


def where(dc, w):
    dc.where = w
    return dc


# ---- menus ---------------------------------------------------------------
LOGO = Image.open(os.path.join(ROOT, "resources/drawables/logo_mark.png")).convert("RGBA")


def menu_title(T, dc, title, sub, logo):
    cx = dc.getWidth() // 2
    where(dc, "menu title")
    if logo:
        dc.drawBitmap(cx - LOGO.width // 2, T.px(dc, 64), LOGO)
    T.fitLine(dc, T.px(dc, 104 if logo else 84), title, T.title(), T.body(), SAFE_MENU, WHITE)
    if sub is not None:
        T.text(dc, cx, T.px(dc, 131 if logo else 113), T.label(), GREY, sub, JUSTIFY_CENTER)


def row_item(T, dc, row, focused):
    w, h = dc.getWidth(), dc.getHeight()
    mid = h // 2
    icon = row.get("icon")
    textX = T.px(dc, 116 if icon is not None else 84)
    iconX = T.px(dc, 84)
    x0 = T.px(dc, 48)
    surfR = T.px(dc, 342)
    rightX = T.px(dc, 324)
    if focused:
        dc.setColor(SURFACE, -1)
        dc.fillRoundedRectangle(x0, T.px(dc, SP_M), surfR - x0, h - T.px(dc, 2 * SP_M), T.px(dc, SP_L))
        dc.setColor(GREEN, -1)
        dc.fillRoundedRectangle(x0, mid - T.px(dc, 18), T.px(dc, 4), T.px(dc, 36), 2)
    if icon is not None:
        W.icon(dc, icon, iconX, mid, T.px(dc, 26), GREEN if focused else SOFT)
    right = rightX - T.px(dc, SP_L)
    value = row.get("value")
    if value is not None:
        right = rightX - T.body().width(value) - T.px(dc, SP_M)
    nf = T.title() if focused else T.body()
    T.text(dc, textX, mid - nf.line_h + T.px(dc, SP_S), nf, WHITE if focused else SOFT,
           T.fit(dc, row["name"], nf, right - textX), JUSTIFY_LEFT)
    if row.get("sub") is not None:
        T.text(dc, textX, mid + T.px(dc, SP_M), T.small(), GREY, T.fit(dc, row["sub"], T.small(), right - textX), JUSTIFY_LEFT)
    if value is not None:
        T.text(dc, rightX, mid - T.body().line_h // 2, T.body(), GREEN if row.get("on") else GREY, value, JUSTIFY_RIGHT)
    else:
        W.icon(dc, W.CHEVRON, rightX - T.px(dc, SP_S), mid, T.px(dc, 18), SOFT if focused else GREY)


def wrap_row_item(T, dc, row, focused):
    w, h = dc.getWidth(), dc.getHeight()
    textX = T.px(dc, 84)
    x0 = T.px(dc, 48)
    surfR = T.px(dc, 342)
    right = T.px(dc, 324) - T.px(dc, SP_L)
    if focused:
        dc.setColor(SURFACE, -1)
        dc.fillRoundedRectangle(x0, T.px(dc, SP_M), surfR - x0, h - T.px(dc, 2 * SP_M), T.px(dc, SP_L))
        dc.setColor(GREEN, -1)
        dc.fillRoundedRectangle(x0, h // 2 - T.px(dc, 18), T.px(dc, 4), T.px(dc, 36), 2)
    font = T.body()
    sub = row.get("sub")
    lines = T.wrap(dc, row["name"], font, right - textX, 2 if sub is not None else 3)
    lh = font.line_h - T.px(dc, 4)
    subH = T.small().line_h if sub is not None else 0
    y = (h - len(lines) * lh - subH) // 2
    for i, ln in enumerate(lines):
        T.text(dc, textX, y + i * lh, font, WHITE if focused else SOFT, ln, JUSTIFY_LEFT)
    if sub is not None:
        T.text(dc, textX, y + len(lines) * lh, T.small(), GREEN if focused else GREY,
               T.fit(dc, sub, T.small(), right - textX), JUSTIFY_LEFT)


def draw_row(T, dc, row, focused):
    (wrap_row_item if row.get("wrap") else row_item)(T, dc, row, focused)


def menu_screen(res, name, title, sub, logo, rows, focus=None):
    """focus None: list at the top (title, first row focused). Else that row centred."""
    sc = Screen(res, name, "menu")
    T, cv = sc.T, sc.cv
    S = res
    itemH = T.px(None, 88)
    if focus is None:
        menu_title(T, W.Dc(cv, res, w=S, h=T.px(None, 156)), title, sub, logo)
        y = T.px(None, 156)
        f = 0
        start = 0
    else:
        f = focus
        start = max(0, focus - 1)
        y = S // 2 - itemH // 2 - (focus - start) * itemH
    for i in range(start, min(len(rows), start + 4)):
        if y > S:
            break
        dc = where(W.Dc(cv, res, w=S, h=itemH, ox=0, oy=y), "row %d%s" % (i, " (focused)" if i == f else ""))
        draw_row(T, dc, rows[i], i == f)
        y += itemH
    # MenuMask: bands and everything outside r164
    top, bot, r = T.px(None, 62), T.px(None, 316), T.px(None, SAFE_MENU)
    yy, xx = np.mgrid[0:S, 0:S]
    vis = ((yy >= top) & (yy < bot) & ((xx - S // 2) ** 2 + (yy - S // 2) ** 2 <= (r + 2) ** 2))
    a = np.array(cv.img)
    a[~vis] = 0
    cv.img = Image.fromarray(a)
    for t in cv.texts:
        if t.ink is not None:
            x0, y0, m = t.ink
            m = m & vis[y0:y0 + m.shape[0], x0:x0 + m.shape[1]]
            t.ink = (x0, y0, m)
    return sc


def measure_rows(res, rows, what, events):
    """Every row drawn focused (title font): which names or subtitles get cut."""
    for row in rows:
        cv = W.Canvas(res)
        T = W.Theme(res)
        dc = where(W.Dc(cv, res, w=res, h=T.px(None, 88)), what)
        draw_row(T, dc, row, True)
        events.extend(cv.events)


# ---- page screens ----------------------------------------------------------
def session_detail(res, L, sid):
    sc = Screen(res, "detail_" + sid)
    T, dc = sc.T, sc.dc
    name, cat, steps, desc, safety = L.ses(sid)
    cx = T.cx(dc)
    where(dc, "header")
    W.icon(dc, cat, cx, T.px(dc, 52), T.px(dc, 22), GREEN)
    T.centerText(dc, T.px(dc, 68), T.label(), GREEN, L.cat(cat).upper())
    where(dc, "session name")
    T.fitLine(dc, T.px(dc, 84), name, T.title(), T.body(), SAFE_PAGE, WHITE)
    tot = minutes(total_sec(steps))
    T.centerText(dc, T.px(dc, 113), T.small(), GREY,
                 L.f("MinSteps1", [tot]) if len(steps) == 1 else L.f("MinStepsN", [tot, len(steps)]))
    T.divider(dc, T.px(dc, 140), SAFE_PAGE, T.px(dc, SP_XL))
    rowH = T.px(dc, 22)
    y = T.px(dc, 146)
    maxRows = 5
    where(dc, "purpose")
    if desc and len(steps) <= 3:
        dl = min(3, maxRows - len(steps))
        dw = T.lineWidth(dc, y, rowH * dl, SAFE_PAGE) - T.px(dc, SP_M)
        lines = T.wrap(dc, desc, T.small(), dw, dl)
        for ln in lines:
            T.centerText(dc, y, T.small(), SOFT, ln)
            y += rowH
        maxRows -= len(lines)
    shown = maxRows - 1 if len(steps) > maxRows else len(steps)
    lastY = y + rowH * (maxRows - 1)
    half = T.lineWidth(dc, lastY + T.px(dc, SP_S), T.px(dc, 14), SAFE_PAGE) // 2 - T.px(dc, SP_M)
    where(dc, "step table")
    for i in range(shown):
        eid = steps[i][0]
        nm = L.ex(eid)[0] if eid in EXERCISES else eid
        tm = W.mss(steps[i][1])
        x0, x1 = cx - half, cx + half
        nameX = x0 + T.small().width("5  ")
        nameMax = x1 - nameX - T.small().width("  " + tm)
        T.text(dc, x0, y, T.small(), GREEN, str(i + 1), JUSTIFY_LEFT)
        T.text(dc, nameX, y, T.small(), WHITE, T.fit(dc, nm, T.small(), nameMax), JUSTIFY_LEFT)
        T.text(dc, x1, y, T.small(), GREY, tm, JUSTIFY_RIGHT)
        y += rowH
    if shown < len(steps):
        T.centerText(dc, y, T.small(), GREY, L.f("More", [len(steps) - shown]))
    T.divider(dc, T.px(dc, 260), SAFE_PAGE, T.px(dc, SP_XL))
    where(dc, "safety note")
    noteW = T.lineWidth(dc, T.px(dc, 266), T.px(dc, 40), SAFE_PAGE) - T.px(dc, SP_M)
    for i, ln in enumerate(T.wrap(dc, safety, T.label(), noteW, 2)):
        T.centerText(dc, T.px(dc, 266 + 18 * i), T.label(), GREY, ln)
    where(dc, "start pill")
    T.pill(dc, 312, L.s("Start"))
    T.startHint(dc)
    return sc


def hud_common(sc, L, title):
    T, dc = sc.T, sc.dc
    sc.kind = "hud"
    where(dc, "clock")
    T.centerText(dc, T.px(dc, 34), T.label(), SOFT, "07:45")
    where(dc, "title")
    T.fitLine(dc, T.px(dc, 54), title, T.title(), T.body(), SAFE_HUD, GREEN)
    cy = T.px(dc, W.RING_CY)
    r = T.px(dc, W.RING_R)
    p = T.px(dc, W.RING_PEN)
    sc.ring = (T.cx(dc), cy, r - p / 2.0, r + p / 2.0)
    return cy


def state_line(sc, s, color):
    sc.dc.where = "state line"
    sc.T.fitLine(sc.dc, sc.T.px(sc.dc, 286), s, sc.T.small(), None, SAFE_HUD, color)


def info_row(sc, icon_id, value, step):
    T, dc = sc.T, sc.dc
    where(dc, "info row")
    y = T.px(dc, 308)
    leftX = T.cx(dc) - T.px(dc, 70)
    W.icon(dc, icon_id, leftX, y + T.px(dc, 9), T.px(dc, 14), GREEN)
    T.text(dc, leftX + T.px(dc, SP_L), y, T.body(), WHITE, value, JUSTIFY_LEFT)
    T.text(dc, T.cx(dc) + T.px(dc, 74), y, T.body(), WHITE, step, JUSTIFY_RIGHT)


def player_breathing(res, L, eid="box", paced=False, cue_override=None):
    sc = Screen(res, "player_breath_" + eid + ("_coach" if paced else ""))
    T, dc = sc.T, sc.dc
    name, typ, cue, pat = L.ex(eid)
    cy = hud_common(sc, L, name)
    phase, pm = 0, 600
    where(dc, "ring")
    W.segmentRing(T, dc, cy, pat, phase, pm, W.RING_R, W.RING_PEN, GREEN)
    k = 0.5 - 0.5 * math.cos(math.pi * pm / 1000)
    r = int(T.px(dc, 46) + (T.px(dc, 76) - T.px(dc, 46)) * k)
    dc.setColor(SURFACE, -1)
    dc.fillCircle(T.cx(dc), cy, r)
    dc.setColor(GREEN_DIM, -1)
    dc.setPenWidth(2)
    dc.drawCircle(T.cx(dc), cy, r)
    dc.setPenWidth(1)
    W.icon(dc, W.UP, T.cx(dc), T.px(dc, 120), T.px(dc, 10), GREEN)
    where(dc, "phase word")
    T.centerText(dc, T.px(dc, 132), T.title(), WHITE, L.s("Inhale"))
    where(dc, "phase seconds")
    T.centerText(dc, T.px(dc, 162), T.hero(), WHITE, "3")
    state_line(sc, cue_override or cue, GREY)
    p = "%d-%d-%d-%d" % tuple(pat)
    info_row(sc, W.HEART if paced else W.LUNGS, (p + " · 58") if paced else p, "2/3")
    where(dc, "segment bar")
    W.segmentBar(T, dc, T.px(dc, 336), T.px(dc, 56), [2, 3, 2], 1, 400)
    return sc


def figure_label(a, t):
    seq = a.get("seq") or []
    total = sum(sg[2] for sg in seq) if seq and len(seq[0]) > 2 else 0
    if total:
        tt = t % total
        for sg in seq:
            if tt < sg[2]:
                return sg[-1] if isinstance(sg[-1], str) else a.get("holdLabel", "HOLD")
            tt -= sg[2]
    return a.get("holdLabel", "HOLD")


def phase_options(ph, rep, sd):
    full, tight, norep = ph, ph, ph
    if rep is not None:
        full += " · %s" % rep
        tight += "·%s" % rep
    if sd is not None:
        full += " · " + sd
        tight += "·" + sd
        norep += "·" + sd
    return [full, tight, norep, ph]


def phase_label(T, dc, ph, rep, sd):
    return T.ringLabel(dc, T.px(dc, 236), T.label(), GREEN, T.px(dc, W.RING_CY), phase_options(ph, rep, sd))


def player_figure(res, L, eid="calf_stretch", reps=None, side=True, t=1500, cue_override=None, state=None):
    sc = Screen(res, "player_figure_" + eid)
    T, dc = sc.T, sc.dc
    name, typ, cue, pat = L.ex(eid)
    cy = hud_common(sc, L, name)
    where(dc, "ring")
    W.segmentRing(T, dc, cy, [1], 0, 450, W.RING_R, W.RING_PEN, GREEN)
    a = mm.ANIMS[eid]
    ops, info = mm.render(a, t, (195.0, 150.0), False, False)
    k = res / 390.0
    d = ImageDraw.Draw(sc.cv.img)
    mm.draw_ops_pil(d, [o for o in ops if o[0] != "clip"], 0, 0, k)
    sc.cv.marks.append(("figure", ops_bbox(ops, k)))
    where(dc, "timer")
    T.centerText(dc, T.px(dc, 194), T.num(), WHITE, "00:24")
    ph = L.phase(info.get("label") if isinstance(info, dict) and info.get("label") else figure_label(a, t))
    where(dc, "phase label")
    phase_label(T, dc, ph, reps, L.s("LeftShort") if side else None)
    if state == "next":
        state_line(sc, L.f("NextName", [cue_override]), GREEN)
    else:
        state_line(sc, cue_override or (cue if L.code == "id" else a.get("cue", cue)), GREY)
    info_row(sc, W.CLOCK, "08:12", "3/7")
    where(dc, "segment bar")
    W.segmentBar(T, dc, T.px(dc, 336), T.px(dc, 56), [1, 1, 2, 2, 1, 1, 1], 2, 450)
    return sc


def ops_bbox(ops, k):
    xs, ys = [], []
    for o in ops:
        kind = o[0]
        if kind in ("outline", "polyline"):
            for x, y in o[3]:
                xs.append(x); ys.append(y)
        elif kind == "poly":
            for x, y in o[2]:
                xs.append(x); ys.append(y)
        elif kind in ("circle",):
            xs += [o[2] - o[4], o[2] + o[4]]; ys += [o[3] - o[4], o[3] + o[4]]
        elif kind == "ellipse":
            xs += [o[2] - o[4], o[2] + o[4]]; ys += [o[3] - o[5], o[3] + o[5]]
        elif kind == "line":
            xs += [o[3], o[5]]; ys += [o[4], o[6]]
    if not xs:
        return (0, 0, 0, 0)
    return (min(xs) * k, min(ys) * k, max(xs) * k, max(ys) * k)


def player_countdown(res, L, first="calf_stretch"):
    sc = Screen(res, "player_countdown")
    T, dc = sc.T, sc.dc
    cy = hud_common(sc, L, L.s("GetReady"))
    W.segmentRing(T, dc, cy, [1], 0, 300, W.RING_R, W.RING_PEN, GREEN)
    where(dc, "starts in")
    T.centerText(dc, T.px(dc, 128), T.label(), GREY, L.s("StartsIn"))
    where(dc, "count")
    T.centerText(dc, T.px(dc, 150), T.hero(), WHITE, "5")
    state_line(sc, L.ex(first)[0], GREY)
    info_row(sc, W.CLOCK, "10:00", "1/7")
    W.segmentBar(T, dc, T.px(dc, 336), T.px(dc, 56), [1, 1, 2, 2, 1, 1, 1], 0, 0)
    return sc


def player_generic(res, L, eid="bodyscan"):
    sc = Screen(res, "player_plain_" + eid)
    T, dc = sc.T, sc.dc
    name, typ, cue, pat = L.ex(eid)
    cy = hud_common(sc, L, name)
    W.segmentRing(T, dc, cy, [1], 0, 600, W.RING_R, W.RING_PEN, GREEN)
    where(dc, "type label")
    T.centerText(dc, T.px(dc, 128), T.label(), GREEN, L.s("Type%d" % typ))
    where(dc, "timer")
    T.centerText(dc, T.px(dc, 150), T.hero(), WHITE, "04:32")
    where(dc, "side")
    T.centerText(dc, T.px(dc, 218), T.label(), WHITE, L.s("Left"))
    state_line(sc, L.s("StartNext"), GREEN)
    info_row(sc, W.CLOCK, "08:12", "2/4")
    W.segmentBar(T, dc, T.px(dc, 336), T.px(dc, 56), [1, 2, 1, 1], 1, 600)
    W.Theme.startHint(T, dc)
    return sc


def end_prompt(res, L):
    sc = Screen(res, "end_prompt")
    T, dc = sc.T, sc.dc
    cx = T.cx(dc)
    where(dc, "running")
    T.centerText(dc, T.px(dc, 96), T.label(), AMBER, L.s("SessionRunning"))
    where(dc, "title")
    T.centerText(dc, T.px(dc, 120), T.title(), WHITE, L.s("EndSession"))
    where(dc, "note")
    T.centerText(dc, T.px(dc, 158), T.small(), GREY, L.s("SavedIfOver"))
    T.divider(dc, T.px(dc, 196), SAFE_PAGE, T.px(dc, SP_XXXL))
    w, h, y = T.px(dc, 120), T.px(dc, 30), T.px(dc, 214)
    dc.setColor(SURFACE, -1)
    dc.fillRoundedRectangle(cx - w // 2, y, w, h, h // 2)
    where(dc, "end pill")
    T.centerText(dc, y + T.px(dc, 1), T.title(), AMBER, L.s("End"))
    if T.title().width(L.s("End")) > w - T.px(dc, SP_L):
        sc.cv.event("pill", text=L.s("End"), where="end pill")
    where(dc, "back hint")
    T.centerText(dc, T.px(dc, 262), T.label(), GREY, L.s("BackKeepGoing"))
    W.Theme.startHint(T, dc, AMBER)
    return sc


def completion(T, dc, x, y, s, color):
    h = s / 2.0
    dc.setColor(color, -1)
    dc.setPenWidth(3)
    dc.drawCircle(x, y, int(h))
    dc.drawLine(int(x - h * 0.42), int(y + h * 0.02), int(x - h * 0.10), int(y + h * 0.34))
    dc.drawLine(int(x - h * 0.10), int(y + h * 0.34), int(x + h * 0.45), int(y - h * 0.30))
    dc.setPenWidth(1)


def summary(res, L, sid="post_run_15", badge=None):
    sc = Screen(res, "summary" + ("_badge" if badge else ""))
    T, dc = sc.T, sc.dc
    cx = T.cx(dc)
    completion(T, dc, cx, T.px(dc, 70), T.px(dc, 24), GREEN)
    where(dc, "status")
    T.fitLine(dc, T.px(dc, 102), L.s("SessionComplete"), T.title(), T.body(), SAFE_PAGE, WHITE)
    sub = L.ses(sid)[0] + " · " + L.s("SavedConnect")
    if badge is not None:
        sub = L.f("NewBadge", [badge])
    where(dc, "subtitle")
    T.fitLine(dc, T.px(dc, 134), sub, T.small(), None, SAFE_PAGE, GREEN if badge else GREY)
    T.divider(dc, T.px(dc, 164), SAFE_PAGE, T.px(dc, SP_XXL))
    rows = [[W.CLOCK, "15:02", L.s("Duration")], [W.LUNGS, "36", L.s("BreathCycles")], [W.HEART, "62 → 55", L.s("HeartRate") if "HeartRate" in L.S else "HR"]]
    ROW_Y, ROW_H = summary_rows()
    iconS = T.px(dc, 18)
    lineH = T.body().line_h
    lastY = T.px(dc, ROW_Y + ROW_H * (len(rows) - 1))
    half = T.lineWidth(dc, lastY, lineH, SAFE_PAGE) // 2 - T.px(dc, SP_XL)
    where(dc, "stat rows")
    for i, (ic, val, lab) in enumerate(rows):
        y = T.px(dc, ROW_Y + ROW_H * i)
        midY = y + lineH // 2
        W.icon(dc, ic, cx - half + iconS // 2, midY, iconS, SOFT)
        labelX = cx - half + iconS + T.px(dc, SP_M)
        valueW = T.body().width(val)
        labelMax = (cx + half) - valueW - T.px(dc, SP_M) - labelX
        T.text(dc, labelX, midY - T.small().line_h // 2, T.small(), GREY, T.fit(dc, lab, T.small(), labelMax), JUSTIFY_LEFT)
        T.text(dc, cx + half, y, T.body(), WHITE, val, JUSTIFY_RIGHT)
        if i < len(rows) - 1:
            ly = y + T.px(dc, ROW_H) - T.px(dc, SP_S) - T.px(dc, 2)
            dc.setColor(LINE, -1)
            dc.drawLine(cx - half, ly, cx + half, ly)
    where(dc, "done pill")
    T.pill(dc, 296, L.s("Done"))
    T.startHint(dc)
    return sc


def summary_rows():
    src = read("source/UI/SessionSummaryView.mc")
    y = int(re.search(r"ROW_Y = (\d+)", src).group(1))
    h = int(re.search(r"ROW_H = (\d+)", src).group(1))
    return y, h


WHY_ARGS = {0: [94, "3 h"], 1: [45, "2 h"], 2: ["40 min"], 3: [36], 4: [62], 5: [55], 7: [24], 8: [88]}


def smart_pick(res, L, sid="post_run_15", why=0):
    sc = Screen(res, "smart_pick_why%d" % why)
    T, dc = sc.T, sc.dc
    cx = T.cx(dc)
    name, cat, steps, desc, saf = L.ses(sid)
    W.icon(dc, W.SPARK, cx, T.px(dc, 50), T.px(dc, 22), GREEN)
    where(dc, "caps")
    T.centerText(dc, T.px(dc, 66), T.label(), GREEN, L.s("PickCaps"))
    where(dc, "session name")
    T.fitLine(dc, T.px(dc, 84), name, T.title(), T.body(), SAFE_PAGE, WHITE)
    where(dc, "minutes")
    T.centerText(dc, T.px(dc, 113), T.small(), GREY, L.f("PickSub", [minutes(total_sec(steps)), L.cat(cat)]))
    T.divider(dc, T.px(dc, 140), SAFE_PAGE, T.px(dc, SP_XL))
    w = T.lineWidth(dc, T.px(dc, 174), T.px(dc, 25), SAFE_PAGE) - T.px(dc, SP_XXL)
    where(dc, "why")
    for i, ln in enumerate(T.wrap(dc, L.f("Why%d" % why, WHY_ARGS.get(why, [])), T.small(), w, 2)):
        T.centerText(dc, T.px(dc, 150 + 24 * i), T.small(), WHITE, ln)
    T.divider(dc, T.px(dc, 208), SAFE_PAGE, T.px(dc, SP_XL))
    where(dc, "stats")
    for x, lab, val in ((cx - T.px(dc, 100), L.s("BatteryCaps"), "62"), (cx, L.s("StressCaps"), "31"),
                        (cx + T.px(dc, 100), L.s("LastRunCaps"), L.f("AgoHour", [3]))):
        T.text(dc, x, T.px(dc, 216), T.label(), GREY, lab, JUSTIFY_CENTER)
        T.text(dc, x, T.px(dc, 236), T.body(), WHITE, val, JUSTIFY_CENTER)
    where(dc, "steps hint")
    T.centerText(dc, T.px(dc, 270), T.label(), GREY, L.s("StepsHint"))
    where(dc, "start pill")
    T.pill(dc, 300, L.s("Start"))
    T.startHint(dc)
    return sc


def sore_spot(res, L, region=0):
    sc = Screen(res, "sore_spot_%d" % region)
    T, dc = sc.T, sc.dc
    cx = T.cx(dc)
    W.icon(dc, W.TARGET, cx, T.px(dc, 48), T.px(dc, 20), GREEN)
    where(dc, "caps")
    T.centerText(dc, T.px(dc, 64), T.label(), GREEN, L.s("SoreCaps"))
    k = res / 390.0
    ops = mm.body_map(region)
    mm.draw_ops_pil(ImageDraw.Draw(sc.cv.img), ops, 0, 0, k)
    sc.cv.marks.append(("figure", ops_bbox(ops, k)))
    W.icon(dc, W.UP, cx + T.px(dc, 112), T.px(dc, 150), T.px(dc, 12), SOFT)
    W.icon(dc, W.DOWN, cx + T.px(dc, 112), T.px(dc, 204), T.px(dc, 12), SOFT)
    where(dc, "counter")
    T.text(dc, cx + T.px(dc, 112), T.px(dc, 166), T.label(), GREY, "%d/9" % (region + 1), JUSTIFY_CENTER)
    where(dc, "region")
    T.fitLine(dc, T.px(dc, 272), L.s("Sore%d" % region), T.title(), T.body(), SAFE_PAGE, WHITE)
    where(dc, "moves")
    T.centerText(dc, T.px(dc, 306), T.small(), GREY, L.f("SoreSub", [4, 8]))
    T.startHint(dc)
    return sc


def progress_streak(res, L):
    sc = Screen(res, "progress_streak")
    T, dc = sc.T, sc.dc
    cx = T.cx(dc)
    W.icon(dc, W.TROPHY, cx, T.px(dc, 48), T.px(dc, 20), GREEN)
    where(dc, "caps")
    T.centerText(dc, T.px(dc, 64), T.label(), GREEN, L.s("ProgressCaps"))
    where(dc, "streak")
    T.centerText(dc, T.px(dc, 82), T.hero(), WHITE, "12")
    where(dc, "streak label")
    T.centerText(dc, T.px(dc, 162), T.small(), SOFT, L.s("DayStreakN"))
    where(dc, "best")
    T.centerText(dc, T.px(dc, 188), T.small(), GREY, L.f("BestStreak", [21]))
    T.divider(dc, T.px(dc, 218), SAFE_PAGE, T.px(dc, SP_XL))
    where(dc, "weeks")
    for x, lab, v, col in ((cx - T.px(dc, 70), L.s("ThisWeekCaps"), (5, 62), WHITE), (cx + T.px(dc, 70), L.s("LastWeekCaps"), (7, 95), SOFT)):
        T.text(dc, x, T.px(dc, 226), T.label(), GREY, lab, JUSTIFY_CENTER)
        T.text(dc, x, T.px(dc, 246), T.body(), col, L.f("WeekValue", list(v)), JUSTIFY_CENTER)
    gap, y = T.px(dc, 26), T.px(dc, 292)
    for i in range(7):
        x = cx + (i - 3) * gap
        if i % 3 != 1:
            dc.setColor(GREEN, -1)
            dc.fillCircle(x, y, T.px(dc, 7))
        else:
            dc.setColor(TRACK, -1)
            dc.setPenWidth(2)
            dc.drawCircle(x, y, T.px(dc, 6))
            dc.setPenWidth(1)
    where(dc, "last 7 days")
    T.centerText(dc, T.px(dc, 306), T.label(), GREY, L.s("Last7Days"))
    return sc


BADGE_MARKS = ["1", "10", "50", "100", "3d", "7d", "30d", "MO", "BR", "CO", "10h", "10"]


def progress_badges(res, L, nxt=5):
    sc = Screen(res, "progress_badges")
    T, dc = sc.T, sc.dc
    cx = T.cx(dc)
    W.icon(dc, W.TROPHY, cx, T.px(dc, 48), T.px(dc, 20), GREEN)
    where(dc, "caps")
    T.centerText(dc, T.px(dc, 64), T.label(), GREEN, L.s("BadgesCaps"))
    where(dc, "earned")
    T.centerText(dc, T.px(dc, 82), T.small(), SOFT, L.f("BadgesEarned", [5, 12]))
    r = T.px(dc, 21)
    where(dc, "badges")
    for i in range(12):
        x = cx + T.px(dc, -96 + 64 * (i % 4))
        y = T.px(dc, 132 + 48 * (i // 4))
        on = i < 5
        if on:
            dc.setColor(GREEN, -1); dc.fillCircle(x, y, r)
        else:
            dc.setColor(SURFACE, -1); dc.fillCircle(x, y, r)
            dc.setColor(TRACK, -1); dc.setPenWidth(2); dc.drawCircle(x, y, r); dc.setPenWidth(1)
        T.text(dc, x, y - T.label().line_h // 2, T.label(), BG if on else GREY, BADGE_MARKS[i], JUSTIFY_CENTER)
    where(dc, "next badge")
    T.fitLine(dc, T.px(dc, 262), L.f("NextBadge", [L.s("Badge%d" % nxt)]), T.small(), None, SAFE_PAGE, WHITE)
    half, y = T.px(dc, 70), T.px(dc, 292)
    dc.setColor(TRACK, -1)
    dc.fillRoundedRectangle(cx - half, y, 2 * half, T.px(dc, 6), T.px(dc, 3))
    dc.setColor(GREEN, -1)
    dc.fillRoundedRectangle(cx - half, y, 2 * half * 4 // 7, T.px(dc, 6), T.px(dc, 3))
    where(dc, "count")
    T.centerText(dc, T.px(dc, 304), T.label(), GREY, "4 / 7")
    return sc


def onboarding(res, L, health=False):
    sc = Screen(res, "onboarding_" + ("health" if health else "welcome"))
    T, dc = sc.T, sc.dc
    where(dc, "caps")
    T.centerText(dc, T.px(dc, 64), T.label(), AMBER if health else GREEN, L.s("HealthCaps" if health else "WelcomeCaps"))
    where(dc, "title")
    T.fitLine(dc, T.px(dc, 84), L.s("HealthTitle") if health else "RESTORA", T.title(), T.body(), SAFE_PAGE, WHITE)
    lineH, top = T.px(dc, 25), T.px(dc, 120)
    maxW = min(T.lineWidth(dc, top + lineH * i, lineH, SAFE_PAGE) for i in range(5))
    where(dc, "body")
    for i, ln in enumerate(T.wrap(dc, L.s("HealthBody" if health else "WelcomeBody"), T.small(), maxW - T.px(dc, SP_M), 5)):
        T.centerText(dc, top + lineH * i, T.small(), WHITE if health else GREY, ln)
    where(dc, "pill")
    T.pill(dc, 296, L.s("Understand" if health else "Next"))
    T.startHint(dc)
    return sc


# ---- custom workouts ---------------------------------------------------------
WK_CATS = []
for i in range(60):
    p = os.path.join(ROOT, "resources/workouts/c%d.json" % i)
    if not os.path.exists(p):
        break
    WK_CATS.append(json.load(open(p, encoding="utf-8")))
WK = json.load(open(os.path.join(ROOT, "tools/workouts/wk_strings.json"), encoding="utf-8"))


def wk_cat_name(L, c):
    return WK["cats"][c][1 if L.code == "id" else 0]


def title_line(T, dc, name, short):
    """WorkoutPlayerView.titleLine: one line (title/body/small, full then short), two small lines, cut."""
    names = [name, short]
    y = T.px(dc, 54)
    w = T.lineWidth(dc, y, T.title().line_h, SAFE_HUD) - T.px(dc, SP_M)
    for f in (T.title(), T.body(), T.small()):
        for n in names:
            if f.width(n) <= w:
                if f is not T.title() or n is not name:
                    dc.cv.event("smaller", text=name, font="title", to=f.name + ("" if n is name else " short"), where="title")
                T.centerText(dc, y, f, GREEN, n)
                return 1
    top = T.px(dc, 48)
    fh = T.small().line_h
    lh = fh - T.px(dc, 6)
    widths = [T.lineWidth(dc, top, fh, SAFE_HUD) - T.px(dc, SP_M), T.lineWidth(dc, top + lh, fh, SAFE_HUD) - T.px(dc, SP_M)]
    for n in names:
        lines = T.wrapWidths(dc, n, T.small(), widths)
        if lines:
            dc.cv.event("smaller", text=name, font="title", to="small 2 lines", where="title")
            for i, ln in enumerate(lines):
                T.centerText(dc, top + i * lh, T.small(), GREEN, ln)
            return 2
    T.centerText(dc, y, T.small(), GREEN, T.fit(dc, short, T.small(), w))
    return 0


def next_name(T, dc, name, short):
    """WorkoutPlayerView.nextName: one line or two per-line widths; body then small; full then short."""
    R = 80
    lines, font = None, None
    for f in (T.body(), T.small()):
        fh = f.line_h
        lh = fh - T.px(dc, 4)
        m = T.px(dc, SP_M)
        one = T.lineWidth(dc, T.px(dc, 214), fh, R) - m
        two = [T.lineWidth(dc, T.px(dc, 202), fh, R) - m, T.lineWidth(dc, T.px(dc, 202) + lh, fh, R) - m]
        for n in (name, short):
            lines = [n] if f.width(n) <= one else T.wrapWidths(dc, n, f, two)
            if lines:
                font = f
                break
        if lines:
            break
    if lines is None:
        font = T.small()
        fh = font.line_h
        lh = fh - T.px(dc, 4)
        m = T.px(dc, SP_M)
        w1 = T.lineWidth(dc, T.px(dc, 202), fh, R) - m
        w2 = T.lineWidth(dc, T.px(dc, 202) + lh, fh, R) - m
        ev = list(dc.cv.events)
        first = T.wrap(dc, short, font, w1, 2)
        if len(first) < 2:
            lines = first
        else:
            dc.cv.events[:] = ev
            lines = [first[0], T.fit(dc, short[len(first[0]) + 1:], font, w2)]
    y = T.px(dc, 214 if len(lines) == 1 else 202)
    lh = font.line_h - T.px(dc, 4)
    for i, ln in enumerate(lines):
        T.centerText(dc, y + i * lh, font, WHITE, ln)


def wk_cue(L, i):
    return WK["cues"][i][2 if L.code == "id" else 1]


def workout_player_work(res, L, name, timed=True, anim="squats", short=None):
    short = short or name
    sc = Screen(res, "workout_work_" + ("timed" if timed else "reps"))
    T, dc = sc.T, sc.dc
    sc.kind = "hud"
    where(dc, "clock")
    T.centerText(dc, T.px(dc, 34), T.label(), SOFT, "07:45")
    where(dc, "title")
    title_line(T, dc, name, short)
    cy = T.px(dc, W.RING_CY)
    r, p = T.px(dc, W.RING_R), T.px(dc, W.RING_PEN)
    sc.ring = (T.cx(dc), cy, r - p / 2.0, r + p / 2.0)
    W.segmentRing(T, dc, cy, [1, 1, 1], 1, 500, W.RING_R, W.RING_PEN, GREEN)
    a = mm.ANIMS.get(anim) or next(iter(mm.ANIMS.values()))
    ops, info = mm.render(a, 1200, (195.0, 150.0), False, False)
    k = res / 390.0
    mm.draw_ops_pil(ImageDraw.Draw(sc.cv.img), [o for o in ops if o[0] != "clip"], 0, 0, k)
    sc.cv.marks.append(("figure", ops_bbox(ops, k)))
    where(dc, "timer")
    if timed:
        T.centerText(dc, T.px(dc, 194), T.num(), WHITE, "00:40")
    else:
        T.centerText(dc, T.px(dc, 198), T.body(), WHITE, L.f("RepsN", [12]))
    where(dc, "phase label")
    ph = L.phase("DOWN")
    T.ringLabel(dc, T.px(dc, 236), T.label(), GREEN, cy, [ph + " · 2/3", ph + "·2/3", ph])
    state_line(sc, wk_cue(L, 1) if timed else L.s("StartSetDone"), GREY if timed else GREEN)
    info_row(sc, W.CLOCK, "12:30", "5/12")
    W.segmentBar(T, dc, T.px(dc, 336), T.px(dc, 56), [3, 3, 3, 3], 1, 333)
    if not timed:
        T.startHint(dc)
    return sc


def workout_player_rest(res, L, next_name_, short=None):
    short = short or next_name_
    sc = Screen(res, "workout_rest")
    T, dc = sc.T, sc.dc
    sc.kind = "hud"
    where(dc, "clock")
    T.centerText(dc, T.px(dc, 34), T.label(), SOFT, "07:45")
    where(dc, "title")
    T.fitLine(dc, T.px(dc, 54), L.s("Rest"), T.title(), T.body(), SAFE_HUD, GREEN)
    cy = T.px(dc, W.RING_CY)
    r, p = T.px(dc, W.RING_R), T.px(dc, W.RING_PEN)
    sc.ring = (T.cx(dc), cy, r - p / 2.0, r + p / 2.0)
    W.segmentRing(T, dc, cy, [1], 0, 300, W.RING_R, W.RING_PEN, GREEN)
    where(dc, "set of")
    T.centerText(dc, T.px(dc, 112), T.label(), GREY, L.f("SetOf", [2, 3]))
    where(dc, "count")
    T.centerText(dc, T.px(dc, 132), T.hero(), WHITE, "45")
    where(dc, "next name")
    next_name(T, dc, next_name_, short)
    state_line(sc, L.s("StartSkipRest"), GREEN)
    T.startHint(dc)
    info_row(sc, W.CLOCK, "12:30", "5/12")
    W.segmentBar(T, dc, T.px(dc, 336), T.px(dc, 56), [3, 3, 3, 3], 1, 333)
    return sc


def workout_summary(res, L, name):
    sc = Screen(res, "workout_summary")
    T, dc = sc.T, sc.dc
    cx = T.cx(dc)
    completion(T, dc, cx, T.px(dc, 70), T.px(dc, 24), GREEN)
    where(dc, "status")
    T.fitLine(dc, T.px(dc, 102), L.s("WorkoutDone"), T.title(), T.body(), SAFE_PAGE, WHITE)
    where(dc, "subtitle")
    T.fitLine(dc, T.px(dc, 134), name + " · " + L.s("SavedConnect"), T.small(), None, SAFE_PAGE, GREY)
    T.divider(dc, T.px(dc, 164), SAFE_PAGE, T.px(dc, SP_XXL))
    where(dc, "rows")
    for i, (lab, val) in enumerate(((L.s("Duration"), "32:10"), (L.s("SetsDone"), "12/12"))):
        y = T.px(dc, 182 + 44 * i)
        half = T.lineWidth(dc, y, T.body().line_h, SAFE_PAGE) // 2 - T.px(dc, SP_XL)
        T.text(dc, cx - half, y + T.px(dc, 2), T.small(), GREY, lab, JUSTIFY_LEFT)
        T.text(dc, cx + half, y, T.body(), WHITE, val, JUSTIFY_RIGHT)
    where(dc, "done pill")
    T.pill(dc, 296, L.s("Done"))
    T.startHint(dc)
    return sc


def glance(res, L):
    """Estimate only: the glance uses the system font, drawn here with
    Roboto Condensed at about the system size."""
    from PIL import ImageFont
    sc = Screen(res, "glance", "glance")
    gw, gh = int(res * 0.62), int(res * 0.21)
    img = Image.new("RGB", (gw, gh), (0, 0, 0))
    d = ImageDraw.Draw(img)
    size = max(14, gh // 3 - 2)
    try:
        f = ImageFont.truetype(os.path.join(ROOT, "tools/fonts/RobotoCondensed-VF.ttf"), size)
    except OSError:
        f = ImageFont.load_default()
    lines = ["RESTORA", L.f("GlancePick", [L.cat(5), 15]), L.f("GlanceStreak", [12])]
    cols = [W.rgb(GREEN), W.rgb(WHITE), W.rgb(GREY)]
    top = (gh - 3 * size) // 2
    for i, (s, c) in enumerate(zip(lines, cols)):
        d.text((0, top + i * size), s, font=f, fill=c)
        if d.textlength(s, font=f) > gw:
            sc.cv.event("glance", text=s)
    sc.cv.img.paste(img, ((res - gw) // 2 + gw // 6, (res - gh) // 2))
    return sc


# ------------------------------------------------------------------ checks
def check(sc):
    """Problems on one rendered screen: [(kind, where, text, detail)]."""
    out = []
    S = sc.res
    c = S / 2.0
    k = 390.0 / S
    recs = [t for t in sc.cv.texts if t.ink is not None and t.ink[2].any()]
    if sc.kind != "glance":
        for t in recs:
            if sc.kind == "menu" and not ("focused" in t.where or t.where == "menu title"):
                continue
            x0, y0, m = t.ink
            ys, xs = np.nonzero(m)
            d = np.sqrt((xs + x0 + 0.5 - c) ** 2 + (ys + y0 + 0.5 - c) ** 2).max() * k
            if d > 193:
                out.append(("bezel", t.where, t.s, "terpotong tepi layar (%.0f dari 195)" % d))
            elif d > 182:
                out.append(("edge", t.where, t.s, "mepet tepi (%.0f dari 195)" % d))
        for i in range(len(recs)):
            for j in range(i + 1, len(recs)):
                a, b = recs[i], recs[j]
                if sc.kind == "menu" and not (("focused" in a.where or a.where == "menu title") and
                                              ("focused" in b.where or b.where == "menu title")):
                    continue
                if overlap(a.ink, b.ink, 1) > 0:
                    out.append(("overlap", a.where + " / " + b.where, a.s + " | " + b.s, "teks bertumpuk"))
        if sc.ring is not None:
            rcx, rcy, rin, rout = sc.ring
            for t in recs:
                x0, y0, m = t.ink
                ys, xs = np.nonzero(m)
                dd = np.sqrt((xs + x0 + 0.5 - rcx) ** 2 + (ys + y0 + 0.5 - rcy) ** 2)
                hit = ((dd > rin - 2) & (dd < rout + 2)).sum()
                if hit > 0:
                    out.append(("ring", t.where, t.s, "menyentuh cincin progres (%d px)" % hit))
        for kind, box in sc.cv.marks:
            if kind == "figure" and sc.ring is not None:
                rcx, rcy, rin, rout = sc.ring
                x0, y0, x1, y1 = box
                far = max(math.hypot(x - rcx, y - rcy) for x, y in ((x0, y0), (x1, y0), (x0, y1), (x1, y1)))
                del far  # figures are scale-free: same fit at every size (checked by motion_model)
    for kind, kw in sc.cv.events:
        if kind == "cut":
            out.append(("cut", kw["where"], kw["text"], "dipotong jadi \"%s\"" % kw["shown"]))
        elif kind == "smaller":
            out.append(("smaller", kw["where"], kw["text"], "turun ke font %s" % kw["to"]))
        elif kind == "pill":
            out.append(("pill", kw["where"], kw["text"], "label lebih lebar dari tombol"))
        elif kind == "glance":
            out.append(("glance", "glance", kw["text"], "perkiraan: lebih lebar dari glance"))
        elif kind == "offcanvas":
            # a menu row below the visible part of the list is meant to be off screen
            if sc.kind == "menu" and not ("focused" in kw["where"] or kw["where"] == "menu title"):
                continue
            out.append(("bezel", kw["where"], kw["text"], "keluar layar"))
    return out


def overlap(a, b, pad):
    ax, ay, am = a
    bx, by, bm = b
    x0, y0 = max(ax, bx), max(ay, by)
    x1, y1 = min(ax + am.shape[1], bx + bm.shape[1]), min(ay + am.shape[0], by + bm.shape[0])
    if x1 <= x0 or y1 <= y0:
        return 0
    sa = am[y0 - ay:y1 - ay, x0 - ax:x1 - ax]
    sb = bm[y0 - by:y1 - by, x0 - bx:x1 - bx]
    return int((sa & sb).sum())


SERIOUS = ("bezel", "overlap", "ring", "cut", "pill", "edge")


# ------------------------------------------------------------------ the set
def home_rows(L):
    pick = L.ses("post_run_15")
    last = L.ses("full_mobility_10")
    rows = [dict(name=L.s("TodaysPick"), sub=L.f("ContinueSub", [pick[0], 15]), icon=W.SPARK),
            dict(name=L.s("Continue"), sub=L.f("ContinueSub", [last[0], minutes(total_sec(last[2]))]), icon=W.PLAY),
            dict(name=L.s("SoreSpot"), sub=L.s("SoreSpotSub"), icon=W.TARGET),
            dict(name=L.s("MyRoutines"), sub=L.s("RoutinesSub0"), icon=W.LIST),
            dict(name=L.s("Workouts"), sub=L.f("WorkoutsSubN", [3]), icon=W.DUMBBELL)]
    rows += [dict(name=L.cat(c), sub=L.s("CatSub%d" % c), icon=c) for c in range(14)]
    rows += [dict(name=L.s("Progress"), sub=L.f("ProgressSubN", [12]), icon=W.TROPHY),
             dict(name=L.s("History"), sub=L.s("HistorySub"), icon=W.HISTORY),
             dict(name=L.s("Settings"), sub=L.s("SettingsSub"), icon=W.SETTINGS)]
    return rows


def session_rows(L, ids):
    out = []
    for sid in ids:
        n, cat, steps, desc, saf = L.ses(sid)
        m = minutes(total_sec(steps))
        out.append(dict(name=n, sub=L.f("StepsMin1", [m]) if len(steps) == 1 else L.f("StepsMinN", [len(steps), m])))
    return out


def module_rows(L, cat):
    groups = list(range(5)) if cat == 0 else [g for g, c in ((0, 1), (1, 4), (2, 13), (3, 5), (4, 11)) if c == cat]
    rows = [dict(name=L.s("Grp%d" % g), sub=L.f("GroupSub", [len(GROUPS[g])]), icon=W.LUNGS) for g in groups]
    rows += session_rows(L, ORDER[cat])
    total = len(ORDER[cat]) + sum(len(GROUPS[g]) for g in groups)
    return rows, (L.s("Sessions1") if total == 1 else L.f("SessionsN", [total]))


def settings_rows(L):
    on, off = L.s("On"), L.s("Off")

    def t(name, sub, v=True):
        return dict(name=L.s(name), sub=sub, value=on if v else off, on=v)
    rows = [t("Haptics", L.s("HapticsSub")), t("Tones", L.s("TonesSub"), False),
            dict(name=L.s("Countdown"), sub=L.s("CountdownSub"), value="5 s", on=True),
            dict(name=L.s("Rest"), sub=L.s("RestSub"), value="10 s", on=True),
            t("AutoNext", L.s("AutoNextSub")), t("Adaptive", L.s("AdaptiveSub")), t("Connect", L.s("ConnectSub")),
            t("HrHrv", L.f("HrHrvSub", [L.S.get("SensorsAll", "HR + HRV")])), t("Motion", L.s("MotionSub")),
            t("Reduced", L.s("ReducedSub"), False), t("FigureGuide", L.s("FigureGuideSub")),
            t("BreathPulse", L.s("BreathPulseSub")), t("Xray", L.s("XraySub"), False),
            dict(name=L.s("MotionDetail"), sub=L.s("MotionDetailSub"), value=L.s("Std"), on=True),
            dict(name=L.s("CustomIn"), sub=L.s("CustomBreathingSub"), value="4 s", on=True),
            dict(name=L.s("CustomHold"), sub=L.s("AfterInhale"), value="2 s", on=True),
            dict(name=L.s("CustomOut"), sub=L.s("CustomBreathingSub"), value="6 s", on=True),
            dict(name=L.s("CustomPause"), sub=L.s("AfterExhale"), value="2 s", on=True),
            dict(name=L.s("CustomLen"), sub=L.s("SessionMinutes"), value="10 min", on=True),
            dict(name=L.s("About"), sub=L.s("AboutSub"))]
    return rows


def wk_exercise_rows(L):
    rows = []
    for c, cat in enumerate(WK_CATS):
        for e in cat:
            rows.append(dict(name=e[0], sub=L.phase("REPS") if False else "", wrap=True))
    return rows


def build(res, lang):
    """(rendered screens, extra events from measuring every list row and session)."""
    L = Lang(lang)
    screens = []
    hr = home_rows(L)
    screens.append(menu_screen(res, "home", "RESTORA", L.s("HomeSub"), True, hr))
    screens.append(menu_screen(res, "home_modules", "RESTORA", None, True, hr, focus=7))
    rows, sub = module_rows(L, 0)
    screens.append(menu_screen(res, "breathe_menu", L.cat(0), sub, False, rows))
    screens.append(menu_screen(res, "breathe_group", L.s("Grp1"), L.f("SessionsN", [len(GROUPS[1])]), False,
                               session_rows(L, GROUPS[1]), focus=3))
    screens.append(session_detail(res, L, "calm_sigh_2"))
    screens.append(session_detail(res, L, "post_run_15"))
    screens.append(player_countdown(res, L))
    screens.append(player_breathing(res, L, "box"))
    screens.append(player_breathing(res, L, "hr_paced", paced=True) if "hr_paced" in EXERCISES else player_breathing(res, L, "resonance"))
    screens.append(player_figure(res, L, "calf_stretch", side=True))
    screens.append(player_figure(res, L, "cat_cow", reps=12, side=False, state="next",
                                 cue_override=L.ex("hamstring")[0]))
    screens.append(player_generic(res, L, "bodyscan"))
    screens.append(end_prompt(res, L))
    screens.append(summary(res, L))
    screens.append(summary(res, L, badge=L.s("Badge9")))
    screens.append(smart_pick(res, L, why=0))
    screens.append(smart_pick(res, L, why=1))
    screens.append(sore_spot(res, L, 0))
    screens.append(sore_spot(res, L, 6))
    screens.append(progress_streak(res, L))
    screens.append(progress_badges(res, L, 9))
    screens.append(menu_screen(res, "settings", L.s("Settings"), None, False, settings_rows(L)))
    screens.append(menu_screen(res, "settings_mid", L.s("Settings"), None, False, settings_rows(L), focus=7))
    screens.append(onboarding(res, L, False))
    screens.append(onboarding(res, L, True))
    wl = [dict(name="Leg Day", sub=L.f("StepsMinN", [6, 35]), icon=W.DUMBBELL),
          dict(name=L.s("NewWorkout"), sub=L.s("NewWorkoutSub"), icon=W.PLUS)]
    screens.append(menu_screen(res, "workouts", L.s("Workouts"), L.s("WorkoutsCaps"), False, wl))
    cats = [dict(name=wk_cat_name(L, c), sub=L.f("SessionsN", [len(WK_CATS[c])]) if False else "%d" % len(WK_CATS[c]))
            for c in range(len(WK_CATS))]
    screens.append(menu_screen(res, "workout_categories", L.s("AddMove"), L.s("CategoryCaps"), False, cats, focus=4))
    exr = [dict(name=e[0], sub="3 x 10", wrap=True) for e in WK_CATS[0][:12]]
    screens.append(menu_screen(res, "workout_moves", wk_cat_name(L, 0), None, False, exr, focus=1))
    long_name = max((e[0] for cat in WK_CATS for e in cat), key=len)
    screens.append(workout_player_work(res, L, "Dumbbell Bench Press", True))
    long_short = next(e[1] or e[0] for cat in WK_CATS for e in cat if e[0] == long_name)
    screens.append(workout_player_work(res, L, long_name, False, short=long_short))
    screens.append(workout_player_rest(res, L, long_name, short=long_short))
    screens.append(workout_summary(res, L, "Leg Day"))
    screens.append(glance(res, L))

    # ---- measuring everything that is not drawn above
    ev = []
    measure_rows(res, hr, "home row", ev)
    for c in range(14):
        rows, sub = module_rows(L, c)
        measure_rows(res, rows, "%s list row" % L.cat(c), ev)
        sc = menu_screen(res, "m", L.cat(c), sub, False, rows[:1])
        ev += sc.cv.events
    for g in range(5):
        sc = menu_screen(res, "g", L.s("Grp%d" % g), L.f("SessionsN", [len(GROUPS[g])]), False, [])
        ev += sc.cv.events
    measure_rows(res, settings_rows(L), "settings row", ev)
    measure_rows(res, cats, "workout category row", ev)
    measure_rows(res, [dict(name=e[0], sub="3 x 10", wrap=True) for cat in WK_CATS for e in cat], "workout move row", ev)
    extra = []
    for sid in SESSIONS:
        extra.append(session_detail(res, L, sid))
    for sid in ("post_run_15", "box_5", "mindful_5", "warmup_5"):
        for w in range(12):
            extra.append(smart_pick(res, L, sid, w))
    for r in range(9):
        extra.append(sore_spot(res, L, r))
    for b in range(12):
        extra.append(progress_badges(res, L, b))
    for eid, (n, t, tag, cue, pat) in EXERCISES.items():
        if t == 0 and pat:
            extra.append(player_breathing(res, L, eid))
        elif eid in mm.ANIMS:
            extra.append(player_figure(res, L, eid, reps=12 if t in (2, 3) else None, side=(t == 3)))
            extra.append(player_figure(res, L, eid, reps=None, side=False, state="next", cue_override=n))
        else:
            extra.append(player_generic(res, L, eid))
    allnames = {e[0]: (e[1] or e[0]) for cat in WK_CATS for e in cat}
    names = sorted(allnames, key=len, reverse=True)[:60]
    for nm in names:
        extra.append(workout_player_work(res, L, nm, False, short=allnames[nm]))
        extra.append(workout_player_rest(res, L, nm, short=allnames[nm]))
    # every move name through the title and next-name logic (no figure)
    for nm, sh in allnames.items():
        cv = W.Canvas(res)
        T = W.Theme(res)
        dc = where(W.Dc(cv, res), "workout title")
        title_line(T, dc, nm, sh)
        where(dc, "workout next name")
        next_name(T, dc, nm, sh)
        ev.extend(e for e in cv.events if e[0] == "cut")
    # every phase word with rep count and side inside the ring
    keys = sorted(set(PHASE_KEY) | set(WK["phases"]))
    for kk in keys:
        cv = W.Canvas(res)
        T = W.Theme(res)
        dc = where(W.Dc(cv, res), "phase label in ring")
        for rep in (None, "12", "2/3"):
            for sd in (None, L.s("LeftShort"), L.s("RightShort")):
                phase_label(T, dc, L.phase(kk), rep, sd)
        ev.extend(e for e in cv.events if e[0] == "cut")
    for i in range(len(WK["cues"])):
        sc = Screen(res, "cue")
        sc.kind = "hud"
        state_line(sc, wk_cue(L, i), GREY)
        extra.append(sc)
    return screens, ev, extra


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "build", "screens")
    os.makedirs(out, exist_ok=True)
    report = {}
    for lang in LANGS:
        for res in RESOLUTIONS:
            screens, ev, extra = build(res, lang)
            probs = []
            for sc in screens:
                sc.cv.img.save(os.path.join(out, "%s_%d_%s.png" % (sc.name, res, lang)))
                for p in check(sc):
                    probs.append((sc.name,) + p)
            for kind, kw in ev:
                if kind == "cut":
                    probs.append(("(semua baris)", "cut", kw["where"], kw["text"], "dipotong jadi \"%s\"" % kw["shown"]))
                elif kind == "smaller":
                    probs.append(("(semua baris)", "smaller", kw["where"], kw["text"], "turun ke font %s" % kw["to"]))
            for sc in extra:
                for p in check(sc):
                    probs.append(("(semua: %s)" % sc.name.split("_")[0], ) + p)
            report[(lang, res)] = probs
            print(lang, res, len(screens), "screens", len(extra), "extra",
                  sum(1 for p in probs if p[1] in SERIOUS), "problems")
    write_report(out, report)
    sheets(out)
    bad = sum(1 for v in report.values() for p in v if p[1] in SERIOUS)
    return 1 if bad else 0


def write_report(out, report):
    lines = ["# Restora screen check (own renders, not the Connect IQ simulator)", ""]
    for (lang, res), probs in report.items():
        seen = set()
        uniq = []
        for p in probs:
            key = (p[1], p[2], p[3])
            if key in seen:
                continue
            seen.add(key)
            uniq.append(p)
        ser = [p for p in uniq if p[1] in SERIOUS]
        lines.append("## %s %d: %d problems, %d smaller-font fallbacks" % (lang, res, len(ser),
                                                                           sum(1 for p in uniq if p[1] == "smaller")))
        for p in ser:
            lines.append("- %s | %s | %s | %s | %s" % p)
        lines.append("")
    with open(os.path.join(out, "report.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    with open(os.path.join(out, "report.json"), "w", encoding="utf-8") as f:
        json.dump({"%s_%d" % k: v for k, v in report.items()}, f, ensure_ascii=False, indent=0)


def sheets(out):
    """One sheet per screen: 390 / 416 / 454 side by side, English over Indonesian."""
    names = sorted({fn.rsplit("_", 2)[0] for fn in os.listdir(out) if fn.endswith(".png") and "_390_" in fn})
    os.makedirs(os.path.join(out, "sheets"), exist_ok=True)
    for nm in names:
        pad = 12
        W_ = sum(RESOLUTIONS) + pad * 4
        H_ = 2 * max(RESOLUTIONS) + pad * 3
        img = Image.new("RGB", (W_, H_), (40, 40, 40))
        for li, lang in enumerate(LANGS):
            x = pad
            for res in RESOLUTIONS:
                p = os.path.join(out, "%s_%d_%s.png" % (nm, res, lang))
                if os.path.exists(p):
                    im = Image.open(p)
                    mask = Image.new("L", im.size, 0)
                    ImageDraw.Draw(mask).ellipse([0, 0, im.size[0] - 1, im.size[1] - 1], fill=255)
                    y = pad + li * (max(RESOLUTIONS) + pad) + (max(RESOLUTIONS) - res) // 2
                    img.paste(im, (x, y), mask)
                x += res + pad
        img.save(os.path.join(out, "sheets", nm + ".png"))


if __name__ == "__main__":
    sys.exit(main())
