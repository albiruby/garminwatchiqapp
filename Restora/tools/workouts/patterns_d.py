"""Stage D movement patterns for the core: crunches, sit-ups, leg raises,
hollow holds, dead bugs, Russian twists, back extensions, ab rollouts,
hanging raises and kneeling cable crunches.

Same conventions as patterns.py: side view, +x is the direction the figure
faces (supine: head toward -x, legs toward +x)."""
import math

import patterns as pt  # noqa: F401  (sets sys.path)
import motion_model as mm
from motion_model import (P_X, P_Y, P_SPINE, P_TORSO, P_HEAD, P_UAN, P_FAN, P_UAF, P_FAF,
                          P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF, POSE_LEN,
                          TORSO, THIGH, SHIN, ANKLE_H, FLAT_FOOT, NEUTRAL_ANKLE,
                          A_REPETITION, A_HOLD, PROP_FLOOR, EASE_LINEAR, ik)
from patterns import lerp, smooth, torso_axes, arm_ik, M_ABS, M_HIPF, M_BACK, M_GLUTE, M_SHLD
from patterns_c import (_anim, _surface, _ball, _w, _dir, hands_at, ARM, LEG, KNEE_Y, HAND_Y, CORE, EIO,
                        R_SWISS, R_MED, BALL_SW, BALL_MED)

SY = 5.6                   # hip / shoulder line above the floor when lying
FEET = (22.0, ANKLE_H)     # planted feet for bent-knee floor work
SEAT_Y = 5.0               # hip height when sitting on the floor
HIPF = mm.PART_THIGH_N | mm.PART_THIGH_F


# ---------------------------------------------------------------------------
# Building blocks
# ---------------------------------------------------------------------------
def set_legs(p, legs, d=0.0, near=None):
    """legs: "bent" (feet planted at FEET), "table" (90-90), ("straight", angle),
    ("knees", thigh, shin) absolute; near overrides the near leg only."""
    hip = (p[P_X], p[P_Y])

    def one(spec, th_i, sh_i, ft_i, dx):
        if spec == "bent":
            th, sh = ik(hip, (FEET[0] + dx, FEET[1]), THIGH, SHIN, 1)
            p[th_i], p[sh_i], p[ft_i] = th, sh, FLAT_FOOT
        elif spec == "table":
            p[th_i], p[sh_i] = 90.0, 0.0
            p[ft_i] = round(NEUTRAL_ANKLE - 25.0, 1)
        elif spec[0] == "straight":
            p[th_i] = p[sh_i] = round(spec[1], 1)
            p[ft_i] = round(spec[1] + NEUTRAL_ANKLE - 35.0, 1)
        elif spec[0] == "knees":
            p[th_i], p[sh_i] = round(spec[1], 1), round(spec[2], 1)
            p[ft_i] = round(spec[2] + NEUTRAL_ANKLE - 25.0, 1)
    one(near if near is not None else legs, P_THN, P_SHN, P_FTN, 0.0)
    one(legs, P_THF, P_SHF, P_FTF, 0.6)
    return p


def set_arm_style(p, style):
    t = p[P_TORSO]
    if style == "head":            # hands behind the head, elbows wide
        p[P_UAN], p[P_FAN] = round(t - 60.0, 1), round(t + 62.0, 1)
        p[P_UAF], p[P_FAF] = round(t - 58.0, 1), round(t + 63.0, 1)
    elif style == "reach":         # arms long toward the knees
        a = max(t - 158.0, -38.0)
        p[P_UAN] = p[P_FAN] = round(a, 1)
        p[P_UAF] = p[P_FAF] = round(a + 2.0, 1)
    elif style == "overhead":      # arms long past the head
        p[P_UAN] = p[P_FAN] = round(t - 4.0, 1)
        p[P_UAF] = p[P_FAF] = round(t - 2.0, 1)
    elif style == "up":            # arms to the ceiling
        p[P_UAN], p[P_FAN], p[P_UAF], p[P_FAF] = 90.0, 92.0, 94.0, 96.0
    elif style == "floor":         # arms long on the floor beside the body
        sh = torso_axes(p)[3]
        a = math.degrees(math.asin(max(-1.0, min(1.0, (2.2 - sh[1]) / ARM))))
        p[P_UAN], p[P_FAN] = round(a - 1.0, 1), round(a + 1.0, 1)
        p[P_UAF], p[P_FAF] = round(a, 1), round(a + 2.0, 1)
    elif style == "chest":         # weight held on the chest
        p[P_UAN], p[P_FAN] = round(t - 150.0, 1), round(t - 25.0, 1)
        p[P_UAF], p[P_FAF] = round(t - 148.0, 1), round(t - 23.0, 1)
    return p


