"""Stage F movement patterns: rows and biceps curls.

Same conventions as patterns.py: side view, +x is the direction the figure
faces."""
import math

import patterns as pt  # noqa: F401  (sets sys.path)
import motion_model as mm
from motion_model import (P_X, P_Y, P_TORSO, P_HEAD, P_UAN, P_FAN, P_UAF, P_FAF,
                          P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF, POSE_LEN,
                          TORSO, THIGH, SHIN, ANKLE_H, FLAT_FOOT, NEUTRAL_ANKLE,
                          A_REPETITION, EASE_LINEAR, ik)
from patterns import lerp, smooth, torso_axes, arm_ik, squat_pose, head_for, M_BACK, M_SHLD, M_FARM
from patterns_c import _anim, _surface, _dir, ARM, LEG, EIO
from patterns_e import seated_base, SEAT_Y, BAR

M_BICEPS = 0          # no biceps belly in the renderer; the arm highlight carries it
ARM_N = mm.PART_ARM_N
UARM, FARM = mm.UARM, mm.FARM


def _rep(frames, up, down, t_up=260, t_dn=320, top=220, bottom=220):
    n = len(frames) - 1
    seq = [[i, i + 1, t_up, EASE_LINEAR, up] for i in range(n)]
    seq += [[n, n, top, EASE_LINEAR, up]]
    seq += [[n - i, n - i - 1, t_dn, EASE_LINEAR, down] for i in range(n)]
    seq += [[0, 0, bottom, EASE_LINEAR, down]]
    return seq


def _reach(p, side, hand, prefer="up"):
    """Arm IK to hand, choosing the elbow that sits higher (up) or lower (down)."""
    best = None
    for b in (-1, 1):
        q = list(p)
        arm_ik(q, side, hand, b)
        sh = torso_axes(q)[3]
        el_y = sh[1] + UARM * math.sin(math.radians(q[P_UAN if side == "n" else P_UAF]))
        key = el_y if prefer == "up" else -el_y
        if best is None or key > best[0]:
            best = (key, q)
    for i in (P_UAN, P_FAN, P_UAF, P_FAF):
        if (side == "n" and i in (P_UAN, P_FAN)) or (side == "f" and i in (P_UAF, P_FAF)):
            p[i] = best[1][i]
    return p


def _rib(p, along=15.0, out=4.0):
    """A point on the front of the trunk, along the spine from the hip."""
    hip = (p[P_X], p[P_Y])
    t, f = _dir(p[P_TORSO]), _dir(p[P_TORSO] - 90.0)
    return (hip[0] + along * t[0] + out * f[0], hip[1] + along * t[1] + out * f[1])


# ---------------------------------------------------------------------------
# Rows
# ---------------------------------------------------------------------------
def row_anim(cue=0, kind="bent", equip=None, one=False, n=3):
    """kind: bent (hip hinge, pull to the ribs), seated (on the floor, cable
    handle pulled to the belly), face (standing, rope pulled to the face),
    inverted (body straight under a low bar, chest to the bar)."""
    if kind == "inverted":
        return inverted_row_anim(cue)
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        if kind == "bent":
            p = squat_pose(0.28)
            p[P_TORSO] = 32.0
            p[P_HEAD] = round(32.0 + 22.0, 1)
            sh = torso_axes(p)[3]
            start = (sh[0] + 2.0, sh[1] - (ARM - 0.8))
            end = _rib(p, 13.0, 5.0)
            prefer = "up"
        elif kind == "seated":
            p = seated_base(lerp(84.0, 96.0, d))
            p[P_Y] = 5.0
            for th_i, sh_i, ft_i in ((P_THN, P_SHN, P_FTN), (P_THF, P_SHF, P_FTF)):
                p[th_i], p[sh_i] = 8.0, -8.0
                p[ft_i] = round(-8.0 + NEUTRAL_ANKLE + 10.0, 1)
            sh = torso_axes(p)[3]
            start = (sh[0] + ARM - 1.2, sh[1] - 6.0)
            end = _rib(p, 12.0, 5.0)
            prefer = "down"
        else:   # face pull
            p = squat_pose(0.0)
            p[P_TORSO] = round(lerp(90.0, 96.0, d), 1)
            p[P_HEAD] = 90.0
            sh = torso_axes(p)[3]
            start = (sh[0] + ARM - 1.0, sh[1] + 3.0)
            end = (sh[0] + 8.0, sh[1] + 9.0)
            prefer = "up"
        hand = (lerp(start[0], end[0], d), lerp(start[1], end[1], d))
        _reach(p, "n", hand, prefer)
        if one:
            p[P_UAF], p[P_FAF] = round(p[P_TORSO] - 100.0, 1), round(p[P_TORSO] - 96.0, 1)
            if kind == "bent":
                sh = torso_axes(p)[3]
                _reach(p, "f", (sh[0] + 8.0, sh[1] - ARM + 4.0), "up")
        else:
            _reach(p, "f", (hand[0] + 0.6, hand[1]), prefer)
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames, "PULL", "RETURN"), cue, M_BACK | M_SHLD,
              highlight=mm.PART_TORSO | ARM_N, equip=equip, handBend=0.0)
    return a


