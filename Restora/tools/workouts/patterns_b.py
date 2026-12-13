"""Stage B movement patterns: lunges, hip hinges (deadlifts) and presses
lying on a bench or the floor. Same conventions as patterns.py: side view,
+x is the direction the figure faces, poses solved here so the watch only
interpolates."""
import math

import patterns as pt
import motion_model as mm
from motion_model import (P_X, P_Y, P_TORSO, P_HEAD, P_UAN, P_FAN, P_UAF, P_FAF,
                          P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF, POSE_LEN,
                          TORSO, UARM, FARM, THIGH, SHIN, FOOT, ANKLE_H, FLAT_FOOT,
                          STAND_HIP_Y, A_REPETITION, A_HOLD, PROP_FLOOR, PROP_CHAIR, PROP_BENCH,
                          EASE_LINEAR, dirv, d2r, ik)
from patterns import (lerp, smooth, grip, set_arms, arm_ik, torso_axes, head_for, foot_on_floor,
                      squat_pose, split_pose, ref_unwrap, unwrap, rep_anim, _rear_leg,
                      M_QUAD, M_HAM, M_GLUTE, M_HIPF, M_BACK, M_CHEST, M_SHLD, M_ABS, M_FARM, M_CALF, LEG_PARTS)

ARM = UARM + FARM
TOE_DX = FOOT * math.cos(d2r(FLAT_FOOT))          # ankle -> ball of the foot, flat
TOE_Y = ANKLE_H + FOOT * math.sin(d2r(FLAT_FOOT))
M_TRI = 0            # no triceps bit on the figure: presses light chest + shoulders
ARMS = mm.PART_ARM_N


def _fix_angles(p, ref):
    for q in (P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF, P_UAN, P_FAN, P_UAF, P_FAF, P_TORSO, P_HEAD):
        p[q] = round(ref[q] + ((p[q] - ref[q] + 180) % 360 - 180), 1)
    return p


def _wrist(p, side="n"):
    j = mm.fk(p)
    return j[mm.J_WRIST_N] if side == "n" else j[mm.J_WRIST_F]


# ---------------------------------------------------------------------------
# Lunges
# ---------------------------------------------------------------------------
def split_at(d, front_ankle, rear_toe, drop, rear_heel=48.0, lean=4.0):
    """Split stance with the front (near) ankle and the rear (far) ball of the
    foot given; front foot flat on its surface (front_ankle[1] - ANKLE_H)."""
    p = [0.0] * POSE_LEN
    p[P_FTN] = FLAT_FOOT
    ft0 = FLAT_FOOT - rear_heel
    rear_ankle0 = (rear_toe[0] - FOOT * math.cos(d2r(ft0)), rear_toe[1] - FOOT * math.sin(d2r(ft0)))
    hx = (front_ankle[0] + rear_ankle0[0]) / 2.0 - 1.0
    top = STAND_HIP_Y + max(front_ankle[1], rear_ankle0[1])
    stand_y = top
    for y in [top - k * 0.25 for k in range(320)]:
        if math.hypot(front_ankle[0] - hx, front_ankle[1] - y) <= THIGH + SHIN - 1.2 and \
                math.hypot(rear_ankle0[0] - hx, rear_ankle0[1] - y) <= THIGH + SHIN - 1.2:
            stand_y = y
            break
    hip = (hx, stand_y - drop * d)
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_THN], p[P_SHN] = ik(hip, front_ankle, THIGH, SHIN, 1)
    _rear_leg(p, hip, rear_toe, rear_heel)
    tor = 90.0 - lean * d
    p[P_TORSO] = round(tor, 1)
    p[P_HEAD] = head_for(tor)
    return p


