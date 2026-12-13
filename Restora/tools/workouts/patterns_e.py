"""Stage E movement patterns: vertical pulls. Pull-ups and chin-ups on a
pull-up station, lat pulldowns seated or kneeling, and straight-arm
pulldowns and pullovers.

Same conventions as patterns.py: side view, +x is the direction the figure
faces."""
import math

import patterns as pt  # noqa: F401  (sets sys.path)
import motion_model as mm
from motion_model import (P_X, P_Y, P_TORSO, P_HEAD, P_UAN, P_FAN, P_UAF, P_FAF,
                          P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF, POSE_LEN,
                          TORSO, THIGH, SHIN, ANKLE_H, FLAT_FOOT, NEUTRAL_ANKLE,
                          A_REPETITION, EASE_LINEAR, ik)
from patterns import lerp, smooth, torso_axes, arm_ik, squat_pose, M_BACK, M_SHLD, M_ABS, M_FARM
from patterns_c import _anim, _surface, _dir, hands_at, ARM, KNEE_Y, EIO
from patterns_d import BAR_Y, pull_bar, kneel, hang

PULL = mm.PART_TORSO | mm.PART_ARM_N
BAR = [mm.EQ_BAR, 0, 0]
M_LAT = M_BACK | M_SHLD


def _rep(frames, up, down, t_up=260, t_dn=320, top=200, bottom=250):
    n = len(frames) - 1
    seq = [[i, i + 1, t_up, EASE_LINEAR, up] for i in range(n)]
    seq += [[n, n, top, EASE_LINEAR, up]]
    seq += [[n - i, n - i - 1, t_dn, EASE_LINEAR, down] for i in range(n)]
    seq += [[0, 0, bottom, EASE_LINEAR, down]]
    return seq


# ---------------------------------------------------------------------------
# Pull-ups on the bar
# ---------------------------------------------------------------------------
def pullup_anim(cue=0, legs="bent", n=4):
    """Dead hang to chin over the bar. legs: bent (knees soft, feet behind)
    or l (legs held level in front)."""
    hx = 0.5
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        tor = lerp(90.0, 106.0, d)
        sh = (hx - lerp(0.5, 10.0, d), lerp(BAR_Y - ARM + 0.6, BAR_Y - 9.0, d))
        t = _dir(tor)
        hip = (sh[0] - TORSO * t[0], sh[1] - TORSO * t[1])
        p = [0.0] * POSE_LEN
        p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
        p[P_TORSO] = round(tor, 1)
        p[P_HEAD] = round(lerp(88.0, 96.0, d), 1)
        if legs == "l":
            p[P_THN] = p[P_THF] = p[P_SHN] = p[P_SHF] = 2.0
            p[P_FTN] = p[P_FTF] = round(2.0 + NEUTRAL_ANKLE - 40.0, 1)
        else:
            p[P_THN], p[P_SHN] = -84.0, -118.0
            p[P_THF], p[P_SHF] = -86.0, -122.0
            p[P_FTN] = p[P_FTF] = round(-120.0 + NEUTRAL_ANKLE - 40.0, 1)
        hands_at(p, (hx, BAR_Y), 1)
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames, "PULL", "LOWER", 300, 380), cue, M_LAT | M_FARM,
              highlight=PULL, equip=BAR, handBend=0.0)
    return pull_bar(a, hang())


# ---------------------------------------------------------------------------
# Lat pulldowns
# ---------------------------------------------------------------------------
SEAT_Y = 18.0


def seated_base(tor=96.0):
    p = [0.0] * POSE_LEN
    hip = (0.0, SEAT_Y + 4.0)
    p[P_X], p[P_Y] = hip
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = round(tor - 6.0, 1)
    for th_i, sh_i, ft_i, dx in ((P_THN, P_SHN, P_FTN, 0.0), (P_THF, P_SHF, P_FTF, 0.6)):
        th, sh = ik(hip, (THIGH + 2.0 + dx, ANKLE_H), THIGH, SHIN, 1)
        p[th_i], p[sh_i], p[ft_i] = th, sh, FLAT_FOOT
    return p


def pulldown_anim(cue=0, kneeling=False, n=3):
    """Hands from overhead down to the upper chest, chest up, slight lean back."""
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        tor = lerp(94.0, 104.0, d)
        if kneeling:
            p = kneel(90.0, tor)
            p[P_HEAD] = round(tor - 6.0, 1)
        else:
            p = seated_base(tor)
        sh = torso_axes(p)[3]
        top = (sh[0] + 6.0, sh[1] + ARM - 1.5)
        low = (sh[0] + 9.0, sh[1] + 3.0)
        hand = (lerp(top[0], low[0], d), lerp(top[1], low[1], d))
        hands_at(p, hand, 1)
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames, "PULL", "RETURN"), cue, M_LAT, highlight=PULL, equip=BAR,
              handBend=0.0)
    if not kneeling:
        _surface(a, -14.0, 12.0, SEAT_Y)
    return a


def straight_arm_anim(cue=0, lying=False, equip=None):
    """Long arms sweep from overhead down to the thighs (pulldown) or, lying on
    a bench, from behind the head up over the chest (pullover)."""
    frames = []
    n = 4
    for i in range(n + 1):
        d = smooth(i / n)
        if lying:
            p = [0.0] * POSE_LEN
            p[P_X], p[P_Y] = 0.0, 22.0
            p[P_TORSO], p[P_HEAD] = 180.0, 178.0
            for th_i, sh_i, ft_i, dx in ((P_THN, P_SHN, P_FTN, 0.0), (P_THF, P_SHF, P_FTF, 0.6)):
                th, sh = ik((0.0, 22.0), (THIGH + 8.0 + dx, ANKLE_H), THIGH, SHIN, 1)
                p[th_i], p[sh_i], p[ft_i] = th, sh, FLAT_FOOT
            ang = lerp(186.0, 92.0, d)
        else:
            p = squat_pose(0.18)
            p[P_TORSO] = round(p[P_TORSO] - 18.0, 1)
            p[P_HEAD] = round(p[P_TORSO] - 4.0, 1)
            ang = lerp(62.0, -72.0, d)
        p[P_UAN] = p[P_FAN] = round(ang, 1)
        p[P_UAF] = p[P_FAF] = round(ang + 2.0, 1)
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames, "PULL", "RETURN", 280, 320), cue, M_LAT, highlight=PULL,
              equip=equip or BAR, handBend=0.0)
    if lying:
        _surface(a, -34.0, 8.0, 17.0)
    return a
