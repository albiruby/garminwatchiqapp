"""Stage C movement patterns on the floor: planks, push-ups, mountain
climbers, pikes, bear crawls, inchworms, reverse planks and bridges.

Same conventions as patterns.py: side view, +x is the direction the figure
faces (prone: head toward +x, supine: head toward -x)."""
import math

import patterns as pt  # noqa: F401  (sets sys.path)
import motion_model as mm
from motion_model import (P_X, P_Y, P_TORSO, P_HEAD, P_UAN, P_FAN, P_UAF, P_FAF,
                          P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF, POSE_LEN,
                          TORSO, UARM, FARM, THIGH, SHIN, FOOT, ANKLE_H, FLAT_FOOT, NEUTRAL_ANKLE,
                          A_REPETITION, A_HOLD, PROP_FLOOR, PROP_BENCH, PROP_BALL,
                          EASE_LINEAR, d2r, ik)
from patterns import (lerp, smooth, grip, set_arms, arm_ik, torso_axes, squat_pose, ref_unwrap, unwrap,
                      M_QUAD, M_HAM, M_GLUTE, M_HIPF, M_BACK, M_CHEST, M_SHLD, M_ABS, LEG_PARTS)

ARM = UARM + FARM
LEG = THIGH + SHIN
HAND_Y = 1.8              # wrist height with the palm flat on the floor (handBend 90)
SH_HAND = ARM + HAND_Y - 1.0   # shoulder height above the floor, arms straight down
KNEE_Y = 2.4              # knee joint centre when kneeling on the floor
ELBOW_Y = 2.2             # elbow joint centre on the floor (forearm plank)
CORE = mm.PART_TORSO
EIO = mm.EASE_IN_OUT_SINE
BALL_SW, BALL_BOSU, BALL_MED = 0, 1, 2
R_SWISS, R_BOSU, R_MED = 11.0, 9.0, 5.0


def _w(a):
    return round((a + 180.0) % 360.0 - 180.0, 1)


def _dir(a):
    return math.cos(d2r(a)), math.sin(d2r(a))


# ---------------------------------------------------------------------------
# Prone body: a straight line from the feet (or knees) to the shoulders
# ---------------------------------------------------------------------------
def body_on_toes(theta, toe=(0.0, 0.0), dors=18.0):
    """Rigid body rising at theta (ankle -> shoulder), on the balls of the feet."""
    p = [0.0] * POSE_LEN
    shin = theta + 180.0
    foot = shin + NEUTRAL_ANKLE + dors
    f = _dir(foot)
    ankle = (toe[0] - FOOT * f[0], toe[1] - FOOT * f[1])
    t = _dir(theta)
    hip = (ankle[0] + LEG * t[0], ankle[1] + LEG * t[1])
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_THN] = p[P_SHN] = _w(shin)
    p[P_THF], p[P_SHF] = p[P_THN], p[P_SHN]
    p[P_FTN] = p[P_FTF] = _w(foot)
    p[P_TORSO] = round(theta, 1)
    p[P_HEAD] = round(theta + 6.0, 1)
    return p


def body_on_knees(theta, knee=(0.0, KNEE_Y), shin_up=24.0):
    """Hips to shoulders straight at theta, knees on the floor, feet up."""
    p = [0.0] * POSE_LEN
    t = _dir(theta)
    hip = (knee[0] + THIGH * t[0], knee[1] + THIGH * t[1])
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_THN] = p[P_THF] = _w(theta + 180.0)
    p[P_SHN] = p[P_SHF] = _w(180.0 - shin_up)
    p[P_FTN] = p[P_FTF] = _w(180.0 - shin_up + NEUTRAL_ANKLE - 40.0)
    p[P_TORSO] = round(theta, 1)
    p[P_HEAD] = round(theta + 6.0, 1)
    return p


def _shoulder_y(p):
    return torso_axes(p)[3][1]


def solve_theta(build, sh_y, lo=-10.0, hi=70.0):
    """theta at which build(theta) puts the shoulder at height sh_y."""
    for _ in range(50):
        mid = (lo + hi) / 2.0
        if _shoulder_y(build(mid)) < sh_y:
            lo = mid
        else:
            hi = mid
    return (lo + hi) / 2.0


def plank_body(support="toes", sh_y=SH_HAND, toe=(0.0, 0.0), dors=18.0, knee_x=0.0, dth=0.0):
    if support == "knees":
        build = lambda th: body_on_knees(th, (knee_x, KNEE_Y))  # noqa: E731
    else:
        build = lambda th: body_on_toes(th, toe, dors)  # noqa: E731
    return build(solve_theta(build, sh_y) + dth)


def hands_down(p, hand_y=0.0, dx=0.0, bend=-1, one=False):
    """Straight arms to the floor (or a raised surface) under the shoulders."""
    sh = torso_axes(p)[3]
    arm_ik(p, "n", (sh[0] + dx, hand_y + HAND_Y), bend)
    if one:
        _arm_behind(p)
    else:
        arm_ik(p, "f", (sh[0] + dx + 0.6, hand_y + HAND_Y), bend)
    return p


def _auto_bend(p, hand):
    """Pick the elbow side that keeps a flat palm (forearm + 90) off the floor."""
    best, score = -1, None
    for b in (-1, 1):
        q = list(p)
        arm_ik(q, "n", hand, b)
        sc = ((q[P_FAN] + 90.0) + 180.0) % 360.0 - 180.0
        if score is None or sc > score:
            best, score = b, sc
    return best


def hands_at(p, hand, bend=-1, one=False):
    if bend == 0:
        bend = _auto_bend(p, hand)
    arm_ik(p, "n", hand, bend)
    if one:
        _arm_behind(p)
    else:
        arm_ik(p, "f", (hand[0] + 0.6, hand[1]), bend)
    return p


def _arm_behind(p):
    """Far hand resting on the low back (one-arm push-up)."""
    t = p[P_TORSO]
    p[P_UAF], p[P_FAF] = round(t + 200.0, 1), round(t + 200.0 - 120.0, 1)