def _step_frame(hip, planted, moving, moving_foot, torso, planted_side, planted_foot=FLAT_FOOT):
    p = [0.0] * POSE_LEN
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    a, b = (P_THN, P_SHN) if planted_side == "n" else (P_THF, P_SHF)
    c, e = (P_THF, P_SHF) if planted_side == "n" else (P_THN, P_SHN)
    p[a], p[b] = ik(hip, planted, THIGH, SHIN, 1)
    p[c], p[e] = ik(hip, moving, THIGH, SHIN, 1)
    p[P_FTN if planted_side == "n" else P_FTF] = planted_foot
    p[P_FTF if planted_side == "n" else P_FTN] = round(moving_foot, 1)
    p[P_TORSO] = round(torso, 1)
    p[P_HEAD] = head_for(torso)
    return p


def lunge_frames(kind="forward", drop=18.0, front_y=0.0, rear_y=0.0, rear_heel=48.0, lean=4.0, stride=32.0):
    """Stand -> step (forward: the near foot steps ahead; reverse: the far
    foot steps back) -> lower. front_y / rear_y lift that foot onto a box.
    Returns (frames, n_step) where frames[n_step] is the top of the split."""
    stand = squat_pose(0.0)
    if kind == "forward":
        rear_toe = (0.8 + TOE_DX, TOE_Y + rear_y)
        front_ankle = (rear_toe[0] + stride - TOE_DX, ANKLE_H + front_y)
    else:
        front_ankle = (0.0, ANKLE_H + front_y)
        rear_toe = (front_ankle[0] + TOE_DX - stride, TOE_Y + rear_y)
    split = [split_at(smooth(i / 4), front_ankle, rear_toe, drop, rear_heel, lean) for i in range(5)]
    top = split[0]
    steps = []
    for u in (0.3, 0.6):
        hip = (lerp(stand[P_X], top[P_X], u), lerp(stand[P_Y], top[P_Y], u) + 1.5 * math.sin(math.pi * u))
        if kind == "forward":
            start = (0.0, ANKLE_H)
            end = front_ankle
            mv = (lerp(start[0], end[0], u), lerp(start[1], end[1], u) + 7.0 * math.sin(math.pi * u))
            # rear heel lifts as the body travels over the ball of the foot
            heel = lerp(0.0, rear_heel * 0.8, u)
            p = [0.0] * POSE_LEN
            p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
            p[P_THN], p[P_SHN] = ik(hip, mv, THIGH, SHIN, 1)
            p[P_FTN] = round(lerp(FLAT_FOOT, FLAT_FOOT + 10.0, math.sin(math.pi * u)), 1)
            _rear_leg(p, hip, rear_toe, heel)
            p[P_TORSO], p[P_HEAD] = 90.0, 90.0
        else:
            start = (0.8, ANKLE_H)
            end_toe = rear_toe
            ft_end = top[P_FTF]
            end = (end_toe[0] - FOOT * math.cos(d2r(ft_end)), end_toe[1] - FOOT * math.sin(d2r(ft_end)))
            mv = (lerp(start[0], end[0], u), lerp(start[1], end[1], u) + 6.0 * math.sin(math.pi * u))
            p = _step_frame(hip, front_ankle, mv, lerp(FLAT_FOOT, ft_end, u), 90.0, "n")
        steps.append(p)
    frames = [stand] + steps + split
    for f in frames[1:]:
        _fix_angles(f, stand)
    return frames, 1 + len(steps)