def supine(tor=180.0, spine=0.0, head=2.0, arms="head", legs="bent", hip=(0.0, SY), near=None):
    p = [0.0] * POSE_LEN
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_TORSO] = round(tor, 1)
    p[P_SPINE] = round(spine, 2)
    p[P_HEAD] = round(tor - head, 1)
    set_legs(p, legs, near=near)
    set_arm_style(p, arms)
    return p


def rotate_pose(p, deg, pivot):
    """Rock the whole rigid body by deg around a floor point."""
    q = list(p)
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    dx, dy = p[P_X] - pivot[0], p[P_Y] - pivot[1]
    q[P_X] = round(pivot[0] + dx * c - dy * s, 2)
    q[P_Y] = round(pivot[1] + dx * s + dy * c, 2)
    for i in (P_TORSO, P_HEAD, P_UAN, P_FAN, P_UAF, P_FAF, P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF):
        q[i] = round(p[i] + deg, 1)
    return q


def _rep(frames, up="CURL", down="LOWER", t_up=240, t_dn=280, pause=200, top_hold=150):
    n = len(frames) - 1
    seq = [[i, i + 1, t_up, EASE_LINEAR, up] for i in range(n)]
    seq += [[n, n, top_hold, EASE_LINEAR, up]]
    seq += [[n - i, n - i - 1, t_dn, EASE_LINEAR, down] for i in range(n)]
    seq += [[0, 0, pause, EASE_LINEAR, down]]
    return seq


# ---------------------------------------------------------------------------
# Crunches and sit-ups (hips stay on the floor, the torso curls)
# ---------------------------------------------------------------------------
def crunch_anim(cue=0, arms="head", legs="bent", tor_top=152.0, spine_top=2.6, equip=None, ball=False,
                knee_drive=False, n=3):
    frames = []
    if ball:
        hip0 = (0.0, 2 * R_SWISS + 2.0)
        lo, hi = 196.0, 160.0
    else:
        hip0 = (0.0, SY)
        lo, hi = 180.0, tor_top
    for i in range(n + 1):
        d = smooth(i / n)
        p = supine(lerp(lo, hi, d), lerp(0.0, spine_top, d), lerp(2.0, 26.0, d), arms, legs, hip0)
        if ball:
            set_legs(p, "bent")
            th, sh = ik(hip0, (30.0, ANKLE_H), THIGH, SHIN, 1)
            p[P_THN], p[P_SHN] = th, sh
            th, sh = ik(hip0, (30.6, ANKLE_H), THIGH, SHIN, 1)
            p[P_THF], p[P_SHF] = th, sh
        if knee_drive:
            th = lerp(90.0, 118.0, d)
            p[P_THN] = p[P_THF] = round(th, 1)
            p[P_SHN] = p[P_SHF] = round(th - 95.0, 1)
            p[P_FTN] = p[P_FTF] = round(p[P_SHN] + NEUTRAL_ANKLE - 25.0, 1)
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames), cue, M_ABS, highlight=CORE, equip=equip, handBend=0.0,
              floorHalf=44.0)
    if ball:
        _ball(a, 0.0, R_SWISS, R_SWISS, BALL_SW)
    return a


