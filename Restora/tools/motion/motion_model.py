#!/usr/bin/env python3
"""RESTORA exercise motion model: the single source of truth for poses.

Defines a side-view human skeleton, authors exercise poses (with 2-link IK so
feet and hands land where they should), validates them, and generates:

  source/Motion/Exercise/ExercisePoseData.mc   pose + animation data for Monkey C
  source/Tests/MotionGolden.mc                 golden values for unit tests
  tools/mockups/figure_frames.js               draw ops for the HTML mockups
  docs/mockups/motion-*.png                    frame-strip previews

The forward kinematics, sampling and drawing here mirror the Monkey C code in
source/Motion/ line for line, so the previews show what the watch draws.

Usage:  python3 tools/motion/motion_model.py
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# ---------------------------------------------------------------------------
# Skeleton (figure units; standing height ~ 100). Angles are absolute degrees,
# counter-clockwise from +x, y up. The figure faces +x (right).
# ---------------------------------------------------------------------------
TORSO, NECK, HEAD_R = 30.0, 5.0, 6.5
UARM, FARM = 16.0, 15.0
THIGH, SHIN, FOOT = 25.0, 24.0, 10.0
HEEL_LOCAL = (-0.7, -4.7)          # heel in the foot frame (x along ankle->toe)
FLAT_FOOT = -23.6                  # foot angle that puts sole on the floor
NEUTRAL_ANKLE = 66.4               # foot - shin angle when standing (shin -90, flat foot)
ANKLE_H = 4.0                      # ankle height above floor with a flat foot
# front view with legs (bust units, waist = 0); see natural_front_legs()
FL_HIP_X, FL_HIP_Y = 4.6, -4.0
FL_THIGH, FL_SHIN = 23.0, 22.0
FL_SHOE_DROP, FL_SHOE_W0, FL_SHOE_W1 = 1.8, 2.0, 2.4
FL_FLOOR = FL_HIP_Y - FL_THIGH - FL_SHIN - FL_SHOE_DROP - FL_SHOE_W1
FL_SHORTS = 0.5
F_ROLL = 12                        # front view: whole-figure roll (deg, CCW) about the anim's pivot
F_NEAR_K, F_FAR_K = 0.95, 0.62
F_UARM, F_FARM, F_HAND = 15.1, 14.0, 4.5

# Pose vector layout (shared with Monkey C, Skeleton.mc):
P_X, P_Y, P_SPINE, P_TORSO, P_HEAD = 0, 1, 2, 3, 4
P_UAN, P_FAN, P_UAF, P_FAF = 5, 6, 7, 8          # arms: near / far
P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF = 9, 10, 11, 12, 13, 14  # legs
POSE_LEN = 15

# Joint output layout (FK result, x/y pairs):
J_HIP, J_SHOULDER, J_HEAD = 0, 1, 2
J_ELBOW_N, J_WRIST_N, J_ELBOW_F, J_WRIST_F = 3, 4, 5, 6
J_KNEE_N, J_ANKLE_N, J_TOE_N, J_HEEL_N = 7, 8, 9, 10
J_KNEE_F, J_ANKLE_F, J_TOE_F, J_HEEL_F = 11, 12, 13, 14
J_SPINE_C = 15                     # spine control point (curve)
JOINTS = 16

# Body parts (bit flags) for highlighting.
PART_TORSO, PART_HEAD = 1, 2
PART_ARM_N, PART_ARM_F = 4, 8
PART_THIGH_N, PART_SHIN_N, PART_FOOT_N = 16, 32, 64
PART_THIGH_F, PART_SHIN_F, PART_FOOT_F = 128, 256, 512
ALL_PARTS = 1023


def d2r(a):
    return a * math.pi / 180.0


def dirv(a):
    return (math.cos(d2r(a)), math.sin(d2r(a)))


def fk(p):
    """Forward kinematics: pose vector -> list of joint (x, y)."""
    j = [None] * JOINTS
    hip = (p[P_X], p[P_Y])
    t = dirv(p[P_TORSO])
    sh = (hip[0] + TORSO * t[0], hip[1] + TORSO * t[1])
    hd = dirv(p[P_HEAD])
    head = (sh[0] + (NECK + HEAD_R) * hd[0], sh[1] + (NECK + HEAD_R) * hd[1])
    mid = ((hip[0] + sh[0]) / 2, (hip[1] + sh[1]) / 2)
    nrm = (-t[1], t[0])            # left normal of the spine (up when facing right)
    j[J_HIP], j[J_SHOULDER], j[J_HEAD] = hip, sh, head
    j[J_SPINE_C] = (mid[0] + p[P_SPINE] * nrm[0], mid[1] + p[P_SPINE] * nrm[1])

    def chain(base, a1, l1, a2, l2):
        u = dirv(a1)
        m = (base[0] + l1 * u[0], base[1] + l1 * u[1])
        v = dirv(a2)
        return m, (m[0] + l2 * v[0], m[1] + l2 * v[1])

    j[J_ELBOW_N], j[J_WRIST_N] = chain(sh, p[P_UAN], UARM, p[P_FAN], FARM)
    j[J_ELBOW_F], j[J_WRIST_F] = chain(sh, p[P_UAF], UARM, p[P_FAF], FARM)
    for (kn, an, tn, hn, th, shn, ft) in ((J_KNEE_N, J_ANKLE_N, J_TOE_N, J_HEEL_N, P_THN, P_SHN, P_FTN),
                                          (J_KNEE_F, J_ANKLE_F, J_TOE_F, J_HEEL_F, P_THF, P_SHF, P_FTF)):
        knee, ankle = chain(hip, p[th], THIGH, p[shn], SHIN)
        f = dirv(p[ft])
        toe = (ankle[0] + FOOT * f[0], ankle[1] + FOOT * f[1])
        heel = (ankle[0] + HEEL_LOCAL[0] * f[0] - HEEL_LOCAL[1] * f[1],
                ankle[1] + HEEL_LOCAL[0] * f[1] + HEEL_LOCAL[1] * f[0])
        j[kn], j[an], j[tn], j[hn] = knee, ankle, toe, heel
    return j


def ik(base, target, l1, l2, bend):
    """2-link IK. bend=+1 rotates the first link CCW from the base->target line."""
    dx, dy = target[0] - base[0], target[1] - base[1]
    d = min(math.hypot(dx, dy), l1 + l2 - 1e-6)
    a = math.degrees(math.atan2(dy, dx))
    c = (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d)
    alpha = math.degrees(math.acos(max(-1.0, min(1.0, c))))
    a1 = a + bend * alpha
    m = (base[0] + l1 * math.cos(d2r(a1)), base[1] + l1 * math.sin(d2r(a1)))
    a2 = math.degrees(math.atan2(target[1] - m[1], target[0] - m[0]))
    return round(a1, 1), round(a2, 1)


def pose(**kw):
    p = [0.0] * POSE_LEN
    for k, v in kw.items():
        p[globals()["P_" + k.upper()]] = float(v)
    return p


def shoulder_of(p):
    t = dirv(p[P_TORSO])
    return (p[P_X] + TORSO * t[0], p[P_Y] + TORSO * t[1])


def with_arms(p, near_target, far_target, bend=-1):
    sh = shoulder_of(p)
    p[P_UAN], p[P_FAN] = ik(sh, near_target, UARM, FARM, bend)
    p[P_UAF], p[P_FAF] = ik(sh, far_target, UARM, FARM, bend)
    return p


def with_leg(p, side, ankle_target, bend=1):
    th, sh = (P_THN, P_SHN) if side == "n" else (P_THF, P_SHF)
    p[th], p[sh] = ik((p[P_X], p[P_Y]), ankle_target, THIGH, SHIN, bend)
    return p


# ---------------------------------------------------------------------------
# Exercise poses
# ---------------------------------------------------------------------------
def calf_stretch_poses():
    # Hold: rear (near) leg straight back, heel down; front (far) knee bent;
    # hands on a wall at x = 41; torso leaning forward.
    rear = -115.0
    hip_y = ANKLE_H + (THIGH + SHIN) * -math.sin(d2r(rear))
    hold = pose(x=0, y=round(hip_y, 1), torso=62, head=52, thn=rear, shn=rear, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
    with_leg(hold, "f", (14.0, ANKLE_H))
    with_arms(hold, (39.6, 75.0), (39.4, 77.0))      # wrists just off the wall; palms flat on it
    # Start: upright split stance with both feet already planted where the hold
    # keeps them, arms relaxed. The transition only leans in and reaches the wall.
    rear_ankle = (hold[P_X] + (THIGH + SHIN) * math.cos(d2r(rear)), ANKLE_H)
    sy = 49.6
    sx = rear_ankle[0] + math.sqrt((THIGH + SHIN) ** 2 - (sy - ANKLE_H) ** 2) * 0.999
    start = pose(x=round(sx, 1), y=sy, torso=86, head=84, ftn=FLAT_FOOT, ftf=FLAT_FOOT,
                 uan=-96, fan=-88, uaf=-94, faf=-86)
    with_leg(start, "n", rear_ankle)
    with_leg(start, "f", (14.0, ANKLE_H))
    return [start, hold]


def cat_cow_poses():
    # Quadruped: knees under hips, wrists under shoulders, shins on the floor.
    knee = (0.0, 2.9)                                 # tibia resting on the floor
    hip = (knee[0], knee[1] + THIGH)
    torso = round(math.degrees(math.asin((UARM + FARM + 2.0 - hip[1]) / TORSO)), 1)
    base = dict(x=hip[0], y=hip[1], torso=torso, thn=-90, shn=180, ftn=192, thf=-90, shf=180, ftf=192)
    sh = (hip[0] + TORSO * math.cos(d2r(torso)), hip[1] + TORSO * math.sin(d2r(torso)))
    wrist = (sh[0], 1.8)                              # palm flat on the floor
    cat = pose(spine=4.5, head=-62, **base)     # rounded back, head down
    cow = pose(spine=-3.5, head=28, **base)     # gentle extension, gaze forward/up
    for p in (cat, cow):
        with_arms(p, wrist, (wrist[0] - 1.0, wrist[1]), bend=1)
    return [cat, cow]


def ankle_pump_poses():
    # Lying on the back, legs straight; foot alternates point / flex.
    base = dict(x=0, y=4.6, torso=180, head=178, thn=0, shn=0, thf=0, shf=0, uan=178, fan=178, uaf=178, faf=178)
    flex = pose(ftn=NEUTRAL_ANKLE + 22, ftf=NEUTRAL_ANKLE + 22, **base)
    point = pose(ftn=NEUTRAL_ANKLE - 40, ftf=NEUTRAL_ANKLE - 40, **base)
    return [point, flex]


STAND_HIP_Y = ANKLE_H + THIGH + SHIN          # hip height standing straight
SUPINE = dict(y=5.6, torso=180, head=178, uan=178, fan=178, uaf=178, faf=178)   # lying on the back


def heel_raise_poses():
    # Standing, arms by the sides; rise onto the balls of the feet. The foot
    # pivots on the toe, so the ankle (and the whole body) moves up and a
    # little forward.
    arms = dict(uan=-92, fan=-86, uaf=-90, faf=-84, torso=90, head=90, spine=0)
    flat = pose(x=0, y=STAND_HIP_Y, thn=-90, shn=-90, thf=-90, shf=-90, ftn=FLAT_FOOT, ftf=FLAT_FOOT, **arms)
    toe = (FOOT * math.cos(d2r(FLAT_FOOT)), ANKLE_H + FOOT * math.sin(d2r(FLAT_FOOT)))
    up_ft = FLAT_FOOT - 30.0
    ankle = (toe[0] - FOOT * math.cos(d2r(up_ft)), toe[1] - FOOT * math.sin(d2r(up_ft)))
    up = pose(x=round(ankle[0], 2), y=round(ankle[1] + THIGH + SHIN, 2), thn=-90, shn=-90, thf=-90, shf=-90,
              ftn=up_ft, ftf=up_ft, **arms)
    return [flat, up]


def heel_slide_poses():
    # Lying on the back: the near heel slides along the floor toward the hip
    # (knee rises), then back out. The far leg stays straight.
    # Keyframes along the slide keep the heel on the floor: the ankle path is
    # sampled and the foot angle solved so the heel just touches the floor.
    frames = []
    y0 = SUPINE["y"]
    for s in (0.0, 0.25, 0.5, 0.75, 1.0):
        ax = (THIGH + SHIN) + (30.0 - (THIGH + SHIN)) * s
        ay = y0 + (ANKLE_H - y0) * s
        p = pose(x=0, thf=0, shf=0, ftf=NEUTRAL_ANKLE, ftn=NEUTRAL_ANKLE, **SUPINE)
        if s > 0.0:
            with_leg(p, "n", (ax, ay), bend=1)
            # foot angle within the ankle's range that brings the heel closest
            # to the floor, preferring a relaxed ankle
            best, cost = None, 1e9
            for k in range(-480, 300):
                dors = k * 0.1
                fa = p[P_SHN] + NEUTRAL_ANKLE + dors
                hy = ay + HEEL_LOCAL[0] * math.sin(d2r(fa)) + HEEL_LOCAL[1] * math.cos(d2r(fa))
                c = abs(hy - 0.2) + 0.02 * abs(dors)
                ty = ay + FOOT * math.sin(d2r(fa))
                if hy > -0.3 and ty > 0.4 and c < cost:
                    best, cost = fa, c
            p[P_FTN] = round(best, 1)
        frames.append(p)
    return frames


def childs_pose_poses():
    # From all fours, sink the hips back toward the heels, chest down, arms
    # long on the floor, forehead resting near the floor.
    # Keyframes are built geometrically at several points of the movement (knee
    # fixed on the floor, hands sliding forward on the floor) so the linear
    # blend between neighbours never pushes a knee or hand into the floor.
    knee = (0.0, 2.9)
    legs = dict(shn=180, ftn=192, shf=180, ftf=192)
    a_start, a_hold = 90.0, 180.0 - 36.87                # hip angle around the knee
    sh_start_y = UARM + FARM + 2.0
    wrist_start = None
    frames = []
    for s in (0.0, 1 / 6, 2 / 6, 3 / 6, 4 / 6, 5 / 6, 1.0):
        a = a_start + (a_hold - a_start) * s
        hip = (knee[0] + THIGH * math.cos(d2r(a)), knee[1] + THIGH * math.sin(d2r(a)))
        th = round(a - 180.0, 1)                         # hip -> knee
        sh_y = sh_start_y + (10.0 - sh_start_y) * s
        t = round(math.degrees(math.asin((sh_y - hip[1]) / TORSO)), 1)
        p = pose(x=round(hip[0], 2), y=round(hip[1], 2), torso=t, head=-20, thn=th, thf=th, spine=3.0 * s, **legs)
        sh = shoulder_of(p)
        if wrist_start is None:
            wrist_start = sh[0]
        wx = wrist_start + 9.0 * s                       # hands walk forward a little
        reach = min(UARM + FARM - 1.5, math.hypot(1, sh[1] - 1.8) + 0.0)
        wx = max(wx, sh[0] + math.sqrt(max(0.0, (UARM + FARM - 2.0) ** 2 - (sh[1] - 1.8) ** 2)) * s)
        with_arms(p, (wx, 2.6 + 3.2 * math.sin(math.pi * s)), (wx - 1.0, 2.6 + 3.2 * math.sin(math.pi * s)), bend=1)
        frames.append(p)
    return frames


def legs_wall_poses():
    # Lying on the back, hips close to the wall, legs resting up the wall.
    # Start with knees bent (feet on the wall), then straighten the legs up.
    hold = pose(x=0, thn=90, shn=90, thf=90, shf=90, ftn=90 + NEUTRAL_ANKLE - 20, ftf=90 + NEUTRAL_ANKLE - 20,
                **SUPINE)
    start = pose(x=0, ftn=90 + NEUTRAL_ANKLE - 40, ftf=90 + NEUTRAL_ANKLE - 40, **SUPINE)
    with_leg(start, "n", (2.0, 33.0), bend=1)
    with_leg(start, "f", (2.0, 33.0), bend=1)
    return [start, hold]


LEGS_CHAIR_SHIN_Y = 24.0


def legs_chair_poses(shin_y=None):
    # Lying on the back, calves resting on a support (chair seat, or a lower
    # stack of pillows), knees bent.
    if shin_y is None:
        shin_y = LEGS_CHAIR_SHIN_Y
    k_dy = shin_y - SUPINE["y"]
    k_dx = math.sqrt(THIGH ** 2 - k_dy ** 2)
    th = round(math.degrees(math.atan2(k_dy, k_dx)), 1)
    rest = pose(x=0, thn=th, shn=0, thf=th, shf=0, ftn=NEUTRAL_ANKLE - 15, ftf=NEUTRAL_ANKLE - 15, **SUPINE)
    return [rest]


PILLOW_SHIN_Y = 15.0


def pillow_support():
    # [x0, x1, top, backX, backTop]: a low block under the calves
    k_dx = math.sqrt(THIGH ** 2 - (PILLOW_SHIN_Y - SUPINE["y"]) ** 2)
    return [round(k_dx + 1.0, 1), round(k_dx + 27.0, 1), PILLOW_SHIN_Y - 3.0, 0.0, 0.0]


SEAT_Y = 23.0          # chair seat top for a seated figure (knee height ~28)


def seated_march_poses():
    # Sitting upright on a chair, hands on the thighs; lift one knee, lower,
    # then the other.
    hip = (0.0, ANKLE_H + SHIN)
    base = dict(x=hip[0], y=hip[1], torso=90, head=90, spine=0)

    def seated(lift_n, lift_f):
        p = pose(thn=lift_n, shn=-90, thf=lift_f, shf=-90, ftn=FLAT_FOOT, ftf=FLAT_FOOT, **base)
        kn = (hip[0] + THIGH * math.cos(d2r(lift_n)), hip[1] + THIGH * math.sin(d2r(lift_n)))
        kf = (hip[0] + THIGH * math.cos(d2r(lift_f)), hip[1] + THIGH * math.sin(d2r(lift_f)))
        # hands rest on the thighs, two thirds of the way to the knee
        with_arms(p, (hip[0] + (kn[0] - hip[0]) * 0.62, hip[1] + (kn[1] - hip[1]) * 0.62 + 4.5),
                  (hip[0] + (kf[0] - hip[0]) * 0.62 - 1.0, hip[1] + (kf[1] - hip[1]) * 0.62 + 4.5), bend=-1)
        return p
    return [seated(0, 0), seated(28, 0), seated(0, 28)]


def walk_poses():
    # Walking in place, side view: contact (near leg forward), passing, contact
    # (far leg forward), passing. Arms swing opposite to the legs.
    hy = 51.5
    up = dict(x=0, y=hy, torso=88, head=88, spine=0)

    def contact(front, back, arm_front_n):
        p = pose(**up)
        fs, bs = ("n", "f") if front == "n" else ("f", "n")
        with_leg(p, fs, (12.0, ANKLE_H + 1.0), bend=1)
        with_leg(p, bs, (-12.0, ANKLE_H + 5.0), bend=1)
        p[P_FTN if fs == "n" else P_FTF] = FLAT_FOOT + 4.0          # heel strike, toes up
        p[P_FTN if bs == "n" else P_FTF] = FLAT_FOOT - 20.0         # toe-off
        fwd, back_ = (-68.0, -52.0), (-112.0, -104.0)
        (p[P_UAN], p[P_FAN]), (p[P_UAF], p[P_FAF]) = (fwd, back_) if arm_front_n else (back_, fwd)
        return p

    def passing(stance):
        p = pose(uan=-90, fan=-84, uaf=-90, faf=-84, **up)
        p[P_Y] = hy + 1.0
        ss, ws = ("n", "f") if stance == "n" else ("f", "n")
        with_leg(p, ss, (0.0, ANKLE_H), bend=1)
        with_leg(p, ws, (2.0, 16.0), bend=1)
        p[P_FTN if ss == "n" else P_FTF] = FLAT_FOOT
        p[P_FTN if ws == "n" else P_FTF] = FLAT_FOOT - 6.0
        return p
    # near leg forward pairs with the far arm forward
    return [contact("n", "f", False), passing("n"), contact("f", "n", True), passing("f")]


def hamstring_poses():
    # Long sitting on the floor, legs straight, hinge forward from the hips
    # and reach toward the shins.
    legs = dict(thn=0, shn=0, thf=0, shf=0, ftn=NEUTRAL_ANKLE, ftf=NEUTRAL_ANKLE)
    start = pose(x=0, y=5.0, torso=90, head=88, **legs)
    with_arms(start, (16.0, 10.5), (15.0, 10.5), bend=-1)
    hold = pose(x=0, y=5.0, torso=42, head=22, spine=2.5, **legs)
    with_arms(hold, (40.0, 10.5), (39.0, 10.5), bend=-1)
    return [start, hold]


def quad_stretch_poses():
    # Standing on the far leg, one hand on a wall; the near knee bends so the
    # heel comes to the glute and the near hand holds the ankle. The shin and
    # foot angles are unwrapped (-260 rather than 100) so the blend swings the
    # heel backwards, not forwards through a kick.
    stand = dict(x=0, y=STAND_HIP_Y, torso=90, head=90, thf=-90, shf=-90, ftf=FLAT_FOOT)
    # weight already on the far leg, near foot just off the floor
    start = pose(ftn=FLAT_FOOT, uan=-92, fan=-88, **stand)
    with_leg(start, "n", (0.0, ANKLE_H + 3.0), bend=1)
    with_arms(start, (2.0, STAND_HIP_Y - 25.0), (24.0, 80.0), bend=-1)
    mid = pose(thn=-95.0, shn=-150.0, ftn=-150.0 + NEUTRAL_ANKLE, **stand)
    with_arms(mid, (-4.0, STAND_HIP_Y - 18.0), (24.0, 80.0), bend=-1)
    hold = pose(thn=-100.0, shn=-260.0, ftn=-260.0 + NEUTRAL_ANKLE - 40.0, **stand)
    j = fk(hold)
    with_arms(hold, (j[J_ANKLE_N][0] + 1.0, j[J_ANKLE_N][1] - 1.0), (24.0, 80.0), bend=-1)
    return [start, mid, hold]


def hip_flexor_poses():
    # Half kneeling: near knee down behind, far foot flat in front. The hips
    # shift forward to open the front of the near hip.
    knee = (-8.0, 2.9)
    front_ankle = (24.0, ANKLE_H)

    def kneel(thigh):
        hip = (knee[0] - THIGH * math.cos(d2r(thigh)), knee[1] - THIGH * math.sin(d2r(thigh)))
        p = pose(x=round(hip[0], 2), y=round(hip[1], 2), torso=90, head=90, thn=thigh, shn=180, ftn=192,
                 ftf=FLAT_FOOT)
        with_leg(p, "f", front_ankle, bend=1)
        j = fk(p)
        with_arms(p, (j[J_KNEE_F][0] - 3.0, j[J_KNEE_F][1] + 5.0), (j[J_KNEE_F][0] - 4.0, j[J_KNEE_F][1] + 5.0),
                  bend=-1)
        return p
    return [kneel(-90.0), kneel(-112.0)]


def knee_chest_poses():
    # Lying on the back; draw the near knee toward the chest and hold it
    # just below the knee with both hands. The far leg stays long.
    start = pose(x=0, thn=0, shn=0, thf=0, shf=0, ftn=NEUTRAL_ANKLE, ftf=NEUTRAL_ANKLE, **SUPINE)
    start[P_UAN], start[P_FAN], start[P_UAF], start[P_FAF] = -4.0, -2.0, -4.0, -2.0   # arms by the sides
    hold = pose(x=0, thn=132.0, shn=-6.0, thf=0, shf=0, ftn=-6.0 + NEUTRAL_ANKLE - 20.0, ftf=NEUTRAL_ANKLE,
                **SUPINE)
    j = fk(hold)
    with_arms(hold, (j[J_KNEE_N][0] + 3.0, j[J_KNEE_N][1] + 2.5), (j[J_KNEE_N][0] + 2.0, j[J_KNEE_N][1] + 2.5),
              bend=-1)
    return [start, hold]


def figure_four_poses():
    # Lying on the back, far foot flat with the knee bent; the near ankle
    # crosses over the far knee and the near knee opens out (figure four).
    arms = dict(uan=-4, fan=-2, uaf=-4, faf=-2)

    def base():
        p = pose(x=0, y=SUPINE["y"], torso=180, head=178, ftf=FLAT_FOOT, **arms)
        with_leg(p, "f", (30.0, ANKLE_H), bend=1)
        return p
    start = base()
    with_leg(start, "n", (29.0, ANKLE_H), bend=1)
    start[P_FTN] = FLAT_FOOT
    hold = base()
    kf = fk(hold)[J_KNEE_F]
    with_leg(hold, "n", (kf[0] - 1.0, kf[1] + 4.5), bend=1)
    hold[P_FTN] = hold[P_SHN] + NEUTRAL_ANKLE
    return [start, hold]


def transition_poses():
    # Slow transition: from lying on the back, roll up to sitting with the
    # hands beside the hips.
    lie = pose(x=0, y=SUPINE["y"], torso=180, head=178, thn=0, shn=0, thf=0, shf=0,
               ftn=NEUTRAL_ANKLE, ftf=NEUTRAL_ANKLE, uan=-4, fan=-2, uaf=-4, faf=-2)
    # Arms stay low and forward the whole way (no swing through the floor):
    # propped on the hands beside the hips, then hands resting on the thighs.
    legs = dict(thn=0, shn=0, thf=0, shf=0, ftn=NEUTRAL_ANKLE, ftf=NEUTRAL_ANKLE)
    prop = pose(x=0, y=5.3, torso=155, head=140, uan=-52, fan=-4, uaf=-54, faf=-6, **legs)
    sit = pose(x=0, y=5.0, torso=92, head=90, uan=-100, fan=-20, uaf=-102, faf=-22, **legs)
    return [lie, prop, sit]


F_ARM_DEFAULT_L = (-97.6, -92.5)    # upper arm, forearm (deg) hanging by the side
F_ARM_DEFAULT_R = (-82.4, -87.5)


def bust_pose(tilt=0.0, ll=0.0, lr=0.0, la=F_ARM_DEFAULT_L, ra=F_ARM_DEFAULT_R, r_front=0):
    """Front figure pose: [0] head tilt, [1] / [2] shoulder lift, [3] / [4] left
    upper arm / forearm angle, [5] / [6] right, [7] 1 = right arm in front of
    the torso (e.g. holding the other arm)."""
    p = [0.0] * POSE_LEN
    p[0], p[1], p[2] = float(tilt), float(ll), float(lr)
    p[3], p[4], p[5], p[6] = float(la[0]), float(la[1]), float(ra[0]), float(ra[1])
    p[7] = float(r_front)
    return p


def neck_side_poses():
    # Front view: ear toward the shoulder; the opposite shoulder stays down.
    return [bust_pose(), bust_pose(tilt=28.0, ll=0.0, lr=-0.6)]


def shoulder_roll_poses():
    # Front view: shoulders lift toward the ears, then roll back and down.
    return [bust_pose(), bust_pose(ll=4.5, lr=4.5), bust_pose(ll=2.0, lr=2.0)]


def ankle_circle_poses():
    # Lying, lower-leg close-up (as ankle pumps); the foot travels through
    # flex -> neutral -> point -> neutral, drawn with a circling arrow.
    base = dict(x=0, y=4.6, torso=180, head=178, thn=0, shn=0, thf=0, shf=0, uan=178, fan=178, uaf=178, faf=178)
    return [pose(ftn=NEUTRAL_ANKLE + d, ftf=NEUTRAL_ANKLE + d, **base) for d in (20.0, -8.0, -36.0, -8.0)]


def ankle_mob_poses():
    # Half kneeling: the front knee drives forward over the toes with the
    # front heel down (ankle dorsiflexion), then back.
    knee = (-14.0, 2.9)
    front_ankle = (16.0, ANKLE_H)

    def kneel(hip_x):
        hy = knee[1] + math.sqrt(THIGH ** 2 - (hip_x - knee[0]) ** 2)
        th = round(math.degrees(math.atan2(knee[1] - hy, knee[0] - hip_x)), 1)
        p = pose(x=hip_x, y=round(hy, 2), torso=88, head=88, thn=th, shn=180, ftn=192, ftf=FLAT_FOOT)
        with_leg(p, "f", front_ankle, bend=1)
        j = fk(p)
        with_arms(p, (j[J_KNEE_F][0] - 2.0, j[J_KNEE_F][1] + 4.0), (j[J_KNEE_F][0] - 3.0, j[J_KNEE_F][1] + 4.0),
                  bend=-1)
        return p
    return [kneel(x) for x in (-10.0, -6.0, -2.0, 2.0, 5.0)]


def thoracic_rot_poses():
    # All fours: the near arm opens up toward the ceiling (gaze follows),
    # then threads under the chest.
    knee = (0.0, 2.9)
    hip = (knee[0], knee[1] + THIGH)
    torso = round(math.degrees(math.asin((UARM + FARM + 2.0 - hip[1]) / TORSO)), 1)
    legs = dict(x=hip[0], y=hip[1], torso=torso, thn=-90, shn=180, ftn=192, thf=-90, shf=180, ftf=192)
    sh = (hip[0] + TORSO * math.cos(d2r(torso)), hip[1] + TORSO * math.sin(d2r(torso)))
    wrist = (sh[0], 1.8)

    def quad(head, near):
        p = pose(head=head, **legs)
        with_arms(p, wrist, (wrist[0] - 1.0, wrist[1]), bend=1)
        if near == "up":
            p[P_UAN], p[P_FAN] = 92.0, 90.0
        elif near == "under":
            with_arms(p, (sh[0] - 13.0, 5.0), (wrist[0] - 1.0, wrist[1]), bend=1)
        return p
    return [quad(-20, "floor"), quad(55, "up"), quad(-60, "under")]


def arm_circle_poses():
    # Standing; the near arm sweeps a full circle (down, forward, up, back).
    arms = dict(uaf=-90, faf=-86, torso=90, head=90, spine=0)
    base = dict(x=0, y=STAND_HIP_Y, thn=-90, shn=-90, thf=-90, shf=-90, ftn=FLAT_FOOT, ftf=FLAT_FOOT, **arms)
    return [pose(uan=a, fan=a, **base) for a in (-90.0, 0.0, 90.0, 180.0, 270.0)]


def toe_curl_poses():
    # Close-up of the lower leg and foot: the forefoot presses down (toes
    # curl) then lifts (toes spread). The foot is highlighted.
    base = dict(x=0, y=4.6, torso=180, head=178, thn=0, shn=0, thf=0, shf=0, uan=178, fan=178, uaf=178, faf=178)
    return [pose(ftn=NEUTRAL_ANKLE + 4, ftf=NEUTRAL_ANKLE + 4, **base),
            pose(ftn=NEUTRAL_ANKLE - 30, ftf=NEUTRAL_ANKLE - 30, **base)]


def hip_9090_poses():
    # Seated, hands behind on the floor, feet wide: the knees drop to one side
    # then the other ("windshield wipers"), rotating the hips.
    def seated(near_down, far_down):
        p = pose(x=0, y=5.0, torso=104, head=96, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        with_leg(p, "n", (20.0, 9.0) if near_down else (24.0, ANKLE_H), bend=1)
        with_leg(p, "f", (20.0, 9.0) if far_down else (24.0, ANKLE_H), bend=1)
        if near_down:
            p[P_THN], p[P_SHN], p[P_FTN] = 20.0, -20.0, -20.0 + NEUTRAL_ANKLE - 20.0
        if far_down:
            p[P_THF], p[P_SHF], p[P_FTF] = 20.0, -20.0, -20.0 + NEUTRAL_ANKLE - 20.0
        with_arms(p, (-13.0, 2.6), (-14.0, 2.6), bend=-1)
        return p
    return [seated(False, False), seated(True, False), seated(False, True)]


def worlds_greatest_poses():
    # Long lunge, rear knee off the floor, both hands down inside the front
    # foot; the near arm then rotates up toward the ceiling (gaze follows).
    rear = -138.0
    hip_y = ANKLE_H + 2.0 + (THIGH + SHIN) * -math.sin(d2r(rear))
    base = dict(x=0, y=round(hip_y, 1), torso=32, thn=rear, shn=rear, ftn=-38.0,
                ftf=FLAT_FOOT, spine=2.0)
    down = pose(head=8, **base)
    with_leg(down, "f", (22.0, ANKLE_H), bend=1)
    with_arms(down, (17.0, 2.4), (16.0, 2.4), bend=1)
    up = pose(head=70, **base)
    with_leg(up, "f", (22.0, ANKLE_H), bend=1)
    with_arms(up, (17.0, 2.4), (16.0, 2.4), bend=1)
    up[P_UAN], up[P_FAN] = 96.0, 94.0
    return [down, up]


def hip_circle_poses():
    # Standing, hands on the hips, feet still: the pelvis circles forward,
    # side, back, side while the chest stays over the feet.
    frames = []
    for hx, t in ((3.0, 85.0), (0.0, 90.0), (-3.0, 95.0), (0.0, 90.0)):
        hy = ANKLE_H + math.sqrt((THIGH + SHIN - 0.6) ** 2 - hx ** 2)
        p = pose(x=hx, y=round(hy, 2), torso=t, head=90, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        with_leg(p, "n", (0.0, ANKLE_H), bend=1)
        with_leg(p, "f", (0.0, ANKLE_H), bend=1)
        with_arms(p, (hx + 4.0, hy + 3.0), (hx + 3.0, hy + 3.0), bend=-1)
        frames.append(p)
    return frames


def knee_raise_poses():
    # Standing tall; one knee lifts to hip height, lowers, then the other.
    def stand(lift_n, lift_f):
        p = pose(x=0, y=STAND_HIP_Y, torso=90, head=90, thn=-90, shn=-90, thf=-90, shf=-90,
                 ftn=FLAT_FOOT, ftf=FLAT_FOOT, uan=-96, fan=-70, uaf=-84, faf=-60)
        if lift_n:
            p[P_THN], p[P_SHN], p[P_FTN] = 0.0, -90.0, FLAT_FOOT - 10.0
        if lift_f:
            p[P_THF], p[P_SHF], p[P_FTF] = 0.0, -90.0, FLAT_FOOT - 10.0
        return p
    return [stand(False, False), stand(True, False), stand(False, True)]


def cross_body_poses():
    # Front 3/4: the near arm crosses the chest; the other hand holds it just
    # above the elbow.
    hold = bust_pose(la=(6.0, 12.0), ra=(-122.0, 98.0), r_front=1)
    return [bust_pose(), hold]


def chest_opener_poses():
    # Front 3/4: both arms open wide and slightly back, chest lifts.
    return [bust_pose(), bust_pose(tilt=0.0, la=(-164.0, -160.0), ra=(-16.0, -20.0))]


def thoracic_ext_poses():
    # Seated on a chair with a low backrest, hands behind the head: the upper
    # back extends over the backrest, then returns.
    def seated(t, head, spine):
        p = pose(x=0, y=SEAT_Y + 5.0, torso=t, head=head, spine=spine, thn=0, shn=-90, thf=0, shf=-90,
                 ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        sh = shoulder_of(p)
        hd = dirv(head)
        back = (sh[0] + 9.0 * hd[0] - 5.0 * hd[1] * 0.0 - 4.0, sh[1] + 9.0 * hd[1])
        with_arms(p, back, (back[0] - 0.8, back[1]), bend=1)
        return p
    return [seated(92.0, 92.0, 0.0), seated(110.0, 118.0, -3.0)]


def reclined_butterfly_poses():
    # Lying on the back, soles together close to the hips. In a side view the
    # knees opening out to the sides shows as the knees lowering a little with
    # the feet resting on their outer edges; an arrow shows the opening.
    start = pose(x=0, ftn=FLAT_FOOT, ftf=FLAT_FOOT, **SUPINE)
    with_leg(start, "n", (24.0, ANKLE_H), bend=1)
    with_leg(start, "f", (24.0, ANKLE_H), bend=1)
    hold = pose(x=0, **SUPINE)
    with_leg(hold, "n", (20.0, ANKLE_H + 1.5), bend=1)
    with_leg(hold, "f", (20.0, ANKLE_H + 1.5), bend=1)
    hold[P_FTN] = hold[P_SHN] + NEUTRAL_ANKLE - 25.0
    hold[P_FTF] = hold[P_SHF] + NEUTRAL_ANKLE - 25.0
    return [start, hold]


def supine_twist_poses():
    # Lying on the back, knees bent; both knees lower to one side while the
    # shoulders stay down.
    start = pose(x=0, ftn=FLAT_FOOT, ftf=FLAT_FOOT, **SUPINE)
    with_leg(start, "n", (22.0, ANKLE_H), bend=1)
    with_leg(start, "f", (22.0, ANKLE_H), bend=1)
    # knees roll to one side: in profile they lower and the feet roll onto
    # their edges; the arrow shows the direction of the twist
    hold = pose(x=0, **SUPINE)
    with_leg(hold, "n", (27.0, ANKLE_H + 2.0), bend=1)
    with_leg(hold, "f", (27.5, ANKLE_H + 1.0), bend=1)
    hold[P_FTN] = hold[P_SHN] + NEUTRAL_ANKLE - 25.0
    hold[P_FTF] = hold[P_SHF] + NEUTRAL_ANKLE - 25.0
    return [start, hold]


def open_book_poses():
    # Lying on the side, seen from above: knees bent forward, arms reaching
    # forward together; the top arm sweeps open over the body to the back.
    base = dict(x=0, y=40.0, torso=180, head=178, thn=90, shn=0, thf=90, shf=0,
                ftn=NEUTRAL_ANKLE, ftf=NEUTRAL_ANKLE, uaf=90, faf=90)
    return [pose(uan=90, fan=90, **base), pose(uan=180, fan=180, **base), pose(uan=262, fan=262, **base)]


def supported_rest_poses():
    return legs_chair_poses(11.0)


def supported_rest_support():
    k_dx = math.sqrt(THIGH ** 2 - (11.0 - SUPINE["y"]) ** 2)
    return [round(k_dx + 1.0, 1), round(k_dx + 27.0, 1), 8.0, 0.0, 0.0]


def savasana_poses():
    # Lying still on the back, arms long by the sides, feet falling open.
    p = pose(x=0, y=SUPINE["y"], torso=180, head=178, thn=0, shn=0, thf=0, shf=0,
             ftn=NEUTRAL_ANKLE - 25, ftf=NEUTRAL_ANKLE - 25, uan=-4, fan=-2, uaf=-4, faf=-2)
    return [p]


# ---- Warm Up / Prehab / Travel (added with the three new modules) --------
STAND_ARMS = dict(uan=-96, fan=-82, uaf=-86, faf=-74)


def leg_swing_poses():
    # Brisk pendulum swing on the near leg while standing tall on the far
    # leg. Keyframes sample a cosine (back -132 deg -> front -15 deg) so the
    # linear blend speeds up through the bottom and slows at each end, like a
    # real pendulum. The knee softens smoothly toward the bottom so the toes
    # clear the floor. Arms counter-swing.
    amp = 52.0
    frames = []
    n = 6
    for i in range(n + 1):
        s = i / n
        c = -math.cos(math.pi * s)                 # -1 back .. +1 front
        th = -73.5 + 58.5 * c
        ua_n, ua_f = -90.0 - 26.0 * c, -90.0 + 26.0 * c
        flex = 8.0 + amp * math.sin(math.pi * s) ** 2
        p = pose(x=0, y=STAND_HIP_Y, torso=90.0 - 1.5 * c, head=90, thf=-90, shf=-90, ftf=FLAT_FOOT,
                 uan=ua_n, fan=ua_n + 12.0 + 10.0 * max(0.0, -c), uaf=ua_f, faf=ua_f + 12.0 + 10.0 * max(0.0, c),
                 thn=th, shn=th - flex)
        p[P_FTN] = p[P_SHN] + NEUTRAL_ANKLE - 12.0 - 16.0 * max(0.0, -c) - 10.0 * math.sin(math.pi * s)
        frames.append([round(v, 1) for v in p])
    return frames


def side_leg_swing_poses():
    # Front view, hands on hips, standing on the far leg: the near leg swings
    # out to the side (40 deg) and back across the body (-22 deg) in front of
    # the standing leg. Keyframes sample a cosine so the linear blend moves
    # like a pendulum; the knee softens only as much as the shoe needs to
    # clear the floor through the bottom of the swing.
    frames = []
    n = 6
    clear = FL_THIGH + FL_SHIN - 1.8
    for i in range(n + 1):
        c = -math.cos(math.pi * i / n)              # -1 across .. +1 out
        abd = 9.0 + 31.0 * c
        need = (clear / math.cos(d2r(abd)) - FL_THIGH) / FL_SHIN
        soft = 4.0 + 22.0 * math.cos(max(-1.0, min(1.0, abd / 34.0)) * math.pi / 2) ** 2
        bend = max(math.degrees(math.acos(min(1.0, need))) + 4.0, soft)
        frames.append([0.0, 0.0, 0.0, -122.0, -62.0, -58.0, -118.0, 0.0,
                       round(abd, 1), round(bend, 1), 0.0, 0.0, 0.0, 0.0, 0.0])
    return frames


def high_knee_poses():
    # Brisk march on the spot: knee to hip height, opposite arm drives forward.
    def stand(lift_n, lift_f):
        p = pose(x=0, y=STAND_HIP_Y, torso=90, head=90, thn=-90, shn=-90, thf=-90, shf=-90,
                 ftn=FLAT_FOOT, ftf=FLAT_FOOT, uan=-92, fan=-80, uaf=-88, faf=-76)
        if lift_n:
            p[P_THN], p[P_SHN], p[P_FTN] = 5.0, -88.0, FLAT_FOOT - 12.0
            p[P_UAN], p[P_FAN], p[P_UAF], p[P_FAF] = -118.0, -60.0, -62.0, 20.0
        if lift_f:
            p[P_THF], p[P_SHF], p[P_FTF] = 5.0, -88.0, FLAT_FOOT - 12.0
            p[P_UAN], p[P_FAN], p[P_UAF], p[P_FAF] = -62.0, 20.0, -118.0, -60.0
        return p
    return [stand(False, False), stand(True, False), stand(False, True)]


def butt_kick_poses():
    # Bouncy jog on the spot with a short flight phase. Each step: land flat
    # with a soft knee while the other heel snaps up to the glute, roll onto
    # the toes, push off into a small hop (both feet off the floor), touch
    # down on the other forefoot, settle. Shin angles are unwrapped (-238) so
    # the heel travels back, not forward.
    front_arm, back_arm = (-60.0, 20.0), (-118.0, -40.0)
    mid_arm = (-90.0, -10.0)
    flat_ankle = (0.8, ANKLE_H)
    toe = (flat_ankle[0] + FOOT * math.cos(d2r(FLAT_FOOT)), 0.5)
    idx = {"n": (P_THN, P_SHN, P_FTN), "f": (P_THF, P_SHF, P_FTF)}

    def arms(p, fwd_side, k):
        fa = (mid_arm[0] + (front_arm[0] - mid_arm[0]) * k, mid_arm[1] + (front_arm[1] - mid_arm[1]) * k)
        ba = (mid_arm[0] + (back_arm[0] - mid_arm[0]) * k, mid_arm[1] + (back_arm[1] - mid_arm[1]) * k)
        (p[P_UAN], p[P_FAN]), (p[P_UAF], p[P_FAF]) = (fa, ba) if fwd_side == "n" else (ba, fa)

    def free_leg(p, side, thigh, shin, point):
        th, sh, ft = idx[side]
        p[th], p[sh] = thigh, shin
        p[ft] = shin + NEUTRAL_ANKLE - point

    def on_toes(p, side, foot):
        ankle = (toe[0] - FOOT * math.cos(d2r(foot)), toe[1] - FOOT * math.sin(d2r(foot)))
        with_leg(p, side, ankle, bend=1)
        p[idx[side][2]] = foot

    def base(y, torso=85):
        return pose(x=0, y=y, torso=torso, head=88, ftn=FLAT_FOOT, ftf=FLAT_FOOT)

    def step(sup):
        oth = "f" if sup == "n" else "n"
        land = base(STAND_HIP_Y - 2.0)                 # flat, soft knee, other heel at the glute
        with_leg(land, sup, flat_ankle, bend=1)
        free_leg(land, oth, -102.0, -238.0, 40.0)
        arms(land, sup, 1.0)
        off = base(STAND_HIP_Y + 1.0)                  # roll to the toes, heel starts down
        on_toes(off, sup, -58.0)
        free_leg(off, oth, -96.0, -200.0, 34.0)
        arms(off, sup, 0.6)
        fly = base(STAND_HIP_Y + 7.0, torso=86)        # small hop: both feet off the floor
        free_leg(fly, sup, -97.0, -130.0, 26.0)
        free_leg(fly, oth, -86.0, -142.0, 28.0)
        arms(fly, sup, 0.0)
        touch = base(STAND_HIP_Y + 0.6)                # other forefoot touches down
        on_toes(touch, oth, -48.0)
        free_leg(touch, sup, -99.0, -168.0, 36.0)
        arms(touch, oth, 0.6)
        return [land, off, fly, touch]
    frames = step("n") + step("f")
    return [[round(v, 1) for v in p] for p in frames]


def reverse_lunge_poses():
    # Step the near foot back onto its ball (it lifts a little as it travels),
    # then lower the rear knee toward the floor with the front knee over the
    # ankle; push back up and step in. Keyframes follow the rear ankle's path
    # so the blend between neighbours keeps the foot above the floor. Angles
    # are unwrapped against the standing pose.
    front_ankle = (10.0, ANKLE_H)
    arms = dict(uan=-95, fan=-60, uaf=-85, faf=-50)
    stand = pose(x=0, y=STAND_HIP_Y, torso=90, head=90, ftn=FLAT_FOOT, ftf=FLAT_FOOT, **arms)
    with_leg(stand, "f", front_ankle, bend=1)
    with_leg(stand, "n", (0.0, ANKLE_H), bend=1)

    def frame(hip, ankle, foot):
        p = pose(x=round(hip[0], 2), y=round(hip[1], 2), torso=90, head=90, ftf=FLAT_FOOT, **arms)
        with_leg(p, "f", front_ankle, bend=1)
        with_leg(p, "n", ankle, bend=1)
        p[P_FTN] = foot
        for q in (P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF):
            p[q] = round(stand[q] + ((p[q] - stand[q] + 180) % 360 - 180), 1)
        return p
    plant = (-27.0, 10.5)
    frames = [stand]
    for u in (0.25, 0.5, 0.75, 1.0):            # step back
        ankle = (plant[0] * u, ANKLE_H + (plant[1] - ANKLE_H) * u + 6.0 * math.sin(math.pi * u))
        frames.append(frame((-3.0 * u, STAND_HIP_Y - 4.5 * u), ankle, FLAT_FOOT + (-82.0 - FLAT_FOOT) * u))
    for v in (1 / 3, 2 / 3, 1.0):               # lower
        frames.append(frame((-3.0 - 2.0 * v, STAND_HIP_Y - 4.5 - 17.0 * v), plant, -82.0 - 8.0 * v))
    return frames


def ankle_bounce_poses():
    # Small, light bounces on the balls of the feet; heels stay off the floor.
    arms = dict(uan=-92, fan=-60, uaf=-88, faf=-56, torso=90, head=90, spine=0)
    toe = (FOOT * math.cos(d2r(FLAT_FOOT)), ANKLE_H + FOOT * math.sin(d2r(FLAT_FOOT)))

    def on_toes(lift, up_deg):
        ft = FLAT_FOOT - up_deg
        ankle = (toe[0] - FOOT * math.cos(d2r(ft)), toe[1] - FOOT * math.sin(d2r(ft)) + lift)
        return pose(x=round(ankle[0], 2), y=round(ankle[1] + THIGH + SHIN - 0.1, 2), thn=-88, shn=-92,
                    thf=-88, shf=-92, ftn=ft, ftf=ft, **arms)
    return [on_toes(0.0, 18.0), on_toes(3.0, 34.0)]


def glute_bridge_poses():
    # Lying on the back, knees bent, feet flat; press through the heels and
    # lift the hips until shoulders, hips and knees line up.
    arms = dict(uan=-4.0, fan=-2.0, uaf=-4.0, faf=-2.0)
    feet = (22.0, ANKLE_H)
    down = pose(x=0, y=SUPINE["y"], torso=180, head=178, ftn=FLAT_FOOT, ftf=FLAT_FOOT, **arms)
    with_leg(down, "n", feet, bend=1)
    with_leg(down, "f", (feet[0] + 0.5, feet[1]), bend=1)
    sh = shoulder_of(down)
    hy = SUPINE["y"] + 17.0
    hx = sh[0] + math.sqrt(TORSO ** 2 - (hy - sh[1]) ** 2)
    t = 180.0 + math.degrees(math.atan2(hy - sh[1], hx - sh[0]))
    up = pose(x=round(hx, 2), y=round(hy, 2), torso=round(t, 1), head=181, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
    with_leg(up, "n", feet, bend=1)
    with_leg(up, "f", (feet[0] + 0.5, feet[1]), bend=1)
    # arms stay on the floor: same wrist position as lying down
    j = fk(down)
    with_arms(up, j[J_WRIST_N], j[J_WRIST_F], bend=1)
    return [down, up]


def bird_dog_poses():
    # All fours; reach the near arm forward and the far leg back, level with
    # the back, then return. Opposite arm and leg.
    knee = (0.0, 2.9)
    hip = (knee[0], knee[1] + THIGH)
    torso = round(math.degrees(math.asin((UARM + FARM + 2.0 - hip[1]) / TORSO)), 1)
    base = dict(x=hip[0], y=hip[1], torso=torso, head=-10, thn=-90, shn=180, ftn=192, thf=-90, shf=180, ftf=192)
    sh = (hip[0] + TORSO * math.cos(d2r(torso)), hip[1] + TORSO * math.sin(d2r(torso)))
    wrist = (sh[0], 1.8)
    home = pose(**base)
    with_arms(home, wrist, (wrist[0] - 1.0, wrist[1]), bend=1)
    reach = pose(**base)
    reach[P_HEAD] = -4.0
    with_arms(reach, wrist, (wrist[0] - 1.0, wrist[1]), bend=1)
    reach[P_UAN], reach[P_FAN] = 4.0, 4.0
    reach[P_THF], reach[P_SHF], reach[P_FTF] = -176.0, -180.0, -180.0 + NEUTRAL_ANKLE - 10.0
    home[P_SHF], home[P_FTF] = -180.0, -168.0
    return [home, reach]


def slow_calf_raise_poses():
    return heel_raise_poses()


def single_leg_balance_poses():
    # Stand on the far leg; lift the near foot with the knee bent and stay
    # steady, arms relaxed and a little away from the body.
    stand = pose(x=0, y=STAND_HIP_Y, torso=90, head=90, thn=-90, shn=-90, thf=-90, shf=-90,
                 ftn=FLAT_FOOT, ftf=FLAT_FOOT, uan=-84, fan=-70, uaf=-98, faf=-84)
    lift = pose(x=0, y=STAND_HIP_Y, torso=90, head=90, thn=-48, shn=-104, thf=-90, shf=-90,
                ftn=-104 + NEUTRAL_ANKLE + 4, ftf=FLAT_FOOT, uan=-72, fan=-58, uaf=-108, faf=-96)
    return [stand, lift]


WALL_SIT_X = -6.5


def wall_sit_poses():
    # Back flat on a wall, feet forward; slide down until the knees are bent
    # about 90 degrees with knees over the ankles, then hold.
    feet = (25.0, ANKLE_H)
    hx = 0.0
    start = pose(x=hx, y=round(ANKLE_H + math.sqrt((THIGH + SHIN - 6.0) ** 2 - feet[0] ** 2), 2), torso=90, head=90,
                 ftn=FLAT_FOOT, ftf=FLAT_FOOT, uan=-92, fan=-86, uaf=-88, faf=-84)
    with_leg(start, "n", feet, bend=1)
    with_leg(start, "f", (feet[0] + 0.5, feet[1]), bend=1)
    hold = pose(x=hx, y=ANKLE_H + SHIN, torso=90, head=90, thn=0, shn=-90, thf=0, shf=-90,
                ftn=FLAT_FOOT, ftf=FLAT_FOOT)
    with_leg(hold, "f", (feet[0] + 0.5, feet[1]), bend=1)
    with_arms(hold, (16.0, ANKLE_H + SHIN + 4.0), (15.0, ANKLE_H + SHIN + 4.0), bend=-1)
    return [start, hold]


def seated_heel_toe_poses():
    # Sitting upright on a seat: lift the toes with the heels down, then lift
    # the heels with the toes down (both feet together).
    hip = (0.0, ANKLE_H + SHIN)
    heel0 = (THIGH + HEEL_LOCAL[0] * math.cos(d2r(FLAT_FOOT)) - HEEL_LOCAL[1] * math.sin(d2r(FLAT_FOOT)),
             ANKLE_H + HEEL_LOCAL[0] * math.sin(d2r(FLAT_FOOT)) + HEEL_LOCAL[1] * math.cos(d2r(FLAT_FOOT)))
    toe0 = (THIGH + FOOT * math.cos(d2r(FLAT_FOOT)), ANKLE_H + FOOT * math.sin(d2r(FLAT_FOOT)))

    def seated(ft, about):
        if about == "heel":
            ax = heel0[0] - (HEEL_LOCAL[0] * math.cos(d2r(ft)) - HEEL_LOCAL[1] * math.sin(d2r(ft)))
            ay = heel0[1] - (HEEL_LOCAL[0] * math.sin(d2r(ft)) + HEEL_LOCAL[1] * math.cos(d2r(ft)))
        else:
            ax = toe0[0] - FOOT * math.cos(d2r(ft))
            ay = toe0[1] - FOOT * math.sin(d2r(ft))
        p = pose(x=hip[0], y=hip[1], torso=90, head=90, ftn=round(ft, 1), ftf=round(ft, 1))
        with_leg(p, "n", (ax, ay), bend=1)
        with_leg(p, "f", (ax - 1.0, ay), bend=1)
        j = fk(p)
        with_arms(p, (j[J_KNEE_N][0] - 9.0, j[J_KNEE_N][1] + 4.5), (j[J_KNEE_N][0] - 10.0, j[J_KNEE_N][1] + 4.5),
                  bend=-1)
        return p
    return [seated(FLAT_FOOT + 22.0, "heel"), seated(FLAT_FOOT - 26.0, "toe")]


def seated_knee_hug_poses():
    # Sitting tall on a seat; draw the near knee up toward the chest and hold
    # it just below the knee with both hands.
    hip = (0.0, ANKLE_H + SHIN)
    start = pose(x=hip[0], y=hip[1], torso=90, head=90, thn=0, shn=-90, thf=0, shf=-90, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
    j = fk(start)
    with_arms(start, (j[J_KNEE_N][0] - 9.0, j[J_KNEE_N][1] + 4.5), (j[J_KNEE_N][0] - 10.0, j[J_KNEE_N][1] + 4.5),
              bend=-1)
    hold = pose(x=hip[0], y=hip[1], torso=94, head=92, thn=56, shn=-82, thf=0, shf=-90,
                ftn=-82 + NEUTRAL_ANKLE - 20, ftf=FLAT_FOOT)
    j = fk(hold)
    with_arms(hold, (j[J_KNEE_N][0] + 2.0, j[J_KNEE_N][1] - 3.0), (j[J_KNEE_N][0] + 1.0, j[J_KNEE_N][1] - 3.0),
              bend=-1)
    return [start, hold]


# Figure centre in the HUD ring (390-px units), shared with SessionPlayerView.
# ---- Running Drills ---------------------------------------------------------
def _arms_swing(p, fwd_side, fwd=(-50.0, 30.0), back=(-125.0, -60.0)):
    """Opposite arm drive: fwd_side's arm forward, the other back."""
    (p[P_UAN], p[P_FAN]), (p[P_UAF], p[P_FAF]) = (fwd, back) if fwd_side == "n" else (back, fwd)