def lunge_anim(kind="forward", g="hips", equip=None, cue=0, front_y=0.0, rear_y=0.0, hold=False,
               muscle=None, arm_fn=None, step=True):
    frames, ns = lunge_frames(kind, front_y=front_y, rear_y=rear_y,
                              rear_heel=70.0 if rear_y else 48.0, drop=16.0 if rear_y else 18.0)
    if not step:                  # split squat: the feet stay where they are
        frames = ref_unwrap(frames[ns:])
        ns = 0
    n = len(frames) - 1
    for i, p in enumerate(frames):
        d = 0.0 if i <= ns else (i - ns) / (n - ns)
        grip(p, g, d)
        if arm_fn:
            arm_fn(p, d, i <= ns)
    a = dict(type=A_REPETITION, poses=ref_unwrap(frames), loop=True, props=PROP_FLOOR,
             highlight=mm.PART_THIGH_N, muscle=muscle or (M_QUAD | M_GLUTE | M_HIPF), cue=cue)
    seq = [[i, i + 1, 260, EASE_LINEAR, "STEP"] for i in range(ns)]
    seq += [[i, i + 1, 260, EASE_LINEAR, "DOWN"] for i in range(ns, n)]
    if hold:
        seq += [[n, n, 2400, EASE_LINEAR, "HOLD"]]
    seq += [[i, i - 1, 200, EASE_LINEAR, "UP"] for i in range(n, ns, -1)]
    seq += [[i, i - 1, 240, EASE_LINEAR, "PUSH"] for i in range(ns, 0, -1)]
    a["seq"] = seq
    if front_y or rear_y:
        jt = mm.fk(frames[-1])
        cx = (jt[mm.J_TOE_N][0] + jt[mm.J_HEEL_N][0]) / 2.0 if front_y else jt[mm.J_TOE_F][0]
        a["props"] = PROP_FLOOR | PROP_CHAIR
        a["chair"] = [round(cx - 8.0, 1), round(cx + 8.0, 1), front_y or rear_y, round(cx - 8.0, 1), 0.0]
    if equip:
        a["equip"] = equip
    return a


def split_jump_anim(g="hips", equip=None, cue=0):
    """Jump lunge: lower in the split, explode up, land back in the split."""
    frames = [split_at(smooth(i / 4), (12.0, ANKLE_H), (-11.0, TOE_Y), 18.0) for i in range(5)]
    air = list(frames[0])
    air[P_Y] = round(air[P_Y] + 7.0, 2)
    air[P_FTN] = round(air[P_FTN] - 20.0, 1)
    for p in frames + [air]:
        grip(p, g, 0.5)
    frames = ref_unwrap(frames + [air])
    seq = [[i, i + 1, 200, EASE_LINEAR, "DOWN"] for i in range(4)]
    seq += [[4 - i, 3 - i, 90, EASE_LINEAR, "JUMP"] for i in range(4)]
    seq += [[0, 5, 200, EASE_LINEAR, "JUMP"], [5, 0, 200, EASE_LINEAR, "LAND"]]
    a = dict(type=A_REPETITION, poses=frames, seq=seq, loop=True, props=PROP_FLOOR,
             highlight=LEG_PARTS, muscle=M_QUAD | M_GLUTE | M_CALF, cue=cue)
    if equip:
        a["equip"] = equip
    return a


# ---------------------------------------------------------------------------
# Hip hinge: deadlifts
# ---------------------------------------------------------------------------
def hinge_bottom(shin_fwd, knee_flex, bar_y, bar_dx=1.5, ankle_x=0.0, bar_at=None):
    """Hip from the shin lean and knee bend; the torso angle that lets
    straight arms reach the bar at bar_y just in front of the shin (or at
    bar_at x, e.g. a trap bar)."""
    ankle = (ankle_x, ANKLE_H)
    shin = -90.0 - shin_fwd
    thigh = shin + knee_flex
    knee = (ankle[0] - SHIN * math.cos(d2r(shin)), ankle[1] - SHIN * math.sin(d2r(shin)))
    hip = (knee[0] - THIGH * math.cos(d2r(thigh)), knee[1] - THIGH * math.sin(d2r(thigh)))
    if bar_at is None:
        k = (bar_y - ankle[1]) / max(0.1, knee[1] - ankle[1])
        bar_x = ankle[0] + (knee[0] - ankle[0]) * max(0.0, min(1.0, k)) + bar_dx
    else:
        bar_x = bar_at
    best = None
    for t10 in range(-50, 901):
        t = t10 / 10.0
        sh = (hip[0] + TORSO * math.cos(d2r(t)), hip[1] + TORSO * math.sin(d2r(t)))
        err = abs(math.hypot(sh[0] - bar_x, sh[1] - bar_y) - (ARM - 0.5))
        if best is None or err < best[0]:
            best = (err, t)
    return hip, best[1], (bar_x, bar_y)


