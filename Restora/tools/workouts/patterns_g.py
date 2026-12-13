"""Stage G movement patterns: shoulder presses, front and rear raises,
triceps extensions, pressdowns, kickbacks and dips.

Same conventions as patterns.py: side view, +x is the direction the figure
faces."""
import math

import patterns as pt  # noqa: F401  (sets sys.path)
import motion_model as mm
from motion_model import (P_X, P_Y, P_TORSO, P_HEAD, P_UAN, P_FAN, P_UAF, P_FAF,
                          P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF, POSE_LEN,
                          TORSO, THIGH, SHIN, ANKLE_H, FLAT_FOOT, NEUTRAL_ANKLE,
                          A_REPETITION, EASE_LINEAR, ik)
from patterns import lerp, smooth, torso_axes, squat_pose, M_SHLD, M_CHEST, M_BACK
from patterns_c import _anim, _surface, ARM
from patterns_e import seated_base, SEAT_Y, BAR
from patterns_f import _reach, _rep
import patterns_b as pb

ARMS = mm.PART_ARM_N
UARM, FARM = mm.UARM, mm.FARM


def _base(kind, d=0.0, dip=0.0):
    if kind == "seated":
        return seated_base(92.0)
    p = squat_pose(dip)
    return p


# ---------------------------------------------------------------------------
# Presses and raises
# ---------------------------------------------------------------------------
def ohp_anim(cue=0, kind="stand", equip=None, push=False, one=False, n=3):
    """Hands from the front of the shoulders to straight overhead. push: the
    knees dip and drive first."""
    frames = []
    if push:
        dip = _base(kind, dip=0.16)
        sh = torso_axes(dip)[3]
        _reach(dip, "n", (sh[0] + 9.0, sh[1] + 4.0), "down")
        _reach(dip, "f", (sh[0] + 9.6, sh[1] + 4.0), "down")
        frames.append(dip)
    for i in range(n + 1):
        d = smooth(i / n)
        p = _base(kind)
        sh = torso_axes(p)[3]
        lo = (sh[0] + 9.0, sh[1] + 4.0)
        hi = (sh[0] + 1.5, sh[1] + ARM - 0.8)
        hand = (lerp(lo[0], hi[0], d), lerp(lo[1], hi[1], d))
        _reach(p, "n", hand, "down")
        if one:
            p[P_UAF], p[P_FAF] = -90.0, -84.0
        else:
            _reach(p, "f", (hand[0] + 0.6, hand[1]), "down")
        frames.append(p)
    if push:
        frames = [frames[1], frames[0]] + frames[2:]
        seq = [[0, 1, 260, EASE_LINEAR, "DIP"], [1, 2, 200, EASE_LINEAR, "PRESS"]]
        seq += [[i, i + 1, 180, EASE_LINEAR, "PRESS"] for i in range(2, len(frames) - 1)]
        k = len(frames) - 1
        seq += [[k, k, 220, EASE_LINEAR, "PRESS"]]
        seq += [[k - i, k - i - 1, 300, EASE_LINEAR, "LOWER"] for i in range(k - 2)]
        seq += [[2, 0, 300, EASE_LINEAR, "LOWER"], [0, 0, 200, EASE_LINEAR, "LOWER"]]
    else:
        seq = _rep(frames, "PRESS", "LOWER", 280, 320)
    a = _anim(A_REPETITION, frames, seq, cue, M_SHLD, highlight=ARMS | mm.PART_TORSO, equip=equip,
              handBend=0.0)
    if kind == "seated":
        _surface(a, -14.0, 12.0, SEAT_Y)
    return a


def raise_anim(cue=0, kind="front", equip=None, seated=False, n=3):
    """Straight arms lifted. front: from the thighs to eye level; rear: bent
    over, arms lifted back and out."""
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        if kind == "rear":
            p = squat_pose(0.24)
            p[P_TORSO], p[P_HEAD] = 28.0, 52.0
            ang = lerp(-82.0, -10.0, d)
            p[P_UAN], p[P_FAN] = round(ang - 12.0, 1), round(ang, 1)
            p[P_UAF], p[P_FAF] = round(ang - 10.0, 1), round(ang + 2.0, 1)
        else:
            p = seated_base(92.0) if seated else squat_pose(0.0)
            ang = lerp(-82.0, 8.0, d)
            p[P_UAN] = p[P_FAN] = round(ang, 1)
            p[P_UAF] = p[P_FAF] = round(ang + 2.0, 1)
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames, "LIFT", "LOWER", 300, 340), cue, M_SHLD,
              highlight=ARMS, equip=equip, handBend=0.0)
    if seated:
        _surface(a, -14.0, 12.0, SEAT_Y)
    return a