def bicycle_anim(cue=0):
    """Shoulders up, hands at the head; knees take turns toward the chest."""
    base = supine(158.0, 2.2, 24.0, "head", "table")
    a = list(base)
    set_legs(a, ("knees", 30.0, 24.0), near=("knees", 122.0, 28.0))
    b = list(base)
    set_legs(b, ("knees", 122.0, 28.0), near=("knees", 30.0, 24.0))
    b[P_TORSO] = round(b[P_TORSO] + 3.0, 1)
    frames = [a, b]
    seq = [[0, 1, 450, EIO, "TWIST"], [1, 0, 450, EIO, "TWIST"]]
    return _anim(A_REPETITION, frames, seq, cue, M_ABS | M_HIPF, highlight=CORE | HIPF, handBend=0.0,
                 floorHalf=44.0)


def situp_anim(cue=0, kind="situp", arms="reach", equip=None):
    """kind: situp (knees bent, all the way up), rollup (legs long, reach past
    the toes), vup (legs and torso rise together), jackknife (arms overhead
    to the toes)."""
    frames = []
    n = 4
    for i in range(n + 1):
        d = smooth(i / n)
        if kind == "situp":
            p = supine(lerp(180.0, 92.0, d), lerp(0.0, 3.2, math.sin(math.pi * d)), lerp(2.0, 10.0, d),
                       arms, "bent")
        elif kind == "rollup":
            tor = lerp(180.0, 70.0, d)
            p = supine(tor, 3.0 * d * d, lerp(2.0, 28.0, d), "overhead" if d < 0.3 else "reach",
                       ("straight", 0.0))
            set_arm_style(p, "overhead" if i == 0 else "reach")
        else:   # vup / jackknife: balance on the seat
            tor = lerp(178.0, 128.0, d)
            p = supine(tor, lerp(0.0, 2.0, d), lerp(2.0, 12.0, d), "overhead" if i == 0 else "reach",
                       ("straight", lerp(4.0, 52.0, d)))
            if kind == "jackknife" and i > 0:
                set_arm_style(p, "reach")
        frames.append(p)
    up = "RISE" if kind == "situp" else "CURL"
    a = _anim(A_REPETITION, frames, _rep(frames, up, "LOWER", 260, 300), cue, M_ABS | M_HIPF,
              highlight=CORE | HIPF, equip=equip, handBend=0.0, floorHalf=44.0)
    return a


def reverse_crunch_anim(cue=0, bench=False):
    """Knees curl toward the chest and the hips peel off the floor."""
    sh_y = SY + (16.0 if bench else 0.0)
    sh = (-30.0, sh_y)
    frames = []
    n = 3
    for i in range(n + 1):
        d = smooth(i / n)
        tor = lerp(180.0, 200.0, d)
        hip = (sh[0] - TORSO * math.cos(math.radians(tor)), sh[1] - TORSO * math.sin(math.radians(tor)))
        p = supine(tor, lerp(0.0, 1.0, d), 2.0, "floor", "table", hip)
        p[P_HEAD] = 178.0
        th = lerp(90.0, 135.0, d)
        set_legs(p, ("knees", th, th - lerp(90.0, 100.0, d)))
        if bench:
            p[P_UAN], p[P_FAN] = 150.0, 60.0      # hands hold the bench behind the head
            p[P_UAF], p[P_FAF] = 152.0, 62.0
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames), cue, M_ABS | M_HIPF, highlight=CORE | HIPF, handBend=0.0,
              floorHalf=44.0)
    if bench:
        _surface(a, sh[0] - 14.0, sh[0] + 34.0, 16.0)
    return a