def forearms_down(p, elbow_y=ELBOW_Y):
    """Forearm plank: elbows under the shoulders, forearms along the floor."""
    sh = torso_axes(p)[3]
    dy = sh[1] - elbow_y
    el = (sh[0] - math.sqrt(max(0.0, UARM * UARM - dy * dy)), elbow_y) if dy < UARM else (sh[0], sh[1] - UARM)
    ua = math.degrees(math.atan2(el[1] - sh[1], el[0] - sh[0]))
    p[P_UAN], p[P_FAN] = round(ua, 1), 0.0
    p[P_UAF], p[P_FAF] = round(ua + 2.0, 1), 2.0
    return p


def elbow_plank(support="toes", toe=(0.0, 0.0), lift=0.0, dth=0.0):
    p = plank_body(support, UARM + ELBOW_Y + lift - 0.4, toe, dth=dth)
    return forearms_down(p, ELBOW_Y + lift)


def hand_plank(support="toes", toe=(0.0, 0.0), hand_y=0.0, dx=0.0, one=False, dth=0.0, hand_x=None):
    p = plank_body(support, hand_y + SH_HAND - 0.2, toe, dth=dth)
    if hand_x is not None:
        return hands_at(p, (hand_x, hand_y + HAND_Y), one=one)
    return hands_down(p, hand_y, dx, one=one)


def _anim(kind, frames, seq, cue, muscle, highlight=CORE, props=PROP_FLOOR, equip=None, **extra):
    unwrap(frames[0], frames[0])
    a = dict(type=kind, poses=ref_unwrap(frames), seq=seq, loop=kind == A_REPETITION, props=props,
             highlight=highlight, muscle=muscle, cue=cue)
    a["handBend"] = 90.0
    if kind == A_HOLD:
        a["holdLabel"] = "HOLD"
    if equip:
        a["equip"] = equip
    a.update(extra)
    return a


def _surface(a, x0, x1, y):
    """Flat bench top from x0 to x1 at height y, with two legs."""
    a["props"] |= PROP_BENCH
    a["bench"] = [round(x0, 1), round(y, 1), round(x1, 1), round(y, 1)]
    a["benchLegs"] = [round(x0 + 2.0, 1), round(y, 1), round(x1 - 2.0, 1), round(y, 1)]
    return a


def _ball(a, x, y, r, kind):
    a["props"] |= PROP_BALL
    a["balls"] = a.get("balls", []) + [round(x, 1), round(y, 1), r, kind]
    return a


def _rise(p):
    """The set-up pose before a hold: hips a touch low, knees soft."""
    q = list(p)
    q[P_Y] = round(q[P_Y] - 2.5, 2)
    q[P_TORSO] = round(q[P_TORSO] + 4.0, 1)
    q[P_HEAD] = round(q[P_HEAD] + 6.0, 1)
    return q


# ---------------------------------------------------------------------------
# Planks
# ---------------------------------------------------------------------------
def plank_anim(arms="elbow", support="toes", cue=0, feet_y=0.0, hands_y=0.0, ball=None, equip=None,
               extended=False, hold=True):
    """Plank hold. feet_y: feet on a bench; hands_y / ball: hands or forearms
    raised (bench, swiss ball, bosu)."""
    toe = (0.0, feet_y)
    lift = hands_y
    if ball == "hands_swiss":
        lift = 2 * R_SWISS - ELBOW_Y + 0.6 if arms == "elbow" else 2 * R_SWISS
    elif ball == "hands_bosu":
        lift = R_BOSU - ELBOW_Y + 0.6 if arms == "elbow" else R_BOSU
    elif ball == "feet_swiss":
        toe = (0.0, 2 * R_SWISS - 1.0)
    elif ball == "feet_bosu":
        toe = (0.0, R_BOSU - 0.5)
    if arms == "elbow":
        p = elbow_plank(support, toe, lift)
        q = elbow_plank(support, toe, lift, dth=-2.5)
    else:
        p = hand_plank(support, toe, lift, dx=10.0 if extended else 0.0)
        hx = mm.fk(p)[mm.J_WRIST_N][0]
        q = hand_plank(support, toe, lift, dth=-3.5, hand_x=hx)
    frames = [q, p]
    a = _anim(A_HOLD, frames, [[0, 1, 1400, EIO, "LIFT"]], cue, M_ABS | M_SHLD | M_GLUTE, equip=equip,
              handBend=0.0 if arms == "elbow" else 90.0)
    j = mm.fk(p)
    if feet_y:
        tx = j[mm.J_TOE_N][0]
        _surface(a, tx - 12.0, tx + 4.0, feet_y)
    if hands_y and not ball:
        hx = j[mm.J_WRIST_N][0] if arms == "hand" else j[mm.J_ELBOW_N][0]
        _surface(a, hx - 6.0, hx + 12.0, hands_y)
    if ball in ("hands_swiss", "hands_bosu"):
        el = j[mm.J_ELBOW_N] if arms == "elbow" else j[mm.J_WRIST_N]
        if ball == "hands_swiss":
            _ball(a, el[0] + (4.0 if arms == "elbow" else 0.0), R_SWISS, R_SWISS, BALL_SW)
        else:
            _ball(a, el[0] + (4.0 if arms == "elbow" else 0.0), 0.0, R_BOSU, BALL_BOSU)
    if ball in ("feet_swiss", "feet_bosu"):
        tx = j[mm.J_TOE_N][0]
        if ball == "feet_swiss":
            _ball(a, tx + 3.0, R_SWISS, R_SWISS, BALL_SW)
        else:
            _ball(a, tx, 0.0, R_BOSU, BALL_BOSU)
    return a