def hinge_frames(shin_fwd, knee_flex, bar_y, n=5, bar_at=None, single=False, bar_dx=1.5):
    hip_b, tor_b, bar_b = hinge_bottom(shin_fwd, knee_flex, bar_y, bar_at=bar_at, bar_dx=bar_dx)
    stand = squat_pose(0.0)
    bar_top_x = stand[P_X] + 3.0
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        p = [0.0] * POSE_LEN
        # knees bend early and straighten late: hips lead on the way down
        hip = (lerp(stand[P_X], hip_b[0], d), lerp(stand[P_Y], hip_b[1], d))
        p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
        p[P_THN], p[P_SHN] = ik(hip, (0.0, ANKLE_H), THIGH, SHIN, 1)
        p[P_FTN] = FLAT_FOOT
        if single:
            tor = lerp(90.0, tor_b, d)
            # free leg lifts behind, in line with the torso
            back = tor - 180.0
            th = lerp(-90.0, back, d)
            flex = 2.0 * d
            for _ in range(60):
                p[P_THF], p[P_SHF] = round(th, 1), round(th - flex, 1)
                p[P_FTF] = round(p[P_SHF] + 66.4 - 25.0 * d, 1)
                jt = mm.fk(p)
                if i == 0 or min(jt[mm.J_TOE_F][1], jt[mm.J_HEEL_F][1]) >= 0.4:
                    break
                flex += 2.0
        else:
            p[P_THF], p[P_SHF] = ik(hip, (0.8, ANKLE_H), THIGH, SHIN, 1)
            p[P_FTF] = FLAT_FOOT
            tor = lerp(90.0, tor_b, d)
        p[P_TORSO] = round(tor, 1)
        p[P_HEAD] = round(head_for(tor), 1)
        sh = torso_axes(p)[3]
        bx = lerp(bar_top_x, bar_b[0], d)
        # straight arms toward the bar line
        dx = max(-ARM + 1.0, min(ARM - 1.0, bx - sh[0]))
        target = (sh[0] + dx, sh[1] - math.sqrt((ARM - 0.5) ** 2 - dx * dx))
        arm_ik(p, "n", target, -1)
        arm_ik(p, "f", (target[0] + 0.6, target[1]), -1)
        frames.append(p)
    return frames


def deadlift_anim(equip, shin_fwd=16.0, knee_flex=82.0, bar_y=9.5, cue=0, single=False, bar_at=None,
                  muscle=M_HAM | M_GLUTE | M_BACK, partial=0.0, labels=("LOWER", "LIFT"), row=False,
                  bar_dx=1.5):
    frames = hinge_frames(shin_fwd, knee_flex, bar_y, bar_at=bar_at, single=single, bar_dx=bar_dx)
    if partial:                   # top part of the pull only (rack pull)
        keep = (len(frames) - 1) - int(round(partial * (len(frames) - 1)))
        frames = frames[:keep + 1]
    frames = ref_unwrap(frames)
    n = len(frames) - 1
    seq = [[i, i + 1, 260, EASE_LINEAR, labels[0]] for i in range(n)]
    seq += [[n, n, 250, EASE_LINEAR, labels[0]]]
    if row:
        b = list(frames[-1])
        sh = torso_axes(b)[3]
        t, back, front, _ = torso_axes(b)
        target = (sh[0] + front[0] * 4.0 + t[0] * -12.0, sh[1] + front[1] * 4.0 + t[1] * -12.0)
        arm_ik(b, "n", target, -1)
        frames.append(unwrap(b, frames[0]))
        seq += [[n, n + 1, 400, EASE_LINEAR, "ROW"], [n + 1, n, 400, EASE_LINEAR, "LOWER"]]
    seq += [[n - i, n - i - 1, 200, EASE_LINEAR, labels[1]] for i in range(n)]
    seq += [[0, 0, 300, EASE_LINEAR, labels[1]]]
    return dict(type=A_REPETITION, poses=frames, seq=seq, loop=True, props=PROP_FLOOR,
                highlight=mm.PART_THIGH_N | mm.PART_TORSO, muscle=muscle, cue=cue, equip=equip)