# ---------------------------------------------------------------------------
# Leg work from lying on the back
# ---------------------------------------------------------------------------
def leg_raise_anim(cue=0, kind="raise"):
    """raise / lever: straight legs up and down; flutter / scissor: legs
    take turns; circle: legs draw a small loop."""
    def lie(near, far, tor=180.0):
        p = supine(tor, 0.0, 2.0, "floor", ("straight", far), near=("straight", near))
        return p
    if kind in ("raise", "lever"):
        top = 80.0 if kind == "raise" else 55.0
        frames = [lie(lerp(8.0, top, smooth(i / 3)), lerp(8.0, top, smooth(i / 3))) for i in range(4)]
        seq = _rep(frames, "LIFT", "LOWER", 260, 300)
        kind_a = A_REPETITION
    elif kind in ("flutter", "scissor"):
        lo_, hi_ = (12.0, 30.0) if kind == "flutter" else (15.0, 55.0)
        frames = [lie(lo_, hi_, 168.0), lie(hi_, lo_, 168.0)]
        for f in frames:
            f[P_HEAD] = round(f[P_TORSO] - 18.0, 1)
            f[P_SPINE] = 1.6
        t = 240 if kind == "flutter" else 420
        seq = [[0, 1, t, EIO, "KICK"], [1, 0, t, EIO, "KICK"]]
        kind_a = A_REPETITION
    else:   # circle
        pts = [(40.0, 40.0), (55.0, 55.0), (40.0, 40.0), (25.0, 25.0)]
        frames = [lie(a, b) for a, b in pts]
        seq = [[i, (i + 1) % 4, 300, EIO, "CIRCLE"] for i in range(4)]
        kind_a = A_REPETITION
    return _anim(kind_a, frames, seq, cue, M_ABS | M_HIPF, highlight=CORE | HIPF, handBend=0.0,
                 floorHalf=44.0)


def hollow_anim(cue=0, rock=False):
    p = supine(168.0, 1.8, 16.0, "overhead", ("straight", 16.0))
    q = supine(180.0, 0.0, 2.0, "overhead", ("straight", 4.0))
    if rock:
        frames = [rotate_pose(p, -5.0, (-10.0, 0.0)), rotate_pose(p, 5.0, (-10.0, 0.0))]
        for f in frames:
            f[P_Y] = round(f[P_Y] + 1.4, 2)
        seq = [[0, 1, 500, EIO, "ROCK"], [1, 0, 500, EIO, "ROCK"]]
        return _anim(A_REPETITION, frames, seq, cue, M_ABS, highlight=CORE, handBend=0.0, floorHalf=44.0)
    seq = [[0, 1, 900, EIO, "LIFT"]]
    return _anim(A_HOLD, [q, p], seq, cue, M_ABS, highlight=CORE, handBend=0.0, floorHalf=44.0)


def dead_bug_anim(cue=0):
    base = supine(180.0, 0.0, 2.0, "up", "table")
    ext = list(base)
    set_legs(ext, "table", near=("straight", 14.0))
    ext[P_UAF] = ext[P_FAF] = 170.0           # far arm reaches past the head
    frames = [base, ext]
    seq = [[0, 1, 650, EIO, "REACH"], [1, 1, 200, EASE_LINEAR, "REACH"], [1, 0, 650, EIO, "RETURN"],
           [0, 0, 200, EASE_LINEAR, "RETURN"]]
    return _anim(A_REPETITION, frames, seq, cue, M_ABS, highlight=CORE, handBend=0.0, floorHalf=44.0)


# ---------------------------------------------------------------------------
# Seated: Russian twist, V hold, L-sit
# ---------------------------------------------------------------------------
def seated(tor=125.0, legs="bent", feet_up=False, head=-8.0):
    p = [0.0] * POSE_LEN
    p[P_X], p[P_Y] = 0.0, SEAT_Y
    p[P_TORSO] = round(tor, 1)
    p[P_SPINE] = 1.2
    p[P_HEAD] = round(tor + head - (tor - 90.0) * 0.7, 1)
    hip = (0.0, SEAT_Y)
    if legs == "bent":
        foot = (26.0, ANKLE_H + (14.0 if feet_up else 0.0))
        th, sh = ik(hip, foot, THIGH, SHIN, 1)
        p[P_THN], p[P_SHN] = th, sh
        th, sh = ik(hip, (foot[0] + 0.6, foot[1]), THIGH, SHIN, 1)
        p[P_THF], p[P_SHF] = th, sh
        p[P_FTN] = p[P_FTF] = FLAT_FOOT if not feet_up else round(sh + NEUTRAL_ANKLE - 20.0, 1)
    else:
        a = legs[1]
        p[P_THN] = p[P_SHN] = p[P_THF] = p[P_SHF] = round(a, 1)
        p[P_FTN] = p[P_FTF] = round(a + NEUTRAL_ANKLE - 30.0, 1)
    return p