def plank_move_anim(move, arms="hand", cue=0, support="toes", equip=None, feet_y=0.0, ball=None):
    """Plank with a repeated limb move: leg_lift, arm_raise, shoulder_tap,
    opposite (arm + leg), knee_tuck (knee to elbow), knee_twist, row."""
    toe = (0.0, feet_y)
    if ball == "feet_swiss":
        toe = (0.0, 2 * R_SWISS - 1.0)
    base = elbow_plank(support, toe) if arms == "elbow" else hand_plank(support, toe)
    top = list(base)
    sh = torso_axes(base)[3]
    lab = ("LIFT", "LOWER")
    if move in ("leg_lift", "opposite"):
        top[P_THN] = _w(base[P_THN] - 16.0)
        top[P_SHN] = top[P_THN]
        top[P_FTN] = _w(top[P_SHN] + NEUTRAL_ANKLE - 30.0)
    if move in ("arm_raise", "opposite"):
        top[P_UAN] = round(base[P_TORSO] + 4.0, 1)
        top[P_FAN] = round(base[P_TORSO] + 6.0, 1)
    if move == "shoulder_tap":
        arm_ik(top, "n", (sh[0] - 5.0, sh[1] - 10.0), -1)
        lab = ("TAP", "RETURN")
    if move == "row":
        t, back, front, _ = torso_axes(top)
        arm_ik(top, "n", (sh[0] + front[0] * 5.0 - t[0] * 12.0, sh[1] + front[1] * 5.0 - t[1] * 12.0), -1)
        lab = ("ROW", "LOWER")
    if move in ("knee_tuck", "knee_twist"):
        hip = (base[P_X], base[P_Y])
        floor = toe[1] + KNEE_Y + 4.0
        knee_tgt = (sh[0] - 10.0, max(floor, hip[1] - 12.0))
        th = math.degrees(math.atan2(knee_tgt[1] - hip[1], knee_tgt[0] - hip[0]))
        top[P_THN] = _w(th)
        top[P_SHN] = _w(th - 150.0)
        top[P_FTN] = _w(top[P_SHN] + NEUTRAL_ANKLE - 34.0)
        lab = ("DRIVE", "RETURN")
    frames = [base, top]
    seq = [[0, 1, 700, EIO, lab[0]], [1, 1, 300, EASE_LINEAR, lab[0]], [1, 0, 700, EIO, lab[1]],
           [0, 0, 300, EASE_LINEAR, lab[1]]]
    a = _anim(A_REPETITION, frames, seq, cue, M_ABS | M_SHLD | M_GLUTE, equip=equip,
              handBend=0.0 if arms == "elbow" else 90.0)
    if feet_y:
        tx = mm.fk(base)[mm.J_TOE_N][0]
        _surface(a, tx - 12.0, tx + 4.0, feet_y)
    if ball == "feet_swiss":
        _ball(a, mm.fk(base)[mm.J_TOE_N][0] + 3.0, R_SWISS, R_SWISS, BALL_SW)
    return a


def mountain_climber_anim(cue=0, hands_y=0.0, ball=None, cross=False, slow=False, feet_ball=False):
    """Alternating knee drives from a high plank."""
    toe = (0.0, R_BOSU - 0.5) if feet_ball else (0.0, 0.0)
    lift = hands_y
    if ball == "swiss":
        lift = 2 * R_SWISS
    base = hand_plank("toes", toe, lift)
    sh = torso_axes(base)[3]
    hand = mm.fk(base)[mm.J_WRIST_N]

    def drive(p, side):
        q = list(p)
        hip = (q[P_X], q[P_Y])
        reach = 8.0 if not cross else 11.0
        knee_tgt = (sh[0] - reach, max(lift + KNEE_Y + 4.0, hip[1] - 12.0))
        th = math.degrees(math.atan2(knee_tgt[1] - hip[1], knee_tgt[0] - hip[0]))
        a, b, c = (P_THN, P_SHN, P_FTN) if side == "n" else (P_THF, P_SHF, P_FTF)
        q[a] = _w(th)
        q[b] = _w(th - 150.0)
        q[c] = _w(q[b] + NEUTRAL_ANKLE - 34.0)
        q[P_Y] = round(q[P_Y] + 4.0, 2)
        q[P_TORSO] = round(q[P_TORSO] - 6.0, 1)
        hands_at(q, hand, -1)
        return q

    n_up, f_up = drive(base, "n"), drive(base, "f")
    frames = [base, n_up, f_up]
    ms = 420 if slow else 220
    lab = "DRIVE"
    seq = [[0, 1, ms, EIO, lab], [1, 0, ms, EIO, lab], [0, 2, ms, EIO, lab], [2, 0, ms, EIO, lab]]
    a = _anim(A_REPETITION, frames, seq, cue, M_ABS | M_HIPF | M_SHLD, highlight=CORE | LEG_PARTS)
    j = mm.fk(base)
    if hands_y and not ball:
        _surface(a, j[mm.J_WRIST_N][0] - 6.0, j[mm.J_WRIST_N][0] + 12.0, hands_y)
    if ball == "swiss":
        _ball(a, j[mm.J_WRIST_N][0], R_SWISS, R_SWISS, BALL_SW)
    if feet_ball:
        _ball(a, j[mm.J_TOE_N][0], 0.0, R_BOSU, BALL_BOSU)
    return a


def _circles(c0, r0, c1, r1, upper=True):
    dx, dy = c1[0] - c0[0], c1[1] - c0[1]
    d = math.hypot(dx, dy)
    d = max(abs(r0 - r1) + 1e-6, min(r0 + r1 - 1e-6, d))
    a = (r0 * r0 - r1 * r1 + d * d) / (2 * d)
    h = math.sqrt(max(0.0, r0 * r0 - a * a))
    mx, my = c0[0] + a * dx / d, c0[1] + a * dy / d
    p1 = (mx - h * dy / d, my + h * dx / d)
    p2 = (mx + h * dy / d, my - h * dx / d)
    return p1 if (p1[1] > p2[1]) == upper else p2


def legs_to_toe(p, toe):
    """Straight legs from the hip down to a planted ball of the foot."""
    hip = (p[P_X], p[P_Y])
    a1 = _circles(hip, LEG, toe, FOOT, upper=True)
    a2 = _circles(hip, LEG, toe, FOOT, upper=False)
    vx, vy = hip[0] - toe[0], hip[1] - toe[1]
    ank = a1 if vx * (a1[1] - toe[1]) - vy * (a1[0] - toe[0]) >= 0 else a2
    th = math.degrees(math.atan2(ank[1] - hip[1], ank[0] - hip[0]))
    ft = math.degrees(math.atan2(toe[1] - ank[1], toe[0] - ank[0]))
    p[P_THN] = p[P_SHN] = p[P_THF] = p[P_SHF] = _w(th)
    p[P_FTN] = p[P_FTF] = _w(ft)
    return ((ft - th) + 180.0) % 360.0 - 180.0 - NEUTRAL_ANKLE


