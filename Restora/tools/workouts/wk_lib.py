"""Helpers shared by the custom-workout generators: camera auto-fit,
validation and ring check of generated animations, previews and GIFs."""
import contextlib
import io
import math
import os

import patterns  # noqa: F401  (sets sys.path for motion_model)
import motion_model as mm

RING_LIMIT = 76.0
FLOOR_MIN = 16.0           # floor line half-width kept in the fit          # keep 2 px inside the built-in r78 limit
BOX = (195.0, mm.FIG_CY)


def _points(ops):
    pts = []
    for op in ops:
        k = op[0]
        if k == "poly":
            pts += op[2]
        elif k == "circle":
            pts += [[op[2] + dx * op[4], op[3] + dy * op[4]] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
        elif k == "ellipse":
            pts += [[op[2] + dx * op[4], op[3] + dy * op[5]] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
        elif k == "polyline":
            pts += op[3]
        elif k == "line":
            pts += [[op[3], op[4]], [op[5], op[6]]]
    return pts


def times(a, step=50):
    span = mm.cycle_ms(a) + (2000 if not a["loop"] else 0)
    return range(0, span + 1, step)


def worst_radius(a, step=50):
    worst = 0.0
    for t in times(a, step):
        for mirror in (False, True):
            ops, _ = mm.render(a, t, BOX, mirror=mirror)
            for x, y in _points(ops):
                worst = max(worst, math.hypot(x - 195.0, y - mm.RING_CY))
    return worst


LOW_JOINTS = (mm.J_TOE_N, mm.J_HEEL_N, mm.J_TOE_F, mm.J_HEEL_F, mm.J_WRIST_N, mm.J_WRIST_F, mm.J_KNEE_N, mm.J_KNEE_F)


def _lowest(p):
    j = mm.fk(p)
    return min(j[i][1] for i in LOW_JOINTS)


def _blend(p0, p1, k):
    return [p0[q] + (p1[q] - p0[q]) * k for q in range(mm.POSE_LEN)]


def fix_dips(a, tol=0.35, rounds=4):
    """Blending joint angles makes a planted foot dip a little between two
    keyframes. Where it dips by more than tol, add the corrected midpoint as
    a keyframe (body lifted by the dip) and split the segment in two."""
    if a.get("view") == mm.VIEW_BUST:
        return a
    for _ in range(rounds):
        changed = False
        seq = []
        for s in a["seq"]:
            p0, p1 = a["poses"][s[0]], a["poses"][s[1]]
            floor0 = min(0.0, _lowest(p0), _lowest(p1))
            worst, wk = 0.0, 0.5
            for i in range(1, 16):
                k = mm.ease(s[3], i / 16.0)
                dip = floor0 - _lowest(_blend(p0, p1, k))
                if dip > worst:
                    worst, wk = dip, i / 16.0
            if s[0] != s[1] and worst > tol and s[2] >= 80:
                mid = _blend(p0, p1, mm.ease(s[3], wk))
                mid[mm.P_Y] = round(mid[mm.P_Y] + worst, 2)
                mid = [round(v, 2) for v in mid]
                a["poses"].append(mid)
                m = len(a["poses"]) - 1
                t0 = int(s[2] * wk)
                seq += [[s[0], m, t0, mm.EASE_LINEAR, s[4]], [m, s[1], s[2] - t0, mm.EASE_LINEAR, s[4]]]
                changed = True
            else:
                seq.append(s)
        a["seq"] = seq
        if not changed:
            break
    return a


def fit_cam(a, max_scale=2.0):
    """Choose cam [x, y, scale] so every frame (both sides) fits the ring,
    then size the floor line to the room left at floor level."""
    props = a["props"]
    want_floor = a.get("floorHalf", 40.0)
    a["floorHalf"] = FLOOR_MIN           # fit with a short floor, widen it after
    a["cam"] = [0.0, 0.0, 1.0]
    xs, ys = [], []
    for t in times(a, 100):
        ops, _ = mm.render(a, t, (0.0, 0.0))
        for x, y in _points(ops):
            xs.append(x)
            ys.append(-y)
    xc = (min(xs) + max(xs)) / 2.0
    yc = (min(ys) + max(ys)) / 2.0
    lo, hi = 0.6, max_scale
    for _ in range(9):
        s = (lo + hi) / 2.0
        a["cam"] = [round(xc, 1), round(yc + 36.0 / s, 1), round(s, 3)]
        if worst_radius(a, 50) <= RING_LIMIT:
            lo = s
        else:
            hi = s
    s = math.floor(lo * 100) / 100.0
    a["cam"] = [round(xc, 1), round(yc + 36.0 / s, 1), s]
    if props & mm.PROP_FLOOR:
        fy = BOX[1] + a["cam"][1] * s          # screen y of the floor
        dy = fy - mm.RING_CY
        chord = math.sqrt(max(0.0, (RING_LIMIT - 1.0) ** 2 - dy * dy))
        # the floor is centred on camx: half-width limited by the chord
        a["floorHalf"] = round(max(FLOOR_MIN, min(want_floor, chord / s - 0.5)), 1)
    return a


@contextlib.contextmanager
def only(anims):
    saved = mm.ANIMS
    mm.ANIMS = anims
    try:
        yield
    finally:
        mm.ANIMS = saved


def check(anims):
    """Run motion_model's pose validation and ring check on generated anims."""
    with only(anims):
        problems = mm.validate()
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            style = mm.XRAY
            mm.XRAY = False
            problems += mm.check_ring()
            mm.XRAY = style
    return problems


def _tile(a, t, cell, k, label=None):
    from PIL import Image, ImageDraw
    # centre the HUD ring (r78) in the tile, as on the watch
    ops, info = mm.render(a, t, (cell / 2, cell / 2 - (mm.RING_CY - mm.FIG_CY)))
    ops = [op for op in ops if op[0] not in ("clip", "unclip")]
    tile = Image.new("RGB", (cell * k, cell * k), "#000000")
    d = ImageDraw.Draw(tile)
    mm.draw_ops_pil(d, ops, 0, 0, k)
    return tile, info


def contact_sheet(items, path, cols=6, cell=170, k=2, frames=(0.0, 0.5)):
    """items: [(title, anim)]; each cell shows the start and the mid frame."""
    from PIL import Image, ImageDraw
    rows = (len(items) + cols - 1) // cols
    w = cell * k * len(frames)
    img = Image.new("RGB", (cols * w, rows * (cell * k + 34 * k)), "#000000")
    dr = ImageDraw.Draw(img)
    for i, (title, a) in enumerate(items):
        x0 = (i % cols) * w
        y0 = (i // cols) * (cell * k + 34 * k)
        dr.text((x0 + 8 * k, y0 + 4 * k), title[:38], fill="#C9CEC9", font_size=11 * k)
        total = mm.cycle_ms(a)
        for f, frac in enumerate(frames):
            t = int(total * frac) if a["loop"] else (0 if frac == 0 else total + 1500)
            tile, info = _tile(a, t, cell, k)
            img.paste(tile, (x0 + f * cell * k, y0 + 30 * k))
        dr.rectangle([x0, y0, x0 + w - 1, y0 + cell * k + 34 * k - 1], outline="#1E2421")
    img = img.resize((img.width // 2, img.height // 2), Image.LANCZOS)
    img.save(path)


def gif(a, path, title=None, cell=200, k=2, fps=20):
    from PIL import Image, ImageDraw
    total = mm.cycle_ms(a) + (2000 if not a["loop"] else 0)
    n = max(1, int(total / (1000 / fps)))
    frames = []
    for i in range(n):
        t = int(i * 1000 / fps)
        tile, info = _tile(a, t, cell, k)
        dr = ImageDraw.Draw(tile)
        if title:
            dr.text((8 * k, 6 * k), title, fill="#C9CEC9", font_size=11 * k)
        dr.text((8 * k, (cell - 18) * k), info["label"], fill="#4FC97A", font_size=11 * k)
        frames.append(tile.resize((cell, cell), Image.LANCZOS).convert("P", palette=Image.ADAPTIVE, colors=64))
    frames[0].save(path, save_all=True, append_images=frames[1:], duration=int(1000 / fps), loop=0, disposal=2)


def prepare(a):
    """Dip fix + camera fit for a generated variant. Restora's own session
    animations (patterns_i.restora) keep the framing they were tuned with."""
    if a.pop("session", False):
        return a
    fix_dips(a)
    return fit_cam(a)