def russian_twist_anim(cue=0, feet_up=False, equip=None):
    """Lean back and turn: in side view the hands sweep from one hip to the other."""
    a = seated(128.0, "bent", feet_up)
    b = list(a)
    sh = torso_axes(a)[3]
    hands_a = (sh[0] + 20.0, sh[1] - 12.0)     # near hip side, low
    hands_b = (sh[0] + 26.0, sh[1] - 4.0)      # turned the other way: hands high across the body
    arm_ik(a, "n", hands_a, 1)
    arm_ik(a, "f", (hands_a[0] + 0.6, hands_a[1]), 1)
    arm_ik(b, "n", hands_b, 1)
    arm_ik(b, "f", (hands_b[0] + 0.6, hands_b[1]), 1)
    b[P_SPINE] = -0.6
    frames = [a, b]
    seq = [[0, 1, 420, EIO, "TWIST"], [1, 0, 420, EIO, "TWIST"]]
    return _anim(A_REPETITION, frames, seq, cue, M_ABS, highlight=CORE, equip=equip, handBend=0.0)


def lsit_anim(cue=0):
    """Hands beside the hips push the body off the floor, legs long."""
    lo = seated(92.0, ("straight", 0.0))
    hi = seated(92.0, ("straight", 4.0))
    hi[P_Y] = round(SEAT_Y + 3.5, 2)
    for p in (lo, hi):
        p[P_SPINE] = 0.0
        p[P_HEAD] = 88.0
        hands_at(p, (p[P_X] + 1.0, HAND_Y), -1)
    seq = [[0, 1, 700, EIO, "LIFT"]]
    return _anim(A_HOLD, [lo, hi], seq, cue, M_ABS | M_HIPF | M_SHLD, highlight=CORE | HIPF)


# ---------------------------------------------------------------------------
# Prone: superman, swimming, back extension
# ---------------------------------------------------------------------------
PRONE_Y = 4.6


def prone(tor=0.0, lift=0.0, arms_lift=0.0, near_leg=None, far_arm=None):
    p = [0.0] * POSE_LEN
    p[P_X], p[P_Y] = 0.0, PRONE_Y
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = round(tor + 6.0 + tor * 0.4, 1)
    leg = 180.0 - lift
    for th, sh, ft in ((P_THN, P_SHN, P_FTN), (P_THF, P_SHF, P_FTF)):
        p[th] = p[sh] = round(leg, 1)
        p[ft] = round(leg + NEUTRAL_ANKLE - 50.0, 1)
    if near_leg is not None:
        p[P_THN] = p[P_SHN] = round(180.0 - near_leg, 1)
        p[P_FTN] = round(p[P_SHN] + NEUTRAL_ANKLE - 50.0, 1)
    arm = tor + arms_lift
    p[P_UAN], p[P_FAN] = round(arm, 1), round(arm + 2.0, 1)
    p[P_UAF], p[P_FAF] = round(arm + (far_arm if far_arm is not None else 0.0) + 1.0, 1), round(arm + 3.0, 1)
    return p