def pike_pose(d, base, hand, toe_y=0.0, elbows=False, rise=52.0):
    """Straight legs swing up around a fixed ankle; the shoulders stay over
    the hands (or elbows); d = 0 plank .. 1 full pike."""
    j0 = mm.fk(base)
    ank0 = j0[mm.J_ANKLE_N]
    ank = (ank0[0], lerp(ank0[1], toe_y + 6.0, d))
    leg0 = math.degrees(math.atan2(j0[mm.J_HIP][1] - ank0[1], j0[mm.J_HIP][0] - ank0[0]))
    leg = lerp(leg0, rise, d)
    hip = (ank[0] + LEG * math.cos(d2r(leg)), ank[1] + LEG * math.sin(d2r(leg)))
    reach_max = TORSO + (UARM if elbows else ARM - 0.5) - 1.0
    tgt = (j0[mm.J_ELBOW_N][0], j0[mm.J_ELBOW_N][1]) if elbows else hand
    if math.hypot(hip[0] - tgt[0], hip[1] - tgt[1]) > reach_max:
        lo, hi = leg0, leg
        for _ in range(30):
            mid = (lo + hi) / 2.0
            hp = (ank[0] + LEG * math.cos(d2r(mid)), ank[1] + LEG * math.sin(d2r(mid)))
            if math.hypot(hp[0] - tgt[0], hp[1] - tgt[1]) > reach_max:
                hi = mid
            else:
                lo = mid
        leg = lo
        hip = (ank[0] + LEG * math.cos(d2r(leg)), ank[1] + LEG * math.sin(d2r(leg)))
    if elbows:
        sh = _circles(hip, TORSO, (j0[mm.J_ELBOW_N][0], j0[mm.J_ELBOW_N][1]), UARM, upper=True)
    else:
        sh = _circles(hip, TORSO, hand, ARM - 0.5, upper=True)
    p = list(base)
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    tor = math.degrees(math.atan2(sh[1] - hip[1], sh[0] - hip[0]))
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = round(tor + lerp(6.0, -20.0, d), 1)
    shin = leg + 180.0
    p[P_THN] = p[P_SHN] = p[P_THF] = p[P_SHF] = _w(shin)
    # ball of the foot stays on the floor in front of the ankle
    s_ = max(-1.0, min(1.0, (toe_y - ank[1]) / FOOT))
    foot = math.degrees(math.asin(s_))           # toward +x and down
    foot = -180.0 - foot if base[P_FTN] < -90.0 and d < 0.15 else foot
    p[P_FTN] = p[P_FTF] = _w(foot)
    if elbows:
        el = j0[mm.J_ELBOW_N]
        p[P_UAN] = p[P_UAF] = round(math.degrees(math.atan2(el[1] - sh[1], el[0] - sh[0])), 1)
        p[P_FAN] = p[P_FAF] = 0.0
    else:
        hands_at(p, hand, -1)
    return p


def pike_anim(cue=0, jump=False, ball=False, elbows=False):
    """Plank -> hips up into a pike (hands and toes stay put), and back.
    ball: toes on a swiss ball."""
    toe = (0.0, 2 * R_SWISS - 1.0) if ball else (0.0, 0.0)
    base = elbow_plank("toes", toe) if elbows else hand_plank("toes", toe)
    hand = mm.fk(base)[mm.J_WRIST_N]
    n = 4
    frames = [base] + [pike_pose(smooth(i / n), base, hand, toe[1], elbows, 48.0 if not ball else 40.0)
                       for i in range(1, n + 1)]
    for f in frames[1:]:
        _fix_foot(f)
    seq = [[i, i + 1, 220 if jump else 300, EASE_LINEAR, "LIFT"] for i in range(n)]
    seq += [[n, n, 300, EASE_LINEAR, "LIFT"]]
    seq += [[n - i, n - i - 1, 220 if jump else 300, EASE_LINEAR, "LOWER"] for i in range(n)]
    seq += [[0, 0, 250, EASE_LINEAR, "LOWER"]]
    a = _anim(A_REPETITION, frames, seq, cue, M_ABS | M_SHLD | M_HIPF, handBend=0.0 if elbows else 90.0)
    if ball:
        _ball(a, mm.fk(base)[mm.J_TOE_N][0] + 3.0, R_SWISS, R_SWISS, BALL_SW)
    return a


def _fix_foot(p):
    """Keep the ankle inside its range: rotate the foot toward neutral."""
    for sh, ft in ((P_SHN, P_FTN), (P_SHF, P_FTF)):
        rel = ((p[ft] - p[sh]) + 180.0) % 360.0 - 180.0
        dors = rel - NEUTRAL_ANKLE
        if dors > 34.0:
            p[ft] = _w(p[sh] + NEUTRAL_ANKLE + 34.0)
        elif dors < -55.0:
            p[ft] = _w(p[sh] + NEUTRAL_ANKLE - 55.0)


# ---------------------------------------------------------------------------
# Push-ups: the body pivots on the toes (or knees), hands stay planted
# ---------------------------------------------------------------------------
def pushup_frames(support="toes", hand_y=0.0, toe_y=0.0, depth=1.0, n=4, one=False, wide=0.0, dx=0.0):
    top = hand_plank(support, (0.0, toe_y), hand_y, dx=dx, one=one)
    hand = mm.fk(top)[mm.J_WRIST_N]
    frames = []
    if support == "knees":
        build = lambda th: body_on_knees(th)  # noqa: E731
    else:
        build = lambda th: body_on_toes(th, (0.0, toe_y))  # noqa: E731
    sh_top = _shoulder_y(top)
    sh_bot = hand_y + 10.5 + wide
    for i in range(n + 1):
        d = smooth(i / n) * depth
        th = solve_theta(build, lerp(sh_top, sh_bot, d))
        p = build(th)
        bend = -1
        hands_at(p, (hand[0], hand[1]), bend, one=one)
        frames.append(p)
    return frames