# ---------------------------------------------------------------------------
# Presses lying down (bench, floor, swiss ball)
# ---------------------------------------------------------------------------
BENCH_Y = 20.0          # pad top
BODY = 5.6              # hip / shoulder line above the surface when lying


def lying_pose(torso=180.0, surface=BENCH_Y, feet=(22.0, ANKLE_H), hip_x=0.0, hook=False, knees_up=False):
    """Lying on the back on a surface at height `surface`: hip at hip_x,
    torso angle 180 = flat (head toward -x), 150 = incline, 195 = decline."""
    p = [0.0] * POSE_LEN
    hip = (hip_x, surface + BODY)
    p[P_X], p[P_Y] = round(hip[0], 2), round(hip[1], 2)
    p[P_TORSO] = round(torso, 1)
    p[P_HEAD] = round(torso - 2.0 if torso > 170 else torso + (180.0 - torso) * 0.3, 1)
    for side, dx in (("n", 0.0), ("f", 0.6)):
        a, b = (P_THN, P_SHN) if side == "n" else (P_THF, P_SHF)
        tgt = (feet[0] + dx, feet[1])
        if math.hypot(tgt[0] - hip[0], tgt[1] - hip[1]) > THIGH + SHIN - 0.5:
            tgt = (hip[0] + (THIGH + SHIN - 0.6) * 0.8, feet[1])
        p[a], p[b] = ik(hip, tgt, THIGH, SHIN, 1)
        p[P_FTN if side == "n" else P_FTF] = FLAT_FOOT if not hook else round(p[b] + 66.4 - 30.0, 1)
    return p


def press_arms(p, d, one=False, wide=0.0, floor=False):
    """d = 0 arms locked over the shoulders, 1 bar at the chest."""
    t, back, front, sh = torso_axes(p)
    # top: straight up over the shoulder (perpendicular to the torso, toward the front)
    top = (sh[0] + front[0] * (ARM - 0.6) + t[0] * -1.0, sh[1] + front[1] * (ARM - 0.6) + t[1] * -1.0)
    if floor:
        low = (sh[0] + front[0] * 12.0 + t[0] * -14.0, sh[1] + front[1] * 12.0 + t[1] * -14.0)
    else:
        low = (sh[0] + front[0] * (8.5 + wide) + t[0] * -7.5, sh[1] + front[1] * (8.5 + wide) + t[1] * -7.5)
    w = (lerp(top[0], low[0], d), lerp(top[1], low[1], d))
    # elbows travel down toward the floor side of the body (behind the back line)
    arm_ik(p, "n", w, 1 if p[P_TORSO] > 90 else -1)
    if one:
        set_arms(p, p[P_UAN], p[P_FAN], p[P_TORSO] - 175.0, p[P_TORSO] - 172.0)
    else:
        arm_ik(p, "f", (w[0] + 0.6, w[1]), 1 if p[P_TORSO] > 90 else -1)
    return p


def bench_props(a, torso, hip_x=0.0, surface=BENCH_Y):
    """Pad: seat under the hips, back pad along the torso; legs under both."""
    t = dirv(torso)
    seat0 = (hip_x + 7.0, surface)
    pivot = (hip_x - 2.0, surface)
    end = (pivot[0] + t[0] * 34.0, pivot[1] + t[1] * 34.0)
    a["props"] = PROP_FLOOR | PROP_BENCH
    a["bench"] = [round(v, 1) for v in (seat0[0], seat0[1], pivot[0], pivot[1], end[0], end[1])]
    a["benchLegs"] = [round(v, 1) for v in (seat0[0] - 2.0, surface, end[0] - t[0] * 4.0, end[1] - t[1] * 4.0)]
    return a