def superman_anim(cue=0, kind="hold"):
    """hold: arms and legs lift together; swim: opposite arm and leg take turns."""
    flat = prone(0.0, 0.0, 0.0)
    if kind == "swim":
        a = prone(10.0, 6.0, 4.0, near_leg=12.0, far_arm=-6.0)
        b = prone(10.0, 6.0, 4.0, near_leg=2.0, far_arm=8.0)
        seq = [[0, 1, 320, EIO, "KICK"], [1, 0, 320, EIO, "KICK"]]
        return _anim(A_REPETITION, [a, b], seq, cue, M_BACK | M_GLUTE, highlight=CORE | HIPF, handBend=0.0)
    up = prone(14.0, 10.0, 6.0)
    seq = [[0, 1, 800, EIO, "LIFT"], [1, 1, 500, EASE_LINEAR, "LIFT"], [1, 0, 800, EIO, "LOWER"],
           [0, 0, 300, EASE_LINEAR, "LOWER"]]
    return _anim(A_REPETITION, [flat, up], seq, cue, M_BACK | M_GLUTE, highlight=CORE | HIPF, handBend=0.0)


# ---------------------------------------------------------------------------
# Kneeling: ab rollout, kneeling cable crunch, quadruped
# ---------------------------------------------------------------------------
def kneel(thigh_up, tor, knee=(0.0, KNEE_Y)):
    """Knee on the floor, thigh rising at thigh_up (knee -> hip), shins flat behind."""
    p = [0.0] * POSE_LEN
    t = _dir(thigh_up)
    hip = (knee[0] + THIGH * t[0], knee[1] + THIGH * t[1])
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = round(tor + 8.0, 1)
    for th, sh, ft in ((P_THN, P_SHN, P_FTN), (P_THF, P_SHF, P_FTF)):
        p[th] = _w(thigh_up + 180.0)
        p[sh] = 180.0
        p[ft] = 191.0
    return p


def rollout_anim(cue=0, implement="wheel", equip=None):
    wy = {"wheel": 7.0, "barbell": mm.EQ_R_PLATE, "ball": R_SWISS * 2.0 - 1.0}[implement]
    frames = []
    r = ARM - 1.0
    for i in range(5):
        d = i / 4.0
        thigh_up = lerp(90.0, 28.0, d)
        arm = lerp(95.0, 162.0, d)
        p = kneel(thigh_up, 0.0)
        sh_y = wy + r * math.sin(math.radians(arm))
        s_ = max(-1.0, min(1.0, (sh_y - p[P_Y]) / TORSO))
        tor = math.degrees(math.asin(s_))
        p[P_TORSO] = round(tor, 1)
        sh = torso_axes(p)[3]
        hand = (sh[0] - r * math.cos(math.radians(arm)), sh[1] - r * math.sin(math.radians(arm)))
        hands_at(p, hand, -1)
        p[P_HEAD] = round(tor + 4.0, 1)
        frames.append(p)
    seq = _rep(frames, "ROLL", "RETURN", 260, 240, 250, 200)
    a = _anim(A_REPETITION, frames, seq, cue, M_ABS | M_SHLD, highlight=CORE | mm.PART_ARM_N, equip=equip,
              handBend=20.0)
    if implement == "ball":
        j0 = mm.fk(frames[0])
        _ball(a, j0[mm.J_WRIST_N][0] + 4.0, R_SWISS, R_SWISS, BALL_SW)
    return a


def kneeling_crunch_anim(cue=0, oblique=False):
    """Kneeling, hands by the head (rope); the torso curls down toward the floor."""
    frames = []
    n = 3
    for i in range(n + 1):
        d = smooth(i / n)
        p = kneel(88.0, lerp(82.0, 18.0, d))
        p[P_SPINE] = round(lerp(0.0, -3.0, d), 2)
        p[P_HEAD] = round(p[P_TORSO] - lerp(0.0, 30.0, d), 1)
        t = p[P_TORSO]
        p[P_UAN], p[P_FAN] = round(t + 50.0, 1), round(t - 96.0, 1)
        p[P_UAF], p[P_FAF] = round(t + 48.0, 1), round(t - 97.0, 1)
        frames.append(p)
    return _anim(A_REPETITION, frames, _rep(frames, "CURL", "RETURN", 240, 280), cue, M_ABS, highlight=CORE,
                 handBend=0.0)