def pushup_anim(cue=0, support="toes", hand_y=0.0, toe_y=0.0, one=False, ball=None, equip=None, pause=False,
                explode=False, hold=False, row=False, raise_arm=False, knee=False, hip_lead=False):
    frames = pushup_frames(support, hand_y, toe_y, one=one)
    n = len(frames) - 1
    lab = ("LOWER", "PUSH")
    seq = [[i, i + 1, 260, EASE_LINEAR, lab[0]] for i in range(n)]
    if pause:
        seq = [[0, 1, 260, EASE_LINEAR, lab[0]], [1, 1, 400, EASE_LINEAR, lab[0]], [1, 2, 260, EASE_LINEAR, lab[0]],
               [2, 3, 260, EASE_LINEAR, lab[0]], [3, 3, 400, EASE_LINEAR, lab[0]], [3, 4, 260, EASE_LINEAR, lab[0]],
               [4, 4, 400, EASE_LINEAR, lab[0]]]
    elif hold:
        seq += [[n, n, 1600, EASE_LINEAR, "HOLD"]]
    else:
        seq += [[n, n, 120, EASE_LINEAR, lab[0]]]
    seq += [[n - i, n - i - 1, 180 if explode else 220, EASE_LINEAR, lab[1]] for i in range(n)]
    top = frames[0]
    if explode:
        air = list(top)
        t = _dir(air[P_TORSO])
        lift = 6.0
        air[P_Y] = round(air[P_Y] + lift, 2)
        air[P_TORSO] = round(air[P_TORSO] + 5.0, 1)
        sh = torso_axes(air)[3]
        set_arms(air, -80.0, -70.0, -78.0, -68.0)
        frames.append(air)
        k = len(frames) - 1
        seq += [[0, k, 180, EASE_LINEAR, "JUMP"], [k, 0, 180, EASE_LINEAR, "LAND"]]
    if row:
        r = list(top)
        sh = torso_axes(r)[3]
        t, back, front, _ = torso_axes(r)
        arm_ik(r, "n", (sh[0] + front[0] * 4.0 - t[0] * 12.0, sh[1] + front[1] * 4.0 - t[1] * 12.0), -1)
        frames.append(r)
        k = len(frames) - 1
        seq += [[0, k, 450, EIO, "ROW"], [k, 0, 450, EIO, "LOWER"]]
    if raise_arm:
        r = list(top)
        r[P_UAN] = 90.0
        r[P_FAN] = 92.0
        frames.append(r)
        k = len(frames) - 1
        seq += [[0, k, 500, EIO, "LIFT"], [k, 0, 500, EIO, "LOWER"]]
    if knee:
        # hips rise a little so the knee can swing forward under the body
        j0 = mm.fk(frames[0])
        toe = j0[mm.J_TOE_N]
        sh = j0[mm.J_SHOULDER]
        hy = 30.0
        hx = sh[0] - math.sqrt(max(0.0, TORSO * TORSO - (sh[1] - hy) ** 2))
        reach = math.hypot(hx - toe[0], hy - toe[1])
        b = _body_at(frames[0], sh, toe, reach, head=frames[0][P_HEAD] - frames[0][P_TORSO],
                     hand=j0[mm.J_WRIST_N], bend=-1)
        hip = (b[P_X], b[P_Y])
        mid = list(b)
        mid[P_THN] = -92.0
        mid[P_SHN] = _w(-92.0 - 140.0)
        mid[P_FTN] = _w(mid[P_SHN] + NEUTRAL_ANKLE - 50.0)
        th = math.degrees(math.atan2(max(KNEE_Y + 8.0, hip[1] - 12.0) - hip[1], (sh[0] - 10.0) - hip[0]))
        b[P_THN] = _w(th)
        b[P_SHN] = _w(th - 150.0)
        b[P_FTN] = _w(b[P_SHN] + NEUTRAL_ANKLE - 50.0)
        frames += [mid, b]
        km, k = len(frames) - 2, len(frames) - 1
        seq = [[0, km, 220, EIO, "DRIVE"], [km, k, 220, EIO, "DRIVE"], [k, k, 200, EASE_LINEAR, "DRIVE"],
               [k, km, 220, EIO, "RETURN"], [km, 0, 220, EIO, "RETURN"]] + seq
    seq += [[0, 0, 200, EASE_LINEAR, lab[1]]]
    a = _anim(A_REPETITION, frames, seq, cue, M_CHEST | M_SHLD | M_ABS, highlight=mm.PART_ARM_N | CORE,
              equip=equip)
    j = mm.fk(top)
    if hand_y and ball is None and not equip:
        _surface(a, j[mm.J_WRIST_N][0] - 8.0, j[mm.J_WRIST_N][0] + 10.0, hand_y)
    if toe_y and ball is None:
        tx = j[mm.J_TOE_N][0]
        _surface(a, tx - 12.0, tx + 4.0, toe_y)
    if ball == "hands_swiss":
        _ball(a, j[mm.J_WRIST_N][0], R_SWISS, R_SWISS, BALL_SW)
    elif ball == "hands_bosu":
        _ball(a, j[mm.J_WRIST_N][0], 0.0, R_BOSU, BALL_BOSU)
    elif ball == "hands_med":
        _ball(a, j[mm.J_WRIST_N][0], R_MED, R_MED, BALL_MED)
    elif ball == "feet_swiss":
        _ball(a, j[mm.J_TOE_N][0] + 3.0, R_SWISS, R_SWISS, BALL_SW)
    return a


def wall_pushup_anim(cue=0):
    """Standing, leaning into a wall at shoulder height."""
    def build(th):
        return body_on_toes(th, (0.0, 0.0), dors=-12.0)
    top = build(64.0)
    sh = torso_axes(top)[3]
    hand = (sh[0] + ARM - 2.0, sh[1] - 4.0)
    wall_x = hand[0] + 1.4
    frames = []
    for i in range(5):
        d = smooth(i / 4)
        p = build(lerp(64.0, 54.0, d))
        p[P_HEAD] = round(p[P_TORSO] + 14.0, 1)
        hands_at(p, hand, -1)
        frames.append(p)
    seq = [[i, i + 1, 250, EASE_LINEAR, "LOWER"] for i in range(4)]
    seq += [[4 - i, 3 - i, 220, EASE_LINEAR, "PUSH"] for i in range(4)] + [[0, 0, 200, EASE_LINEAR, "PUSH"]]
    return _anim(A_REPETITION, frames, seq, cue, M_CHEST | M_SHLD, highlight=mm.PART_ARM_N | CORE,
                 props=PROP_FLOOR | mm.PROP_WALL, wallX=round(wall_x, 1), wallY=[0.0, 80.0], handBend=-70.0)


def _hip_from(sh, toe, reach, hip_up=True):
    return _circles(sh, TORSO, toe, reach, upper=hip_up)


def _body_at(base, sh, toe, reach, head=None, hand=None, bend=1, hip_up=True):
    hip = _hip_from(sh, toe, reach, hip_up)
    p = list(base)
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    tor = math.degrees(math.atan2(sh[1] - hip[1], sh[0] - hip[0]))
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = round(tor + (head if head is not None else -10.0), 1)
    legs_to_toe(p, toe)
    if hand is not None:
        hands_at(p, hand, bend)
    return p