def _leg(p, side, thigh, shin, foot_rel):
    th, sh, ft = (P_THN, P_SHN, P_FTN) if side == "n" else (P_THF, P_SHF, P_FTF)
    p[th], p[sh], p[ft] = thigh, shin, shin + NEUTRAL_ANKLE + foot_rel


def _on_toes(p, side, toe, foot):
    """Stance leg on the ball of the foot: toe point and foot angle."""
    ankle = (toe[0] - FOOT * math.cos(d2r(foot)), toe[1] - FOOT * math.sin(d2r(foot)))
    with_leg(p, side, ankle, bend=1)
    p[P_FTN if side == "n" else P_FTF] = foot


def _other(side):
    return "f" if side == "n" else "n"


def a_skip_poses():
    # Skip on the spot: land flat on the stance leg with the other knee at hip
    # height (toes up), then a small hop off that same foot; switch sides.
    # The opposite arm drives forward.
    def land(sup):
        p = pose(x=0, y=STAND_HIP_Y - 2.0, torso=88, head=88, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        with_leg(p, sup, (0.5, ANKLE_H), bend=1)
        _leg(p, _other(sup), 0.0, -92.0, 10.0)
        _arms_swing(p, sup)
        return p

    def hop(sup):
        p = pose(x=0, y=STAND_HIP_Y + 4.5, torso=88, head=88, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        _on_toes(p, sup, (5.5, 1.2), -60.0)
        _leg(p, _other(sup), 4.0, -90.0, 10.0)
        _arms_swing(p, sup, (-42.0, 40.0), (-132.0, -66.0))
        return p
    return [[round(v, 1) for v in q] for q in (land("n"), hop("n"), land("f"), hop("f"))]


def b_skip_poses():
    # As the A-skip, then the lifted leg extends forward and paws down and
    # back under the hip before the next skip.
    def lift(sup):
        p = pose(x=0, y=STAND_HIP_Y - 2.0, torso=88, head=88, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        with_leg(p, sup, (0.5, ANKLE_H), bend=1)
        _leg(p, _other(sup), 0.0, -92.0, 8.0)
        _arms_swing(p, sup)
        return p

    def extend(sup):
        p = pose(x=0, y=STAND_HIP_Y + 4.0, torso=88, head=88, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        _on_toes(p, sup, (5.5, 1.2), -58.0)
        _leg(p, _other(sup), -6.0, -22.0, 0.0)
        _arms_swing(p, sup, (-42.0, 40.0), (-132.0, -66.0))
        return p

    def paw(sup):
        p = pose(x=0, y=STAND_HIP_Y + 1.0, torso=88, head=88, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        _on_toes(p, sup, (6.0, 0.8), -48.0)
        _leg(p, _other(sup), -78.0, -86.0, -6.0)
        _arms_swing(p, sup, (-70.0, 0.0), (-110.0, -40.0))
        return p
    return [[round(v, 1) for v in q] for q in
            (lift("n"), extend("n"), paw("n"), lift("f"), extend("f"), paw("f"))]


def straight_leg_bound_poses():
    # Straight-leg run on the spot: land on a long leg under the hip while the
    # other straight leg swings forward, short flight, scissor and switch.
    # Arms swing long and opposite.
    def contact(sup):
        p = pose(x=0, y=STAND_HIP_Y - 0.6, torso=86, head=88, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        _on_toes(p, sup, (11.8, 1.0), FLAT_FOOT - 10.0)
        _leg(p, _other(sup), -56.0, -70.0, -5.0)
        _arms_swing(p, sup, (-52.0, -36.0), (-128.0, -116.0))
        return p

    def flight(sup):
        p = pose(x=0, y=STAND_HIP_Y + 6.0, torso=86, head=88, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        _leg(p, sup, -114.0, -128.0, -25.0)
        _leg(p, _other(sup), -74.0, -84.0, -5.0)
        _arms_swing(p, sup, (-62.0, -48.0), (-118.0, -106.0))
        return p
    return [[round(v, 1) for v in q] for q in (contact("n"), flight("n"), contact("f"), flight("f"))]


def quick_feet_poses():
    # Tiny, fast steps on the balls of the feet; arms bent and quick.
    def step(up):
        p = pose(x=1.0, y=54.0, torso=86, head=88, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        _on_toes(p, _other(up), (9.6, 1.0), FLAT_FOOT - 20.0)
        _leg(p, up, -72.0, -128.0, -15.0)
        _arms_swing(p, _other(up), (-66.0, 20.0), (-112.0, -30.0))
        return p
    return [[round(v, 1) for v in q] for q in (step("n"), step("f"))]


def stride_poses():
    # Relaxed fast running on the spot: mid-stance with the swing heel under
    # the hip, then toe-off behind with the other knee driving forward.
    def mid(sup):
        p = pose(x=0, y=STAND_HIP_Y - 3.0, torso=84, head=87, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        with_leg(p, sup, (1.0, ANKLE_H), bend=1)
        _leg(p, _other(sup), -58.0, -150.0, -6.0)
        _arms_swing(p, _other(sup), (-75.0, 15.0), (-105.0, -35.0))
        return p

    def toe_off(sup):
        p = pose(x=0, y=STAND_HIP_Y + 0.5, torso=84, head=87, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        _on_toes(p, sup, (-11.0, 1.8), -52.0)
        _leg(p, _other(sup), -22.0, -98.0, 0.0)
        _arms_swing(p, _other(sup), (-40.0, 42.0), (-132.0, -72.0))
        return p
    return [[round(v, 1) for v in q] for q in (mid("n"), toe_off("n"), mid("f"), toe_off("f"))]


# ---- Core -------------------------------------------------------------------
def plank_poses():
    # Forearm plank: elbows under the shoulders, forearms on the floor, on the
    # toes with the body in one straight line. Starts from the knees.
    elbow_y = 2.6
    sh_y = elbow_y + UARM
    toe_y = 0.3
    foot_drop = FOOT * math.sin(d2r(80.0))
    s = (sh_y - toe_y - foot_drop) / (TORSO + THIGH + SHIN)
    th = math.degrees(math.asin(s))
    hip_y = toe_y + foot_drop + (THIGH + SHIN) * s
    plank = pose(x=0, y=round(hip_y, 2), torso=round(th, 1), head=round(th - 6, 1), spine=0,
                 thn=round(180 + th, 1), shn=round(180 + th, 1), ftn=280.0,
                 thf=round(180 + th, 1), shf=round(180 + th, 1), ftf=280.0)
    sh = shoulder_of(plank)
    plank[P_UAN], plank[P_FAN], plank[P_UAF], plank[P_FAF] = -90.0, 0.0, -90.0, 0.0
    # knees down: same shoulders, hips lower, shins on the floor
    kh = 14.0
    kt = math.degrees(math.asin((sh_y - kh) / TORSO))
    hx = sh[0] - TORSO * math.cos(d2r(kt))
    kthigh = 180.0 + math.degrees(math.asin((kh - 2.9) / THIGH))
    knees = pose(x=round(hx, 2), y=kh, torso=round(kt, 1), head=round(kt - 8, 1),
                 thn=round(kthigh, 1), shn=163.0, ftn=264.0, thf=round(kthigh, 1), shf=163.0, ftf=264.0)
    knees[P_UAN], knees[P_FAN], knees[P_UAF], knees[P_FAF] = -90.0, 0.0, -90.0, 0.0
    return [knees, plank]


def dead_bug_poses():
    # On the back, arms up, knees over hips (tabletop). Lower the near arm
    # overhead and the far leg long, just off the floor; return; switch.
    def frame(arm_side, leg_side):
        p = pose(x=0, **SUPINE)
        p[P_UAN] = p[P_FAN] = p[P_UAF] = p[P_FAF] = 90.0
        _leg(p, "n", 90.0, 0.0, 0.0)
        _leg(p, "f", 90.0, 0.0, 0.0)
        if arm_side:
            ua, fa = (P_UAN, P_FAN) if arm_side == "n" else (P_UAF, P_FAF)
            p[ua], p[fa] = 168.0, 170.0
        if leg_side:
            _leg(p, leg_side, 12.0, 8.0, -14.0)
        return p
    return [frame(None, None), frame("n", "f"), frame("f", "n")]


def hollow_hold_poses():
    # Lying flat, then lift shoulders, arms and straight legs off the floor
    # with the low back pressed down, and hold.
    flat = pose(x=0, y=SUPINE["y"], torso=180, head=178, uan=-4, fan=-2, uaf=-4, faf=-2)
    _leg(flat, "n", 0.0, 0.0, 0.0)
    _leg(flat, "f", 0.0, 0.0, 0.0)
    hold = pose(x=0, y=SUPINE["y"], torso=163, head=160, spine=2.0, uan=166, fan=168, uaf=165, faf=167)
    _leg(hold, "n", 20.0, 20.0, -30.0)
    _leg(hold, "f", 19.0, 19.0, -30.0)
    return [flat, hold]


def reverse_crunch_poses():
    # On the back, knees bent over the hips; curl the hips off the floor,
    # knees toward the chest, then lower slowly. Hands stay on the floor.
    arms = dict(uan=-4.0, fan=-2.0, uaf=-4.0, faf=-2.0)
    table = pose(x=0, y=SUPINE["y"], torso=180, head=178, **arms)
    _leg(table, "n", 90.0, 0.0, 0.0)
    _leg(table, "f", 89.0, -1.0, 0.0)
    sh = shoulder_of(table)
    hy, hx = SUPINE["y"] + 4.5, -2.5
    t = 180.0 + math.degrees(math.asin((hy - sh[1]) / TORSO))
    curl = pose(x=round(sh[0] - TORSO * math.cos(d2r(t)), 2), y=hy, torso=round(t, 1), head=180)
    _leg(curl, "n", 128.0, 44.0, 0.0)
    _leg(curl, "f", 127.0, 43.0, 0.0)
    j = fk(table)
    with_arms(curl, j[J_WRIST_N], j[J_WRIST_F], bend=1)
    return [table, curl]


def _side_plank_world(p, pivot, pt, x_far):
    """Projected (3/4) then rolled point of the front view, figure units."""
    x, y = pt[0] * (F_FAR_K if pt[0] > 0 else F_NEAR_K), pt[1]
    rc, rs = math.cos(d2r(p[F_ROLL])), math.sin(d2r(p[F_ROLL]))
    dx, dy = x - pivot[0], y - pivot[1]
    return (pivot[0] + dx * rc - dy * rs, pivot[1] + dx * rs + dy * rc)


def _far_hand(p, ua, fa):
    sh = (11.4, 27.5 + p[2])
    el = (sh[0] + F_UARM * math.cos(d2r(ua)), sh[1] + F_UARM * math.sin(d2r(ua)))
    wr = (el[0] + F_FARM * math.cos(d2r(fa)), el[1] + F_FARM * math.sin(d2r(fa)))
    tip = (wr[0] + F_HAND * math.cos(d2r(fa)), wr[1] + F_HAND * math.sin(d2r(fa)))
    return sh, el, wr, tip


SIDE_PLANK_ABD = -5.0


def side_plank_pivot():
    # far (lower) shoe toe, projected: the roll keeps it on the floor
    th = d2r(-90.0 + SIDE_PLANK_ABD)
    x = FL_HIP_X + (FL_THIGH + FL_SHIN) * math.cos(th)
    y = FL_HIP_Y + (FL_THIGH + FL_SHIN) * math.sin(th) - FL_SHOE_DROP
    return (round(x * F_FAR_K, 2), round(y, 2))


def side_plank_poses():
    # Front view, rolled onto the far side: straight support arm under the
    # shoulder, feet stacked. From hips low (hand on the hip) lift into a
    # straight line and reach the top arm to the sky.
    pivot = side_plank_pivot()
    floor = FL_FLOOR + 0.4

    def solve(roll, vertical):
        best = None
        for i in range(0, 1201):
            a = -60.0 + i * 0.1
            p = bust_pose()
            p[8], p[10], p[F_ROLL] = SIDE_PLANK_ABD, SIDE_PLANK_ABD, roll
            sh, _el, _wr, tip = _far_hand(p, a, a)
            ws, wt = _side_plank_world(p, pivot, sh, True), _side_plank_world(p, pivot, tip, True)
            err = abs(wt[1] - floor)
            if vertical:
                err += 0.3 * abs(wt[0] - ws[0])
            if best is None or err < best[0]:
                best = (err, a)
        return best

    def frame(roll, top_arm, vertical):
        best = None
        if vertical:
            for r10 in range(-820, -600, 2):
                e, a = solve(r10 / 10.0, True)
                if best is None or e < best[0]:
                    best = (e, a, r10 / 10.0)
            _e, a, roll = best
        else:
            _e, a = solve(roll, False)
        p = bust_pose(la=top_arm(roll), ra=(round(a, 1), round(a, 1)))
        p[8], p[10], p[F_ROLL] = SIDE_PLANK_ABD, SIDE_PLANK_ABD, round(roll, 1)
        return p
    # start: down on the forearm (upper arm straight down, forearm along the
    # floor toward the head), hips low; the roll puts the elbow on the floor
    low = None
    for r10 in range(-880, -650, 2):
        roll = r10 / 10.0
        p = bust_pose(la=(-120.0, -48.0), ra=(round(-90.0 - roll, 1), round(-roll, 1)))
        p[8], p[10], p[F_ROLL] = SIDE_PLANK_ABD, SIDE_PLANK_ABD, roll
        _sh, el, _wr, _tip = _far_hand(p, p[5], p[6])
        err = abs(_side_plank_world(p, pivot, el, True)[1] - (floor + 1.4))
        if low is None or err < low[0]:
            low = (err, p)
    low = low[1]
    high = frame(None, lambda r: (round(90.0 - r, 1), round(90.0 - r, 1)), True)
    return [low, high]


# ---- Desk Break -------------------------------------------------------------
UPPER_BODY = PART_TORSO | PART_HEAD | PART_ARM_N | PART_ARM_F


def chin_tuck_poses():
    # Sitting tall (upper-body close-up): from a forward head, glide the chin
    # straight back so the ears sit over the shoulders; hold, release.
    def seated(head):
        p = pose(x=0, y=ANKLE_H + SHIN, torso=92, head=head, thn=0, shn=-90, thf=0, shf=-90,
                 ftn=FLAT_FOOT, ftf=FLAT_FOOT, uan=-94, fan=-84, uaf=-92, faf=-82)
        return p
    return [seated(78.0), seated(95.0)]


def back_extension_poses():
    # Standing, hands on the low back; hips press forward and the chest lifts
    # into a gentle back bend, then return.
    def stand(torso, head, hip_dx, spine):
        p = pose(x=hip_dx, y=STAND_HIP_Y - 1.0, torso=torso, head=head, spine=spine, ftn=FLAT_FOOT, ftf=FLAT_FOOT)
        with_leg(p, "n", (0.0, ANKLE_H), bend=1)
        with_leg(p, "f", (0.5, ANKLE_H), bend=1)
        hip = (p[P_X], p[P_Y])
        tb = dirv(torso)
        back = (hip[0] + 7.0 * tb[0] - 7.0 * tb[1], hip[1] + 7.0 * tb[1] + 7.0 * tb[0])
        with_arms(p, back, (back[0] + 0.8, back[1]), bend=1)
        return p
    return [stand(90.0, 90.0, 0.0, 0.0), stand(106.0, 108.0, 2.5, -2.5)]


def wrist_stretch_poses():
    # Standing (upper-body close-up): near arm straight ahead, palm away and
    # fingers up; the other hand draws the fingers gently back.
    start = pose(x=0, y=STAND_HIP_Y, torso=90, head=90, thn=-90, shn=-90, thf=-90, shf=-90,
                 ftn=FLAT_FOOT, ftf=FLAT_FOOT, uan=-55, fan=-25, uaf=-70, faf=-35)
    hold = pose(x=0, y=STAND_HIP_Y, torso=90, head=88, thn=-90, shn=-90, thf=-90, shf=-90,
                ftn=FLAT_FOOT, ftf=FLAT_FOOT, uan=-2, fan=-2)
    j = fk(hold)
    tip = (j[J_WRIST_N][0] + 3.0, j[J_WRIST_N][1] + 4.6)
    sh = shoulder_of(hold)
    hold[P_UAF], hold[P_FAF] = ik(sh, (tip[0] + 1.2, tip[1] + 0.6), UARM, FARM, -1)
    return [start, hold]


# ---- Hip Opener -------------------------------------------------------------
def pigeon_poses():
    # Near shin folded across in front (the foot sits near the other hip, so
    # from the side the shin points back under the body), far leg long
    # behind. Sit tall with the hands on the front leg, then fold forward
    # onto the forearms.
    hy = 10.0
    front_th = -math.degrees(math.asin((hy - 2.7) / THIGH))
    back_th = 180.0 + math.degrees(math.asin((hy - 2.9) / THIGH))

    def base(torso, head, spine):
        p = pose(x=0, y=hy, torso=torso, head=head, spine=spine)
        p[P_THN], p[P_SHN], p[P_FTN] = round(front_th, 1), 178.0, 190.0
        p[P_THF], p[P_SHF], p[P_FTF] = round(back_th - 360.0, 1), -180.0, -168.0
        return p
    tall = base(82.0, 86.0, 0.0)
    with_arms(tall, (16.0, 9.5), (15.0, 9.5), bend=-1)
    fold = base(15.0, 10.0, 1.5)
    sh = shoulder_of(fold)
    el = (sh[0] + 2.0, 2.6)
    fold[P_UAN] = fold[P_UAF] = round(math.degrees(math.atan2(el[1] - sh[1], el[0] - sh[0])), 1)
    fold[P_FAN] = fold[P_FAF] = 0.0
    return [tall, fold]


FROG_STEPS = 5


def frog_poses():
    # On forearms and knees with the knees wide (seen from the side: knees
    # under the hips, shins back on the floor). Rock the hips back toward the
    # heels to open the inner thighs, then forward again. Keyframes follow
    # the hip's arc around the knee (cosine spaced); elbows and forearms stay
    # planted, so the torso angle keeps the shoulder one upper arm from the
    # elbow.
    elbow_y = 2.6
    knee = (0.0, 2.9)
    out, elbow = [], None
    for i in range(FROG_STEPS):
        u = 0.5 - 0.5 * math.cos(math.pi * i / (FROG_STEPS - 1))
        ang = d2r(90.0 + 20.0 * u)
        hip = (knee[0] + THIGH * math.cos(ang), knee[1] + THIGH * math.sin(ang))
        th = math.degrees(math.atan2(knee[1] - hip[1], knee[0] - hip[0]))
        if elbow is None:
            t = math.degrees(math.asin((elbow_y + UARM - hip[1]) / TORSO))
            elbow = (hip[0] + TORSO * math.cos(d2r(t)), elbow_y)
        else:
            lo, hi = -45.0, 25.0            # shoulder distance to the elbow grows with t
            for _ in range(50):
                t = 0.5 * (lo + hi)
                sh = (hip[0] + TORSO * math.cos(d2r(t)), hip[1] + TORSO * math.sin(d2r(t)))
                if math.hypot(sh[0] - elbow[0], sh[1] - elbow[1]) > UARM:
                    hi = t
                else:
                    lo = t
        p = pose(x=round(hip[0], 2), y=round(hip[1], 2), torso=round(t, 1), head=round(t - 10 + 4 * u, 1),
                 thn=round(th, 1), shn=180.0, ftn=192.0, thf=round(th, 1), shf=180.0, ftf=192.0)
        sh = shoulder_of(p)
        ua = round(math.degrees(math.atan2(elbow[1] - sh[1], elbow[0] - sh[0])), 1)
        p[P_UAN], p[P_FAN], p[P_UAF], p[P_FAF] = ua, 0.0, ua, 0.0
        out.append(p)
    return out


FIG_CY = 150.0

# Easing ids (shared with Easing.mc)
EASE_LINEAR, EASE_IN_OUT_SINE, EASE_OUT_CUBIC, EASE_IN_OUT_QUAD = 0, 1, 2, 3

# Animation types (shared with ExercisePoseData.mc)
A_STATIC, A_HOLD, A_REPETITION, A_SEQUENCE, A_BREATH_SYNC = 0, 1, 2, 3, 4

# Props
PROP_FLOOR, PROP_WALL, PROP_CHAIR, PROP_BENCH, PROP_BALL = 1, 2, 4, 8, 16
VIEW_SIDE, VIEW_BUST = 0, 1          # side figure / front-view bust

# Arrow kinds: straight (x0,y0,x1,y1) / arc (cx,cy,r,a0,a1). The last field
# binds the arrow to a segment index, or ON_HOLD (shown once a HOLD is reached).
ARROW_LINE, ARROW_ARC = 0, 1
ON_HOLD = 9


def ease(kind, t):
    t = max(0.0, min(1.0, t))
    if kind == EASE_IN_OUT_SINE:
        return 0.5 - 0.5 * math.cos(math.pi * t)
    if kind == EASE_OUT_CUBIC:
        u = 1.0 - t
        return 1.0 - u * u * u
    if kind == EASE_IN_OUT_QUAD:
        return 2 * t * t if t < 0.5 else 1.0 - 2 * (1 - t) * (1 - t)
    return t


ANIMS = {
    # id: definition. seq = [[fromPose, toPose, durationMs, easing, phaseLabel], ...]
    "calf_stretch": dict(
        type=A_HOLD, poses=calf_stretch_poses(), handBend=45.0,
        seq=[[0, 1, 1200, EASE_OUT_CUBIC, "SET UP"]], loop=False, holdLabel="HOLD",
        cam=[9.0, 46.0, 0.8], props=PROP_FLOOR | PROP_WALL, wallX=41.5,
        highlight=PART_SHIN_N, cue="Keep heel down",
        # arrow pressing the rear heel down (figure units), shown while holding
        arrows=[[ARROW_LINE, -29.0, 22.0, -29.0, 8.0, ON_HOLD]],
    ),
    "cat_cow": dict(
        type=A_BREATH_SYNC, poses=cat_cow_poses(), handBend=90.0,
        seq=[[0, 1, 4000, EASE_IN_OUT_SINE, "COW"], [1, 0, 4000, EASE_IN_OUT_SINE, "CAT"]], loop=True,
        cam=[2.0, 23.0, 1.2], props=PROP_FLOOR, highlight=PART_TORSO, cue="Flow with breath",
        # arc above the mid-back: direction follows the segment (down into cow, up into cat)
        arrows=[[ARROW_ARC, 14.0, 30.0, 17.0, 66.0, 114.0, 0], [ARROW_ARC, 14.0, 30.0, 17.0, 114.0, 66.0, 1]],
    ),
    "ankle_pumps": dict(
        type=A_REPETITION, poses=ankle_pump_poses(),
        seq=[[0, 1, 1000, EASE_IN_OUT_SINE, "FLEX"], [1, 0, 1000, EASE_IN_OUT_SINE, "POINT"]], loop=True,
        # simplified lower-leg view: only the near shin and foot are drawn
        cam=[42.0, 6.0, 3.0], parts=PART_SHIN_N | PART_FOOT_N, floorHalf=18.0,
        props=PROP_FLOOR, highlight=PART_SHIN_N | PART_FOOT_N,
        cue="Keep moving",
        # range arc around the ankle covering point..flex, plus a direction arc per segment
        rangeJoint=J_ANKLE_N, range=[10.0, NEUTRAL_ANKLE - 40, NEUTRAL_ANKLE + 22],
        arrows=[[ARROW_ARC, 49.0, 4.6, 12.0, 34.0, 82.0, 0], [ARROW_ARC, 49.0, 4.6, 12.0, 82.0, 34.0, 1]],
    ),
    "heel_raises": dict(
        type=A_REPETITION, poses=heel_raise_poses(), handBend=10.0,
        seq=[[0, 1, 1200, EASE_IN_OUT_SINE, "RISE"], [1, 0, 1500, EASE_IN_OUT_SINE, "LOWER"]], loop=True,
        cam=[3.0, 52.0, 0.74], props=PROP_FLOOR, floorHalf=26.0,
        highlight=PART_SHIN_N | PART_SHIN_F, cue="Up on toes, lower slowly",
        arrows=[[ARROW_LINE, -9.0, 6.0, -9.0, 20.0, 0], [ARROW_LINE, -9.0, 20.0, -9.0, 6.0, 1]],
    ),
    "knee_bends": dict(
        type=A_REPETITION, poses=heel_slide_poses(),
        seq=[[0, 1, 500, EASE_LINEAR, "SLIDE IN"], [1, 2, 500, EASE_LINEAR, "SLIDE IN"],
             [2, 3, 500, EASE_LINEAR, "SLIDE IN"], [3, 4, 500, EASE_LINEAR, "SLIDE IN"],
             [4, 3, 500, EASE_LINEAR, "SLIDE OUT"], [3, 2, 500, EASE_LINEAR, "SLIDE OUT"],
             [2, 1, 500, EASE_LINEAR, "SLIDE OUT"], [1, 0, 500, EASE_LINEAR, "SLIDE OUT"]], loop=True,
        cam=[7.0, 14.0, 0.98], props=PROP_FLOOR, floorHalf=52.0,
        highlight=PART_THIGH_N | PART_SHIN_N, cue="Heel stays on the floor",
        arrows=[[ARROW_LINE, 50.0, -5.0, 34.0, -5.0, i] for i in range(4)]
               + [[ARROW_LINE, 34.0, -5.0, 50.0, -5.0, i] for i in range(4, 8)],
    ),
    "childs_pose": dict(
        type=A_HOLD, poses=childs_pose_poses(), handBend=80.0,
        seq=[[i, i + 1, 450, EASE_LINEAR, "SINK BACK"] for i in range(6)], loop=False, holdLabel="REST",
        cam=[8.0, 16.0, 1.2], props=PROP_FLOOR, floorHalf=46.0,
        highlight=PART_TORSO, cue="Breathe into the back",
    ),
    "legs_wall": dict(
        type=A_HOLD, poses=legs_wall_poses(),
        seq=[[0, 1, 2500, EASE_IN_OUT_SINE, "LEGS UP"]], loop=False, holdLabel="RELAX",
        cam=[-14.0, 27.0, 1.12], props=PROP_FLOOR | PROP_WALL, wallX=6.0, wallY=[0.0, 60.0], floorHalf=36.0,
        highlight=PART_THIGH_N | PART_SHIN_N, cue="Let the legs rest",
    ),
    "legs_chair": dict(
        type=A_STATIC, poses=legs_chair_poses(),
        seq=[[0, 0, 1000, EASE_LINEAR, "REST"]], loop=False, holdLabel="REST",
        cam=[2.0, 16.0, 1.05], props=PROP_FLOOR | PROP_CHAIR, chair=[14.0, 44.0, 21.0, 0.0, 0.0], floorHalf=50.0,
        highlight=PART_SHIN_N, cue="Calves rest on the seat",
    ),
    "supine_elev": dict(
        type=A_STATIC, poses=legs_chair_poses(PILLOW_SHIN_Y),
        seq=[[0, 0, 1000, EASE_LINEAR, "REST"]], loop=False, holdLabel="REST",
        cam=[2.0, 12.0, 1.05], props=PROP_FLOOR | PROP_CHAIR, chair=pillow_support(), floorHalf=50.0,
        highlight=PART_SHIN_N, cue="Legs on pillows, relax",
    ),
    "seated_march": dict(
        type=A_REPETITION, poses=seated_march_poses(), handBend=-20.0,
        seq=[[0, 1, 900, EASE_IN_OUT_SINE, "LIFT"], [1, 0, 900, EASE_IN_OUT_SINE, "LOWER"],
             [0, 2, 900, EASE_IN_OUT_SINE, "LIFT"], [2, 0, 900, EASE_IN_OUT_SINE, "LOWER"]], loop=True,
        cam=[6.0, 42.0, 0.95], props=PROP_FLOOR | PROP_CHAIR, chair=[-11.0, 10.0, SEAT_Y, -11.0, 54.0],
        floorHalf=34.0, highlight=PART_THIGH_N | PART_THIGH_F, cue="Lift knees, alternate",
    ),
    "walk_cool": dict(
        type=A_REPETITION, poses=walk_poses(), handBend=8.0,
        seq=[[0, 1, 450, EASE_LINEAR, "STEP"], [1, 2, 450, EASE_LINEAR, "STEP"],
             [2, 3, 450, EASE_LINEAR, "STEP"], [3, 0, 450, EASE_LINEAR, "STEP"]], loop=True,
        cam=[0.0, 50.0, 0.74], props=PROP_FLOOR, floorHalf=30.0,
        highlight=PART_THIGH_N | PART_SHIN_N, cue="Easy pace, loose arms",
    ),
    "hamstring": dict(
        type=A_HOLD, poses=hamstring_poses(), handBend=0.0,
        seq=[[0, 1, 2500, EASE_IN_OUT_SINE, "HINGE"]], loop=False, holdLabel="HOLD",
        cam=[22.0, 20.0, 1.12], props=PROP_FLOOR, floorHalf=36.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Hinge at hips, back long",
    ),
    "quad_stretch": dict(
        type=A_HOLD, poses=quad_stretch_poses(), handBend=20.0,
        seq=[[0, 1, 1000, EASE_IN_OUT_SINE, "HEEL UP"], [1, 2, 1000, EASE_IN_OUT_SINE, "HEEL UP"]], loop=False,
        holdLabel="HOLD",
        cam=[6.0, 48.0, 0.76], props=PROP_FLOOR | PROP_WALL, wallX=26.0, wallY=[50.0, 98.0], floorHalf=28.0,
        highlight=PART_THIGH_N, cue="Heel to glute, knees close",
    ),
    "hip_flexor": dict(
        type=A_HOLD, poses=hip_flexor_poses(), handBend=40.0,
        seq=[[0, 1, 2200, EASE_IN_OUT_SINE, "SHIFT"]], loop=False, holdLabel="HOLD",
        cam=[6.0, 35.0, 0.98], props=PROP_FLOOR, floorHalf=38.0,
        highlight=PART_THIGH_N, cue="Tuck pelvis, shift forward",
    ),
    "knee_chest": dict(
        type=A_HOLD, poses=knee_chest_poses(), handBend=40.0,
        seq=[[0, 1, 2200, EASE_IN_OUT_SINE, "DRAW IN"]], loop=False, holdLabel="HOLD",
        cam=[-12.0, 16.0, 1.0], props=PROP_FLOOR, floorHalf=40.0,
        highlight=PART_THIGH_N, cue="Hug knee in, back relaxed",
    ),
    "hip_mobility": dict(
        type=A_HOLD, poses=figure_four_poses(),
        seq=[[0, 1, 2200, EASE_IN_OUT_SINE, "CROSS"]], loop=False, holdLabel="HOLD",
        cam=[-6.0, 16.0, 1.05], props=PROP_FLOOR, floorHalf=44.0,
        highlight=PART_THIGH_N, cue="Figure four, ease into it",
    ),
    "transition": dict(
        type=A_HOLD, poses=transition_poses(), handBend=0.0,
        seq=[[0, 1, 2000, EASE_IN_OUT_SINE, "ROLL UP"], [1, 2, 2000, EASE_IN_OUT_SINE, "SIT UP"]], loop=False,
        holdLabel="SIT", cam=[-6.0, 18.0, 1.0], props=PROP_FLOOR, floorHalf=46.0,
        highlight=PART_TORSO, cue="Exit the position slowly",
    ),
    "neck_side": dict(
        type=A_HOLD, view=VIEW_BUST, poses=neck_side_poses(),
        seq=[[0, 1, 2200, EASE_IN_OUT_SINE, "TILT"]], loop=False, holdLabel="HOLD",
        cam=[0.0, 19.0, 1.25], props=0, highlight=2, cue="Ear toward shoulder, soft",
        arrows=[[ARROW_ARC, 0.0, 31.0, 19.0, 72.0, 104.0, 0]],
    ),
    "shoulder_rolls": dict(
        type=A_REPETITION, view=VIEW_BUST, poses=shoulder_roll_poses(),
        seq=[[0, 1, 1100, EASE_IN_OUT_SINE, "UP"], [1, 2, 900, EASE_IN_OUT_SINE, "BACK"],
             [2, 0, 900, EASE_IN_OUT_SINE, "DOWN"]], loop=True,
        cam=[0.0, 19.0, 1.25], props=0, highlight=2, cue="Roll shoulders back slowly",
        arrows=[[ARROW_ARC, -14.5, 28.5, 4.5, 270.0, 90.0, 0], [ARROW_ARC, -14.5, 28.5, 4.5, 90.0, 0.0, 1],
                [ARROW_ARC, -14.5, 28.5, 4.5, 0.0, -90.0, 2]],
    ),
    "ankle_circles": dict(
        type=A_REPETITION, poses=ankle_circle_poses(),
        seq=[[i, (i + 1) % 4, 700, EASE_IN_OUT_SINE, "CIRCLE"] for i in range(4)], loop=True,
        cam=[42.0, 6.0, 2.7], parts=PART_SHIN_N | PART_FOOT_N, floorHalf=18.0,
        props=PROP_FLOOR, highlight=PART_FOOT_N, cue="Circle the ankle slowly",
        arrows=[[ARROW_ARC, 51.0, 9.0, 8.0, 30.0 + 90.0 * i, 110.0 + 90.0 * i, i] for i in range(4)],
    ),
    "ankle_mob": dict(
        type=A_REPETITION, poses=ankle_mob_poses(), handBend=40.0,
        seq=[[i, i + 1, 375, EASE_LINEAR, "DRIVE"] for i in range(4)]
            + [[4 - i, 3 - i, 375, EASE_LINEAR, "BACK"] for i in range(4)], loop=True,
        cam=[2.0, 35.0, 0.98], props=PROP_FLOOR, floorHalf=36.0,
        highlight=PART_SHIN_F | PART_FOOT_F, cue="Knee over toes, heel down",
    ),
    "thoracic_rot": dict(
        type=A_REPETITION, poses=thoracic_rot_poses(), handBend=90.0,
        seq=[[0, 1, 1500, EASE_IN_OUT_SINE, "OPEN"], [1, 0, 1200, EASE_IN_OUT_SINE, "RETURN"],
             [0, 2, 1500, EASE_IN_OUT_SINE, "THREAD"], [2, 0, 1200, EASE_IN_OUT_SINE, "RETURN"]], loop=True,
        cam=[6.0, 28.0, 0.95], props=PROP_FLOOR, floorHalf=40.0,
        highlight=PART_TORSO | PART_ARM_N, cue="Open the chest to the side",
    ),
    "shoulder_mob": dict(
        type=A_REPETITION, poses=arm_circle_poses(), handBend=0.0,
        seq=[[i, i + 1, 800, EASE_LINEAR, "CIRCLE"] for i in range(4)], loop=True,
        cam=[3.0, 58.0, 0.66], props=PROP_FLOOR, floorHalf=26.0,
        highlight=PART_ARM_N, cue="Slow circles, easy range",
    ),
    "toe_curls": dict(
        type=A_REPETITION, poses=toe_curl_poses(),
        seq=[[0, 1, 900, EASE_IN_OUT_SINE, "CURL"], [1, 0, 900, EASE_IN_OUT_SINE, "SPREAD"]], loop=True,
        cam=[44.0, 6.0, 3.2], parts=PART_SHIN_N | PART_FOOT_N, floorHalf=16.0,
        props=PROP_FLOOR, highlight=PART_FOOT_N, cue="Curl, then spread the toes",
    ),
    "hip_9090": dict(
        type=A_REPETITION, poses=hip_9090_poses(), handBend=60.0,
        seq=[[0, 1, 1400, EASE_IN_OUT_SINE, "ROTATE"], [1, 0, 1200, EASE_IN_OUT_SINE, "CENTRE"],
             [0, 2, 1400, EASE_IN_OUT_SINE, "ROTATE"], [2, 0, 1200, EASE_IN_OUT_SINE, "CENTRE"]], loop=True,
        cam=[6.0, 18.0, 1.15], props=PROP_FLOOR, floorHalf=40.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Knees side to side, slow",
    ),
    "worlds_greatest": dict(
        type=A_REPETITION, poses=worlds_greatest_poses(), handBend=80.0,
        seq=[[0, 1, 1800, EASE_IN_OUT_SINE, "REACH UP"], [1, 0, 1500, EASE_IN_OUT_SINE, "HAND DOWN"]], loop=True,
        cam=[2.0, 32.0, 0.68], props=PROP_FLOOR, floorHalf=46.0,
        highlight=PART_THIGH_N | PART_TORSO, cue="Lunge, hand down, reach up",
    ),
    "hip_circles": dict(
        type=A_REPETITION, poses=hip_circle_poses(), handBend=20.0,
        seq=[[i, (i + 1) % 4, 700, EASE_IN_OUT_SINE, "CIRCLE"] for i in range(4)], loop=True,
        cam=[1.0, 52.0, 0.74], props=PROP_FLOOR, floorHalf=24.0,
        highlight=PART_TORSO, cue="Slow circles, knees soft",
        arrows=[[ARROW_ARC, 0.0, 52.0, 9.0, 300.0 - 90.0 * i, 220.0 - 90.0 * i, i] for i in range(4)],
    ),
    "knee_raise": dict(
        type=A_REPETITION, poses=knee_raise_poses(), handBend=10.0,
        seq=[[0, 1, 900, EASE_IN_OUT_SINE, "LIFT"], [1, 0, 900, EASE_IN_OUT_SINE, "LOWER"],
             [0, 2, 900, EASE_IN_OUT_SINE, "LIFT"], [2, 0, 900, EASE_IN_OUT_SINE, "LOWER"]], loop=True,
        cam=[6.0, 52.0, 0.74], props=PROP_FLOOR, floorHalf=26.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Lift knee, stand tall",
    ),
    "cross_body": dict(
        type=A_HOLD, view=VIEW_BUST, poses=cross_body_poses(),
        seq=[[0, 1, 2000, EASE_IN_OUT_SINE, "CROSS"]], loop=False, holdLabel="HOLD",
        cam=[0.0, 19.0, 1.25], props=0, highlight=0, cue="Arm across, gentle hold",
    ),
    "chest_opener": dict(
        type=A_HOLD, view=VIEW_BUST, poses=chest_opener_poses(),
        seq=[[0, 1, 2000, EASE_IN_OUT_SINE, "OPEN"]], loop=False, holdLabel="HOLD",
        cam=[0.0, 19.0, 0.94], props=0, highlight=0, cue="Open arms, lift the chest",
    ),
    "thoracic_ext": dict(
        type=A_REPETITION, poses=thoracic_ext_poses(), handBend=40.0,
        seq=[[0, 1, 2000, EASE_IN_OUT_SINE, "EXTEND"], [1, 0, 1800, EASE_IN_OUT_SINE, "RETURN"]], loop=True,
        cam=[4.0, 42.0, 0.92], props=PROP_FLOOR | PROP_CHAIR, chair=[-11.0, 10.0, SEAT_Y, -11.0, 46.0],
        floorHalf=34.0, highlight=PART_TORSO, cue="Lean back over the chair",
    ),
    "reclined_butterfly": dict(
        type=A_HOLD, poses=reclined_butterfly_poses(),
        seq=[[0, 1, 2500, EASE_IN_OUT_SINE, "OPEN"]], loop=False, holdLabel="REST",
        cam=[-4.0, 14.0, 1.1], props=PROP_FLOOR, floorHalf=44.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Soles together, knees open",
        arrows=[[ARROW_ARC, 0.0, 5.6, 22.0, 62.0, 38.0, ON_HOLD]],
    ),
    "supine_twist": dict(
        type=A_HOLD, poses=supine_twist_poses(),
        seq=[[0, 1, 2500, EASE_IN_OUT_SINE, "TWIST"]], loop=False, holdLabel="HOLD",
        cam=[-4.0, 14.0, 1.1], props=PROP_FLOOR, floorHalf=44.0,
        highlight=PART_TORSO, cue="Knees to one side, breathe",
        arrows=[[ARROW_ARC, 0.0, 5.6, 24.0, 64.0, 40.0, 0]],
    ),
    "open_book": dict(
        type=A_REPETITION, poses=open_book_poses(), handBend=0.0,
        seq=[[0, 1, 1400, EASE_IN_OUT_SINE, "OPEN"], [1, 2, 1400, EASE_IN_OUT_SINE, "OPEN"],
             [2, 1, 1400, EASE_IN_OUT_SINE, "CLOSE"], [1, 0, 1400, EASE_IN_OUT_SINE, "CLOSE"]], loop=True,
        cam=[-4.0, 40.0, 0.95], props=0, highlight=PART_ARM_N | PART_TORSO, cue="Top arm opens behind you",
    ),
    "supported_rest": dict(
        type=A_STATIC, poses=supported_rest_poses(),
        seq=[[0, 0, 1000, EASE_LINEAR, "REST"]], loop=False, holdLabel="REST",
        cam=[2.0, 10.0, 1.0], props=PROP_FLOOR | PROP_CHAIR, chair=supported_rest_support(), floorHalf=50.0,
        highlight=0, cue="Pillow under calves, rest",
    ),
    "relax": dict(
        type=A_STATIC, poses=savasana_poses(),
        seq=[[0, 0, 1000, EASE_LINEAR, "REST"]], loop=False, holdLabel="REST",
        cam=[5.0, 8.0, 0.9], props=PROP_FLOOR, floorHalf=52.0,
        highlight=0, cue="Lie still, soften the body",
    ),
    # ---- Warm Up --------------------------------------------------------
    "leg_swings": dict(
        type=A_REPETITION, poses=leg_swing_poses(), handBend=10.0,
        # linear segments through cosine-spaced keyframes = pendulum timing
        seq=[[i, i + 1, 90, EASE_LINEAR, "SWING"] for i in range(6)]
            + [[6 - i, 5 - i, 90, EASE_LINEAR, "SWING"] for i in range(6)], loop=True,
        cam=[4.0, 50.0, 0.72], props=PROP_FLOOR, floorHalf=30.0,
        highlight=PART_THIGH_N, cue="Swing through, hold a wall",
    ),
    "leg_swings_side": dict(
        type=A_REPETITION, view=VIEW_BUST, legs=True, poses=side_leg_swing_poses(),
        seq=[[i, i + 1, 90, EASE_LINEAR, "SWING"] for i in range(6)]
            + [[6 - i, 5 - i, 90, EASE_LINEAR, "SWING"] for i in range(6)], loop=True,
        cam=[-6.0, -3.0, 0.7], props=PROP_FLOOR, floorHalf=30.0,
        highlight=PART_THIGH_N, cue="Swing out and across",
    ),
    "high_knees": dict(
        type=A_REPETITION, poses=high_knee_poses(), handBend=10.0,
        seq=[[0, 1, 500, EASE_IN_OUT_SINE, "KNEE UP"], [1, 0, 500, EASE_IN_OUT_SINE, "DOWN"],
             [0, 2, 500, EASE_IN_OUT_SINE, "KNEE UP"], [2, 0, 500, EASE_IN_OUT_SINE, "DOWN"]], loop=True,
        cam=[6.0, 52.0, 0.74], props=PROP_FLOOR, floorHalf=26.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Brisk march, arms drive",
    ),
    "butt_kicks": dict(
        type=A_REPETITION, poses=butt_kick_poses(), handBend=20.0,
        # per step: roll to the toes, push off, fly, touch down, settle
        seq=[[b + k, (b + k + 1) % 8, ms, ez, lab] for b in (0, 4)
             for k, ms, ez, lab in ((0, 70, EASE_LINEAR, "KICK"), (1, 100, EASE_OUT_CUBIC, "HOP"),
                                    (2, 90, EASE_LINEAR, "HOP"), (3, 80, EASE_OUT_CUBIC, "KICK"))], loop=True,
        cam=[-2.0, 56.0, 0.74], props=PROP_FLOOR, floorHalf=26.0,
        highlight=PART_SHIN_N | PART_SHIN_F, cue="Light hops, heels up fast",
    ),
    "reverse_lunge": dict(
        type=A_REPETITION, poses=reverse_lunge_poses(), handBend=20.0,
        seq=[[i, i + 1, 220, EASE_LINEAR, "STEP BACK"] for i in range(4)]
            + [[4 + i, 5 + i, 330, EASE_LINEAR, "LOWER"] for i in range(3)]
            + [[7 - i, 6 - i, 330, EASE_LINEAR, "PUSH UP"] for i in range(3)]
            + [[4 - i, 3 - i, 220, EASE_LINEAR, "STEP IN"] for i in range(4)], loop=True,
        cam=[-8.0, 44.0, 0.72], props=PROP_FLOOR, floorHalf=36.0,
        highlight=PART_THIGH_F, cue="Front knee over the ankle",
    ),
    "ankle_bounce": dict(
        type=A_REPETITION, poses=ankle_bounce_poses(), handBend=30.0,
        seq=[[0, 1, 260, EASE_OUT_CUBIC, "BOUNCE"], [1, 0, 260, EASE_IN_OUT_QUAD, "LAND"]], loop=True,
        cam=[4.0, 54.0, 0.72], props=PROP_FLOOR, floorHalf=26.0,
        highlight=PART_SHIN_N | PART_SHIN_F, cue="Small, quick and light",
        arrows=[[ARROW_LINE, -9.0, 8.0, -9.0, 18.0, 0], [ARROW_LINE, -9.0, 18.0, -9.0, 8.0, 1]],
    ),
    # ---- Prehab / Strength ---------------------------------------------
    "glute_bridge": dict(
        type=A_REPETITION, poses=glute_bridge_poses(), handBend=0.0,
        seq=[[0, 1, 1500, EASE_IN_OUT_SINE, "LIFT"], [1, 1, 1000, EASE_LINEAR, "SQUEEZE"],
             [1, 0, 1800, EASE_IN_OUT_SINE, "LOWER"]], loop=True,
        cam=[-4.0, 16.0, 1.05], props=PROP_FLOOR, floorHalf=44.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Squeeze glutes, ribs down",
        arrows=[[ARROW_LINE, -2.0, 30.0, -2.0, 40.0, 0], [ARROW_LINE, -2.0, 40.0, -2.0, 30.0, 2]],
    ),
    "bird_dog": dict(
        type=A_REPETITION, poses=bird_dog_poses(), handBend=90.0,
        seq=[[0, 1, 1500, EASE_IN_OUT_SINE, "REACH"], [1, 1, 1500, EASE_LINEAR, "HOLD"],
             [1, 0, 1500, EASE_IN_OUT_SINE, "RETURN"]], loop=True,
        cam=[2.0, 24.0, 0.86], props=PROP_FLOOR, floorHalf=46.0,
        highlight=PART_TORSO | PART_THIGH_F, cue="Back level, reach long",
    ),
    "slow_calf_raise": dict(
        type=A_REPETITION, poses=slow_calf_raise_poses(), handBend=10.0,
        seq=[[0, 1, 1000, EASE_IN_OUT_SINE, "RISE"], [1, 1, 500, EASE_LINEAR, "PAUSE"],
             [1, 0, 3000, EASE_LINEAR, "LOWER SLOWLY"]], loop=True,
        cam=[3.0, 52.0, 0.74], props=PROP_FLOOR, floorHalf=26.0,
        highlight=PART_SHIN_N | PART_SHIN_F, cue="Up in 1, down in 3",
        arrows=[[ARROW_LINE, -9.0, 6.0, -9.0, 20.0, 0], [ARROW_LINE, -9.0, 20.0, -9.0, 6.0, 2]],
    ),
    "single_leg_balance": dict(
        type=A_HOLD, poses=single_leg_balance_poses(), handBend=10.0,
        seq=[[0, 1, 1500, EASE_IN_OUT_SINE, "LIFT"]], loop=False, holdLabel="BALANCE",
        cam=[4.0, 52.0, 0.74], props=PROP_FLOOR, floorHalf=26.0,
        highlight=PART_SHIN_F | PART_FOOT_F, cue="Soft knee, eyes ahead",
    ),
    "wall_sit": dict(
        type=A_HOLD, poses=wall_sit_poses(), handBend=10.0,
        seq=[[0, 1, 2200, EASE_IN_OUT_SINE, "SLIDE DOWN"]], loop=False, holdLabel="HOLD",
        cam=[10.0, 37.0, 0.8], props=PROP_FLOOR | PROP_WALL, wallX=WALL_SIT_X, wallY=[0.0, 82.0], floorHalf=40.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Knees over ankles, breathe",
    ),
    # ---- Travel ---------------------------------------------------------
    "seated_heel_toe": dict(
        type=A_REPETITION, poses=seated_heel_toe_poses(), handBend=-20.0,
        seq=[[0, 1, 1000, EASE_IN_OUT_SINE, "HEELS UP"], [1, 0, 1000, EASE_IN_OUT_SINE, "TOES UP"]], loop=True,
        cam=[6.0, 42.0, 0.95], props=PROP_FLOOR | PROP_CHAIR, chair=[-11.0, 10.0, SEAT_Y, -11.0, 54.0],
        floorHalf=34.0, highlight=PART_SHIN_N | PART_FOOT_N, cue="Rock heels, then toes",
    ),
    "seated_knee_hug": dict(
        type=A_HOLD, poses=seated_knee_hug_poses(), handBend=30.0,
        seq=[[0, 1, 2000, EASE_IN_OUT_SINE, "DRAW IN"]], loop=False, holdLabel="HOLD",
        cam=[6.0, 42.0, 0.95], props=PROP_FLOOR | PROP_CHAIR, chair=[-11.0, 10.0, SEAT_Y, -11.0, 54.0],
        floorHalf=34.0, highlight=PART_THIGH_N, cue="Sit tall, hug the knee",
    ),
    # ---- Running Drills -------------------------------------------------
    "a_skip": dict(
        type=A_REPETITION, poses=a_skip_poses(), handBend=10.0,
        seq=[[0, 1, 170, EASE_OUT_CUBIC, "SKIP"], [1, 2, 230, EASE_IN_OUT_SINE, "SKIP"],
             [2, 3, 170, EASE_OUT_CUBIC, "SKIP"], [3, 0, 230, EASE_IN_OUT_SINE, "SKIP"]], loop=True,
        cam=[4.0, 54.0, 0.72], props=PROP_FLOOR, floorHalf=26.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Knee up, quick hop",
    ),
    "b_skip": dict(
        type=A_REPETITION, poses=b_skip_poses(), handBend=10.0,
        seq=[[0, 1, 190, EASE_OUT_CUBIC, "EXTEND"], [1, 2, 190, EASE_IN_OUT_QUAD, "PAW BACK"],
             [2, 3, 220, EASE_IN_OUT_SINE, "SKIP"], [3, 4, 190, EASE_OUT_CUBIC, "EXTEND"],
             [4, 5, 190, EASE_IN_OUT_QUAD, "PAW BACK"], [5, 0, 220, EASE_IN_OUT_SINE, "SKIP"]], loop=True,
        cam=[6.0, 54.0, 0.72], props=PROP_FLOOR, floorHalf=28.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Knee up, extend, paw back",
    ),
    "straight_leg_bounds": dict(
        type=A_REPETITION, poses=straight_leg_bound_poses(), handBend=0.0,
        seq=[[0, 1, 180, EASE_OUT_CUBIC, "BOUND"], [1, 2, 200, EASE_IN_OUT_SINE, "BOUND"],
             [2, 3, 180, EASE_OUT_CUBIC, "BOUND"], [3, 0, 200, EASE_IN_OUT_SINE, "BOUND"]], loop=True,
        cam=[6.0, 50.0, 0.7], props=PROP_FLOOR, floorHalf=30.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Legs long, light contacts",
    ),
    "quick_feet": dict(
        type=A_REPETITION, poses=quick_feet_poses(), handBend=20.0,
        seq=[[0, 1, 130, EASE_IN_OUT_SINE, "QUICK"], [1, 0, 130, EASE_IN_OUT_SINE, "QUICK"]], loop=True,
        cam=[6.0, 54.0, 0.74], props=PROP_FLOOR, floorHalf=26.0,
        highlight=PART_SHIN_N | PART_SHIN_F, cue="Tiny fast steps on toes",
    ),
    "strides": dict(
        type=A_REPETITION, poses=stride_poses(), handBend=10.0,
        seq=[[0, 1, 160, EASE_IN_OUT_SINE, "STRIDE"], [1, 2, 180, EASE_IN_OUT_SINE, "STRIDE"],
             [2, 3, 160, EASE_IN_OUT_SINE, "STRIDE"], [3, 0, 180, EASE_IN_OUT_SINE, "STRIDE"]], loop=True,
        cam=[2.0, 52.0, 0.72], props=PROP_FLOOR, floorHalf=30.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Relaxed, fast, tall",
    ),
    # ---- Core -----------------------------------------------------------
    "plank": dict(
        type=A_HOLD, poses=plank_poses(), handBend=0.0,
        seq=[[0, 1, 1500, EASE_IN_OUT_SINE, "LIFT"]], loop=False, holdLabel="HOLD",
        cam=[-6.0, 18.0, 0.86], props=PROP_FLOOR, floorHalf=48.0,
        highlight=PART_TORSO, cue="Body in one straight line",
    ),
    "dead_bug": dict(
        type=A_REPETITION, poses=dead_bug_poses(), handBend=0.0,
        seq=[[0, 1, 1500, EASE_IN_OUT_SINE, "REACH"], [1, 0, 1300, EASE_IN_OUT_SINE, "RETURN"],
             [0, 2, 1500, EASE_IN_OUT_SINE, "REACH"], [2, 0, 1300, EASE_IN_OUT_SINE, "RETURN"]], loop=True,
        cam=[2.0, 18.0, 0.92], props=PROP_FLOOR, floorHalf=46.0,
        highlight=PART_TORSO, cue="Low back stays down",
    ),
    "hollow_hold": dict(
        type=A_HOLD, poses=hollow_hold_poses(), handBend=0.0,
        seq=[[0, 1, 1800, EASE_IN_OUT_SINE, "CURL UP"]], loop=False, holdLabel="HOLD",
        cam=[0.0, 14.0, 0.88], props=PROP_FLOOR, floorHalf=50.0,
        highlight=PART_TORSO, cue="Low back pressed down",
    ),
    "reverse_crunch": dict(
        type=A_REPETITION, poses=reverse_crunch_poses(), handBend=0.0,
        seq=[[0, 1, 1500, EASE_IN_OUT_SINE, "CURL"], [1, 0, 2200, EASE_IN_OUT_SINE, "LOWER"]], loop=True,
        cam=[2.0, 18.0, 0.95], props=PROP_FLOOR, floorHalf=44.0,
        highlight=PART_TORSO, cue="Curl hips up, lower slow",
    ),
    "side_plank": dict(
        type=A_HOLD, view=VIEW_BUST, legs=True, poses=side_plank_poses(), pivot=side_plank_pivot(),
        seq=[[0, 1, 1800, EASE_IN_OUT_SINE, "LIFT"]], loop=False, holdLabel="HOLD",
        cam=[40.0, -34.0, 0.69], props=PROP_FLOOR, floorHalf=56.0,
        highlight=0, cue="Hips high, body in line",
    ),
    # ---- Desk Break -----------------------------------------------------
    "chin_tuck": dict(
        type=A_REPETITION, poses=chin_tuck_poses(), handBend=-10.0, parts=UPPER_BODY,
        seq=[[0, 1, 1200, EASE_IN_OUT_SINE, "TUCK"], [1, 1, 1500, EASE_LINEAR, "HOLD"],
             [1, 0, 1200, EASE_IN_OUT_SINE, "RELEASE"]], loop=True,
        cam=[6.0, 56.0, 1.8], props=0, highlight=PART_HEAD, cue="Chin back, eyes level", clip=[-120, -130, 240, 175],
        arrows=[[ARROW_LINE, 16.0, 66.0, 9.0, 66.0, 0]],
    ),
    "back_extension": dict(
        type=A_REPETITION, poses=back_extension_poses(), handBend=20.0,
        seq=[[0, 1, 1800, EASE_IN_OUT_SINE, "LEAN BACK"], [1, 0, 1800, EASE_IN_OUT_SINE, "RETURN"]], loop=True,
        cam=[0.0, 52.0, 0.74], props=PROP_FLOOR, floorHalf=26.0,
        highlight=PART_TORSO, cue="Hips forward, lift chest",
    ),
    "wrist_stretch": dict(
        type=A_HOLD, poses=wrist_stretch_poses(), handBend=70.0, parts=UPPER_BODY,
        seq=[[0, 1, 1800, EASE_IN_OUT_SINE, "PULL"]], loop=False, holdLabel="HOLD",
        cam=[12.0, 76.0, 1.5], props=0, highlight=PART_ARM_N, cue="Fingers back, arm long", clip=[-130, -130, 260, 150],
    ),
    # ---- Hip Opener -----------------------------------------------------
    "pigeon": dict(
        type=A_HOLD, poses=pigeon_poses(), handBend=0.0,
        seq=[[0, 1, 2500, EASE_IN_OUT_SINE, "FOLD"]], loop=False, holdLabel="SINK",
        cam=[0.0, 20.0, 0.9], props=PROP_FLOOR, floorHalf=48.0,
        highlight=PART_THIGH_N, cue="Square hips, fold forward",
    ),
    "frog": dict(
        type=A_REPETITION, poses=frog_poses(), handBend=0.0,
        seq=[[i, i + 1, 500, EASE_LINEAR, "ROCK BACK"] for i in range(FROG_STEPS - 1)]
            + [[FROG_STEPS - 1 - i, FROG_STEPS - 2 - i, 500, EASE_LINEAR, "FORWARD"] for i in range(FROG_STEPS - 1)],
        loop=True, cam=[2.0, 18.0, 0.95], props=PROP_FLOOR, floorHalf=44.0,
        highlight=PART_THIGH_N | PART_THIGH_F, cue="Knees wide, rock hips back",
    ),
}

# Which content exercises use which animation (ExerciseLibrary ids).
EXERCISE_ANIM = {"calf_stretch": "calf_stretch", "cat_cow": "cat_cow", "ankle_pumps": "ankle_pumps"}


# ---------------------------------------------------------------------------
# Sampling (mirrors PoseSampler.mc)
# ---------------------------------------------------------------------------
def cycle_ms(a):
    return sum(s[2] for s in a["seq"])


def sample(a, t_ms, reduced=False):
    """Return (pose, segmentIndex, segmentPermille, reps)."""
    seq = a["seq"]
    total = cycle_ms(a)
    reps = 0
    if a["loop"]:
        reps = int(t_ms // total)
        t = t_ms % total
    else:
        t = min(t_ms, total)
    acc = 0
    for i, s in enumerate(seq):
        if t < acc + s[2] or i == len(seq) - 1:
            local = min(1.0, (t - acc) / s[2]) if s[2] > 0 else 1.0
            k = ease(s[3], local)
            if reduced:          # reduced motion: snap to the segment's target pose
                k = 1.0
            p0, p1 = a["poses"][s[0]], a["poses"][s[1]]
            return [p0[q] + (p1[q] - p0[q]) * k for q in range(POSE_LEN)], i, int(local * 1000), reps
        acc += s[2]
    return a["poses"][seq[-1][1]], len(seq) - 1, 1000, reps


# ---------------------------------------------------------------------------
# Validation: plausibility checks on every authored pose and sampled frames
# ---------------------------------------------------------------------------
def rel_angle(a, b):
    d = (b - a + 180) % 360 - 180
    return d


def validate():
    problems = []
    for name, a in ANIMS.items():
        if a.get("view") == VIEW_BUST:
            for p in a["poses"]:
                if abs(p[0]) > 40 or not (-2 <= p[1] <= 6) or not (-2 <= p[2] <= 6) \
                        or abs(rel_angle(p[3], p[4])) > 150 or abs(rel_angle(p[5], p[6])) > 150:
                    problems.append("%s: bust pose out of range %s" % (name, p[:3]))
            if a.get("legs"):
                for t in range(0, cycle_ms(a) + 1, 20):
                    p = sample(a, t)[0]
                    for side in (-1, 1):
                        abd, bend = (p[8], p[9]) if side < 0 else (p[10], p[11])
                        if not (-30 <= abd <= 50) or not (0 <= bend <= 90):
                            problems.append("%s: front leg out of range (%.1f, %.1f)" % (name, abd, bend))
                        sole = front_leg(p, side)[3][1] - FL_SHOE_W1
                        if abs(p[F_ROLL]) > 0.01:
                            sole = FL_FLOOR      # rolled: checked on the whole outline below
                        if sole < FL_FLOOR - 0.6:
                            problems.append("%s: shoe %.1f below the floor at %d ms" % (name, FL_FLOOR - sole, t))
                    if abs(p[F_ROLL]) > 0.01:
                        pv = a.get("pivot", (0.0, FL_FLOOR))
                        c, sn = math.cos(d2r(p[F_ROLL])), math.sin(d2r(p[F_ROLL]))
                        low = 1e9
                        for _key, kind, data in front_shapes(p, legs=True):
                            if kind == "poly":
                                pts = [(x, y, 0.0) for x, y in data]
                            elif kind == "circle" and data:
                                pts = [(data[0], data[1], data[2])]
                            else:
                                continue
                            for x, y, r in pts:
                                low = min(low, pv[1] + (x - pv[0]) * sn + (y - pv[1]) * c - r)
                        if low < FL_FLOOR - 0.9:
                            problems.append("%s: rolled figure %.1f below the floor at %d ms" % (name, FL_FLOOR - low, t))
            continue
        frames = [sample(a, t)[0] for t in range(0, cycle_ms(a) + 1, 50)] + a["poses"]
        for p in frames:
            j = fk(p)
            # nothing below the floor (allow 0.6 units for rounding / soft contact)
            for idx in (J_TOE_N, J_HEEL_N, J_TOE_F, J_HEEL_F, J_WRIST_N, J_WRIST_F, J_KNEE_N, J_KNEE_F):
                if j[idx][1] < -0.6:
                    problems.append("%s: joint %d below floor (%.1f)" % (name, idx, j[idx][1]))
            # knees and elbows only bend one way, within anatomical range
            for th, sh in ((P_THN, P_SHN), (P_THF, P_SHF)):
                flex = rel_angle(p[th], p[sh])          # knee flexion: shin rotates CW from thigh
                if not (-170 <= flex <= 2):
                    problems.append("%s: knee flexion out of range (%.1f)" % (name, flex))
            for ua, fa in ((P_UAN, P_FAN), (P_UAF, P_FAF)):
                e = abs(rel_angle(p[ua], p[fa]))
                if e > 150:
                    problems.append("%s: elbow out of range (%.1f)" % (name, e))
            # ankle: dorsiflexion (+) / plantarflexion (-) relative to standing neutral
            for sh, ft in ((P_SHN, P_FTN), (P_SHF, P_FTF)):
                dors = rel_angle(p[sh], p[ft]) - NEUTRAL_ANKLE
                if not (-56 <= dors <= 35):
                    problems.append("%s: ankle %+.1f deg outside -56..+35" % (name, dors))
        # body outline (not just joints) must not sink into the floor
        camy, scale = a["cam"][1], a["cam"][2]
        floor_y = camy * scale                 # screen y of the floor for box (0, 0)
        for t in range(0, cycle_ms(a) + 1, 100):
            ops, _ = render(a, t, (0.0, 0.0))
            deepest = 0.0
            for op in ops:
                if op[0] == "poly":
                    deepest = max(deepest, max(q[1] for q in op[2]) - floor_y)
                elif op[0] == "circle":
                    deepest = max(deepest, op[3] + op[4] - floor_y)
            if deepest > 0.9 * scale:
                problems.append("%s: body outline %.1f units below the floor at %d ms" % (name, deepest / scale, t))
        if name == "calf_stretch":
            j = fk(a["poses"][1])
            if abs(j[J_HEEL_N][1]) > 0.8:
                problems.append("calf_stretch: rear heel not on the floor (%.2f)" % j[J_HEEL_N][1])
            for w in (J_WRIST_N, J_WRIST_F):
                if abs(j[w][0] - a["wallX"]) > 3.0:
                    problems.append("calf_stretch: hand not at the wall (%.1f)" % j[w][0])
        if name == "cat_cow":
            for p in a["poses"]:
                j = fk(p)
                if abs(j[J_WRIST_N][0] - j[J_SHOULDER][0]) > 3:
                    problems.append("cat_cow: wrist not under shoulder")
                if abs(j[J_KNEE_N][0] - j[J_HIP][0]) > 1:
                    problems.append("cat_cow: knee not under hip")
    return sorted(set(problems))


# ---------------------------------------------------------------------------
# Drawing (mirrors FigureRenderer.mc). Output: draw ops in 390-px screen units.
# ---------------------------------------------------------------------------
SOFT, FAR, GREEN, TRACK, PROP = "#C9CEC9", "#6E7570", "#4FC97A", "#26302A", "#3A423D"
# "Anatomy X-Ray" figure style (settings "X-ray figure"; FigureRenderer.X_*)
XRAY = False   # settings "X-ray figure" (off by default: natural figure)
X_BODY, X_RIM, X_FAR_BODY, X_FAR_RIM = "#1A1F24", "#8FA3B0", "#111418", "#4E5A63"
X_RED, X_SCENE = "#E5484D", "#2A3138"


def xray_ops(ops, groups):
    """Restyle classic ops: per group a rim pass (outline / bigger circle)
    then a fill pass; green highlight -> red; props and arrows recoloured."""
    out = []
    for kind, a, b in groups:
        part = ops[a:b]
        if kind == "plain":
            for op in part:
                op = list(op)
                if op[0] in ("clip", "unclip"):
                    pass
                elif op[0] == "line":
                    op[1] = X_SCENE
                elif op[1] == GREEN:
                    op[1] = X_RED
                out.append(op)
            continue
        far = kind == "far"
        rim = X_FAR_RIM if far else X_RIM
        body = X_FAR_BODY if far else X_BODY
        for op in part:
            if op[0] == "poly":
                out.append(["outline", rim, 2, op[2]])
            elif op[0] == "circle":
                out.append(["circle", rim, op[2], op[3], op[4] + 1.0])
        for op in part:
            col = X_RED if op[1] == GREEN else body
            if op[0] == "poly":
                out.append(["poly", col, op[2]])
            elif op[0] == "circle":
                out.append(["circle", col, op[2], op[3], op[4]])
    return out

# ---- Anatomical profiles ---------------------------------------------------
# Half-widths (figure units) sampled at PROFILE_T along each segment, given
# separately for the segment's LEFT normal and RIGHT normal (figure space,
# before mirroring). For limbs pointing down (standing), left = front;
# for the torso and neck (pointing up), left = back.
PROFILE_T = [0.0, 0.25, 0.5, 0.75, 1.0]
THIGH_L, THIGH_R = [4.0, 4.4, 4.1, 3.3, 2.8], [4.8, 4.3, 3.8, 3.1, 2.8]   # quads / hamstrings + glute
SHIN_L, SHIN_R = [2.8, 2.9, 2.6, 2.1, 1.8], [3.0, 4.0, 3.4, 2.3, 1.8]     # tibia / calf bulge
UARM_L, UARM_R = [2.3, 2.5, 2.4, 2.0, 1.8], [2.5, 2.7, 2.4, 2.0, 1.8]     # biceps / triceps
FARM_L, FARM_R = [1.8, 2.1, 1.9, 1.6, 1.3], [1.9, 2.2, 1.8, 1.5, 1.3]
HAND_L, HAND_R = [1.3, 1.7, 1.7, 1.3, 0.7], [1.3, 1.6, 1.5, 1.2, 0.7]
NECK_L, NECK_R = [2.3, 2.2, 2.1, 2.1, 2.1], [2.0, 1.9, 1.9, 2.0, 2.0]     # nape / throat
HAND_LEN = 5.0
# Torso along the spine curve, 7 samples hip -> shoulder: back (glute, lumbar
# curve, shoulder blade) and front (belly, chest).
TORSO_N = 6
TORSO_BACK = [5.6, 5.0, 4.3, 4.5, 5.1, 5.3, 4.4]
TORSO_FRONT = [4.4, 5.0, 5.1, 4.9, 5.5, 5.3, 4.0]
HEAD_DRAW_R, JAW_R = 6.0, 3.8
# Foot outline in the foot frame (x along ankle -> toe), from a flat standing
# foot: heel, arch, ball, toes, instep. Built from world points by rotating
# by -FLAT_FOOT so that rotating by the foot angle reproduces them.
_FOOT_WORLD = [(-1.4, 1.0), (-2.6, -1.6), (-2.3, -3.5), (-1.0, -4.0), (3.0, -3.6), (6.2, -4.0),
               (8.6, -3.9), (9.4, -3.2), (8.5, -2.6), (4.6, -1.3), (1.6, 0.9)]
FOOT_OUTLINE = [(round(x * math.cos(d2r(-FLAT_FOOT)) - y * math.sin(d2r(-FLAT_FOOT)), 2),
                 round(x * math.sin(d2r(-FLAT_FOOT)) + y * math.cos(d2r(-FLAT_FOOT)), 2)) for x, y in _FOOT_WORLD]


class Ops:
    def __init__(self):
        self.ops = []

    def add(self, *op):
        self.ops.append(list(op))


# ---------------------------------------------------------------------------
# Front view (bust): head, neck, trapezius, shoulders, upper arms, chest.
# Pose vector reuse: [0] head tilt (deg, + = toward the screen left),
# [1] left shoulder lift, [2] right shoulder lift (figure units).
# Same numbers as FigureRenderer.drawBust in Monkey C.
# ---------------------------------------------------------------------------
# Front figure, hip up, built like the side figure: tapered limb segments with
# rounded joints, a torso that narrows to the waist, neck, skull and jaw.
# Units match the side skeleton (torso 30, upper arm 16, forearm 15).
# Pose reuse: [0] head tilt (deg, + = toward screen left), [1] left / [2] right
# shoulder lift. 3/4 view: the figure's right side (x > 0) is foreshortened
# and drawn darker. FigureRenderer.drawFront mirrors this line for line.
F_GAP = 0.7                       # outline width around arms in front of the torso
F_TORSO_Y = [0.0, 5.0, 10.0, 15.0, 20.0, 25.0, 29.0]
F_TORSO_W = [7.4, 6.9, 6.5, 6.8, 7.9, 8.9, 9.0]
F_TORSO_LIFT = [0.0, 0.0, 0.0, 0.0, 0.2, 0.6, 1.0]


def f_proj(x, y):
    return (x * (F_FAR_K if x > 0 else F_NEAR_K), y)


def f_rot(x, y, deg, py):
    c, sn = math.cos(d2r(deg)), math.sin(d2r(deg))
    return (x * c - (y - py) * sn, py + x * sn + (y - py) * c)


def f_capsule(ax, ay, bx, by, w0, w1):
    dx, dy = bx - ax, by - ay
    ln = math.hypot(dx, dy) or 1.0
    nx, ny = -dy / ln, dx / ln
    poly = [(ax + nx * w0, ay + ny * w0), (bx + nx * w1, by + ny * w1),
            (bx - nx * w1, by - ny * w1), (ax - nx * w0, ay - ny * w0)]
    return poly, [(ax, ay, w0), (bx, by, w1)]


def front_shapes(p, legs=False):
    """[(colour_key, kind, data)] in figure units after 3/4 projection.
    colour_key: 'far', 'body' (part 1), 'neck' (part 2), 'head',
    'thighN' (part 16, near thigh) and 'legN' with legs."""
    tilt, ll, lr = p[0], p[1], p[2]
    shrug = 0.8 * max(ll, lr)
    out = []
    if legs:
        for side in (1, -1):
            k, rk = fl_k(side)
            for part, ax, ay, bx, by, w0, w1, _ends in front_leg_capsules(p, side):
                key = "far" if side > 0 else ("thighN" if part in ("thigh", "shorts") else "legN")
                poly, caps = f_capsule(ax, ay, bx, by, w0, w1)
                out.append((key, "poly", [(q[0] * k, q[1]) for q in poly]))
                for cx_, cy_, r in caps:
                    out.append((key, "circle", (cx_ * k, cy_, r * rk)))
        out.append(("body", "poly", [f_proj(*q) for q in FL_PELVIS]))

    def add_capsule(key, ax, ay, bx, by, w0, w1):
        poly, caps = f_capsule(ax, ay, bx, by, w0, w1)
        out.append((key, "poly", [f_proj(*q) for q in poly]))
        for cx_, cy_, r in caps:
            out.append((key, "circle", f_proj(cx_, cy_) + (r * (F_FAR_K + 0.2 if cx_ > 0 else 1.0),)))

    def arm(side, lift, ua, fa, key, outline=False):
        shx, shy = side * 11.4, 27.5 + lift
        ex, ey = shx + F_UARM * math.cos(d2r(ua)), shy + F_UARM * math.sin(d2r(ua))
        wx, wy = ex + F_FARM * math.cos(d2r(fa)), ey + F_FARM * math.sin(d2r(fa))
        hx, hy = wx + F_HAND * math.cos(d2r(fa)), wy + F_HAND * math.sin(d2r(fa))
        if outline:
            # thin black gap so an arm in front of the torso stays readable
            g = F_GAP
            add_capsule("gap", wx, wy, hx, hy, 1.5 + g, 0.8 + g)
            add_capsule("gap", ex, ey, wx, wy, 2.0 + g, 1.4 + g)
            add_capsule("gap", shx, shy, ex, ey, 2.6 + g, 1.9 + g)
        add_capsule(key, wx, wy, hx, hy, 1.5, 0.8)            # hand
        add_capsule(key, ex, ey, wx, wy, 2.0, 1.4)            # forearm
        add_capsule(key, shx, shy, ex, ey, 2.6, 1.9)          # upper arm
        c = f_proj(side * 10.6, 27.4 + lift)
        out.append((key, "circle", c + (3.4 * (F_FAR_K + 0.2 if side > 0 else 1.0),)))   # deltoid

    r_front = p[7] > 0.5
    if not r_front:
        arm(1, lr, p[5], p[6], "far")
    # torso: waist to shoulders, then trapezius up to the neck
    left = [(-F_TORSO_W[i], F_TORSO_Y[i] + F_TORSO_LIFT[i] * ll) for i in range(len(F_TORSO_Y))]
    left += [(-9.0, 31.4 + ll), (-5.6, 32.6 + 0.6 * shrug), (-2.5, 33.4 + shrug)]
    right = [(-x, y) for x, y in left]
    right = [(x, y + (F_TORSO_LIFT[i] * (lr - ll) if i < len(F_TORSO_Y) else (lr - ll if i == len(F_TORSO_Y) else 0)))
             for i, (x, y) in enumerate(right)]
    out.append(("body", "poly", [f_proj(*q) for q in left + list(reversed(right))]))
    # trapezius (highlight overlay)
    for side, lift in ((-1, ll), (1, lr)):
        trap = [(side * 2.5, 33.4 + shrug), (side * 5.6, 32.6 + 0.6 * shrug), (side * 9.0, 31.4 + lift),
                (side * 9.4, 29.0 + lift), (side * 5.0, 30.0 + 0.6 * shrug), (side * 2.2, 30.6 + shrug)]
        out.append(("trap", "poly", [f_proj(*q) for q in trap]))
    arms_at = len(out)
    arm(-1, ll, p[3], p[4], "body", outline=True)
    if r_front:
        arm(1, lr, p[5], p[6], "far", outline=True)
    arms = out[arms_at:]
    del out[arms_at:]
    # neck, skull, jaw, nose - rotate with the head tilt around the neck base
    py = 31.0 + shrug
    n0, n1 = f_rot(0.0, py, tilt, py), f_rot(0.0, py + 6.0, tilt, py)
    poly, caps = f_capsule(n0[0], n0[1], n1[0], n1[1], 2.4, 2.1)
    out.append(("neck", "poly", [f_proj(*q) for q in poly]))
    jaw = f_rot(-1.0, py + 8.2, tilt, py)
    skull = f_rot(0.0, py + 11.5, tilt, py)
    nose = f_rot(-5.4, py + 10.6, tilt, py)
    out.append(("head", "circle", f_proj(*jaw) + (3.9,)))
    out.append(("head", "circle", f_proj(*skull) + (6.0,)))
    out.append(("head", "circle", f_proj(*nose) + (1.2,)))
    # arms in front are their own silhouette, drawn last (X-ray: own rim)
    return out + [("arms", "mark", None)] + arms


def render_bust(a, t_ms, box, mirror, reduced):
    p, seg, permille, reps = sample(a, t_ms, reduced)
    camx, camy, scale = a["cam"]
    m = -1.0 if mirror else 1.0
    cx, cy = box

    def S0(pt):
        return (cx + m * (pt[0] - camx) * scale, cy - (pt[1] - camy) * scale)
    S = S0
    roll = p[F_ROLL]
    if abs(roll) > 0.01:
        # whole figure rolled about the pivot (projected figure units), e.g. side plank
        pvx, pvy = a.get("pivot", (0.0, FL_FLOOR))
        rc, rs = math.cos(d2r(roll)), math.sin(d2r(roll))

        def S(pt):
            dx, dy = pt[0] - pvx, pt[1] - pvy
            return S0((pvx + dx * rc - dy * rs, pvy + dx * rs + dy * rc))
    o = Ops()
    hl = a["highlight"]
    legs = a.get("legs", False)
    shapes = front_shapes(p, legs)
    if legs:
        fh = a.get("floorHalf", 40.0)
        x0, x1 = S0((camx - fh, FL_FLOOR)), S0((camx + fh, FL_FLOOR))
        o.add("line", X_SCENE if XRAY else PROP, 2, x0[0], x0[1], x1[0], x1[1])
    if not XRAY:
        if legs:
            natural_front_legs(o, a, p, S, m, scale)
        natural_bust(o, a, p, S, m, scale)
        shapes = []
    elif XRAY:
        # two silhouettes (body, then arms in front): rim pass, then fill pass
        cut = next(i for i, sh in enumerate(shapes) if sh[1] == "mark")
        groups = [shapes[:cut], shapes[cut + 1:]]
        for grp in groups:
            for pass_ in ("rim", "fill"):
                for key, kind, data in grp:
                    if key == "gap" or (key == "trap" and not hl & 2):
                        continue
                    red = (key == "trap") or (key == "neck" and hl & 2) or (key == "body" and hl & 1) \
                        or (key == "thighN" and hl & PART_THIGH_N)
                    fill = X_RED if red else X_BODY
                    if kind == "poly":
                        pts = [list(S(q)) for q in data]
                        if pass_ == "rim":
                            o.add("outline", X_RIM, 2, pts)
                        else:
                            o.add("poly", fill, pts)
                    else:
                        c = S((data[0], data[1]))
                        if pass_ == "rim":
                            o.add("circle", X_RIM, c[0], c[1], data[2] * scale + 1.0)
                        else:
                            o.add("circle", fill, c[0], c[1], data[2] * scale)
        shapes = []
    for key, kind, data in shapes:
        if kind == "mark":
            continue
        if key == "gap":
            col = "#000000"
        elif key == "far":
            col = SOFT                      # same tone as the near arm (front view)
        elif key == "trap":
            if not hl & 2:
                continue
            col = GREEN
        elif key == "neck":
            col = GREEN if hl & 2 else SOFT
        elif key == "body":
            col = GREEN if hl & 1 else SOFT
        elif key == "thighN":
            col = GREEN if hl & PART_THIGH_N else SOFT
        else:
            col = SOFT
        if XRAY:
            if key == "gap":
                continue
            fill = X_RED if col == GREEN else X_BODY
            if kind == "poly":
                o.add("outline", X_RIM, 2, [list(S(q)) for q in data])
                o.add("poly", fill, [list(S(q)) for q in data])
            else:
                c = S((data[0], data[1]))
                o.add("circle", X_RIM, c[0], c[1], data[2] * scale + 1.0)
                o.add("circle", fill, c[0], c[1], data[2] * scale)
            continue
        if kind == "poly":
            o.add("poly", col, [list(S(q)) for q in data])
        else:
            c = S((data[0], data[1]))
            o.add("circle", col, c[0], c[1], data[2] * scale)
    holding = (not a["loop"]) and t_ms >= cycle_ms(a)
    for ar in a.get("arrows", []):
        if not ((ar[-1] == ON_HOLD and holding) or (ar[-1] == seg and not holding)):
            continue
        c = S((ar[1], ar[2]))
        a0, a1 = ar[4], ar[5]
        if mirror:
            a0, a1 = 180 - a0, 180 - a1
        o.add("arrow_arc", X_RED if XRAY else GREEN, c[0], c[1], ar[3] * scale, a0, a1)
    label = a["seq"][seg][4]
    if a["type"] == A_HOLD and t_ms >= cycle_ms(a):
        label = a.get("holdLabel", "HOLD")
    return o.ops, dict(segment=seg, permille=permille, reps=reps, label=label)


# ---------------------------------------------------------------------------
# "Natural" figure style (default; FigureRenderer.drawNatural / drawBustNatural):
# a clothed, skin-toned figure with three-tone shading from one light (screen
# upper left), hair, shoes (bare feet in lower-leg close-ups), a contact
# shadow, and each exercise's target muscles drawn as their own shapes
# (MUSCLES below) instead of tinting whole segments. The "X-ray figure"
# setting switches back to the anatomy X-ray style.
# ---------------------------------------------------------------------------
# materials: [shadow, base, light], near then far side
N_SKIN = ["#8A5A3C", "#C2875F", "#E2AC84"]
N_SKIN_F = ["#4E3324", "#71503A", "#86624A"]
N_SHIRT = ["#1C4A5E", "#2E7391", "#4F9AB8"]
N_SHIRT_F = ["#11303D", "#1D4A5E", "#28607A"]
N_SHORTS = ["#1E2228", "#2E333B", "#474F5A"]
N_SHORTS_F = ["#121519", "#1C2025", "#272C33"]
N_SHOE = ["#8D959C", "#C9CFD4", "#EEF1F3"]
N_SHOE_F = ["#545A60", "#767D83", "#8E959B"]
N_MUSCLE = ["#8E2C28", "#C8463E", "#EE7A6C"]
N_MUSCLE_F = ["#5C1F1C", "#8A3530", "#A8473F"]
N_SOLE, N_HAIR, N_HAIR_HI, N_EYE = "#3B4046", "#2A1D16", "#4A3326", "#1A120D"
N_GROUND, N_FIBRE = "#171B1F", "#F6B2A8"
N_LIGHT = (-0.55, -0.83)          # light direction in screen space (from upper left)
N_INNER, N_BAND0, N_BAND1 = 0.2, 0.32, 0.78   # shade split / highlight band (fractions of width)
N_SLEEVE, N_SHORTS_LEN = 0.55, 0.62   # cloth coverage along upper arm / thigh
N_DETAIL_SCALE = 1.2              # px per figure unit from which ear and eye are drawn
# muscle belly profiles (5 samples between t0 and t1)
N_TAPER = [0.55, 0.95, 1.0, 0.8, 0.35]
N_SYM = [0.45, 0.9, 1.0, 0.9, 0.45]
N_ROOT = [1.0, 0.95, 0.8, 0.5, 0.2]
N_CHEST_B = [0.35, 0.7, 0.95, 1.0, 0.6]

# Target muscles (bit flags, :muscle in ExercisePoseData). _N / _F = near / far.
M_CALF_N, M_CALF_F, M_TIB_N = 1, 2, 4
M_QUAD_N, M_QUAD_F, M_HAM_N, M_HAM_F = 8, 16, 32, 64
M_GLUTE_N, M_GLUTE_F, M_HIPF_N, M_HIPF_F = 128, 256, 512, 1024
M_BACK, M_CHEST, M_SHLD_N, M_FOOT_N = 2048, 4096, 8192, 16384
M_ADD_N, M_ADD_F, M_NECK = 32768, 65536, 131072
M_ABS, M_FARM_N = 262144, 524288          # abdominals / obliques, near forearm (wrist flexors)
MUSCLES = {
    "calf_stretch": M_CALF_N, "cat_cow": M_BACK, "ankle_pumps": M_CALF_N | M_TIB_N,
    "heel_raises": M_CALF_N | M_CALF_F, "knee_bends": M_QUAD_N | M_CALF_N, "childs_pose": M_BACK,
    "legs_wall": M_HAM_N | M_CALF_N, "legs_chair": M_CALF_N, "supine_elev": M_CALF_N,
    "seated_march": M_HIPF_N | M_HIPF_F, "walk_cool": M_QUAD_N | M_CALF_N, "hamstring": M_HAM_N | M_HAM_F,
    "quad_stretch": M_QUAD_N, "hip_flexor": M_HIPF_N, "knee_chest": M_GLUTE_N, "hip_mobility": M_GLUTE_N,
    "transition": M_BACK, "neck_side": M_NECK, "shoulder_rolls": M_NECK, "ankle_circles": M_CALF_N | M_TIB_N,
    "ankle_mob": M_CALF_F, "thoracic_rot": M_CHEST | M_SHLD_N, "shoulder_mob": M_SHLD_N, "toe_curls": M_FOOT_N,
    "hip_9090": M_GLUTE_N | M_GLUTE_F, "worlds_greatest": M_HIPF_N | M_CHEST, "hip_circles": M_BACK,
    "knee_raise": M_HIPF_N | M_HIPF_F, "cross_body": M_SHLD_N, "chest_opener": M_CHEST, "thoracic_ext": M_CHEST,
    "reclined_butterfly": M_ADD_N | M_ADD_F, "supine_twist": M_BACK, "open_book": M_CHEST | M_SHLD_N,
    "supported_rest": 0, "relax": 0,
    "leg_swings": M_HAM_N | M_HIPF_N, "leg_swings_side": M_ADD_N | M_GLUTE_N, "high_knees": M_HIPF_N | M_HIPF_F, "butt_kicks": M_HAM_N | M_HAM_F,
    "reverse_lunge": M_QUAD_F | M_GLUTE_F, "ankle_bounce": M_CALF_N | M_CALF_F,
    "glute_bridge": M_GLUTE_N | M_GLUTE_F | M_HAM_N, "bird_dog": M_BACK | M_GLUTE_F,
    "slow_calf_raise": M_CALF_N | M_CALF_F, "single_leg_balance": M_CALF_F | M_GLUTE_F,
    "wall_sit": M_QUAD_N | M_QUAD_F, "seated_heel_toe": M_CALF_N | M_TIB_N, "seated_knee_hug": M_GLUTE_N,
    "a_skip": M_HIPF_N | M_HIPF_F | M_CALF_N, "b_skip": M_HAM_N | M_HAM_F | M_HIPF_N,
    "straight_leg_bounds": M_HAM_N | M_HAM_F | M_GLUTE_N, "quick_feet": M_CALF_N | M_CALF_F,
    "strides": M_QUAD_N | M_HAM_F | M_CALF_N,
    "plank": M_ABS, "dead_bug": M_ABS, "hollow_hold": M_ABS, "reverse_crunch": M_ABS, "side_plank": M_ABS,
    "chin_tuck": M_NECK, "back_extension": M_BACK, "wrist_stretch": M_FARM_N,
    "pigeon": M_GLUTE_N | M_HIPF_F, "frog": M_ADD_N | M_ADD_F,
}
for _k, _v in MUSCLES.items():
    ANIMS[_k]["muscle"] = _v


def n_width(prof, t):
    """Half-width of a profile at t (linear between PROFILE_T samples)."""
    n = len(PROFILE_T)
    for i in range(1, n):
        if t <= PROFILE_T[i] or i == n - 1:
            t0, t1 = PROFILE_T[i - 1], PROFILE_T[i]
            f = 0.0 if t1 == t0 else max(0.0, min(1.0, (t - t0) / (t1 - t0)))
            return prof[i - 1] + (prof[i] - prof[i - 1]) * f
    return prof[-1]


def natural_figure(o, a, p, j, S, m, scale):
    """Append natural-style figure ops to o. Mirrors FigureRenderer.drawNatural."""
    mus = a.get("muscle", 0)
    parts = a.get("parts", ALL_PARTS)
    hand_bend = a.get("handBend", 0.0)
    bare = parts != ALL_PARTS                       # lower-leg close-ups: bare feet

    def lit_left(nx, ny):
        # left normal (nx, ny) in figure space -> screen (m*nx, -ny)
        return m * nx * N_LIGHT[0] - ny * N_LIGHT[1] > 0

    def seg(pa, pb, left, right, mat, t0=0.0, t1=1.0, k=1.0, caps=True):
        dx, dy = pb[0] - pa[0], pb[1] - pa[1]
        ln = math.hypot(dx, dy)
        if ln < 0.001:
            return
        nx, ny = -dy / ln, dx / ln
        ll = lit_left(nx, ny)
        sg = 1.0 if ll else -1.0                     # sign of the lit normal
        lit_w = left if ll else right
        dark_w = right if ll else left
        cs, lit, dark, inner, b0, b1 = [], [], [], [], [], []
        for t in PROFILE_T:
            tt = t0 + (t1 - t0) * t
            cx_, cy_ = pa[0] + dx * tt, pa[1] + dy * tt
            wl, wd = n_width(lit_w, tt) * k, n_width(dark_w, tt) * k
            cs.append((cx_, cy_, wl, wd))
            lit.append(S((cx_ + sg * nx * wl, cy_ + sg * ny * wl)))
            dark.append(S((cx_ - sg * nx * wd, cy_ - sg * ny * wd)))
            inner.append(S((cx_ - sg * nx * wd * N_INNER, cy_ - sg * ny * wd * N_INNER)))
            b0.append(S((cx_ + sg * nx * wl * N_BAND0, cy_ + sg * ny * wl * N_BAND0)))
            b1.append(S((cx_ + sg * nx * wl * N_BAND1, cy_ + sg * ny * wl * N_BAND1)))
        if caps:
            for (cx_, cy_, wl, wd) in (cs[0], cs[-1]):
                r = (wl + wd) / 2
                off = (wl - wd) / 2
                C = S((cx_ + sg * nx * off, cy_ + sg * ny * off))
                o.add("circle", mat[0], C[0], C[1], r * scale)
                C2 = S((cx_ + sg * nx * (off + r * 0.3), cy_ + sg * ny * (off + r * 0.3)))
                o.add("circle", mat[1], C2[0], C2[1], r * 0.7 * scale)
        o.add("poly", mat[0], [list(q) for q in lit + dark[::-1]])
        o.add("poly", mat[1], [list(q) for q in lit + inner[::-1]])
        o.add("poly", mat[2], [list(q) for q in b1 + b0[::-1]])

    def belly(pa, pb, left, right, side, t0, t1, bulge, mat):
        """Muscle belly along a segment: side +1 = left normal, -1 = right,
        0 = centred across the axis. Base tone plus a highlight line."""
        dx, dy = pb[0] - pa[0], pb[1] - pa[1]
        ln = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / ln, dx / ln
        outer, innr, hi = [], [], []
        for i in range(5):
            t = t0 + (t1 - t0) * i / 4
            b = bulge[i]
            cx_, cy_ = pa[0] + dx * t, pa[1] + dy * t
            if side == 0:
                wo, wi, wh = n_width(left, t) * 0.55 * b, -n_width(right, t) * 0.55 * b, n_width(left, t) * 0.3 * b
            else:
                w = n_width(left if side > 0 else right, t)
                wo, wi, wh = side * w * 0.96, side * w * (1.0 - 0.85 * b), side * w * (0.9 - 0.3 * b)
            outer.append(S((cx_ + nx * wo, cy_ + ny * wo)))
            innr.append(S((cx_ + nx * wi, cy_ + ny * wi)))
            hi.append(S((cx_ + nx * wh, cy_ + ny * wh)))
        o.add("poly", mat[1], [list(q) for q in outer + innr[::-1]])
        o.add("polyline", mat[2], 1, [list(q) for q in hi[1:4]])

    def foot(an, ft, mat, sole):
        ax, ay = j[an]
        fx, fy = math.cos(d2r(ft)), math.sin(d2r(ft))
        pts = [S((ax + lx * fx - ly * fy, ay + lx * fy + ly * fx)) for lx, ly in FOOT_OUTLINE]
        o.add("poly", mat[1], [list(q) for q in pts])
        # sole: heel -> toe tip along the bottom of the outline (points 1..7)
        o.add("polyline", sole, 2, [list(pts[i]) for i in range(1, 8)])
        # top highlight along the instep (points 8..10)
        o.add("polyline", mat[2], 1, [list(pts[i]) for i in (8, 9, 10)])
        return pts

    def leg(kn, an, hn, ft, pth, psh, pft, near):
        skin = N_SKIN if near else N_SKIN_F
        mm_ = N_MUSCLE if near else N_MUSCLE_F
        bits = (lambda nb, fb: mus & (nb if near else fb))
        if parts & psh:
            seg(j[kn], j[an], SHIN_L, SHIN_R, skin)
            if bits(M_TIB_N, 0):
                belly(j[kn], j[an], SHIN_L, SHIN_R, 1, 0.08, 0.7, N_SYM, mm_)
            if bits(M_CALF_N, M_CALF_F):
                belly(j[kn], j[an], SHIN_L, SHIN_R, -1, 0.06, 0.66, N_TAPER, mm_)
                # Achilles tendon: calf belly to the heel
                dx, dy = j[an][0] - j[kn][0], j[an][1] - j[kn][1]
                ln = math.hypot(dx, dy) or 1.0
                nx, ny = -dy / ln, dx / ln
                w = n_width(SHIN_R, 0.66) * 0.75
                T0 = S((j[kn][0] + dx * 0.66 - nx * w, j[kn][1] + dy * 0.66 - ny * w))
                T1 = S((j[hn][0] + 0.4 * dx / ln, j[hn][1] + 0.4 * dy / ln))
                o.add("line", N_FIBRE if near else mm_[2], 1, T0[0], T0[1], T1[0], T1[1])
        if parts & pth:
            seg(j[J_HIP], j[kn], THIGH_L, THIGH_R, skin, N_SHORTS_LEN, 1.0, caps=True)
            seg(j[J_HIP], j[kn], THIGH_L, THIGH_R, N_SHORTS if near else N_SHORTS_F, 0.0, N_SHORTS_LEN, 1.06, caps=False)
            if bits(M_QUAD_N, M_QUAD_F):
                belly(j[J_HIP], j[kn], THIGH_L, THIGH_R, 1, 0.08, 0.9, N_SYM, mm_)
            if bits(M_HAM_N, M_HAM_F):
                belly(j[J_HIP], j[kn], THIGH_L, THIGH_R, -1, 0.1, 0.88, N_SYM, mm_)
            if bits(M_ADD_N, M_ADD_F):
                belly(j[J_HIP], j[kn], THIGH_L, THIGH_R, 0, 0.1, 0.85, N_SYM, mm_)
            if bits(M_GLUTE_N, M_GLUTE_F):
                belly(j[J_HIP], j[kn], THIGH_L, THIGH_R, -1, 0.0, 0.4, N_ROOT, mm_)
            if bits(M_HIPF_N, M_HIPF_F):
                belly(j[J_HIP], j[kn], THIGH_L, THIGH_R, 1, 0.0, 0.45, N_ROOT, mm_)
        if parts & pft:
            if bare:
                pts = foot(an, ft, skin, skin[0])
            else:
                pts = foot(an, ft, N_SHOE if near else N_SHOE_F, N_SOLE)
            if bits(M_FOOT_N, 0):
                # arch muscles: the sole between heel and ball, pulled toward the instep
                c = ((pts[3][0] + pts[9][0]) / 2, (pts[3][1] + pts[9][1]) / 2)
                arch = [pts[i] for i in range(2, 7)]
                inner = [(q[0] + (c[0] - q[0]) * 0.45, q[1] + (c[1] - q[1]) * 0.45) for q in arch]
                o.add("poly", mm_[1], [list(q) for q in arch + inner[::-1]])
                o.add("polyline", mm_[2], 1, [list(q) for q in inner[1:4]])

    def arm(el, wr, fa, part, near):
        if not parts & part:
            return
        skin = N_SKIN if near else N_SKIN_F
        ha = d2r(fa + hand_bend)
        tip = (j[wr][0] + HAND_LEN * math.cos(ha), j[wr][1] + HAND_LEN * math.sin(ha))
        seg(j[wr], tip, HAND_L, HAND_R, skin, caps=False)
        seg(j[el], j[wr], FARM_L, FARM_R, skin)
        seg(j[J_SHOULDER], j[el], UARM_L, UARM_R, skin)
        seg(j[J_SHOULDER], j[el], UARM_L, UARM_R, N_SHIRT if near else N_SHIRT_F, 0.0, N_SLEEVE, 1.12, caps=False)
        if near and mus & M_SHLD_N:
            belly(j[J_SHOULDER], j[el], UARM_L, UARM_R, 0, 0.0, 0.45, N_ROOT, N_MUSCLE)
        if near and mus & M_FARM_N:
            belly(j[el], j[wr], FARM_L, FARM_R, 0, 0.05, 0.6, N_ROOT, N_MUSCLE)

    # contact shadows under the feet that touch the floor (not in close-ups)
    if a["props"] & PROP_FLOOR and not bare:
        for hn, tn in ((J_HEEL_F, J_TOE_F), (J_HEEL_N, J_TOE_N)):
            if min(j[hn][1], j[tn][1]) < 1.5:
                c0, c1 = S((j[hn][0], 0.0)), S((j[tn][0], 0.0))
                o.add("ellipse", N_GROUND, (c0[0] + c1[0]) / 2, c0[1] + 0.6 * scale,
                      abs(c1[0] - c0[0]) / 2 + 2.0 * scale, 1.4 * scale)

    # far side
    arm(J_ELBOW_F, J_WRIST_F, p[P_FAF], PART_ARM_F, False)
    leg(J_KNEE_F, J_ANKLE_F, J_HEEL_F, p[P_FTF], PART_THIGH_F, PART_SHIN_F, PART_FOOT_F, False)

    # torso: shirt along the spine curve with the waistband in shorts colour
    if parts & PART_TORSO:
        hip, sh, ctl = j[J_HIP], j[J_SHOULDER], j[J_SPINE_C]
        qx, qy = 2 * ctl[0] - (hip[0] + sh[0]) / 2, 2 * ctl[1] - (hip[1] + sh[1]) / 2
        back, front, mid, band0, band1, frame = [], [], [], [], [], []
        ll = None
        for i in range(TORSO_N + 1):
            t = i / TORSO_N
            u = 1 - t
            px_ = u * u * hip[0] + 2 * u * t * qx + t * t * sh[0]
            py_ = u * u * hip[1] + 2 * u * t * qy + t * t * sh[1]
            tx = 2 * u * (qx - hip[0]) + 2 * t * (sh[0] - qx)
            ty = 2 * u * (qy - hip[1]) + 2 * t * (sh[1] - qy)
            ln = math.hypot(tx, ty) or 1.0
            nx, ny = -ty / ln, tx / ln              # left normal = back
            frame.append((px_, py_, nx, ny))
            if ll is None:
                ll = lit_left(nx, ny)
            wb, wf = TORSO_BACK[i], TORSO_FRONT[i]
            lw, dw, sg = (wb, wf, 1.0) if ll else (wf, wb, -1.0)
            back.append(list(S((px_ + nx * wb, py_ + ny * wb))))
            front.append(list(S((px_ - nx * wf, py_ - ny * wf))))
            mid.append(list(S((px_ - sg * nx * dw * N_INNER, py_ - sg * ny * dw * N_INNER))))
            band0.append(list(S((px_ + sg * nx * lw * N_BAND0, py_ + sg * ny * lw * N_BAND0))))
            band1.append(list(S((px_ + sg * nx * lw * N_BAND1, py_ + sg * ny * lw * N_BAND1))))
        lit = back if ll else front
        shirt = N_SHIRT
        for i, pt in ((0, hip), (TORSO_N, sh)):
            r = (TORSO_BACK[i] + TORSO_FRONT[i]) / 2
            o.add("circle", N_SHORTS[0] if i == 0 else shirt[0], *S(pt), r * scale)
        o.add("poly", shirt[0], back + front[::-1])
        o.add("poly", shirt[1], lit + mid[::-1])
        o.add("poly", shirt[2], band1 + band0[::-1])
        # waistband / shorts over the pelvis: first third of the curve
        nw = 2                                        # samples 0..2 cover t <= 1/3
        o.add("poly", N_SHORTS[1], back[:nw + 1] + front[:nw + 1][::-1])
        o.add("line", N_SHORTS[2], 1, back[nw][0], back[nw][1], front[nw][0], front[nw][1])
        # back muscles (erector spinae / lats) along the back, chest along the front
        for flag, sgn, i0, prof, bulge in ((M_BACK, 1, 1, TORSO_BACK, N_SYM), (M_CHEST, -1, 2, TORSO_FRONT, N_CHEST_B),
                                           (M_ABS, -1, 1, TORSO_FRONT, N_SYM)):
            if not mus & flag:
                continue
            outer, innr, hi = [], [], []
            for k in range(5):
                px_, py_, nx, ny = frame[i0 + k]
                w, b = prof[i0 + k], bulge[k]
                for lst, f in ((outer, 0.92), (innr, 1.0 - 0.8 * b), (hi, 0.88 - 0.3 * b)):
                    lst.append(S((px_ + sgn * nx * w * f, py_ + sgn * ny * w * f)))
            o.add("poly", N_MUSCLE[1], [list(q) for q in outer + innr[::-1]])
            o.add("polyline", N_MUSCLE[2], 1, [list(q) for q in hi[1:4]])

    # neck, head, hair, ear, eye
    if parts & PART_HEAD:
        hd = dirv(p[P_HEAD])
        neck_end = (j[J_SHOULDER][0] + (NECK + 2.0) * hd[0], j[J_SHOULDER][1] + (NECK + 2.0) * hd[1])
        seg(j[J_SHOULDER], neck_end, NECK_L, NECK_R, N_SKIN, caps=False)
        hx, hy = j[J_HEAD]
        face = (hd[1], -hd[0])
        jaw = (hx + face[0] * 2.2 - hd[0] * 2.6, hy + face[1] * 2.2 - hd[1] * 2.6)
        H, Jw = S((hx, hy)), S(jaw)
        o.add("circle", N_SKIN[0], H[0], H[1], HEAD_DRAW_R * scale)
        o.add("circle", N_SKIN[0], Jw[0], Jw[1], JAW_R * scale)
        lx, ly = N_LIGHT
        o.add("circle", N_SKIN[1], H[0] + lx * 1.2 * scale, H[1] + ly * 1.2 * scale, HEAD_DRAW_R * 0.8 * scale)
        o.add("circle", N_SKIN[1], Jw[0] + lx * 0.8 * scale, Jw[1] + ly * 0.8 * scale, JAW_R * 0.75 * scale)
        o.add("circle", N_SKIN[2], H[0] + lx * 2.6 * scale, H[1] + ly * 2.6 * scale, HEAD_DRAW_R * 0.35 * scale)
        # hair: skull outline from above the brow, over the crown, to the nape
        fa = math.atan2(face[1], face[0])
        hair = []
        for i in range(9):
            ang = fa + d2r(55 + 22.5 * i)              # 55 deg .. 235 deg from the face direction
            rr = HEAD_DRAW_R
            hair.append(list(S((hx + rr * math.cos(ang), hy + rr * math.sin(ang)))))
        hair.append(list(S((hx - face[0] * 1.2 + hd[0] * 1.6, hy - face[1] * 1.2 + hd[1] * 1.6))))
        o.add("poly", N_HAIR, hair)
        o.add("polyline", N_HAIR_HI, 1, hair[1:5])
        # ear just behind the skull centre, eye on the face side; only when the
        # figure is large enough for them to read (a 1 px eye looks like glasses)
        if scale >= N_DETAIL_SCALE:
            E = S((hx - face[0] * 0.6 - hd[0] * 0.4, hy - face[1] * 0.6 - hd[1] * 0.4))
            o.add("ellipse", N_SKIN[0], E[0], E[1], 1.0 * scale, 1.5 * scale)
            Ey = S((hx + face[0] * 3.9 + hd[0] * 0.6, hy + face[1] * 3.9 + hd[1] * 0.6))
            o.add("circle", N_EYE, Ey[0], Ey[1], 0.7 * scale)

    # near side
    leg(J_KNEE_N, J_ANKLE_N, J_HEEL_N, p[P_FTN], PART_THIGH_N, PART_SHIN_N, PART_FOOT_N, True)
    arm(J_ELBOW_N, J_WRIST_N, p[P_FAN], PART_ARM_N, True)


def natural_bust(o, a, p, S, m, scale):
    """Front 3/4 bust in the natural style. Mirrors FigureRenderer.drawBustNatural."""
    mus = a.get("muscle", 0)
    tilt, ll, lr = p[0], p[1], p[2]
    shrug = 0.8 * max(ll, lr)
    r_front = p[7] > 0.5
    lx_f = -m                                        # figure-x sign of the lit side (screen left)

    def P(x, y):
        return list(S(f_proj(x, y)))

    def R(x, r):
        return r * (F_FAR_K + 0.2 if x > 0 else 1.0) * scale

    def capsule(ax, ay, bx, by, w0, w1, mat):
        dx, dy = bx - ax, by - ay
        ln = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / ln, dx / ln
        sg = 1.0 if (m * nx * N_LIGHT[0] - ny * N_LIGHT[1]) > 0 else -1.0
        lx, ly = sg * nx, sg * ny
        for (cx_, cy_, w) in ((ax, ay, w0), (bx, by, w1)):
            o.add("circle", mat[0], *P(cx_, cy_), R(cx_, w))
            o.add("circle", mat[1], *P(cx_ + lx * w * 0.3, cy_ + ly * w * 0.3), R(cx_, w * 0.7))
        o.add("poly", mat[0], [P(ax + lx * w0, ay + ly * w0), P(bx + lx * w1, by + ly * w1),
                               P(bx - lx * w1, by - ly * w1), P(ax - lx * w0, ay - ly * w0)])
        o.add("poly", mat[1], [P(ax + lx * w0, ay + ly * w0), P(bx + lx * w1, by + ly * w1),
                               P(bx - lx * w1 * N_INNER, by - ly * w1 * N_INNER), P(ax - lx * w0 * N_INNER, ay - ly * w0 * N_INNER)])
        o.add("poly", mat[2], [P(ax + lx * w0 * N_BAND1, ay + ly * w0 * N_BAND1), P(bx + lx * w1 * N_BAND1, by + ly * w1 * N_BAND1),
                               P(bx + lx * w1 * N_BAND0, by + ly * w1 * N_BAND0), P(ax + lx * w0 * N_BAND0, ay + ly * w0 * N_BAND0)])

    def gap(ax, ay, bx, by, w0, w1):
        dx, dy = bx - ax, by - ay
        ln = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / ln, dx / ln
        o.add("poly", "#000000", [P(ax + nx * w0, ay + ny * w0), P(bx + nx * w1, by + ny * w1),
                                  P(bx - nx * w1, by - ny * w1), P(ax - nx * w0, ay - ny * w0)])
        o.add("circle", "#000000", *P(ax, ay), R(ax, w0))
        o.add("circle", "#000000", *P(bx, by), R(bx, w1))

    def arm(side, lift, ua, fa, outline):
        far = side > 0
        skin, shirt = (N_SKIN_F, N_SHIRT_F) if far else (N_SKIN, N_SHIRT)
        shx, shy = side * 11.4, 27.5 + lift
        ex, ey = shx + F_UARM * math.cos(d2r(ua)), shy + F_UARM * math.sin(d2r(ua))
        wx, wy = ex + F_FARM * math.cos(d2r(fa)), ey + F_FARM * math.sin(d2r(fa))
        hx, hy = wx + F_HAND * math.cos(d2r(fa)), wy + F_HAND * math.sin(d2r(fa))
        if outline:
            g = F_GAP
            gap(wx, wy, hx, hy, 1.5 + g, 0.8 + g)
            gap(ex, ey, wx, wy, 2.0 + g, 1.4 + g)
            gap(shx, shy, ex, ey, 2.9 + g, 1.9 + g)
        capsule(wx, wy, hx, hy, 1.5, 0.8, skin)
        capsule(ex, ey, wx, wy, 2.0, 1.4, skin)
        capsule(shx, shy, ex, ey, 2.6, 1.9, skin)
        # sleeve over the top of the upper arm, deltoid as the shoulder cap
        mx, my = shx + (ex - shx) * N_SLEEVE, shy + (ey - shy) * N_SLEEVE
        capsule(shx, shy, mx, my, 2.9, 2.4, shirt)
        dx_, dy_ = side * 10.6, 27.4 + lift
        o.add("circle", shirt[0], *P(dx_, dy_), R(dx_, 3.4))
        o.add("circle", shirt[1], *P(dx_ + lx_f * 0.8, dy_ + 0.8), R(dx_, 2.5))
        if side < 0 and mus & M_SHLD_N:
            o.add("circle", N_MUSCLE[1], *P(dx_, dy_), R(dx_, 3.0))
            o.add("circle", N_MUSCLE[2], *P(dx_ + lx_f * 0.9, dy_ + 0.9), R(dx_, 1.2))

    if not r_front:
        arm(1, lr, p[5], p[6], False)
    # torso: waist to shoulders, then trapezius up to the neck
    n = len(F_TORSO_Y)
    left = [(-F_TORSO_W[i], F_TORSO_Y[i] + F_TORSO_LIFT[i] * ll) for i in range(n)]
    left += [(-9.0, 31.4 + ll), (-5.6, 32.6 + 0.6 * shrug), (-2.5, 33.4 + shrug)]
    right = [(-x, y) for x, y in left]
    right = [(x, y + (F_TORSO_LIFT[i] * (lr - ll) if i < n else (lr - ll if i == n else 0)))
             for i, (x, y) in enumerate(right)]
    o.add("poly", N_SHIRT[0], [P(*q) for q in left + list(reversed(right))])
    # lit part: from the lit edge to just past the centre line, then a band
    base, band = [], []
    for i in range(n):
        y = F_TORSO_Y[i] + F_TORSO_LIFT[i] * (ll if lx_f < 0 else lr)
        w = F_TORSO_W[i]
        base.append((lx_f * w, y))
        band.append((lx_f * w * N_BAND1, y))
    for i in range(n - 1, -1, -1):
        y = F_TORSO_Y[i] + F_TORSO_LIFT[i] * (ll if lx_f < 0 else lr)
        base.append((-lx_f * F_TORSO_W[i] * N_INNER, y))
        band.append((lx_f * F_TORSO_W[i] * N_BAND0, y))
    o.add("poly", N_SHIRT[1], [P(*q) for q in base])
    o.add("poly", N_SHIRT[2], [P(*q) for q in band])
    if mus & M_CHEST:
        for side in (-1, 1):
            pts = [(side * (4.6 + 3.4 * math.cos(d2r(k * 45))), 23.2 + 2.6 * math.sin(d2r(k * 45))) for k in range(8)]
            o.add("poly", N_MUSCLE[1] if side < 0 else N_MUSCLE_F[1], [P(*q) for q in pts])
            o.add("line", N_MUSCLE[2], 1, *P(side * 2.4, 24.6), *P(side * 6.6, 24.2))
    if mus & M_ABS:
        for side in (-1, 1):
            pts = [(side * (2.7 + 1.9 * math.cos(d2r(k * 45))), 12.5 + 6.5 * math.sin(d2r(k * 45))) for k in range(8)]
            o.add("poly", N_MUSCLE[1] if side < 0 else N_MUSCLE_F[1], [P(*q) for q in pts])
            o.add("line", N_MUSCLE[2], 1, *P(side * 1.6, 12.5), *P(side * 3.8, 12.5))
    if mus & M_NECK:
        for side, lift in ((-1, ll), (1, lr)):
            trap = [(side * 2.5, 33.4 + shrug), (side * 5.6, 32.6 + 0.6 * shrug), (side * 9.0, 31.4 + lift),
                    (side * 9.4, 29.0 + lift), (side * 5.0, 30.0 + 0.6 * shrug), (side * 2.2, 30.6 + shrug)]
            o.add("poly", N_MUSCLE[1] if side < 0 else N_MUSCLE_F[1], [P(*q) for q in trap])
    # neck, skull, jaw, nose - rotate with the head tilt around the neck base
    py = 31.0 + shrug
    n0, n1 = f_rot(0.0, py, tilt, py), f_rot(0.0, py + 6.0, tilt, py)
    capsule(n0[0], n0[1], n1[0], n1[1], 2.4, 2.1, N_MUSCLE if mus & M_NECK else N_SKIN)
    jaw = f_rot(-1.0, py + 8.2, tilt, py)
    skull = f_rot(0.0, py + 11.5, tilt, py)
    nose = f_rot(-5.4, py + 10.6, tilt, py)
    for c, r in ((jaw, 3.9), (skull, 6.0), (nose, 1.2)):
        o.add("circle", N_SKIN[0], *P(*c), r * scale)
    for c, r in ((jaw, 3.9), (skull, 6.0)):
        q = P(*c)
        o.add("circle", N_SKIN[1], q[0] + N_LIGHT[0] * 0.9 * scale, q[1] + N_LIGHT[1] * 0.9 * scale, r * 0.8 * scale)
    q = P(*skull)
    o.add("circle", N_SKIN[2], q[0] + N_LIGHT[0] * 2.4 * scale, q[1] + N_LIGHT[1] * 2.4 * scale, 6.0 * 0.32 * scale)
    # hair: cap over the crown and the back of the head (the face looks to
    # figure -x), turned with the head tilt around the skull centre
    hc, hs = math.cos(d2r(tilt)), math.sin(d2r(tilt))

    def HR(dx, dy):
        return P(skull[0] + dx * hc - dy * hs, skull[1] + dx * hs + dy * hc)
    hair = []
    for k in range(9):
        ang = d2r(-35 + 21.0 * k)                   # back of the head .. front hairline
        hair.append(HR(6.2 * math.cos(ang), 6.2 * math.sin(ang)))
    hair.append(HR(0.6, 1.8))
    o.add("poly", N_HAIR, hair)
    o.add("polyline", N_HAIR_HI, 1, hair[5:9])
    # arms in front of the torso, each with a thin dark gap
    arm(-1, ll, p[3], p[4], True)
    if r_front:
        arm(1, lr, p[5], p[6], True)


# ---------------------------------------------------------------------------
# Front view with legs (VIEW_BUST + legs=True): the bust above plus hips,
# shorts, two legs and shoes on a floor at FL_FLOOR (bust units, waist = 0).
# Pose reuse beyond the bust: [8] near-leg abduction (deg, + = out to the
# screen left, - = across the body), [9] near knee bend (deg, foreshortens the
# shin), [10] far-leg abduction (+ = out to the right), [11] far knee bend.
# Each leg keeps one depth factor (FL_K) so the near leg stays full size when
# it swings across. FigureRenderer.frontLegs / nFrontLegs mirror this.
# ---------------------------------------------------------------------------


def fl_k(side):
    """(position factor, radius factor) of a leg: near side -1, far side +1."""
    return (F_FAR_K, F_FAR_K + 0.2) if side > 0 else (F_NEAR_K, 1.0)


def front_leg(p, side):
    """hip, knee, ankle, toe (figure units, before projection) and the unit leg direction."""
    abd, bend = (p[8], p[9]) if side < 0 else (p[10], p[11])
    th = d2r(-90.0 + side * abd)
    ux, uy = math.cos(th), math.sin(th)
    hip = (side * FL_HIP_X, FL_HIP_Y)
    knee = (hip[0] + FL_THIGH * ux, hip[1] + FL_THIGH * uy)
    sl = FL_SHIN * math.cos(d2r(bend))
    ankle = (knee[0] + sl * ux, knee[1] + sl * uy)
    toe = (ankle[0], ankle[1] - FL_SHOE_DROP)
    return hip, knee, ankle, toe, (ux, uy)


def front_leg_capsules(p, side):
    """[(part, ax, ay, bx, by, w0, w1, ends)] for one leg: shoe, shin, thigh, shorts.
    ends: 1 = round cap at a, 2 = at b. A joint end that the next capsule's
    cap covers (ankle, knee, hip under the shorts) is left open to save draws."""
    hip, knee, ankle, toe, u = front_leg(p, side)
    sh = (hip[0] + (knee[0] - hip[0]) * FL_SHORTS, hip[1] + (knee[1] - hip[1]) * FL_SHORTS)
    return [("shoe", ankle[0], ankle[1], toe[0], toe[1], FL_SHOE_W0, FL_SHOE_W1, 2),
            ("shin", knee[0], knee[1], ankle[0], ankle[1], 2.9, 1.7, 2),
            ("thigh", hip[0], hip[1], knee[0], knee[1], 4.4, 3.0, 2),
            ("shorts", hip[0], hip[1], sh[0], sh[1], 4.9, 4.1, 3)]


FL_PELVIS = [(-7.4, 0.4), (7.4, 0.4), (7.0, -6.0), (-7.0, -6.0)]


def natural_front_legs(o, a, p, S, m, scale):
    """Floor shadows, legs, shorts and hip muscles under the natural bust."""
    mus = a.get("muscle", 0)
    lx_f = -m

    def cap(ax, ay, bx, by, w0, w1, mat, k, rk, ends=3, flat=False):
        # flat (far leg): base and lit halves only, no round-cap highlight or band
        def P(x, y):
            return list(S((x * k, y)))
        dx, dy = bx - ax, by - ay
        ln = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / ln, dx / ln
        sg = 1.0 if (m * nx * N_LIGHT[0] - ny * N_LIGHT[1]) > 0 else -1.0
        lx, ly = sg * nx, sg * ny
        for (cx_, cy_, w, bit) in ((ax, ay, w0, 1), (bx, by, w1, 2)):
            if not ends & bit:
                continue
            o.add("circle", mat[0], *P(cx_, cy_), w * rk * scale)
            if not flat:
                o.add("circle", mat[1], *P(cx_ + lx * w * 0.3, cy_ + ly * w * 0.3), w * 0.7 * rk * scale)
        o.add("poly", mat[0], [P(ax + lx * w0, ay + ly * w0), P(bx + lx * w1, by + ly * w1),
                               P(bx - lx * w1, by - ly * w1), P(ax - lx * w0, ay - ly * w0)])
        o.add("poly", mat[1], [P(ax + lx * w0, ay + ly * w0), P(bx + lx * w1, by + ly * w1),
                               P(bx - lx * w1 * N_INNER, by - ly * w1 * N_INNER), P(ax - lx * w0 * N_INNER, ay - ly * w0 * N_INNER)])
        if not flat:
            o.add("poly", mat[2], [P(ax + lx * w0 * N_BAND1, ay + ly * w0 * N_BAND1), P(bx + lx * w1 * N_BAND1, by + ly * w1 * N_BAND1),
                                   P(bx + lx * w1 * N_BAND0, by + ly * w1 * N_BAND0), P(ax + lx * w0 * N_BAND0, ay + ly * w0 * N_BAND0)])

    # contact shadows under shoes that touch the floor
    for side in (1, -1):
        k, rk = fl_k(side)
        toe = front_leg(p, side)[3]
        if abs(p[F_ROLL]) < 0.01 and toe[1] - FL_SHOE_W1 < FL_FLOOR + 1.5:
            c = S((toe[0] * k, FL_FLOOR))
            o.add("ellipse", N_GROUND, c[0], c[1] + 0.6 * scale, (FL_SHOE_W1 + 1.2) * rk * scale, 1.4 * scale)
    for side in (1, -1):                              # far leg first, near leg in front
        k, rk = fl_k(side)
        near = side < 0
        mats = {"shoe": N_SHOE if near else N_SHOE_F, "shin": N_SKIN if near else N_SKIN_F,
                "thigh": N_SKIN if near else N_SKIN_F, "shorts": N_SHORTS if near else N_SHORTS_F}
        for part, ax, ay, bx, by, w0, w1, ends in front_leg_capsules(p, side):
            cap(ax, ay, bx, by, w0, w1, mats[part], k, rk, ends, not near)
    # hips / shorts top, under the shirt
    o.add("poly", N_SHORTS[0], [list(S(f_proj(*q))) for q in FL_PELVIS])
    lit = [(lx_f * 7.4, 0.4), (-lx_f * 7.4 * N_INNER, 0.4), (-lx_f * 7.0 * N_INNER, -6.0), (lx_f * 7.0, -6.0)]
    o.add("poly", N_SHORTS[1], [list(S(f_proj(*q))) for q in lit])
    # target muscles on the near leg: adductors (inner thigh), glute medius (outer hip)
    hip, knee, ankle, toe, u = front_leg(p, -1)
    k, rk = fl_k(-1)
    if mus & M_ADD_N:
        ix, iy = -u[1], u[0]                           # toward the body's midline
        a0 = (hip[0] + u[0] * FL_THIGH * 0.22 + ix * 1.9, hip[1] + u[1] * FL_THIGH * 0.22 + iy * 1.9)
        a1 = (hip[0] + u[0] * FL_THIGH * 0.78 + ix * 1.3, hip[1] + u[1] * FL_THIGH * 0.78 + iy * 1.3)
        cap(a0[0], a0[1], a1[0], a1[1], 2.0, 1.2, N_MUSCLE, k, rk)
    if mus & M_GLUTE_N:
        g = S(f_proj(-(FL_HIP_X + 2.3), FL_HIP_Y + 2.6))
        o.add("circle", N_MUSCLE[1], g[0], g[1], 2.5 * scale)
        o.add("circle", N_MUSCLE[2], g[0] + N_LIGHT[0] * 0.9 * scale, g[1] + N_LIGHT[1] * 0.9 * scale, 1.0 * scale)


# ---------------------------------------------------------------------------
# Sore-spot body map: the natural standing figure (front view with legs) with
# one area in the target-muscle red. Areas behind the body (back, glutes,
# hamstrings, calves) turn the figure around: hair over the face. Region order
# matches SoreMap.masks(). FigureRenderer.drawBodyMap mirrors this.
# ---------------------------------------------------------------------------
BM_POSE = [0.0, 0.0, 0.0, F_ARM_DEFAULT_L[0], F_ARM_DEFAULT_L[1], F_ARM_DEFAULT_R[0], F_ARM_DEFAULT_R[1], 0.0,
           4.0, 0.0, 4.0, 0.0, 0.0, 0.0, 0.0]
BM_CAM = (-2.5, -3.2, 1.62)        # figure x / y at the box centre, px (390 grid) per figure unit
BM_CY = 176.0                      # box centre y on the 390 grid
BM_BACK = (2, 4, 6, 7)             # regions seen from behind
BM_REGIONS = 9


def body_map(region, box=(195.0, BM_CY), px=1.0):
    """(ops) for the body map with `region` highlighted; px = screen px per 390 unit."""
    camx, camy, sc = BM_CAM
    scale = sc * px
    cx, cy = box
    p = BM_POSE

    def S(pt):
        return (cx + (pt[0] - camx) * scale, cy - (pt[1] - camy) * scale)
    o = Ops()
    mus = {0: M_NECK, 1: M_SHLD_N | M_CHEST}.get(region, 0)
    a = {"muscle": mus}
    natural_front_legs(o, a, p, S, 1.0, scale)
    natural_bust(o, a, p, S, 1.0, scale)
    back = region in BM_BACK

    def mcap(ax, ay, bx, by, w0, w1, mat, k=None, rk=1.0):
        # shaded muscle capsule (FigureRenderer.fShade): k None = bust projection
        def P(x, y):
            return list(S(f_proj(x, y) if k is None else (x * k, y)))

        def R(x, r):
            return r * ((F_FAR_K + 0.2 if x > 0 else 1.0) if k is None else rk) * scale
        dx, dy = bx - ax, by - ay
        ln = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / ln, dx / ln
        sg = 1.0 if (nx * N_LIGHT[0] - ny * N_LIGHT[1]) > 0 else -1.0
        lx, ly = sg * nx, sg * ny
        for (qx, qy, w) in ((ax, ay, w0), (bx, by, w1)):
            o.add("circle", mat[0], *P(qx, qy), R(qx, w))
            o.add("circle", mat[1], *P(qx + lx * w * 0.3, qy + ly * w * 0.3), R(qx, w * 0.7))
        o.add("poly", mat[0], [P(ax + lx * w0, ay + ly * w0), P(bx + lx * w1, by + ly * w1),
                               P(bx - lx * w1, by - ly * w1), P(ax - lx * w0, ay - ly * w0)])
        o.add("poly", mat[1], [P(ax + lx * w0, ay + ly * w0), P(bx + lx * w1, by + ly * w1),
                               P(bx - lx * w1 * N_INNER, by - ly * w1 * N_INNER), P(ax - lx * w0 * N_INNER, ay - ly * w0 * N_INNER)])
        o.add("poly", mat[2], [P(ax + lx * w0 * N_BAND1, ay + ly * w0 * N_BAND1), P(bx + lx * w1 * N_BAND1, by + ly * w1 * N_BAND1),
                               P(bx + lx * w1 * N_BAND0, by + ly * w1 * N_BAND0), P(ax + lx * w0 * N_BAND0, ay + ly * w0 * N_BAND0)])

    if back:
        # seen from behind: hair over the whole skull
        sk = S(f_proj(-0.3, 42.5))
        o.add("circle", N_HAIR, sk[0], sk[1], 6.5 * scale)
        hl = []
        for i in range(4):
            ang = d2r(110.0 + 25.0 * i)
            hl.append([sk[0] + 5.2 * scale * math.cos(ang), sk[1] - 5.2 * scale * math.sin(ang)])
        o.add("polyline", N_HAIR_HI, 1, hl)
    for side in (1, -1):                              # far side first
        mat = N_MUSCLE if side < 0 else N_MUSCLE_F
        k, rk = fl_k(side)
        hip, knee, ankle, toe, u = front_leg(p, side)
        if region == 1:
            # far deltoid (the near one is M_SHLD_N), forearms of both arms
            if side > 0:
                o.add("circle", N_MUSCLE_F[1], *S(f_proj(10.6, 27.4)), 3.0 * (F_FAR_K + 0.2) * scale)
            ua, fa = (p[3], p[4]) if side < 0 else (p[5], p[6])
            ex = side * 11.4 + F_UARM * math.cos(d2r(ua))
            ey = 27.5 + F_UARM * math.sin(d2r(ua))
            wx, wy = ex + F_FARM * 0.8 * math.cos(d2r(fa)), ey + F_FARM * 0.8 * math.sin(d2r(fa))
            mcap(ex, ey, wx, wy, 1.8, 1.2, mat)
        elif region == 2:
            # lats and the long back muscles beside the spine
            mcap(side * 4.6, 26.5, side * 2.6, 4.0, 3.0, 1.6, mat)
        elif region == 3:
            # hip flexors at the front of the hip, adductors on the inner thigh
            mcap(side * 6.2, -0.6, side * 2.2, -6.8, 1.9, 1.5, mat)
            ix, iy = -side * -u[1], -side * u[0]         # toward the midline
            a0 = (hip[0] + u[0] * FL_THIGH * 0.22 + ix * 1.9, hip[1] + u[1] * FL_THIGH * 0.22 + iy * 1.9)
            a1 = (hip[0] + u[0] * FL_THIGH * 0.78 + ix * 1.3, hip[1] + u[1] * FL_THIGH * 0.78 + iy * 1.3)
            mcap(a0[0], a0[1], a1[0], a1[1], 2.0, 1.2, mat, k, rk)
        elif region == 4:
            mcap(side * 3.7, -0.8, side * 4.3, -6.4, 3.4, 3.1, mat)
        elif region in (5, 6):
            t0, t1 = (0.25, 0.92) if region == 5 else (0.3, 0.9)
            mcap(hip[0] + u[0] * FL_THIGH * t0, hip[1] + u[1] * FL_THIGH * t0,
                 hip[0] + u[0] * FL_THIGH * t1, hip[1] + u[1] * FL_THIGH * t1, 3.0, 2.0, mat, k, rk)
        elif region == 7:
            mcap(knee[0] + u[0] * FL_SHIN * 0.12, knee[1] + u[1] * FL_SHIN * 0.12,
                 knee[0] + u[0] * FL_SHIN * 0.62, knee[1] + u[1] * FL_SHIN * 0.62, 2.6, 1.8, mat, k, rk)
        elif region == 8:
            mcap(knee[0] + u[0] * FL_SHIN * 0.6, knee[1] + u[1] * FL_SHIN * 0.6,
                 ankle[0], ankle[1], 1.6, 1.4, mat, k, rk)
            mcap(ankle[0], ankle[1], toe[0], toe[1], FL_SHOE_W0, FL_SHOE_W1, mat, k, rk)
    return o.ops


def check_body_map():
    """Each body-map area stays in its box (y 88..262 at x 195 +- 96) and under the op budget."""
    problems = []
    for r in range(BM_REGIONS):
        ops = body_map(r)
        xs, ys = [], []
        for op in ops:
            if op[0] == "poly":
                xs += [q[0] for q in op[2]]
                ys += [q[1] for q in op[2]]
            elif op[0] == "circle":
                xs += [op[2] - op[4], op[2] + op[4]]
                ys += [op[3] - op[4], op[3] + op[4]]
            elif op[0] == "ellipse":
                xs += [op[2] - op[4], op[2] + op[4]]
                ys += [op[3] - op[5], op[3] + op[5]]
        box = (min(xs), min(ys), max(xs), max(ys))
        print("  body map %d: %d ops, x %.0f..%.0f, y %.0f..%.0f" % (r, len(ops), box[0], box[2], box[1], box[3]))
        if box[1] < 88 or box[3] > 262 or box[0] < 195 - 96 or box[2] > 195 + 96:
            problems.append("body map %d leaves its box: %s" % (r, [round(v) for v in box]))
        if len(ops) > 160:
            problems.append("body map %d: %d draw ops (limit 160)" % (r, len(ops)))
    return problems


# ---------------------------------------------------------------------------
# Equipment held or used by the figure (custom workouts, side view only).
# def "equip" = [kind, attach, both]: both = 1 draws the far-hand copy too.
# Far-side pieces are drawn before the figure (behind it), near-side pieces
# after it (on top). Mirrors FigureRenderer.drawEquip.
# ---------------------------------------------------------------------------
EQ_NONE, EQ_BARBELL, EQ_DB, EQ_DB_END, EQ_KB, EQ_KB_SWING = 0, 1, 2, 3, 4, 5
EQ_BALL, EQ_PLATE, EQ_BAND, EQ_BAR, EQ_SWISS, EQ_SLED, EQ_SANDBAG = 6, 7, 8, 9, 10, 11, 12
AT_HANDS, AT_BACK, AT_FRONT, AT_ELBOW = 0, 1, 2, 3
EQ_IRON = ["#202428", "#3B4249", "#5E6870"]
EQ_IRON_F = ["#14171A", "#23282D", "#30373D"]
EQ_HUB = "#9AA3AB"
EQ_LEATHER = ["#3A2C22", "#5E4636", "#80624D"]
EQ_BALL_SW = ["#2C3A44", "#46596A", "#68808F"]
EQ_BAND_C = "#D9783A"
EQ_SAND = ["#3D3A26", "#5E5A3A", "#7E7A52"]
EQ_R_PLATE, EQ_R_DB, EQ_R_KB, EQ_R_BALL, EQ_R_SWISS = 9.5, 2.5, 4.2, 5.0, 11.0


def equip_point(j, p, att, side):
    """Where the piece sits: near/far wrist, upper back, front of shoulders, elbow."""
    wr = j[J_WRIST_N] if side == "n" else j[J_WRIST_F]
    if att == AT_HANDS:
        return wr
    t = dirv(p[P_TORSO])
    back = (-t[1], t[0])
    sh = j[J_SHOULDER]
    if att == AT_BACK:
        return (sh[0] + back[0] * 4.6 + t[0] * 1.2, sh[1] + back[1] * 4.6 + t[1] * 1.2)
    if att == AT_FRONT:
        return (sh[0] - back[0] * 4.4 + t[0] * 0.6, sh[1] - back[1] * 4.4 + t[1] * 0.6)
    el = j[J_ELBOW_N] if side == "n" else j[J_ELBOW_F]
    return (el[0] - back[0] * 1.6, el[1] - back[1] * 1.6)


def equip_ops(o, a, p, j, S, scale, far):
    eq = a.get("equip")
    if not eq or a.get("view") == VIEW_BUST:
        return
    for piece in (eq if isinstance(eq[0], (list, tuple)) else [eq]):
        equip_one(o, a, p, j, S, scale, far, piece)


def equip_one(o, a, p, j, S, scale, far, eq):
    kind, att, both = eq[0], eq[1], eq[2]
    lx, ly = N_LIGHT

    def disc(c, r, mat, hub):
        C = S(c)
        o.add("circle", mat[0], C[0], C[1], r * scale)
        o.add("circle", mat[1], C[0] + lx * r * 0.14 * scale, C[1] + ly * r * 0.14 * scale, r * 0.8 * scale)
        o.add("circle", mat[2], C[0] + lx * r * 0.42 * scale, C[1] + ly * r * 0.42 * scale, r * 0.22 * scale)
        if hub:
            o.add("circle", EQ_HUB, C[0], C[1], max(0.6, r * 0.16) * scale)

    # pieces behind the body (swiss ball between the back and the wall)
    if kind == EQ_SWISS:
        if far:
            t = dirv(p[P_TORSO])
            back = (-t[1], t[0])
            mid = (j[J_HIP][0] + t[0] * 13.0, j[J_HIP][1] + t[1] * 13.0)
            disc((mid[0] + back[0] * (EQ_R_SWISS + 4.0), mid[1] + back[1] * (EQ_R_SWISS + 4.0)), EQ_R_SWISS,
                 EQ_BALL_SW, False)
        return
    if kind == EQ_SLED:
        # leg press platform under the near sole, square to the shin
        if not far:
            hl, tp = j[J_HEEL_N], j[J_TOE_N]
            dx, dy = tp[0] - hl[0], tp[1] - hl[1]
            ln = math.hypot(dx, dy) or 1.0
            ux, uy = dx / ln, dy / ln
            nx, ny = uy, -ux                      # away from the foot
            a0 = S((hl[0] - ux * 3 + nx * 1.6, hl[1] - uy * 3 + ny * 1.6))
            a1 = S((tp[0] + ux * 3 + nx * 1.6, tp[1] + uy * 3 + ny * 1.6))
            o.add("line", EQ_IRON[1], 4, a0[0], a0[1], a1[0], a1[1])
        return
    if kind == EQ_BAND:
        sides = ("f",) if far else ("n",)
        if both or not far:
            for s in sides:
                wr = j[J_WRIST_N] if s == "n" else j[J_WRIST_F]
                toe, heel = (j[J_TOE_N], j[J_HEEL_N]) if s == "n" else (j[J_TOE_F], j[J_HEEL_F])
                A = S(((toe[0] + heel[0]) / 2, min(toe[1], heel[1]) + 0.4))
                B = S(wr)
                o.add("line", EQ_BAND_C if s == "n" else "#8A4E28", 2, A[0], A[1], B[0], B[1])
        return
    if far and not both:
        return
    side = "f" if far else "n"
    mat = EQ_IRON_F if far else EQ_IRON
    c = equip_point(j, p, att, side)
    if kind == EQ_BARBELL:
        if far:
            return                                  # the far plate hides behind the near one
        disc(c, EQ_R_PLATE, EQ_IRON, True)
    elif kind == EQ_BAR:
        if not far:
            C = S(c)
            o.add("circle", EQ_IRON[0], C[0], C[1], 1.7 * scale)
            o.add("circle", EQ_HUB, C[0], C[1], 0.8 * scale)
    elif kind == EQ_PLATE:
        if not far:
            disc(c, 7.0, EQ_IRON, True)
    elif kind == EQ_DB_END:
        disc(c, EQ_R_DB + 0.9, mat, not far)
    elif kind == EQ_DB:
        # neutral grip: handle runs forward-back, one head each end
        for s in (-1, 1):
            disc((c[0] + s * 3.6, c[1]), EQ_R_DB, mat, False)
        A, B = S((c[0] - 3.6, c[1])), S((c[0] + 3.6, c[1]))
        o.add("line", mat[1], max(1, int(1.6 * scale + 0.5)), A[0], A[1], B[0], B[1])
    elif kind in (EQ_KB, EQ_KB_SWING):
        if kind == EQ_KB:
            d = (0.0, -1.0)
        else:
            fa = p[P_FAN] if side == "n" else p[P_FAF]
            d = dirv(fa + a.get("handBend", 0.0))
        bc = (c[0] + d[0] * 5.6, c[1] + d[1] * 5.6)
        H0, H1 = S((c[0] + d[0] * 0.6, c[1] + d[1] * 0.6)), S((c[0] + d[0] * 3.0, c[1] + d[1] * 3.0))
        o.add("line", mat[0], max(1, int(1.4 * scale + 0.5)), H0[0], H0[1], H1[0], H1[1])
        disc(bc, EQ_R_KB, mat, False)
    elif kind == EQ_BALL:
        if not far:
            fa = p[P_FAN]
            d = dirv(fa + a.get("handBend", 0.0))
            disc((c[0] + d[0] * 2.8, c[1] + d[1] * 2.8), EQ_R_BALL, EQ_LEATHER, False)
    elif kind == EQ_SANDBAG:
        if not far:
            C = S(c)
            o.add("ellipse", EQ_SAND[0], C[0], C[1], 7.0 * scale, 3.6 * scale)
            o.add("ellipse", EQ_SAND[1], C[0] + lx * scale, C[1] + ly * scale, 5.8 * scale, 2.8 * scale)



def render(a, t_ms, box, mirror=False, reduced=False):
    """box = (cx, cy) screen centre of the figure area. Returns (ops, info)."""
    if a.get("view") == VIEW_BUST:
        return render_bust(a, t_ms, box, mirror, reduced)
    p, seg, permille, reps = sample(a, t_ms, reduced)
    j = fk(p)
    camx, camy, scale = a["cam"]
    m = -1.0 if mirror else 1.0
    cx, cy = box

    def S(pt):
        return (cx + m * (pt[0] - camx) * scale, cy - (pt[1] - camy) * scale)

    o = Ops()
    if "clip" in a:
        c = a["clip"]
        o.add("clip", cx + c[0], cy + c[1], c[2], c[3])

    if a["props"] & PROP_FLOOR:
        fh = a.get("floorHalf", 40.0)
        x0, x1 = S((camx - fh, 0)), S((camx + fh, 0))
        o.add("line", PROP, 2, x0[0], x0[1], x1[0], x1[1])
    if a["props"] & PROP_WALL:
        wy = a.get("wallY", (56.0, 90.0))
        w0, w1 = S((a["wallX"], wy[0])), S((a["wallX"], wy[1]))
        o.add("line", PROP, 3, w0[0], w0[1], w1[0], w1[1])
    if a["props"] & PROP_CHAIR:
        c = a["chair"]
        s0, s1 = S((c[0], c[2])), S((c[1], c[2]))
        o.add("line", PROP, 3, s0[0], s0[1], s1[0], s1[1])
        for lx in (c[0] + 1.5, c[1] - 1.5):
            l0, l1 = S((lx, c[2])), S((lx, 0))
            o.add("line", PROP, 2, l0[0], l0[1], l1[0], l1[1])
        if c[4] > c[2]:
            b0, b1 = S((c[3], c[2])), S((c[3], c[4]))
            o.add("line", PROP, 3, b0[0], b0[1], b1[0], b1[1])
    if a["props"] & PROP_BENCH:
        b = a["bench"]
        for k in range(2, len(b) - 1, 2):
            b0, b1 = S((b[k - 2], b[k - 1])), S((b[k], b[k + 1]))
            o.add("line", PROP, 3, b0[0], b0[1], b1[0], b1[1])
        lg = a.get("benchLegs", [])
        for k in range(0, len(lg) - 1, 2):
            l0, l1 = S((lg[k], lg[k + 1])), S((lg[k], 0))
            o.add("line", PROP, 2, l0[0], l0[1], l1[0], l1[1])

    if a["props"] & PROP_BALL:
        # balls resting on the floor or a bench: [x, y, r, kind, ...] centre and radius;
        # kind 0 swiss ball, 1 bosu (dome up, flat side on the floor), 2 medicine ball
        bl = a["balls"]
        for k in range(0, len(bl) - 3, 4):
            c, r, kind = (bl[k], bl[k + 1]), bl[k + 2], int(bl[k + 3])
            if kind == 1:
                pts = [S((c[0] + r * math.cos(math.pi * q / 12.0), c[1] + r * math.sin(math.pi * q / 12.0)))
                       for q in range(13)]
                o.add("poly", EQ_BALL_SW[1], pts)
                p0, p1 = S((c[0] - r, c[1])), S((c[0] + r, c[1]))
                o.add("line", PROP, 3, p0[0], p0[1], p1[0], p1[1])
                continue
            mat = EQ_BALL_SW if kind == 0 else EQ_LEATHER
            C = S(c)
            o.add("circle", mat[0], C[0], C[1], r * scale)
            o.add("circle", mat[1], C[0] + N_LIGHT[0] * r * 0.14 * scale, C[1] + N_LIGHT[1] * r * 0.14 * scale,
                  r * 0.8 * scale)
            o.add("circle", mat[2], C[0] + N_LIGHT[0] * r * 0.42 * scale, C[1] + N_LIGHT[1] * r * 0.42 * scale,
                  r * 0.22 * scale)

    hl = a["highlight"]
    parts = a.get("parts", ALL_PARTS)
    hand_bend = a.get("handBend", 0.0)

    def col(part, base):
        return GREEN if hl & part else base

    def profile(pa, pb, left, right, color, caps=True):
        """Segment pa -> pb with asymmetric half-width profiles."""
        dx, dy = pb[0] - pa[0], pb[1] - pa[1]
        ln = math.hypot(dx, dy) or 1.0
        ux, uy = dx / ln, dy / ln
        nx, ny = -uy, ux
        ls, rs = [], []
        for i, t in enumerate(PROFILE_T):
            bx, by = pa[0] + dx * t, pa[1] + dy * t
            ls.append(S((bx + nx * left[i], by + ny * left[i])))
            rs.append(S((bx - nx * right[i], by - ny * right[i])))
        o.add("poly", color, [list(q) for q in ls + rs[::-1]])
        if caps:   # rounded joints: circle spanning both sides at each end
            for i in (0, len(PROFILE_T) - 1):
                bx, by = pa[0] + dx * PROFILE_T[i], pa[1] + dy * PROFILE_T[i]
                off = (left[i] - right[i]) / 2
                C = S((bx + nx * off, by + ny * off))
                o.add("circle", color, C[0], C[1], (left[i] + right[i]) / 2 * scale)

    def foot(an, ft_angle, color):
        ax, ay = j[an]
        fx, fy = math.cos(d2r(ft_angle)), math.sin(d2r(ft_angle))
        pts = [S((ax + lx * fx - ly * fy, ay + lx * fy + ly * fx)) for lx, ly in FOOT_OUTLINE]
        o.add("poly", color, [list(q) for q in pts])

    def leg(kn, an, pth, psh, pft, ft_angle, color_base):
        if parts & pth:
            profile(j[J_HIP], j[kn], THIGH_L, THIGH_R, col(pth, color_base))
        if parts & psh:
            profile(j[kn], j[an], SHIN_L, SHIN_R, col(psh, color_base))
        if parts & pft:
            foot(an, ft_angle, col(pft, color_base))

    def arm(el, wr, fa_angle, part, color_base):
        if not parts & part:
            return
        c = col(part, color_base)
        profile(j[J_SHOULDER], j[el], UARM_L, UARM_R, c)
        profile(j[el], j[wr], FARM_L, FARM_R, c)
        ha = d2r(fa_angle + hand_bend)
        tip = (j[wr][0] + HAND_LEN * math.cos(ha), j[wr][1] + HAND_LEN * math.sin(ha))
        profile(j[wr], tip, HAND_L, HAND_R, c, caps=False)

    natural = not XRAY
    g_far = g_body = g_arm = g_end = len(o.ops)
    if natural:
        equip_ops(o, a, p, j, S, scale, True)
        natural_figure(o, a, p, j, S, m, scale)
        equip_ops(o, a, p, j, S, scale, False)
    else:
        # far side first (darker)
        g_far = len(o.ops)
        arm(J_ELBOW_F, J_WRIST_F, p[P_FAF], PART_ARM_F, FAR)
        leg(J_KNEE_F, J_ANKLE_F, PART_THIGH_F, PART_SHIN_F, PART_FOOT_F, p[P_FTF], FAR)
        g_body = len(o.ops)

        # torso along the spine curve (hip -> shoulder through the control point)
        if parts & PART_TORSO:
            tc = col(PART_TORSO, SOFT)
            hip, sh, ctl = j[J_HIP], j[J_SHOULDER], j[J_SPINE_C]
            qx, qy = 2 * ctl[0] - (hip[0] + sh[0]) / 2, 2 * ctl[1] - (hip[1] + sh[1]) / 2
            back, front = [], []
            for i in range(TORSO_N + 1):
                t = i / TORSO_N
                u = 1 - t
                px_ = u * u * hip[0] + 2 * u * t * qx + t * t * sh[0]
                py_ = u * u * hip[1] + 2 * u * t * qy + t * t * sh[1]
                tx = 2 * u * (qx - hip[0]) + 2 * t * (sh[0] - qx)
                ty = 2 * u * (qy - hip[1]) + 2 * t * (sh[1] - qy)
                ln = math.hypot(tx, ty) or 1.0
                nx, ny = -ty / ln, tx / ln          # left normal = back
                back.append(list(S((px_ + nx * TORSO_BACK[i], py_ + ny * TORSO_BACK[i]))))
                front.append(list(S((px_ - nx * TORSO_FRONT[i], py_ - ny * TORSO_FRONT[i]))))
            o.add("poly", tc, back + front[::-1])
            for i, pt in ((0, hip), (TORSO_N, sh)):
                r = (TORSO_BACK[i] + TORSO_FRONT[i]) / 2
                o.add("circle", tc, *S(pt), r * scale)

        # neck + head (skull + jaw, so the face direction reads)
        if parts & PART_HEAD:
            hc = col(PART_HEAD, SOFT)
            hd = dirv(p[P_HEAD])
            neck_end = (j[J_SHOULDER][0] + (NECK + 2.0) * hd[0], j[J_SHOULDER][1] + (NECK + 2.0) * hd[1])
            profile(j[J_SHOULDER], neck_end, NECK_L, NECK_R, hc, caps=False)
            Hd = S(j[J_HEAD])
            o.add("circle", hc, Hd[0], Hd[1], HEAD_DRAW_R * scale)
            face = (hd[1], -hd[0])                   # right normal of the neck = face side
            jaw = (j[J_HEAD][0] + face[0] * 2.2 - hd[0] * 2.6, j[J_HEAD][1] + face[1] * 2.2 - hd[1] * 2.6)
            Jw = S(jaw)
            o.add("circle", hc, Jw[0], Jw[1], JAW_R * scale)

        # near side
        leg(J_KNEE_N, J_ANKLE_N, PART_THIGH_N, PART_SHIN_N, PART_FOOT_N, p[P_FTN], SOFT)
        g_arm = len(o.ops)
        arm(J_ELBOW_N, J_WRIST_N, p[P_FAN], PART_ARM_N, SOFT)
        equip_ops(o, a, p, j, S, scale, True)
        equip_ops(o, a, p, j, S, scale, False)
        g_end = len(o.ops)

    # range indicator
    if "range" in a and not reduced:
        r, a0, a1 = a["range"]
        c = S(j[a["rangeJoint"]])
        o.add("arc", TRACK, 2, c[0], c[1], r * scale, a0 if not mirror else 180 - a0, a1 if not mirror else 180 - a1,
              1 if mirror else 0)
    # direction arrows: bound to the active segment, or ON_HOLD once held
    holding = (not a["loop"]) and t_ms >= cycle_ms(a)
    for ar in a.get("arrows", []):
        if not ((ar[-1] == ON_HOLD and holding) or (ar[-1] == seg and not holding)):
            continue
        if ar[0] == ARROW_LINE:
            A, B = S((ar[1], ar[2])), S((ar[3], ar[4]))
            o.add("arrow_line", GREEN, A[0], A[1], B[0], B[1])
        else:
            c = S((ar[1], ar[2]))
            a0, a1 = ar[4], ar[5]
            if mirror:
                a0, a1 = 180 - a0, 180 - a1
            o.add("arrow_arc", GREEN, c[0], c[1], ar[3] * scale, a0, a1)
    if "clip" in a:
        o.add("unclip")
    if XRAY and not natural:
        o.ops = xray_ops(o.ops, [("plain", 0, g_far), ("far", g_far, g_body), ("body", g_body, g_arm),
                                 ("body", g_arm, g_end), ("plain", g_end, len(o.ops))])
    label = a["seq"][seg][4]
    if a["type"] == A_HOLD and t_ms >= cycle_ms(a):
        label = a.get("holdLabel", "HOLD")
    return o.ops, dict(segment=seg, permille=permille, reps=reps, label=label)


# ---------------------------------------------------------------------------
# Monkey C generation
# ---------------------------------------------------------------------------
def mc_num(v):
    """Float literal with up to 2 decimals (keeps 0.25 exact, no "-0.0")."""
    v = round(float(v), 2)
    if v == 0:
        v = 0.0
    txt = ("%.2f" % v).rstrip("0")
    return txt + "0" if txt.endswith(".") else txt


def mc_arr(vals):
    return "[" + ", ".join(mc_num(v) for v in vals) + "]"


def gen_monkeyc():
    order = list(ANIMS.keys())
    out = []
    out.append("// GENERATED by tools/motion/motion_model.py - do not edit by hand.")
    out.append("import Toybox.Lang;\n")
    out.append("//! Exercise animation data: poses (Skeleton.POSE_LEN floats each), segments")
    out.append("//! [fromPose, toPose, durationMs, easing, label], camera [x, y, px per unit],")
    out.append("//! props, highlighted parts, cue, optional clip / range / arrows.")
    out.append("module ExercisePoseData {\n")
    out.append("    var _anims = null;\n")
    out.append("    //! Animation definition for a content exercise id, or null.")
    out.append("    function forExercise(exerciseId) {")
    out.append("        if (exerciseId == null) {\n            return null;\n        }")
    out.append("        if (_anims == null) {\n            _anims = build();\n        }")
    out.append("        return _anims.get(exerciseId);")
    out.append("    }\n")
    out.append("    function build() as Dictionary {")
    out.append("        var d = {};")
    for name in order:
        a = ANIMS[name]
        out.append("        d.put(\"%s\", {" % name)
        out.append("            :type => %d," % a["type"])
        out.append("            :poses => [")
        out.append(",\n".join("                %s" % mc_arr(p) for p in a["poses"]))
        out.append("            ],")
        segs = ", ".join("[%d, %d, %d, %d, \"%s\"]" % tuple(s) for s in a["seq"])
        out.append("            :seq => [%s]," % segs)
        out.append("            :loop => %s," % ("true" if a["loop"] else "false"))
        out.append("            :cam => %s," % mc_arr(a["cam"]))
        out.append("            :props => %d," % a["props"])
        if a.get("view"):
            out.append("            :view => %d," % a["view"])
        if a.get("legs"):
            out.append("            :legs => true,")
        if "pivot" in a:
            out.append("            :pivot => %s," % mc_arr(a["pivot"]))
        if "wallX" in a:
            out.append("            :wallX => %s," % mc_num(a["wallX"]))
        if "wallY" in a:
            out.append("            :wallY => %s," % mc_arr(a["wallY"]))
        if "chair" in a:
            out.append("            :chair => %s," % mc_arr(a["chair"]))
        out.append("            :highlight => %d," % a["highlight"])
        if a.get("muscle"):
            out.append("            :muscle => %d," % a["muscle"])
        if "parts" in a:
            out.append("            :parts => %d," % a["parts"])
        if "handBend" in a:
            out.append("            :handBend => %s," % mc_num(a["handBend"]))
        if "floorHalf" in a:
            out.append("            :floorHalf => %s," % mc_num(a["floorHalf"]))
        out.append("            :cue => \"%s\"," % a["cue"])
        if "holdLabel" in a:
            out.append("            :holdLabel => \"%s\"," % a["holdLabel"])
        if "clip" in a:
            out.append("            :clip => [%s]," % ", ".join(str(int(v)) for v in a["clip"]))
        if "range" in a:
            out.append("            :rangeJoint => %d," % a["rangeJoint"])
            out.append("            :range => %s," % mc_arr(a["range"]))
        arrows = ", ".join("[%d, %s]" % (ar[0], ", ".join(mc_num(v) if i < len(ar) - 2 else str(int(v))
                                                           for i, v in enumerate(ar[1:]))) for ar in a.get("arrows", []))
        out.append("            :arrows => [%s]" % arrows)
        out.append("        });")
    out.append("        return d;")
    out.append("    }")
    out.append("}")
    return "\n".join(out) + "\n"


def bust_arr(t):
    return "[" + ", ".join("[%s, %s, %d, %s]" % (mc_num(q[0]), mc_num(q[1]), q[2], mc_num(q[3])) for q in t) + "]"


def gen_shapes():
    """Anatomical drawing constants for FigureRenderer.mc (same numbers as render())."""
    def arr(v):
        return mc_arr(v)
    foot = ", ".join("[%s, %s]" % (mc_num(x), mc_num(y)) for x, y in FOOT_OUTLINE)
    lines = ["// GENERATED by tools/motion/motion_model.py - do not edit by hand.",
             "import Toybox.Lang;\n",
             "//! Anatomical figure shapes. Half-widths (figure units) at PROFILE_T along",
             "//! each segment for its LEFT and RIGHT normal (limbs pointing down: left =",
             "//! front; torso/neck pointing up: left = back).",
             "module FigureShapes {",
             "    const PROFILE_T = %s;" % arr(PROFILE_T),
             "    const THIGH_L = %s;" % arr(THIGH_L), "    const THIGH_R = %s;" % arr(THIGH_R),
             "    const SHIN_L = %s;" % arr(SHIN_L), "    const SHIN_R = %s;" % arr(SHIN_R),
             "    const UARM_L = %s;" % arr(UARM_L), "    const UARM_R = %s;" % arr(UARM_R),
             "    const FARM_L = %s;" % arr(FARM_L), "    const FARM_R = %s;" % arr(FARM_R),
             "    const HAND_L = %s;" % arr(HAND_L), "    const HAND_R = %s;" % arr(HAND_R),
             "    const NECK_L = %s;" % arr(NECK_L), "    const NECK_R = %s;" % arr(NECK_R),
             "    const HAND_LEN = %s;" % mc_num(HAND_LEN),
             "    const TORSO_N = %d;" % TORSO_N,
             "    const TORSO_BACK = %s;" % arr(TORSO_BACK), "    const TORSO_FRONT = %s;" % arr(TORSO_FRONT),
             "    const HEAD_DRAW_R = %s;" % mc_num(HEAD_DRAW_R), "    const JAW_R = %s;" % mc_num(JAW_R),
             "    //! Foot outline in the foot frame (x along ankle -> toe).",
             "    const FOOT_OUTLINE = [%s];" % foot,
             "}"]
    return "\n".join(lines) + "\n"


def gen_golden():
    calf = ANIMS["calf_stretch"]
    cc = ANIMS["cat_cow"]
    ap = ANIMS["ankle_pumps"]
    j = fk(calf["poses"][1])
    mid, seg, pm, reps = sample(cc, 2000)
    mid_ap, _, _, reps_ap = sample(ap, 5500)
    lines = ["// GENERATED by tools/motion/motion_model.py - golden values for MotionTests.mc.",
             "import Toybox.Lang;\n",
             "(:debug)",
             "module MotionGolden {",
             "    // FK of calf_stretch hold pose (figure units)",
             "    const CALF_HEEL_N = %s;" % mc_arr(j[J_HEEL_N]),
             "    const CALF_WRIST_N = %s;" % mc_arr(j[J_WRIST_N]),
             "    const CALF_KNEE_F = %s;" % mc_arr(j[J_KNEE_F]),
             "    const CALF_HEAD = %s;" % mc_arr(j[J_HEAD]),
             "    // cat_cow sampled at 2000 ms: torso spine value and head angle",
             "    const CC_2000_SPINE = %s;" % mc_num(round(mid[P_SPINE], 1)),
             "    const CC_2000_HEAD = %s;" % mc_num(round(mid[P_HEAD], 1)),
             "    const CC_2000_SEGMENT = %d;" % seg,
             "    // ankle_pumps at 5500 ms: completed reps and near-foot angle",
             "    const AP_5500_REPS = %d;" % reps_ap,
             "    const AP_5500_FOOT = %s;" % mc_num(round(mid_ap[P_FTN], 1)),
             "}"]
    return "\n".join(lines) + "\n"


# ---------------------------------------------------------------------------
# Previews (PIL) + JS frames for the HTML mockup
# ---------------------------------------------------------------------------
def draw_ops_pil(draw, ops, ox, oy, k):
    from PIL import ImageDraw  # noqa: F401

    def P(x, y):
        return (ox + x * k, oy + y * k)

    for op in ops:
        kind = op[0]
        if kind == "outline":
            pts = [P(x, y) for x, y in op[3]]
            draw.line(pts + [pts[0]], fill=op[1], width=max(1, int(op[2] * k)), joint="curve")
        elif kind == "poly":
            draw.polygon([P(x, y) for x, y in op[2]], fill=op[1])
        elif kind == "circle":
            x, y, r = op[2], op[3], op[4] * k
            cx_, cy_ = P(x, y)
            draw.ellipse([cx_ - r, cy_ - r, cx_ + r, cy_ + r], fill=op[1])
        elif kind == "line":
            draw.line([P(op[3], op[4]), P(op[5], op[6])], fill=op[1], width=max(1, int(op[2] * k)))
        elif kind == "ellipse":
            cx_, cy_ = P(op[2], op[3])
            rx, ry = op[4] * k, op[5] * k
            draw.ellipse([cx_ - rx, cy_ - ry, cx_ + rx, cy_ + ry], fill=op[1])
        elif kind == "polyline":
            draw.line([P(x, y) for x, y in op[3]], fill=op[1], width=max(1, int(op[2] * k)), joint="curve")
        elif kind in ("arc", "arrow_arc"):
            if kind == "arc":
                _, color, wdt, cx_, cy_, r, a0, a1, _cw = op
            else:
                _, color, cx_, cy_, r, a0, a1 = op
                wdt = 2
            c = P(cx_, cy_)
            rr = r * k
            lo, hi = sorted((-a0, -a1))
            draw.arc([c[0] - rr, c[1] - rr, c[0] + rr, c[1] + rr], lo, hi, fill=color, width=max(1, int(wdt * k)))
            if kind == "arrow_arc":
                tip = (c[0] + rr * math.cos(d2r(-a1)), c[1] + rr * math.sin(d2r(-a1)))
                sgn = 1 if a1 > a0 else -1
                tang = d2r(-a1 - sgn * 90)
                _arrow_head(draw, tip, (math.cos(tang), math.sin(tang)), color, k)
        elif kind == "arrow_line":
            a, b = P(op[2], op[3]), P(op[4], op[5])
            draw.line([a, b], fill=op[1], width=max(1, int(2 * k)))
            d = (b[0] - a[0], b[1] - a[1])
            ln = math.hypot(*d) or 1
            _arrow_head(draw, b, (d[0] / ln, d[1] / ln), op[1], k)


def _arrow_head(draw, tip, d, color, k):
    s = 5 * k
    nx, ny = -d[1], d[0]
    base = (tip[0] - d[0] * s, tip[1] - d[1] * s)
    draw.polygon([tip, (base[0] + nx * s * 0.6, base[1] + ny * s * 0.6), (base[0] - nx * s * 0.6, base[1] - ny * s * 0.6)],
                 fill=color)


def previews():
    try:
        from PIL import Image, ImageDraw
    except ImportError:
        print("PIL not available: skipping previews")
        return
    out_dir = os.path.join(ROOT, "docs", "mockups")
    os.makedirs(out_dir, exist_ok=True)
    k = 4
    for name, a in ANIMS.items():
        total = cycle_ms(a)
        times = [int(total * i / 7) for i in range(8)] if a["loop"] else [0, 300, 600, 900, 1200, 2000, 4000, 8000]
        cell = 170
        img = Image.new("RGB", (cell * len(times) * k, cell * k), "#000000")
        dr = ImageDraw.Draw(img)
        for i, t in enumerate(times):
            ops, info = render(a, t, (cell / 2, cell / 2))
            clip = next((op for op in ops if op[0] == "clip"), None)
            ops = [op for op in ops if op[0] not in ("clip", "unclip")]
            tile = Image.new("RGB", (cell * k, cell * k), "#000000")
            draw_ops_pil(ImageDraw.Draw(tile), ops, 0, 0, k)
            if clip:                                   # same clip rect the watch uses
                mask = Image.new("L", tile.size, 0)
                ImageDraw.Draw(mask).rectangle([clip[1] * k, clip[2] * k, (clip[1] + clip[3]) * k,
                                                (clip[2] + clip[4]) * k], fill=255)
                tile = Image.composite(tile, Image.new("RGB", tile.size, "#000000"), mask)
            img.paste(tile, (i * cell * k, 0))
            dr.text((i * cell * k + 16, 10), "%d ms  %s  rep %d" % (t, info["label"], info["reps"]), fill="#8A918C",
                    font_size=22)
        # supersampled: drawn at 2x, downsampled -> approximates on-device anti-aliasing
        img = img.resize((img.width // 2, img.height // 2), Image.LANCZOS)
        img.save(os.path.join(out_dir, "motion-%s.png" % name.replace("_", "-")))
    print("previews -> docs/mockups/motion-*.png")


def gen_js(box):
    """Frames for the HTML mockup HUD (one representative time per exercise)."""
    frames = {}
    for name, a in ANIMS.items():
        frames[name] = {}
        for t in (0, 600, 2000, 5500, 9000):
            for mirror in (False, True):
                ops, info = render(a, t, box, mirror=mirror)
                frames[name]["%d%s" % (t, "m" if mirror else "")] = dict(ops=ops, info=info)
    return "window.FIGURE_FRAMES = " + json.dumps(frames) + ";\n"


# HUD ring: centre y 186, inner edge r84; figures keep >= 6 px clear (r78).
RING_CY, RING_KEEP = 186.0, 78.0


def check_ring():
    """Every frame (50 ms steps, both sides) must stay inside the HUD ring."""
    problems = []
    for name, a in ANIMS.items():
        span = cycle_ms(a) + (2000 if not a["loop"] else 0)
        worst = 0.0
        for t in range(0, span + 1, 50):
            for mirror in (False, True):
                ops, _ = render(a, t, (195.0, FIG_CY), mirror=mirror)
                clip = next((op for op in ops if op[0] == "clip"), None)
                pts = []
                for op in ops:
                    if op[0] == "poly":
                        pts += op[2]
                    elif op[0] == "circle":
                        pts += [[op[2] + dx * op[4], op[3] + dy * op[4]] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
                    elif op[0] == "ellipse":
                        pts += [[op[2] + dx * op[4], op[3] + dy * op[5]] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
                    elif op[0] == "polyline":
                        pts += op[3]
                    elif op[0] in ("line", "arrow_line"):
                        o = op[3:] if op[0] == "line" else op[2:]
                        pts += [[o[0], o[1]], [o[2], o[3]]]
                    elif op[0] in ("arc", "arrow_arc"):
                        cx_, cy_, r = (op[3], op[4], op[5]) if op[0] == "arc" else (op[2], op[3], op[4])
                        a0, a1 = (op[6], op[7]) if op[0] == "arc" else (op[5], op[6])
                        for i in range(9):
                            ang = d2r(a0 + (a1 - a0) * i / 8)
                            pts.append([cx_ + r * math.cos(ang), cy_ - r * math.sin(ang)])
                for x, y in pts:
                    if clip:
                        x = min(max(x, clip[1]), clip[1] + clip[3])
                        y = min(max(y, clip[2]), clip[2] + clip[4])
                    d = math.hypot(x - 195.0, y - RING_CY)
                    worst = max(worst, d)
        if worst > RING_KEEP:
            problems.append("%s: figure reaches r%.1f from the ring centre (limit %.0f)" % (name, worst, RING_KEEP))
        print("  %-12s max radius %.1f / %.0f" % (name, worst, RING_KEEP))
    return problems


def main():
    global XRAY
    style = XRAY
    problems = validate()
    XRAY = False                      # ring fit for the default (natural) figure
    print("ring check, natural figure:")
    problems += check_ring()
    XRAY = True                       # X-ray rim: report only (unchanged style)
    print("ring check, X-ray figure (warnings only):")
    for w in check_ring():
        print("  WARNING " + w)
    XRAY = style
    print("body map check:")
    problems += check_body_map()
    if problems:
        print("POSE VALIDATION FAILED:")
        for p in problems:
            print("  " + p)
        sys.exit(1)
    print("pose validation: ok (%d animations)" % len(ANIMS))
    for name, a in ANIMS.items():
        print("  %-12s poses=%s" % (name, [[round(v, 1) for v in p] for p in a["poses"]]))
    mc_dir = os.path.join(ROOT, "source", "Motion", "Exercise")
    os.makedirs(mc_dir, exist_ok=True)
    with open(os.path.join(mc_dir, "ExercisePoseData.mc"), "w") as f:
        f.write(gen_monkeyc())
    with open(os.path.join(mc_dir, "FigureShapes.mc"), "w") as f:
        f.write(gen_shapes())
    with open(os.path.join(ROOT, "source", "Tests", "MotionGolden.mc"), "w") as f:
        f.write(gen_golden())
    with open(os.path.join(ROOT, "tools", "mockups", "figure_frames.js"), "w") as f:
        f.write(gen_js((195.0, FIG_CY)))
    previews()


if __name__ == "__main__":
    main()