def quadruped(spine=0.0, head=0.0):
    """Hands under shoulders, knees under hips, back level."""
    hip_y = KNEE_Y + THIGH
    p = kneel(90.0, 0.0)
    p[P_TORSO] = 0.0
    p[P_SPINE] = round(spine, 2)
    p[P_HEAD] = round(head, 1)
    sh = torso_axes(p)[3]
    hands_at(p, (sh[0] + 1.0, HAND_Y), -1)
    p[P_Y] = round(hip_y, 2)
    return p


def bird_dog_anim(cue=0):
    a = quadruped(0.0, 4.0)
    b = list(a)
    b[P_THN] = 180.0 - 2.0
    b[P_SHN] = 178.0
    b[P_FTN] = round(178.0 + NEUTRAL_ANKLE - 50.0, 1)
    b[P_UAF] = b[P_FAF] = 4.0
    seq = [[0, 1, 650, EIO, "REACH"], [1, 1, 300, EASE_LINEAR, "REACH"], [1, 0, 650, EIO, "RETURN"],
           [0, 0, 200, EASE_LINEAR, "RETURN"]]
    return _anim(A_REPETITION, [a, b], seq, cue, M_BACK | M_GLUTE | M_ABS, highlight=CORE | HIPF)


# ---------------------------------------------------------------------------
# Hanging from a bar
# ---------------------------------------------------------------------------
BAR_Y = 124.0


def hang(tor=90.0, thigh=-90.0, shin=-90.0, hip_dx=0.0):
    p = [0.0] * POSE_LEN
    t = _dir(tor)
    sh = (hip_dx, BAR_Y - ARM + 0.5)
    hip = (sh[0] - TORSO * t[0], sh[1] - TORSO * t[1])
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = round(tor - 4.0, 1)
    p[P_THN] = p[P_THF] = round(thigh, 1)
    p[P_SHN] = p[P_SHF] = round(shin, 1)
    p[P_FTN] = p[P_FTF] = round(shin + NEUTRAL_ANKLE - 40.0, 1)
    hands_at(p, (sh[0] + 0.5, BAR_Y), -1)
    return p


def hanging_raise_anim(cue=0, kind="knees"):
    down = hang()
    if kind == "knees":
        up = hang(96.0, 8.0, -80.0)
    elif kind == "toes":
        up = hang(130.0, 92.0, 92.0)
    else:   # straight legs to horizontal
        up = hang(98.0, 2.0, 2.0)
    frames = [down, up]
    seq = [[0, 1, 650, EIO, "LIFT"], [1, 1, 200, EASE_LINEAR, "LIFT"], [1, 0, 700, EIO, "LOWER"],
           [0, 0, 250, EASE_LINEAR, "LOWER"]]
    a = _anim(A_REPETITION, frames, seq, cue, M_ABS | M_HIPF, highlight=CORE | HIPF,
              equip=[mm.EQ_BAR, 0, 0], handBend=0.0)
    return pull_bar(a, down)


def pull_bar(a, p):
    """A pull-up station seen side on: the top beam with a post at each end."""
    x = torso_axes(p)[3][0]
    return _surface(a, x - 24.0, x + 58.0, BAR_Y + 1.6)


def cat_cow_anim(cue=0):
    """On hands and knees: round the back up, then let it sag with the chest open."""
    cat = quadruped(2.6, -24.0)
    cow = quadruped(-2.2, 22.0)
    seq = [[0, 1, 1100, EIO, "ROUND"], [1, 1, 300, EASE_LINEAR, "ROUND"], [1, 0, 1100, EIO, "ARCH"],
           [0, 0, 300, EASE_LINEAR, "ARCH"]]
    return _anim(A_REPETITION, [cow, cat], seq, cue, M_BACK | M_ABS, highlight=CORE)