def pike_pushup_anim(cue=0, feet_y=0.0):
    """Hips high, the head lowers toward the floor between the hands."""
    toe0 = (0.0, feet_y)
    base = hand_plank("toes", toe0)
    hand = mm.fk(base)[mm.J_WRIST_N]
    top = pike_pose(1.0, base, hand, toe0[1], rise=58.0 if not feet_y else 75.0)
    _fix_foot(top)
    j = mm.fk(top)
    toe = j[mm.J_TOE_N]
    reach = math.hypot(j[mm.J_HIP][0] - toe[0], j[mm.J_HIP][1] - toe[1])
    sh_top = j[mm.J_SHOULDER]
    frames = []
    for i in range(5):
        d = smooth(i / 4)
        sh = (lerp(sh_top[0], hand[0] - 1.0, d), lerp(sh_top[1], hand[1] + 16.0, d))
        frames.append(_body_at(top, sh, toe, reach, head=lerp(-20.0, -12.0, d), hand=hand, bend=0))
    seq = [[i, i + 1, 280, EASE_LINEAR, "LOWER"] for i in range(4)]
    seq += [[4 - i, 3 - i, 240, EASE_LINEAR, "PUSH"] for i in range(4)] + [[0, 0, 200, EASE_LINEAR, "PUSH"]]
    a = _anim(A_REPETITION, frames, seq, cue, M_SHLD | M_CHEST, highlight=mm.PART_ARM_N | CORE)
    if feet_y:
        _surface(a, toe[0] - 10.0, toe[0] + 6.0, feet_y)
    return a