RACK_Y = 48.0


def inverted_row_anim(cue=0, n=3):
    heel = (34.0, ANKLE_H)
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        th = math.radians(lerp(30.0, 46.0, d))
        p = [0.0] * POSE_LEN
        leg_dir = 180.0 - math.degrees(th)           # from the heel back up to the hip
        hip = (heel[0] + LEG * math.cos(math.radians(leg_dir)), heel[1] + LEG * math.sin(math.radians(leg_dir)))
        p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
        p[P_TORSO] = round(leg_dir, 1)
        p[P_HEAD] = round(leg_dir - 4.0, 1)
        leg = leg_dir - 180.0
        p[P_THN] = p[P_SHN] = p[P_THF] = p[P_SHF] = round(leg, 1)
        p[P_FTN] = p[P_FTF] = round(leg + 90.0, 1)
        frames.append(p)
    sh_top = torso_axes(frames[-1])[3]
    bar = (sh_top[0] + 7.0, sh_top[1] + 9.0)
    for p in frames:
        _reach(p, "n", bar, "down")
        _reach(p, "f", (bar[0] + 0.6, bar[1]), "down")
    a = _anim(A_REPETITION, frames, _rep(frames, "PULL", "LOWER"), cue, M_BACK | M_SHLD,
              highlight=mm.PART_TORSO | ARM_N, equip=BAR, handBend=0.0)
    return _surface(a, bar[0] - 26.0, bar[0] + 22.0, bar[1] + 1.6)


# ---------------------------------------------------------------------------
# Biceps curls
# ---------------------------------------------------------------------------
def curl_anim(cue=0, kind="stand", equip=None, alt=False, n=3):
    """Upper arm still, forearm curls up. kind: stand, seated, incline
    (lying back on an incline bench, arms hanging), preacher (upper arm on a
    sloped pad), concentration (seated, leaning over the thigh)."""
    ua_by = {"stand": -88.0, "seated": -88.0, "incline": -96.0, "preacher": -38.0, "concentration": -82.0}
    fa_lo = {"stand": -80.0, "seated": -80.0, "incline": -92.0, "preacher": -32.0, "concentration": -76.0}
    fa_hi = {"stand": 52.0, "seated": 52.0, "incline": 42.0, "preacher": 92.0, "concentration": 58.0}
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        if kind == "stand":
            p = squat_pose(0.0)
        elif kind == "incline":
            p = seated_base(122.0)
            p[P_HEAD] = 112.0
        elif kind == "concentration":
            p = seated_base(58.0)
            p[P_HEAD] = 40.0
        else:
            p = seated_base(92.0 if kind == "seated" else 84.0)
        ua = ua_by[kind]
        fa = lerp(fa_lo[kind], fa_hi[kind], d)
        p[P_UAN], p[P_FAN] = ua, round(fa, 1)
        far = lerp(fa_lo[kind], fa_hi[kind], 0.0 if alt else d)
        p[P_UAF], p[P_FAF] = round(ua + 2.0, 1), round(far + 2.0, 1)
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames, "CURL", "LOWER", 300, 340), cue, M_BICEPS | M_FARM,
              highlight=ARM_N, equip=equip, handBend=0.0)
    if kind in ("seated", "incline", "concentration", "preacher"):
        _surface(a, -14.0, 12.0, SEAT_Y)
    if kind == "incline":
        a["props"] |= mm.PROP_BENCH
    return a