def bench_press_anim(equip, torso=180.0, cue=0, one=False, wide=0.0, partial=0.0, hold=False, floor=False,
                     ball=False, pause=False):
    if floor:
        base = lying_pose(180.0, surface=0.0, feet=(20.0, ANKLE_H))
    elif ball:
        base = lying_pose(180.0, surface=20.4, feet=(25.0, ANKLE_H))
    elif torso < 180.0:
        base = lying_pose(torso, feet=(16.0, ANKLE_H))
    elif torso > 180.0:
        base = lying_pose(torso, surface=BENCH_Y + 6.0, feet=(24.0, ANKLE_H))
    else:
        base = lying_pose(180.0)
    frames = []
    n = 4
    d0 = partial
    for i in range(n + 1):
        d = d0 + (1.0 - d0) * smooth(i / n)
        p = list(base)
        press_arms(p, d, one=one, wide=wide, floor=floor)
        frames.append(p)
    frames = ref_unwrap(frames)
    if hold:
        seq = [[0, n, 1600, mm.EASE_IN_OUT_SINE, "LOWER"]]
        a = dict(type=A_HOLD, poses=frames, seq=seq, loop=False, holdLabel="HOLD")
    else:
        seq = [[i, i + 1, 300, EASE_LINEAR, "LOWER"] for i in range(n)]
        if pause:
            seq = [[0, 1, 300, EASE_LINEAR, "LOWER"], [1, 1, 400, EASE_LINEAR, "LOWER"],
                   [1, 2, 300, EASE_LINEAR, "LOWER"], [2, 3, 300, EASE_LINEAR, "LOWER"], [3, 3, 400, EASE_LINEAR, "LOWER"],
                   [3, 4, 300, EASE_LINEAR, "LOWER"], [4, 4, 400, EASE_LINEAR, "LOWER"]]
        else:
            seq += [[n, n, 150, EASE_LINEAR, "LOWER"]]
        seq += [[n - i, n - i - 1, 200, EASE_LINEAR, "PRESS"] for i in range(n)]
        seq += [[0, 0, 200, EASE_LINEAR, "PRESS"]]
        a = dict(type=A_REPETITION, poses=frames, seq=seq, loop=True)
    a.update(props=PROP_FLOOR, highlight=ARMS | mm.PART_TORSO, muscle=M_CHEST | M_SHLD, cue=cue, floorHalf=46.0)
    if not floor and not ball:
        bench_props(a, base[P_TORSO] if torso != 180.0 else 180.0, base[P_X],
                    surface=base[P_Y] - BODY)
    eq = equip
    if ball:
        eq = [[mm.EQ_SWISS, 0, 0], equip] if equip else [mm.EQ_SWISS, 0, 0]
    if eq:
        a["equip"] = eq
    return a


def standing_press_anim(equip, cue=0):
    """One-arm cable / band chest press standing in a split stance."""
    base = split_at(0.15, (10.0, ANKLE_H), (-14.0, TOE_Y), 6.0, rear_heel=40.0)
    frames = []
    for i in range(5):
        d = 1.0 - smooth(i / 4)
        p = list(base)
        sh = torso_axes(p)[3]
        w = (sh[0] + lerp(ARM - 1.0, 11.0, d), sh[1] - lerp(1.0, 4.0, d))
        arm_ik(p, "n", w, -1)
        set_arms(p, p[P_UAN], p[P_FAN], -92.0, -60.0)
        frames.append(p)
    frames = ref_unwrap(frames)
    seq = rep_anim(frames[::-1], 900, 1100, labels=("PRESS", "RETURN"))
    seq = [[s[0], s[1], s[2], s[3], s[4]] for s in seq]
    a = dict(type=A_REPETITION, poses=frames[::-1], seq=seq, loop=True, props=PROP_FLOOR,
             highlight=ARMS | mm.PART_TORSO, muscle=M_CHEST | M_SHLD, cue=cue)
    a["seq"] = [[s[0], s[1], s[2], s[3], "PRESS" if s[4] == "PRESS" else "LOWER"] for s in seq]
    if equip:
        a["equip"] = equip
    return a