def dive_pushup_anim(cue=0):
    """Hindu / judo push-up: pike, swoop low and forward, up into a cobra."""
    base = hand_plank("toes")
    hand = mm.fk(base)[mm.J_WRIST_N]
    pk = pike_pose(1.0, base, hand, 0.0, rise=55.0)
    _fix_foot(pk)
    hands_at(pk, hand, 0)
    j = mm.fk(pk)
    toe = j[mm.J_TOE_N]
    hip0 = j[mm.J_HIP]
    sh0 = j[mm.J_SHOULDER]
    tor0 = math.degrees(math.atan2(sh0[1] - hip0[1], sh0[0] - hip0[0]))
    # (shoulder x, shoulder y, torso angle, head offset)
    keys = [(sh0[0], sh0[1], tor0, -20.0), (hand[0] - 4.0, 23.0, -22.7, -5.0),
            (hand[0] + 4.0, 14.0, -35.5, 18.0), (hand[0] + 8.0, 30.0, 51.0, 30.0)]

    def solve(k):
        sx, sy, tor, head = k
        q = list(pk)
        q[P_X] = round(sx - TORSO * math.cos(d2r(tor)), 2)
        q[P_Y] = round(sy - TORSO * math.sin(d2r(tor)), 2)
        q[P_TORSO] = round(tor, 1)
        q[P_HEAD] = round(tor + head, 1)
        legs_to_toe(q, toe)
        hands_at(q, hand, 0)
        return q

    sub = 3
    labels = ("LOWER", "LOWER", "PUSH")
    times = (450, 350, 450)
    frames, seq = [], []
    for a_i in range(3):
        for s_i in range(sub):
            d = s_i / sub
            frames.append(solve(tuple(lerp(keys[a_i][c], keys[a_i + 1][c], d) for c in range(4))))
    frames.append(solve(keys[3]))
    for f in range(len(frames) - 1):
        seq.append([f, f + 1, times[f // sub] // sub, EASE_LINEAR, labels[f // sub]])
    prev = len(frames) - 1
    seq.append([prev, prev, 300, EASE_LINEAR, "PUSH"])
    mid = (hand[0] + 2.0, 29.5, -10.0, -10.0)       # arms straight, hips press back up
    path = [solve(tuple(lerp(keys[3][c], mid[c], s_i / 2) for c in range(4))) for s_i in (1, 2)]
    path += [solve(tuple(lerp(mid[c], keys[0][c], s_i / 3) for c in range(4))) for s_i in (1, 2)]
    for f in path:
        frames.append(f)
        seq.append([prev, len(frames) - 1, 160, EASE_LINEAR, "RETURN"])
        prev = len(frames) - 1
    seq.append([prev, 0, 160, EASE_LINEAR, "RETURN"])
    return _anim(A_REPETITION, frames, seq, cue, M_CHEST | M_SHLD | M_BACK, highlight=mm.PART_ARM_N | CORE)


# ---------------------------------------------------------------------------
# Quadruped and crawling
# ---------------------------------------------------------------------------
def bear_pose(hover=4.0, step=0.0, hand_dx=0.0):
    """Hands under the shoulders, knees under the hips hovering above the floor."""
    p = [0.0] * POSE_LEN
    hip = (0.0, THIGH + KNEE_Y + hover - 1.0)
    p[P_X], p[P_Y] = hip
    p[P_TORSO] = 4.0
    p[P_HEAD] = 14.0
    sh = torso_axes(p)[3]
    for side, kd in (("n", step), ("f", -step)):
        knee = (hip[0] + 2.0 + kd, KNEE_Y + hover)
        toe = (hip[0] - 12.0 + kd, 0.0)
        th = math.degrees(math.atan2(knee[1] - hip[1], knee[0] - hip[0]))
        k = (hip[0] + THIGH * math.cos(d2r(th)), hip[1] + THIGH * math.sin(d2r(th)))
        # shin from the knee back to an ankle whose ball sits on the floor
        best = None
        for sa in range(150, 215):
            ank = (k[0] + SHIN * math.cos(d2r(sa)), k[1] + SHIN * math.sin(d2r(sa)))
            for ft in range(-140, -60, 2):
                tp = (ank[0] + FOOT * math.cos(d2r(ft)), ank[1] + FOOT * math.sin(d2r(ft)))
                dors = ((ft - sa + 180) % 360 - 180) - NEUTRAL_ANKLE
                if not (-50 <= dors <= 30):
                    continue
                e = abs(tp[1]) + 0.05 * abs(tp[0] - toe[0])
                if best is None or e < best[0]:
                    best = (e, sa, ft)
        a, b, c = (P_THN, P_SHN, P_FTN) if side == "n" else (P_THF, P_SHF, P_FTF)
        p[a], p[b], p[c] = round(th, 1), float(best[1]), float(best[2])
    arm_ik(p, "n", (sh[0] + hand_dx, HAND_Y), -1)
    arm_ik(p, "f", (sh[0] - hand_dx + 0.6, HAND_Y), -1)
    return p


def bear_anim(cue=0, crawl=True, hold=False):
    a0 = bear_pose(4.0)
    if hold:
        q = bear_pose(0.0)
        return _anim(A_HOLD, [q, a0], [[0, 1, 1200, EIO, "LIFT"]], cue, M_ABS | M_SHLD | M_QUAD,
                     highlight=CORE | LEG_PARTS)
    a1 = bear_pose(4.5, 5.0, 5.0)
    a2 = bear_pose(4.5, -5.0, -5.0)
    seq = [[0, 1, 300, EIO, "STEP"], [1, 0, 300, EIO, "STEP"], [0, 2, 300, EIO, "STEP"], [2, 0, 300, EIO, "STEP"]]
    return _anim(A_REPETITION, [a0, a1, a2], seq, cue, M_ABS | M_SHLD | M_QUAD, highlight=CORE | LEG_PARTS)


def inchworm_anim(cue=0, stand=True):
    """Stand, fold, walk the hands out to a high plank, walk back, stand."""
    toe = (TOE_DX, 0.0)
    st = squat_pose(0.0)
    grip(st, "sides")
    st[P_TORSO], st[P_HEAD] = 90.0, 90.0
    plank = hand_plank("toes", toe)
    jp = mm.fk(plank)
    hand_pl = jp[mm.J_WRIST_N]

    def polar(pt):
        return (math.degrees(math.atan2(pt[1] - toe[1], pt[0] - toe[0])),
                math.hypot(pt[0] - toe[0], pt[1] - toe[1]))

    hip_st = (st[P_X] - 3.0, st[P_Y])
    a0, r0 = polar(hip_st)
    a1, r1 = polar(jp[mm.J_HIP])
    hx0 = toe[0] + 12.0

    def solve(d):
        ang, r = lerp(a0, a1, d), lerp(r0, r1, d)
        hip = (toe[0] + r * math.cos(d2r(ang)), toe[1] + r * math.sin(d2r(ang)))
        hand = (lerp(hx0, hand_pl[0], d), HAND_Y)
        sh = _circles(hip, TORSO, hand, ARM - 0.3, upper=True)
        q = list(plank)
        q[P_X], q[P_Y] = round(hip[0], 2), round(hip[1], 2)
        tor = math.degrees(math.atan2(sh[1] - hip[1], sh[0] - hip[0]))
        q[P_TORSO] = round(tor, 1)
        q[P_HEAD] = round(tor + lerp(-15.0, 6.0, d), 1)
        legs_to_toe(q, toe)
        hands_at(q, hand, 0)
        return q

    walk = [solve(d) for d in (0.0, 0.25, 0.5, 0.75, 1.0)]
    walk[-1] = plank
    frames = ([st] if stand else []) + walk
    o = 1 if stand else 0
    seq = []
    if stand:
        seq.append([0, 1, 700, EIO, "FOLD"])
    for k in range(4):
        seq.append([o + k, o + k + 1, 330, EASE_LINEAR, "WALK"])
    seq.append([o + 4, o + 4, 400, EASE_LINEAR, "HOLD"])
    for k in range(4, 0, -1):
        seq.append([o + k, o + k - 1, 330, EASE_LINEAR, "WALK"])
    if stand:
        seq.append([1, 0, 700, EIO, "RISE"])
    return _anim(A_REPETITION, frames, seq, cue, M_ABS | M_SHLD | M_HAM, highlight=CORE)


TOE_DX = FOOT * math.cos(d2r(FLAT_FOOT))


# ---------------------------------------------------------------------------
# Supine: reverse plank and bridges
# ---------------------------------------------------------------------------
def reverse_plank_anim(cue=0, leg_pull=False):
    """Sitting -> hips up into a straight line on the heels and straight arms."""
    heel = (0.0, 0.0)
    frames = []
    for i in range(4):
        d = smooth(i / 3)
        p = [0.0] * POSE_LEN
        lean = lerp(150.0, 168.0, d)            # hip -> shoulder points back (-x) and up
        # straight legs from the heel: ankle a little above the heel
        ankle = (heel[0] - 2.0, ANKLE_H + 0.9)
        leg_up = lerp(4.0, 22.0, d)            # leg rises toward the hip (pointing -x)
        t = _dir(180.0 - leg_up)
        hip = (ankle[0] + LEG * t[0], ankle[1] + LEG * t[1])
        p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
        p[P_THN] = p[P_SHN] = _w(-leg_up)
        p[P_THF] = p[P_SHF] = _w(-leg_up + 0.6)
        p[P_FTN] = p[P_FTF] = _w(-leg_up + 20.0)
        p[P_TORSO] = round(lerp(120.0, 180.0 - leg_up, d), 1)
        p[P_HEAD] = round(p[P_TORSO] - lerp(30.0, 10.0, d), 1)
        sh = torso_axes(p)[3]
        arm_ik(p, "n", (sh[0] - 1.0, HAND_Y), 1)
        arm_ik(p, "f", (sh[0] - 0.4, HAND_Y), 1)
        frames.append(p)
    if leg_pull:
        top = list(frames[-1])
        top[P_THN] = _w(top[P_THN] + 30.0)
        top[P_SHN] = top[P_THN]
        top[P_FTN] = _w(top[P_SHN] + 30.0)
        frames.append(top)
        seq = [[0, 3, 900, EIO, "LIFT"], [3, 4, 500, EIO, "KICK"], [4, 3, 500, EIO, "LOWER"],
               [3, 0, 900, EIO, "LOWER"]]
        return _anim(A_REPETITION, frames, seq, cue, M_GLUTE | M_HAM | M_SHLD, highlight=CORE | LEG_PARTS)
    return _anim(A_HOLD, [frames[0], frames[3]], [[0, 1, 1400, EIO, "LIFT"]], cue, M_GLUTE | M_HAM | M_SHLD,
                 highlight=CORE | LEG_PARTS)


SUPINE_Y = 5.6           # hip / shoulder line above the floor when lying


def bridge_pose(d, feet=(22.0, ANKLE_H), single=False, shoulders_y=SUPINE_Y, sh_x=None, feet_on=None,
                arms="floor", march=0.0):
    """Glute bridge: shoulders on the floor (head toward -x), feet planted;
    d = 0 hips down .. 1 hips up in line with the thighs."""
    p = [0.0] * POSE_LEN
    sh = (sh_x if sh_x is not None else -26.0, shoulders_y)
    # hip height: on the floor .. up where shoulder-hip-knee is straight
    hip_lo = (sh[0] + TORSO, shoulders_y)
    best = None
    knee_tgt_up = None
    for k in range(0, 61):
        hy = shoulders_y + k * 0.5
        dx = math.sqrt(max(0.0, TORSO * TORSO - (hy - sh[1]) ** 2))
        hip = (sh[0] + dx, hy)
        try:
            th, shn = ik(hip, feet, THIGH, SHIN, 1)
        except Exception:
            continue
        tor = math.degrees(math.atan2(sh[1] - hip[1], sh[0] - hip[0]))
        line = ((th - (tor + 180.0)) + 180.0) % 360.0 - 180.0
        if best is None or abs(line) < best[0]:
            best = (abs(line), hip)
    hip_up = best[1]
    hip = (lerp(hip_lo[0], hip_up[0], d), lerp(hip_lo[1], hip_up[1], d))
    tor = math.degrees(math.atan2(sh[1] - hip[1], sh[0] - hip[0]))
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = 178.0 if shoulders_y <= SUPINE_Y + 0.1 else round(tor - 4.0, 1)
    p[P_THN], p[P_SHN] = ik(hip, feet, THIGH, SHIN, 1)
    p[P_THF], p[P_SHF] = ik(hip, (feet[0] + 0.6, feet[1]), THIGH, SHIN, 1)
    p[P_FTN] = p[P_FTF] = FLAT_FOOT if feet_on is None else round(p[P_SHN] + NEUTRAL_ANKLE, 1)
    if single:
        # near leg straight, in line with the thigh of the far leg
        p[P_THN] = round(p[P_THF] + 4.0 * d + 30.0 * (1 - d), 1)
        p[P_SHN] = round(p[P_THN], 1)
        p[P_FTN] = round(p[P_SHN] + NEUTRAL_ANKLE - 10.0, 1)
    if march:
        p[P_THN] = round(p[P_THN] + 40.0 * march, 1)
        p[P_SHN] = round(p[P_SHN] + 10.0 * march, 1)
        p[P_FTN] = round(p[P_SHN] + NEUTRAL_ANKLE - 10.0, 1)
    sh_pt = torso_axes(p)[3]
    if arms == "floor":
        ty = max(1.8, sh_pt[1] - 2.0)
        ang = math.degrees(math.asin(max(-1.0, min(1.0, (ty - sh_pt[1]) / ARM))))
        set_arms(p, round(ang - 2.0, 1), round(ang + 2.0, 1), round(ang - 1.0, 1), round(ang + 3.0, 1))
    elif arms == "hips":
        arm_ik(p, "n", (hip[0] - 3.0, hip[1] + 5.5), 1)
        arm_ik(p, "f", (hip[0] - 2.4, hip[1] + 5.5), 1)
    elif arms == "up":
        set_arms(p, 90.0, 92.0, 94.0, 96.0)
    return p


def bridge_anim(cue=0, single=False, equip=None, hold=False, feet_bench=False, feet_ball=None, march=False,
                shoulders_bench=False, lower=False):
    feet = (22.0, ANKLE_H)
    sh_y, sh_x = SUPINE_Y, -26.0
    if feet_bench:
        feet = (24.0, 16.0 + ANKLE_H)
    if feet_ball == "swiss":
        feet = (27.0, 2 * R_SWISS + 1.5)
    if feet_ball == "bosu":
        feet = (24.0, R_BOSU + ANKLE_H - 0.5)
    if shoulders_bench:
        sh_y, sh_x = 16.0 + SUPINE_Y, -24.0
        feet = (24.0, ANKLE_H)
    arms = "hips" if equip and equip[0] in (mm.EQ_BARBELL, mm.EQ_DB, mm.EQ_DB_END, mm.EQ_PLATE, mm.EQ_KB) \
        else "floor"
    n = 4
    on = feet_ball or ("bench" if feet_bench else None)
    frames = [bridge_pose(smooth(i / n), feet, single, sh_y, sh_x, on, arms) for i in range(n + 1)]
    if shoulders_bench:
        # torso starts low (hips near the floor) and ends level with the bench
        pass
    if march:
        top = frames[-1]
        m = bridge_pose(1.0, feet, False, sh_y, sh_x, on, arms, march=1.0)
        frames = [frames[0], top, m]
        seq = [[0, 1, 800, EIO, "LIFT"], [1, 2, 450, EIO, "STEP"], [2, 1, 450, EIO, "STEP"],
               [1, 0, 800, EIO, "LOWER"]]
        kind = A_REPETITION
    elif hold:
        kind = A_HOLD
        frames = [frames[0], frames[-1]]
        seq = [[0, 1, 1300, EIO, "LIFT"]]
    else:
        kind = A_REPETITION
        seq = [[i, i + 1, 220, EASE_LINEAR, "LIFT"] for i in range(n)]
        seq += [[n, n, 600 if not lower else 200, EASE_LINEAR, "SQUEEZE"]]
        seq += [[n - i, n - i - 1, 450 if lower else 260, EASE_LINEAR, "LOWER"] for i in range(n)]
        seq += [[0, 0, 250, EASE_LINEAR, "LOWER"]]
    a = _anim(kind, frames, seq, cue, M_GLUTE | M_HAM, highlight=mm.PART_THIGH_N | CORE, equip=equip,
              floorHalf=44.0, handBend=0.0)
    if feet_bench:
        _surface(a, feet[0] - 8.0, feet[0] + 8.0, 16.0)
    if shoulders_bench:
        _surface(a, sh_x - 12.0, sh_x + 6.0, 16.0)
    if feet_ball == "swiss":
        _ball(a, feet[0] + 2.0, R_SWISS, R_SWISS, BALL_SW)
    elif feet_ball == "bosu":
        _ball(a, feet[0] + 2.0, 0.0, R_BOSU, BALL_BOSU)
    return a
