#!/usr/bin/env python3
"""Base movement patterns for RESTORA custom workouts.

A pattern is a function that returns an animation definition in the same
format as tools/motion/motion_model.py ANIMS (side view, natural figure),
built from a few parameters: how the legs and torso move, how the arms hold
the load (the grip) and which piece of equipment is drawn (motion_model
equip_ops). The Garmin exercise catalog maps every exercise to one of these
(catalog.py), so ~1,800 exercises share a small set of motions.

All poses are solved here (forward kinematics + 2-link IK), so the watch only
interpolates stored poses, exactly as for the built-in exercises.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "tools", "motion"))
import motion_model as mm  # noqa: E402
from motion_model import (P_X, P_Y, P_TORSO, P_HEAD, P_UAN, P_FAN, P_UAF, P_FAF,  # noqa: E402
                          P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF, POSE_LEN,
                          TORSO, UARM, FARM, THIGH, SHIN, FOOT, ANKLE_H, FLAT_FOOT, NEUTRAL_ANKLE,
                          STAND_HIP_Y, A_REPETITION, A_HOLD, A_STATIC, PROP_FLOOR, PROP_WALL, PROP_CHAIR,
                          EASE_LINEAR, dirv, d2r, ik)

# target-muscle bits (FigureRenderer.M_*)
M_CALF = 1 | 2
M_QUAD = 8 | 16
M_HAM = 32 | 64
M_GLUTE = 128 | 256
M_HIPF = 512 | 1024
M_BACK = 2048
M_CHEST = 4096
M_SHLD = 8192
M_ADD = 32768 | 65536
M_ABS = 262144
M_FARM = 524288

SQUAT_MUSCLES = M_QUAD | M_GLUTE
LEG_PARTS = mm.PART_THIGH_N | mm.PART_THIGH_F


def lerp(a, b, t):
    return a + (b - a) * t


def smooth(t):
    """Cosine ease: keyframes sampled with this and played at equal steps
    give a smooth start and stop without per-segment easing."""
    return 0.5 - 0.5 * math.cos(math.pi * t)


def _near(v, r):
    return round(r + ((v - r + 180) % 360 - 180), 1)


# joint angle -> the angle it hangs from (so a blend never flips a joint)
PARENT = {P_HEAD: P_TORSO, P_FAN: P_UAN, P_FAF: P_UAF, P_SHN: P_THN, P_FTN: P_SHN, P_SHF: P_THF, P_FTF: P_SHF}


def unwrap(p, ref):
    """Free angles (torso, upper arms, thighs) take the short way from the
    reference pose; every child angle is kept within 180 deg of its parent,
    so blending two valid poses keeps elbows, knees and ankles valid."""
    for q in (mm.P_SPINE, P_TORSO, P_UAN, P_UAF, P_THN, P_THF):
        p[q] = _near(p[q], ref[q])
    for q in (P_HEAD, P_FAN, P_FAF, P_SHN, P_SHF, P_FTN, P_FTF):
        p[q] = _near(p[q], p[PARENT[q]])
    return p


# ---------------------------------------------------------------------------
# Grips: where the hands are, relative to the shoulder and torso
# ---------------------------------------------------------------------------
def torso_axes(p):
    t = dirv(p[P_TORSO])
    back = (-t[1], t[0])
    front = (t[1], -t[0])
    sh = (p[P_X] + TORSO * t[0], p[P_Y] + TORSO * t[1])
    return t, back, front, sh


def arm_ik(p, side, target, bend):
    sh = torso_axes(p)[3]
    ua, fa = ik(sh, target, UARM, FARM, bend)
    if side == "n":
        p[P_UAN], p[P_FAN] = ua, fa
    else:
        p[P_UAF], p[P_FAF] = ua, fa


def set_arms(p, ua_n, fa_n, ua_f=None, fa_f=None):
    p[P_UAN], p[P_FAN] = ua_n, fa_n
    p[P_UAF] = ua_n + 4.0 if ua_f is None else ua_f
    p[P_FAF] = fa_n + 4.0 if fa_f is None else fa_f


ELBOW_MAX = 145.0


def grip(p, kind, d=0.0):
    """Set both arms for a grip. d = 0 standing .. 1 bottom of the move."""
    t, back, front, sh = torso_axes(p)
    tor = p[P_TORSO]
    if kind == "sides":            # hanging by the sides (suitcase, dumbbells, hang)
        set_arms(p, -92.0, -89.0, -88.0, -86.0)
    elif kind == "behind":         # bar behind the legs (hack squat)
        set_arms(p, -104.0, -98.0, -100.0, -95.0)
    elif kind == "reach":          # counterbalance: by the sides, forward at depth
        ua = lerp(-90.0, -2.0, d)
        set_arms(p, ua, ua + lerp(10.0, 2.0, d), ua - 4.0, ua + lerp(12.0, 4.0, d))
    elif kind == "forward":        # arms straight ahead at shoulder height
        set_arms(p, -4.0, -1.0, -8.0, -4.0)
    elif kind == "goblet":         # weight held at the chest, elbows down
        for s, k in (("n", 0.0), ("f", 0.6)):
            arm_ik(p, s, (sh[0] + front[0] * (7.0 + k) - t[0] * 10.0, sh[1] + front[1] * (7.0 + k) - t[1] * 10.0), -1)
    elif kind == "chest":          # hands together at the chest (bodyweight)
        for s, k in (("n", 0.0), ("f", 0.6)):
            arm_ik(p, s, (sh[0] + front[0] * (8.5 + k) - t[0] * 7.0, sh[1] + front[1] * (8.5 + k) - t[1] * 7.0), -1)
    elif kind == "front_rack":     # bar on the front of the shoulders, elbows high
        ua = tor - 90.0 + 12.0
        set_arms(p, ua, ua + 146.0, ua - 4.0, ua + 142.0)
    elif kind == "back_rack":      # bar on the upper back, hands beside it
        for s, k in (("n", 0.0), ("f", 0.8)):
            arm_ik(p, s, (sh[0] + back[0] * (6.2 + k) + t[0] * 2.0, sh[1] + back[1] * (6.2 + k) + t[1] * 2.0), -1)
    elif kind == "overhead":       # arms locked out above the head
        ua = tor + 6.0
        set_arms(p, ua, ua + 2.0, ua + 3.0, ua + 4.0)
    elif kind == "overhead_one":   # one arm overhead, the other out for balance
        ua = tor + 6.0
        set_arms(p, ua, ua + 2.0, -30.0, -26.0)
    elif kind == "prisoner":       # hands behind the head, elbows open
        for s, k in (("n", 0.0), ("f", 0.6)):
            arm_ik(p, s, (sh[0] + back[0] * (2.0 + k) + t[0] * 10.5, sh[1] + back[1] * (2.0 + k) + t[1] * 10.5), 1)
    elif kind == "hips":           # hands on the hips
        for s, k in (("n", 0.0), ("f", 0.6)):
            arm_ik(p, s, (sh[0] + front[0] * (1.5 + k) - t[0] * 25.0, sh[1] + front[1] * (1.5 + k) - t[1] * 25.0), 1)
    elif kind == "zercher":        # bar in the crook of the elbows at the belly
        for s, k in (("n", 0.0), ("f", 0.6)):
            el = (sh[0] + front[0] * (6.0 + k) - t[0] * 14.5, sh[1] + front[1] * (6.0 + k) - t[1] * 14.5)
            ua = math.degrees(math.atan2(el[1] - sh[1], el[0] - sh[0]))
            if s == "n":
                p[P_UAN], p[P_FAN] = round(ua, 1), round(ua + 138.0, 1)
            else:
                p[P_UAF], p[P_FAF] = round(ua, 1), round(ua + 136.0, 1)
    elif kind == "high_pull":      # elbows high, hands under the chin
        ua = tor - 90.0 + 20.0
        set_arms(p, ua, ua + 140.0, ua - 4.0, ua + 136.0)
    elif kind == "chop_low":       # both hands down by the outside of the knee
        for s, k in (("n", 0.0), ("f", 0.6)):
            arm_ik(p, s, (sh[0] + front[0] * (12.0 + k) - t[0] * 26.0, sh[1] + front[1] * (12.0 + k) - t[1] * 26.0), -1)
    elif kind == "chop_high":      # both hands up and forward
        set_arms(p, 48.0, 54.0, 44.0, 50.0)
    elif kind == "swing_low":      # hands between the thighs at the back of a swing
        ua = tor - 175.0
        set_arms(p, ua, ua + 4.0, ua - 3.0, ua + 2.0)
    else:
        raise ValueError(kind)
    for ua, fa in ((P_UAN, P_FAN), (P_UAF, P_FAF)):
        rel = (p[fa] - p[ua] + 180) % 360 - 180
        if abs(rel) > ELBOW_MAX:            # arms folded past what the model allows
            rel = ELBOW_MAX if rel > 0 else -ELBOW_MAX
        p[ua] = round(p[ua], 1)
        p[fa] = round(p[ua] + rel, 1)
    return p


# ---------------------------------------------------------------------------
# Leg and torso solvers
# ---------------------------------------------------------------------------
def head_for(torso):
    """Neutral neck, eyes kept forward as the torso leans."""
    return round(torso + (90.0 - torso) * 0.55, 1)


def balance_torso(hip, target_x, lo=20.0):
    """Torso angle that puts the shoulder over target_x (leaning forward)."""
    c = max(-1.0, min(1.0, (target_x - hip[0]) / TORSO))
    return max(lo, min(95.0, math.degrees(math.acos(c))))


def foot_on_floor(p, side, ankle, heel_up=0.0):
    """Ankle position for a foot on the floor (or a box top at ankle[1] -
    ANKLE_H); heel_up lifts the heel (deg)."""
    ft = FLAT_FOOT - heel_up
    if heel_up > 0:
        toe = (ankle[0] + FOOT * math.cos(d2r(FLAT_FOOT)), ankle[1] + FOOT * math.sin(d2r(FLAT_FOOT)))
        ankle = (toe[0] - FOOT * math.cos(d2r(ft)), toe[1] - FOOT * math.sin(d2r(ft)))
    p[P_FTN if side == "n" else P_FTF] = ft
    return ankle


def squat_pose(d, shin_b=-116.0, thigh_b=-8.0, bal=4.0, heel_up=0.0, ankle_x=0.0, far_dx=0.8, lean_lo=20.0,
               ground=0.0):
    """Two-foot squat at depth d (0 standing, 1 bottom). The near shin and
    thigh angles are blended; the hip follows from a planted near foot; the
    far leg reaches its own planted foot by IK; the torso leans just enough
    to keep the shoulders over the middle of the foot."""
    p = [0.0] * POSE_LEN
    ankle = foot_on_floor(p, "n", (ankle_x, ground + ANKLE_H), heel_up * d)
    shin = lerp(-90.0, shin_b, d)
    thigh = lerp(-90.0, thigh_b, d)
    s, th = dirv(shin), dirv(thigh)
    hip = (ankle[0] - SHIN * s[0] - THIGH * th[0], ankle[1] - SHIN * s[1] - THIGH * th[1])
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_THN], p[P_SHN] = round(thigh, 1), round(shin, 1)
    far_ankle = foot_on_floor(p, "f", (ankle_x + far_dx, ground + ANKLE_H), heel_up * d)
    p[P_THF], p[P_SHF] = ik(hip, far_ankle, THIGH, SHIN, 1)
    tor = balance_torso(hip, ankle_x + bal * d + 0.6 * (1 - d) * 0.0, lean_lo)
    if d < 0.02:
        tor = 90.0
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = head_for(tor)
    return p


def toes_pose(heel=22.0, lift=0.0):
    """Standing tall on the balls of the feet (heels raised by heel deg),
    optionally with the whole body lifted (lift > 0: in the air)."""
    p = squat_pose(1.0, shin_b=-90.0, thigh_b=-90.0, heel_up=heel)
    p[P_TORSO], p[P_HEAD] = 90.0, 90.0
    p[P_Y] = round(p[P_Y] + lift, 2)
    return p


def hinge_pose(d, knee=18.0, torso_b=38.0, ankle_x=0.0, far_dx=0.8):
    """Hip hinge (swing, deadlift): hips back, soft knees, flat back."""
    p = [0.0] * POSE_LEN
    ankle = foot_on_floor(p, "n", (ankle_x, ANKLE_H))
    shin = -90.0 - 0.45 * knee * d - 4.0 * d
    thigh = -90.0 + knee * d * 1.05
    s, th = dirv(shin), dirv(thigh)
    hip = (ankle[0] - SHIN * s[0] - THIGH * th[0], ankle[1] - SHIN * s[1] - THIGH * th[1])
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_THN], p[P_SHN] = round(thigh, 1), round(shin, 1)
    far_ankle = foot_on_floor(p, "f", (ankle_x + far_dx, ANKLE_H))
    p[P_THF], p[P_SHF] = ik(hip, far_ankle, THIGH, SHIN, 1)
    tor = lerp(90.0, torso_b, d)
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = head_for(tor)
    return p


def _rear_leg(p, hip, toe, heel0):
    """Far (rear) leg with the ball of the foot fixed at toe: the heel lifts
    as far as needed to keep the ankle inside its range."""
    ft = FLAT_FOOT - heel0
    for _ in range(12):
        ankle = (toe[0] - FOOT * math.cos(d2r(ft)), toe[1] - FOOT * math.sin(d2r(ft)))
        th, sh = ik(hip, ankle, THIGH, SHIN, 1)
        dors = ((ft - sh + 180) % 360 - 180) - NEUTRAL_ANKLE
        if dors <= 30.0:
            break
        ft -= (dors - 29.0)
    p[P_THF], p[P_SHF], p[P_FTF] = th, sh, round(ft, 1)
    return ankle


def split_pose(d, front_x=12.0, rear_toe_x=-20.0, drop=18.0, rear_heel=48.0, lean=4.0):
    """Split squat / lunge stance: near leg in front (planted), far leg behind
    on the ball of the foot; the hip drops straight down."""
    p = [0.0] * POSE_LEN
    front_ankle = foot_on_floor(p, "n", (front_x, ANKLE_H))
    toe = (rear_toe_x, ANKLE_H + FOOT * math.sin(d2r(FLAT_FOOT)))
    ft0 = FLAT_FOOT - rear_heel
    rear_ankle0 = (toe[0] - FOOT * math.cos(d2r(ft0)), toe[1] - FOOT * math.sin(d2r(ft0)))
    hx = (front_ankle[0] + rear_ankle0[0]) / 2.0 - 1.0
    stand_y = STAND_HIP_Y
    for y in [STAND_HIP_Y - k * 0.25 for k in range(200)]:
        if math.hypot(front_ankle[0] - hx, front_ankle[1] - y) <= THIGH + SHIN - 1.2 and \
                math.hypot(rear_ankle0[0] - hx, rear_ankle0[1] - y) <= THIGH + SHIN - 1.2:
            stand_y = y
            break
    hip = (hx, stand_y - drop * d)
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_THN], p[P_SHN] = ik(hip, front_ankle, THIGH, SHIN, 1)
    _rear_leg(p, hip, toe, rear_heel)
    tor = 90.0 - lean * d
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = head_for(tor)
    return p


def single_leg_pose(d, free="forward", shin_b=-118.0, thigh_b=-14.0, bal=5.0, ankle_x=0.0, depth=1.0, ground=0.0):
    """Single-leg squat on the near leg; the far leg is held forward (pistol),
    hangs (partial / box) or crosses the standing knee (figure four)."""
    dd = d * depth
    p = squat_pose(dd, shin_b=shin_b, thigh_b=thigh_b, bal=bal, ankle_x=ankle_x, ground=ground)
    hip = (p[P_X], p[P_Y])
    if free == "forward":
        th = lerp(-80.0, -8.0 + 10.0 * (1 - depth), dd)
        p[P_THF], p[P_SHF] = round(th, 1), round(th - lerp(14.0, 0.0, dd), 1)
        p[P_FTF] = round(p[P_SHF] + NEUTRAL_ANKLE + 10.0, 1)
    elif free == "hang":
        # free foot lifted just off the floor beside / behind the standing leg
        th = lerp(-86.0, -66.0, dd)
        flex = lerp(30.0, 50.0, dd)
        for _ in range(40):
            sh = th - flex
            ay = hip[1] + THIGH * math.sin(d2r(th)) + SHIN * math.sin(d2r(sh))
            if ay >= ANKLE_H + 9.0 or flex >= 150.0:
                break
            flex += 4.0
        p[P_THF], p[P_SHF] = round(th, 1), round(th - flex, 1)
        p[P_FTF] = round(p[P_SHF] + NEUTRAL_ANKLE - 14.0, 1)
    elif free == "figure_four":
        # far ankle resting on the near knee
        kn = (hip[0] + THIGH * math.cos(d2r(p[P_THN])), hip[1] + THIGH * math.sin(d2r(p[P_THN])))
        target = (kn[0] + 1.0, kn[1] + 2.5)
        p[P_THF], p[P_SHF] = ik(hip, target, THIGH, SHIN, 1)
        p[P_FTF] = round(p[P_SHF] + NEUTRAL_ANKLE + 8.0, 1)
    return p


def step_up_pose(u, box_x=14.0, box_h=16.0):
    """Step-up keyframe u: 0 standing on the floor, 0.33 near foot on the box,
    1 standing tall on the box (far foot beside it)."""
    p = [0.0] * POSE_LEN
    top = (box_x, box_h + ANKLE_H)
    if u <= 0.34:
        k = u / 0.34
        hip = (lerp(0.0, 2.0, k), STAND_HIP_Y - 1.0 * k)
        near_ankle = (lerp(0.0, box_x, smooth(k)), ANKLE_H + (box_h + 3.0) * math.sin(math.pi * min(1.0, k * 1.1)) * (1 - k) + box_h * k)
        near_ankle = (near_ankle[0], max(near_ankle[1], ANKLE_H))
        if k >= 1.0:
            near_ankle = top
        far_ankle = (0.8, ANKLE_H)
        tor = 90.0 - 6.0 * k
    else:
        k = (u - 0.34) / 0.66
        near_ankle = top
        hip = (lerp(2.0, box_x - 0.5, k), lerp(STAND_HIP_Y - 1.0, box_h + STAND_HIP_Y - 0.4, smooth(k)))
        lift = math.sin(math.pi * min(1.0, k * 1.2))
        far_ankle = (lerp(0.8, box_x + 0.8, smooth(k)), lerp(ANKLE_H, box_h + ANKLE_H, smooth(k)) + 4.0 * lift)
        tor = lerp(84.0, 90.0, k) - 8.0 * math.sin(math.pi * k)
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_THN], p[P_SHN] = ik(hip, near_ankle, THIGH, SHIN, 1)
    p[P_THF], p[P_SHF] = ik(hip, far_ankle, THIGH, SHIN, 1)
    planted_n = near_ankle[1] <= ANKLE_H + 0.1 or near_ankle == top
    lift_k = min(1.0, max(0.0, (near_ankle[1] - ANKLE_H) / 6.0))   # foot points down once clear
    p[P_FTN] = FLAT_FOOT if planted_n else round(lerp(FLAT_FOOT, p[P_SHN] + NEUTRAL_ANKLE - 6.0, lift_k), 1)
    planted_f = far_ankle[1] <= ANKLE_H + 0.1 or abs(far_ankle[1] - top[1]) < 0.1
    p[P_FTF] = FLAT_FOOT if planted_f else round(p[P_SHF] + NEUTRAL_ANKLE - 6.0, 1)
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = head_for(tor)
    return p


def leg_press_pose(d, seat=(0.0, 22.0), back_angle=128.0):
    """Leg press: reclined on the seat, feet on a platform up and forward."""
    p = [0.0] * POSE_LEN
    hip = seat
    p[P_X], p[P_Y] = hip
    # platform travels along a 40 deg line from the hip
    ang = d2r(38.0)
    reach = lerp(THIGH + SHIN - 2.0, 22.0, d)
    ankle = (hip[0] + reach * math.cos(ang), hip[1] + reach * math.sin(ang))
    for s in ("n", "f"):
        th, sh = ik(hip, (ankle[0] + (0.6 if s == "f" else 0.0), ankle[1]), THIGH, SHIN, 1)
        if s == "n":
            p[P_THN], p[P_SHN] = th, sh
            p[P_FTN] = round(sh + NEUTRAL_ANKLE + 4.0, 1)
        else:
            p[P_THF], p[P_SHF] = th, sh
            p[P_FTF] = round(sh + NEUTRAL_ANKLE + 4.0, 1)
    p[P_TORSO] = back_angle
    p[P_HEAD] = round(back_angle - 30.0, 1)
    set_arms(p, -130.0, -100.0, -126.0, -96.0)
    return p


# ---------------------------------------------------------------------------
# Animation builders
# ---------------------------------------------------------------------------
def rep_anim(frames, down_ms, up_ms, labels=("DOWN", "UP"), hold_ms=0):
    """Frames 0..n go down, then back up through the same frames."""
    n = len(frames) - 1
    seq = [[i, i + 1, down_ms // n, EASE_LINEAR, labels[0]] for i in range(n)]
    if hold_ms:
        seq.append([n, n, hold_ms, EASE_LINEAR, labels[0]])
    seq += [[n - i, n - i - 1, up_ms // n, EASE_LINEAR, labels[1]] for i in range(n)]
    return seq


def ref_unwrap(frames):
    for f in frames[1:]:
        unwrap(f, frames[0])
    return frames


def squat_anim(g="reach", equip=None, depth=1.0, shin_b=-116.0, thigh_b=-8.0, bal=4.0, heel_up=0.0,
               props=PROP_FLOOR, cue=0, muscle=SQUAT_MUSCLES, chair=None, wall_x=None, extra=None):
    frames = []
    n = 5
    for i in range(n + 1):
        d = smooth(i / n) * depth
        p = squat_pose(d, shin_b=shin_b, thigh_b=thigh_b, bal=bal, heel_up=heel_up)
        grip(p, g, d / max(depth, 0.01))
        frames.append(p)
    a = dict(type=A_REPETITION, poses=ref_unwrap(frames), seq=rep_anim(frames, 1500, 1100), loop=True,
             props=props, highlight=LEG_PARTS, muscle=muscle, cue=cue)
    if equip:
        a["equip"] = equip
    if chair:
        a["chair"] = chair
    if wall_x is not None:
        a["wallX"] = wall_x
        a["wallY"] = [0.0, 70.0]
    if extra:
        a.update(extra)
    return a


def box_squat_anim(g="reach", equip=None, chop=False, cue=1):
    # sit back to a box behind the heels, touch, stand
    a = squat_anim(g, equip, depth=1.0, shin_b=-104.0, thigh_b=-4.0, bal=2.5, cue=cue,
                   props=PROP_FLOOR | PROP_CHAIR)
    bottom = a["poses"][-1]
    hip_x, hip_y = bottom[P_X], bottom[P_Y]
    a["chair"] = [hip_x - 9.0, hip_x + 1.5, round(hip_y - 6.2, 1), hip_x - 9.0, 0.0]
    if chop:
        frames = a["poses"]
        n = len(frames) - 1
        for i, p in enumerate(frames):
            d = i / n
            lo = grip(list(p), "chop_low")
            hi = grip(list(p), "chop_high")
            for q in (P_UAN, P_FAN, P_UAF, P_FAF):
                p[q] = round(lerp(hi[q], lo[q], d), 1)
        a["muscle"] = SQUAT_MUSCLES | M_ABS | M_SHLD
    return a


def jump_squat_anim(g="reach", equip=None, cue=2):
    frames = []
    n = 5
    for i in range(n + 1):
        d = smooth(i / n)
        p = squat_pose(d, shin_b=-112.0, thigh_b=-12.0, bal=4.0)
        grip(p, g, d)
        frames.append(p)
    toes = toes_pose(30.0)
    air = toes_pose(40.0, lift=8.0)
    for q in (toes, air):
        if g == "reach":
            set_arms(q, 70.0, 76.0, 66.0, 72.0)
        else:
            grip(q, g, 0.0)
    frames = ref_unwrap(frames + [toes, air])
    seq = [[i, i + 1, 220, EASE_LINEAR, "DOWN"] for i in range(n)]
    seq += [[n - i, n - i - 1, 90, EASE_LINEAR, "JUMP"] for i in range(n)]
    seq += [[0, n + 1, 120, EASE_LINEAR, "JUMP"], [n + 1, n + 2, 220, EASE_LINEAR, "JUMP"],
            [n + 2, n + 1, 220, EASE_LINEAR, "LAND"], [n + 1, 0, 160, EASE_LINEAR, "LAND"]]
    a = dict(type=A_REPETITION, poses=frames, seq=seq, loop=True, props=PROP_FLOOR,
             highlight=LEG_PARTS, muscle=SQUAT_MUSCLES | M_CALF, cue=cue)
    if equip:
        a["equip"] = equip
    return a


def thruster_anim(equip=None, g_rack="front_rack", cue=3, ball=False):
    """Front-rack squat, drive up, press overhead, back to the rack."""
    frames = []
    n = 6
    for i in range(n + 1):
        d = smooth(i / n)
        p = squat_pose(d, shin_b=-120.0, thigh_b=-8.0, bal=5.5)
        grip(p, g_rack, d)
        frames.append(p)
    stand = frames[0]
    top = toes_pose(18.0) if ball else squat_pose(0.0)
    grip(top, "overhead", 0.0)
    mid = list(stand)
    for q in (P_UAN, P_FAN, P_UAF, P_FAF):
        mid[q] = round(lerp(stand[q], top[q], 0.5), 1)
    frames = ref_unwrap(frames + [mid, top])
    seq = [[i, i + 1, 230, EASE_LINEAR, "DOWN"] for i in range(n)]
    seq += [[n - i, n - i - 1, 150, EASE_LINEAR, "DRIVE"] for i in range(n)]
    seq += [[0, n + 1, 260, EASE_LINEAR, "THROW" if ball else "PRESS"],
            [n + 1, n + 2, 260, EASE_LINEAR, "THROW" if ball else "PRESS"],
            [n + 2, n + 1, 340, EASE_LINEAR, "CATCH" if ball else "LOWER"],
            [n + 1, 0, 340, EASE_LINEAR, "CATCH" if ball else "LOWER"]]
    a = dict(type=A_REPETITION, poses=frames, seq=seq, loop=True, props=PROP_FLOOR,
             highlight=LEG_PARTS | mm.PART_ARM_N, muscle=SQUAT_MUSCLES | M_SHLD, cue=cue)
    if equip:
        a["equip"] = equip
    return a


def squat_clean_anim(equip, overhead=False, cue=4):
    """Hang -> drive onto the toes -> pull -> drop under into a deep squat
    (front rack or overhead) -> stand -> lower back to the hang."""
    catch_grip = "overhead" if overhead else "front_rack"
    hang = hinge_pose(0.45, knee=22.0, torso_b=52.0)
    grip(hang, "sides")
    flat = squat_pose(0.0)
    grip(flat, "sides")
    ext = toes_pose(24.0)
    grip(ext, "sides")
    pull = squat_pose(0.12)
    grip(pull, "high_pull")
    path = []                                  # drop under, then stand up
    for d in (0.3, 0.6, 1.0):
        q = squat_pose(d, shin_b=-120.0, thigh_b=-6.0, bal=5.0)
        grip(q, catch_grip, d)
        path.append(q)
    up = []
    for d in (0.6, 0.25, 0.0):
        q = squat_pose(d, shin_b=-120.0, thigh_b=-6.0, bal=5.0)
        grip(q, catch_grip, d)
        up.append(q)
    frames = ref_unwrap([hang, flat, ext, pull] + path + up)
    seq = [[0, 1, 260, EASE_LINEAR, "DRIVE"], [1, 2, 160, EASE_LINEAR, "DRIVE"], [2, 3, 200, EASE_LINEAR, "PULL"],
           [3, 4, 140, EASE_LINEAR, "CATCH"], [4, 5, 140, EASE_LINEAR, "CATCH"], [5, 6, 140, EASE_LINEAR, "CATCH"],
           [6, 6, 300, EASE_LINEAR, "CATCH"], [6, 7, 350, EASE_LINEAR, "STAND"], [7, 8, 350, EASE_LINEAR, "STAND"],
           [8, 9, 350, EASE_LINEAR, "STAND"], [9, 9, 400, EASE_LINEAR, "STAND"], [9, 1, 500, EASE_LINEAR, "LOWER"],
           [1, 0, 400, EASE_LINEAR, "LOWER"]]
    return dict(type=A_REPETITION, poses=frames, seq=seq, loop=True, props=PROP_FLOOR,
                highlight=LEG_PARTS | mm.PART_TORSO, muscle=SQUAT_MUSCLES | M_HAM | M_SHLD | M_BACK, cue=cue,
                equip=equip)


def swing_anim(equip, overhead=False, cue=5):
    """Kettlebell swing: hike back between the legs, snap the hips, float."""
    frames = []
    for i in range(5):
        d = smooth(i / 4)
        p = hinge_pose(1.0 - d, knee=24.0, torso_b=36.0)
        lo = grip(list(p), "swing_low")
        top = -2.0 if not overhead else 96.0
        ua = lerp(lo[P_UAN], top, d)
        set_arms(p, round(ua, 1), round(ua + 3.0, 1), round(ua - 3.0, 1), round(ua + 1.0, 1))
        frames.append(p)
    frames = ref_unwrap(frames)
    n = len(frames) - 1
    seq = [[i, i + 1, 170 if not overhead else 190, EASE_LINEAR, "SWING"] for i in range(n)]
    seq += [[n, n, 120, EASE_LINEAR, "SWING"]]
    seq += [[n - i, n - i - 1, 170 if not overhead else 190, EASE_LINEAR, "HINGE"] for i in range(n)]
    return dict(type=A_REPETITION, poses=frames, seq=seq, loop=True, props=PROP_FLOOR,
                highlight=mm.PART_THIGH_N | mm.PART_TORSO, muscle=M_GLUTE | M_HAM | M_BACK, cue=cue,
                equip=equip, handBend=0.0)


def high_pull_anim(equip, cue=6):
    """Sumo squat, stand, pull to the chin with the elbows high."""
    a = sumo_anim("sides", equip, cue=cue)
    stand = squat_pose(0.0, shin_b=-104.0, thigh_b=-16.0, bal=1.5, far_dx=0.6)
    grip(stand, "high_pull")
    frames = a["poses"] + [unwrap(stand, a["poses"][0])]
    n = len(a["poses"]) - 1
    seq = [[i, i + 1, 300, EASE_LINEAR, "DOWN"] for i in range(n)]
    seq += [[n - i, n - i - 1, 220, EASE_LINEAR, "DRIVE"] for i in range(n)]
    seq += [[0, n + 1, 320, EASE_LINEAR, "PULL"], [n + 1, 0, 420, EASE_LINEAR, "LOWER"]]
    a.update(poses=frames, seq=seq, muscle=SQUAT_MUSCLES | M_SHLD | M_BACK)
    return a


def sumo_anim(g="chest", equip=None, cue=7, depth=1.0, heel_up=0.0):
    """Wide stance: knees track out over the toes, torso stays tall. In the
    side view the shins stay steeper and the torso more upright."""
    frames = []
    n = 5
    for i in range(n + 1):
        d = smooth(i / n) * depth
        p = squat_pose(d, shin_b=-104.0, thigh_b=-16.0, bal=1.5, heel_up=heel_up, far_dx=0.6, lean_lo=55.0)
        grip(p, g, d / max(depth, 0.01))
        frames.append(p)
    a = dict(type=A_REPETITION, poses=ref_unwrap(frames), seq=rep_anim(frames, 1500, 1100), loop=True,
             props=PROP_FLOOR, highlight=LEG_PARTS, muscle=SQUAT_MUSCLES | M_ADD, cue=cue)
    if equip:
        a["equip"] = equip
    return a


def releve_anim(cue=8):
    """Plie then rise onto the toes (releve), lower the heels, bend again."""
    a = sumo_anim("hips", None, cue=cue, depth=0.55)
    frames = a["poses"]
    rise = squat_pose(0.0, heel_up=34.0)
    grip(rise, "hips")
    # heels up from the standing frame: lift the whole body by the heel raise
    up = squat_pose(1.0, shin_b=-90.0, thigh_b=-90.0, heel_up=34.0)
    up[P_TORSO], up[P_HEAD] = 90.0, 90.0
    grip(up, "hips")
    frames.append(unwrap(up, frames[0]))
    n = len(frames) - 2
    seq = [[i, i + 1, 260, EASE_LINEAR, "DOWN"] for i in range(n)]
    seq += [[n - i, n - i - 1, 220, EASE_LINEAR, "UP"] for i in range(n)]
    seq += [[0, n + 1, 600, EASE_LINEAR, "RISE"], [n + 1, n + 1, 400, EASE_LINEAR, "RISE"],
            [n + 1, 0, 600, EASE_LINEAR, "LOWER"]]
    a.update(poses=frames, seq=seq, muscle=SQUAT_MUSCLES | M_CALF | M_ADD)
    return a


def split_anim(g="hips", equip=None, cue=9, staggered=False):
    frames = []
    n = 4
    for i in range(n + 1):
        d = smooth(i / n)
        if staggered:
            p = split_pose(d, front_x=4.0, rear_toe_x=-8.0, drop=17.0, rear_heel=26.0, lean=10.0)
        else:
            p = split_pose(d)
        grip(p, g, d)
        frames.append(p)
    a = dict(type=A_REPETITION, poses=ref_unwrap(frames), seq=rep_anim(frames, 1300, 1000), loop=True,
             props=PROP_FLOOR, highlight=mm.PART_THIGH_N, muscle=SQUAT_MUSCLES | M_HIPF, cue=cue)
    if equip:
        a["equip"] = equip
    return a


def single_leg_anim(free="forward", g="forward", equip=None, depth=1.0, cue=10, box=None, step=0.0):
    """box: a bench behind (sit-to-bench); step: stand on a step this high
    with the free leg hanging past its edge (elevated single-leg squat)."""
    frames = []
    n = 5
    for i in range(n + 1):
        d = smooth(i / n)
        p = single_leg_pose(d, free=free, depth=depth, shin_b=-120.0 if free == "forward" else -114.0,
                            thigh_b=-12.0 if free == "forward" else -10.0, bal=6.0 if free == "forward" else 4.0,
                            ground=step)
        grip(p, g, d)
        frames.append(p)
    a = dict(type=A_REPETITION, poses=ref_unwrap(frames), seq=rep_anim(frames, 1700, 1300), loop=True,
             props=PROP_FLOOR, highlight=mm.PART_THIGH_N, muscle=M_QUAD | M_GLUTE, cue=cue)
    if step:
        a["props"] = PROP_FLOOR | PROP_CHAIR
        a["chair"] = [-9.0, 10.0, step, -9.0, 0.0]
    if box:
        bottom = frames[-1]
        a["props"] = PROP_FLOOR | PROP_CHAIR
        a["chair"] = [bottom[P_X] - 9.0, bottom[P_X] + 1.0, round(bottom[P_Y] - 6.2, 1), bottom[P_X] - 9.0, 0.0]
    if equip:
        a["equip"] = equip
    return a


def step_up_anim(g="sides", equip=None, cue=11):
    frames = []
    keys = [0.0, 0.06, 0.15, 0.25, 0.34, 0.5, 0.67, 0.84, 1.0]
    for u in keys:
        p = step_up_pose(u)
        grip(p, g, 0.0)
        frames.append(p)
    frames = ref_unwrap(frames)
    n = len(frames) - 1
    seq = [[i, i + 1, 230, EASE_LINEAR, "STEP" if i < 3 else "DRIVE"] for i in range(n)]
    seq += [[n, n, 300, EASE_LINEAR, "DRIVE"]]
    seq += [[n - i, n - i - 1, 230, EASE_LINEAR, "LOWER"] for i in range(n)]
    a = dict(type=A_REPETITION, poses=frames, seq=seq, loop=True, props=PROP_FLOOR | PROP_CHAIR,
             chair=[9.0, 27.0, 16.0, 9.0, 0.0], highlight=mm.PART_THIGH_N, muscle=M_QUAD | M_GLUTE, cue=cue,
             floorHalf=34.0)
    if equip:
        a["equip"] = equip
    return a


def wall_squat_anim(hold=True, equip=None, swiss=False, cue=12):
    if hold:
        frames = mm.wall_sit_poses()
        frames = [list(f) for f in frames]
        if equip and equip[0] in (mm.EQ_DB,):
            for p in frames:
                grip(p, "sides")
        a = dict(type=A_HOLD, poses=frames, seq=[[0, 1, 2200, mm.EASE_IN_OUT_SINE, "SLIDE DOWN"]], loop=False,
                 holdLabel="HOLD", props=PROP_FLOOR | PROP_WALL, wallX=mm.WALL_SIT_X - 5.6, wallY=[0.0, 70.0],
                 highlight=LEG_PARTS, muscle=M_QUAD | M_GLUTE, cue=cue, floorHalf=36.0)
    else:
        a = squat_anim("forward", None, shin_b=-96.0, thigh_b=-2.0, bal=-6.0, cue=cue, props=PROP_FLOOR | PROP_WALL)
        for p in a["poses"]:
            p[P_TORSO] = 90.0
            p[P_HEAD] = 90.0
            grip(p, "forward" if not equip else "sides")
        bottom = a["poses"][-1]
        a["wallX"] = round(bottom[P_X] - 6.0 - (2 * mm.EQ_R_SWISS + 4.5 if swiss else 0.0), 1)
        a["wallY"] = [0.0, 70.0]
    if swiss:
        a["equip"] = [mm.EQ_SWISS, 0, 0]
    elif equip:
        a["equip"] = equip
    return a


def leg_press_anim(cue=13):
    frames = []
    for i in range(5):
        frames.append(leg_press_pose(smooth(i / 4)))
    frames = ref_unwrap(frames)
    seat = frames[0]
    a = dict(type=A_REPETITION, poses=frames, seq=rep_anim(frames, 1500, 1100, labels=("LOWER", "PUSH")), loop=True,
             props=PROP_CHAIR, chair=[-12.0, 8.0, 16.6, -12.0, 0.0], highlight=LEG_PARTS, muscle=M_QUAD | M_GLUTE,
             cue=cue, equip=[mm.EQ_SLED, 0, 0], floorHalf=30.0)
    return a


def stand_anim(cue=14):
    """Fallback: an even, calm stance that breathes, for exercises without
    their own animation yet."""
    p0 = squat_pose(0.0)
    grip(p0, "sides")
    p1 = list(p0)
    p1[P_Y] += 0.5
    p1[P_UAN] -= 2.0
    p1[P_UAF] += 2.0
    return dict(type=A_REPETITION, poses=[p0, p1], seq=[[0, 1, 2000, mm.EASE_IN_OUT_SINE, "READY"],
                                                    [1, 0, 2000, mm.EASE_IN_OUT_SINE, "READY"]],
                loop=True, props=PROP_FLOOR, highlight=0, muscle=0, cue=cue)