# ---------------------------------------------------------------------------
# Triceps
# ---------------------------------------------------------------------------
def triceps_anim(cue=0, kind="overhead", equip=None, seated=False, n=3):
    """Upper arm still, forearm straightens. overhead: upper arm up, hands from
    behind the head to the ceiling; pressdown: elbows at the sides, hands from
    the chest to the thighs; kickback: bent over, forearm swings back;
    lying: on a bench, hands from the forehead to over the shoulders."""
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        if kind == "lying":
            p = pb.lying_pose(180.0)
            ua = 100.0
            fa = lerp(-20.0 + 180.0 + 20.0, 100.0, d)    # forearm folds back toward the head
            fa = lerp(222.0, 100.0, d)
        elif kind == "kickback":
            p = squat_pose(0.24)
            p[P_TORSO], p[P_HEAD] = 30.0, 54.0
            ua = 200.0
            fa = lerp(-90.0 + 360.0, 200.0, d)
            fa = lerp(270.0, 200.0, d)
        elif kind == "pressdown":
            p = squat_pose(0.06)
            p[P_TORSO] = 84.0
            p[P_HEAD] = 86.0
            ua = -96.0
            fa = lerp(20.0, -86.0, d)
        else:
            p = seated_base(92.0) if seated else squat_pose(0.0)
            ua = 100.0
            fa = lerp(232.0, 98.0, d)
        p[P_UAN], p[P_FAN] = ua, round(fa, 1)
        p[P_UAF], p[P_FAF] = ua + 2.0, round(fa + 2.0, 1)
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames, "EXTEND", "RETURN", 280, 320), cue, 0, highlight=ARMS,
              equip=equip, handBend=0.0)
    if seated:
        _surface(a, -14.0, 12.0, SEAT_Y)
    if kind == "lying":
        pb.bench_props(a, 180.0)
    return a


DIP_Y = 72.0


def dip_anim(cue=0, kind="bars", n=3):
    """bars: body upright between parallel bars, lowered until the elbows bend
    to about 90; bench: hands on a bench behind, legs long in front."""
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        p = [0.0] * POSE_LEN
        if kind == "bars":
            hand = (0.0, DIP_Y)
            tor = lerp(86.0, 74.0, d)
            sh = (hand[0] - lerp(1.0, 6.0, d), hand[1] + lerp(ARM - 1.0, 9.0, d))
            t = (math.cos(math.radians(tor)), math.sin(math.radians(tor)))
            hip = (sh[0] - TORSO * t[0], sh[1] - TORSO * t[1])
            p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
            p[P_TORSO], p[P_HEAD] = round(tor, 1), round(tor + 6.0, 1)
            p[P_THN], p[P_SHN] = -100.0, -150.0
            p[P_THF], p[P_SHF] = -104.0, -154.0
            p[P_FTN] = p[P_FTF] = round(-150.0 + NEUTRAL_ANKLE - 30.0, 1)
        else:
            bench_y = 18.0
            hand = (-6.0, bench_y + 1.0)
            hip = (0.0, lerp(bench_y + 3.0, bench_y - 10.0, d))
            tor = lerp(96.0, 100.0, d)
            p[P_X], p[P_Y] = hip
            p[P_TORSO], p[P_HEAD] = round(tor, 1), round(tor - 8.0, 1)
            for th_i, sh_i, ft_i, dx in ((P_THN, P_SHN, P_FTN, 0.0), (P_THF, P_SHF, P_FTF, 0.6)):
                th, sh_ = ik(hip, (40.0 + dx, ANKLE_H + 1.0), THIGH, SHIN, 1)
                p[th_i], p[sh_i] = th, sh_
                p[ft_i] = round(sh_ + NEUTRAL_ANKLE - 10.0, 1)
        _reach(p, "n", hand, "up" if kind == "bars" else "up")
        _reach(p, "f", (hand[0] + 0.6, hand[1]), "up")
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames, "LOWER", "PRESS", 340, 300), cue, M_CHEST | M_SHLD,
              highlight=ARMS | mm.PART_TORSO, handBend=90.0 if kind == "bench" else 0.0)
    if kind == "bars":
        a["equip"] = BAR
        _surface(a, -34.0, 16.0, DIP_Y + 1.2)
    else:
        _surface(a, -22.0, -2.0, 18.0)
    return a
