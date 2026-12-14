"""Stage J: yoga poses. Each is a hold: one move from a neutral start into
the pose, then the hold timer. Side view, +x is where the figure faces."""
import math

import patterns as pt  # noqa: F401  (sets sys.path)
import motion_model as mm
from motion_model import (P_X, P_Y, P_SPINE, P_TORSO, P_HEAD, P_UAN, P_FAN, P_UAF, P_FAF,
                          P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF, POSE_LEN, THIGH, SHIN,
                          NEUTRAL_ANKLE, A_HOLD)
from patterns import (lerp, torso_axes, squat_pose, hinge_pose, split_pose, single_leg_pose, grip, set_arms,
                      M_ABS, M_BACK, M_SHLD, M_HAM, M_GLUTE, M_QUAD, M_HIPF, M_CALF, M_CHEST)
from patterns_c import (_anim, _w, hand_plank, elbow_plank, hands_at, pike_pose, _fix_foot, forearms_down,
                        ARM, HAND_Y, KNEE_Y, CORE, EIO)
from patterns_d import prone, seated, kneel, PRONE_Y
from patterns_f import _reach

LEGS = mm.PART_THIGH_N | mm.PART_SHIN_N
ARMS = mm.PART_ARM_N


def _hold(start, pose, label, cue, muscle, highlight=CORE, ms=1500, mid=None, **kw):
    if mid:
        # several in-between keyframes keep a pivoting joint (a knee on the
        # mat) on its arc instead of cutting the chord through the floor
        poses = [start] + list(mid) + [pose]
        n = len(poses) - 1
        segs = [[i, i + 1, ms // n, mm.EASE_LINEAR, label] for i in range(n)]
        return _anim(A_HOLD, poses, segs, cue, muscle, highlight=highlight, **kw)
    return _anim(A_HOLD, [start, pose], [[0, 1, ms, EIO, label]], cue, muscle, highlight=highlight, **kw)


def _stand(arms="sides"):
    p = squat_pose(0.0)
    p[P_TORSO], p[P_HEAD] = 90.0, 90.0
    grip(p, arms)
    return p


# ---------------------------------------------------------------------------
# Standing
# ---------------------------------------------------------------------------
def mountain_anim(cue=0, arms_up=False):
    pose = _stand("overhead" if arms_up else "sides")
    if not arms_up:
        pose[P_HEAD] = 92.0
    return _hold(_stand(), pose, "REACH UP" if arms_up else "STAND", cue, M_ABS | M_SHLD,
                 highlight=CORE | ARMS, handBend=0.0)


def chair_anim(cue=0):
    pose = squat_pose(0.55)
    grip(pose, "overhead")
    return _hold(_stand(), pose, "SIT BACK", cue, M_QUAD | M_GLUTE | M_SHLD, highlight=LEGS | ARMS, handBend=0.0)


def warrior_anim(cue=0, arms="overhead", depth=0.5):
    """High lunge / warrior: front knee bent, back leg long. arms overhead
    (warrior one, high lunge) or forward (warrior two shown from the side)."""
    pose = split_pose(depth, front_x=14.0, rear_toe_x=-26.0, drop=16.0, rear_heel=30.0, lean=0.0)
    pose[P_TORSO], pose[P_HEAD] = 90.0, 90.0
    grip(pose, arms)
    start = _stand()
    return _hold(start, pose, "STEP BACK", cue, M_QUAD | M_GLUTE | M_HIPF, highlight=LEGS | CORE, handBend=0.0)


def fold_anim(cue=0, half=False):
    """Standing forward bend: hips hinge, legs long, hands to the floor (or
    to the shins with a flat back for the halfway lift)."""
    pose = hinge_pose(1.0, knee=4.0 if half else 10.0, torso_b=-2.0 if half else -58.0)
    pose[P_HEAD] = round(pose[P_TORSO] + (8.0 if half else -4.0), 1)
    sh = torso_axes(pose)[3]
    if half:
        tgt = (sh[0] - 1.0, sh[1] - ARM + 2.0)
    else:
        tgt = (sh[0] + 4.0, max(HAND_Y + 3.0, sh[1] - ARM + 1.0))
    _reach(pose, "n", tgt, "down")
    _reach(pose, "f", (tgt[0] + 0.6, tgt[1]), "down")
    return _hold(_stand(), pose, "FOLD", cue, M_HAM | M_BACK, highlight=LEGS | CORE, handBend=0.0)


def warrior3_anim(cue=0):
    """Balance on one leg, torso and free leg level, arms reaching forward."""
    pose = single_leg_pose(0.0)
    pose[P_THN], pose[P_SHN] = -92.0, -90.0
    pose[P_TORSO], pose[P_HEAD] = 2.0, 8.0
    pose[P_THF] = pose[P_SHF] = 180.0
    pose[P_FTF] = round(180.0 + NEUTRAL_ANKLE - 30.0, 1)
    set_arms(pose, 0.0, 1.0, 2.0, 3.0)
    return _hold(_stand(), pose, "BALANCE", cue, M_HAM | M_GLUTE | M_ABS, highlight=LEGS | CORE, handBend=0.0)


# ---------------------------------------------------------------------------
# On the hands
# ---------------------------------------------------------------------------
def down_dog_anim(cue=0, elbows=False):
    base = elbow_plank("toes") if elbows else hand_plank("toes")
    hand = mm.fk(base)[mm.J_WRIST_N]
    pose = pike_pose(1.0, base, hand, 1.2 if elbows else 0.0, elbows, 50.0 if elbows else 58.0)
    _fix_foot(pose)
    if elbows:                                   # head between the upper arms, off the floor
        pose[P_HEAD] = round(pose[P_TORSO] + 4.0, 1)
    return _hold(base, pose, "LIFT", cue, M_HAM | M_SHLD | M_CALF, highlight=CORE | ARMS,
                 handBend=0.0 if elbows else 90.0)


def cobra_anim(cue=0, kind="cobra"):
    """Lying face down, chest lifts on the arms. cobra: hips down, arms soft;
    updog: arms straight, thighs off the floor; sphinx: on the forearms."""
    start = prone(14.0 if kind == "sphinx" else 3.0)
    start[P_HEAD] = 2.0
    sh0 = torso_axes(start)[3]
    for side, dx in (("n", 0.0), ("f", 0.6)):            # hands beside the chest, elbows up
        _reach(start, side, (sh0[0] - 10.0 + dx, HAND_Y), "up")
    if kind == "sphinx":
        forearms_down(start)
    tor = {"cobra": 30.0, "updog": 36.0, "sphinx": 20.0}[kind]
    pose = prone(tor)
    if kind == "updog":
        # thighs off the floor: hip up, legs slope down to the tops of the feet
        pose[P_Y] = 15.0
        leg = 180.0 + math.degrees(math.asin((15.0 - 8.0) / (THIGH + SHIN)))
        for i in (P_THN, P_SHN, P_THF, P_SHF):
            pose[i] = round(leg, 1)
        pose[P_FTN] = pose[P_FTF] = round(leg + NEUTRAL_ANKLE - 54.0, 1)   # toes pointed
    pose[P_HEAD] = round(tor + 14.0, 1)
    if kind == "sphinx":
        forearms_down(pose)
    else:
        sh = torso_axes(pose)[3]
        if kind == "cobra":
            for side, dx in (("n", 0.0), ("f", 0.6)):
                _reach(pose, side, (sh0[0] - 10.0 + dx, HAND_Y), "up")
        else:
            hands_at(pose, (sh[0] + 1.0, HAND_Y), 0)
            # up dog flows from a high plank (straight arms the whole way)
            start = hand_plank("toes")
            dx = mm.fk(pose)[mm.J_WRIST_N][0] - mm.fk(start)[mm.J_WRIST_N][0]
            start[P_X] = round(start[P_X] + dx, 2)
    return _hold(start, pose, "LIFT", cue, M_BACK | M_ABS, highlight=CORE, handBend=0.0 if kind == "sphinx" else 90.0)


# ---------------------------------------------------------------------------
# Seated and kneeling
# ---------------------------------------------------------------------------
def boat_anim(cue=0):
    start = seated(110.0)
    pose = seated(122.0, ("straight", 42.0))
    set_arms(pose, 16.0, 18.0, 18.0, 20.0)
    return _hold(start, pose, "LIFT", cue, M_ABS | M_HIPF, highlight=CORE | LEGS, handBend=0.0)


def seated_fold_anim(cue=0, fold=True):
    """Legs long on the floor. fold: hinge forward, hands toward the feet;
    otherwise staff pose, sitting tall with hands beside the hips."""
    start = seated(92.0, ("straight", 0.0))
    hands_at(start, (-3.0, HAND_Y), 0)
    pose = seated(30.0 if fold else 92.0, ("straight", 0.0))
    pose[P_SPINE] = 2.4 if fold else 0.0
    pose[P_HEAD] = round(pose[P_TORSO] - (6.0 if fold else 0.0), 1)
    if fold:
        sh = torso_axes(pose)[3]
        _reach(pose, "n", (sh[0] + ARM - 3.0, sh[1] - 6.0), "down")
        _reach(pose, "f", (sh[0] + ARM - 2.4, sh[1] - 6.0), "down")
    else:
        hands_at(pose, (-3.0, HAND_Y), 0)
    for p in (start, pose):
        p[P_Y] = round(p[P_Y] + 0.3, 2)
    return _hold(start, pose, "FOLD" if fold else "SIT TALL", cue, M_HAM | M_BACK, highlight=CORE | LEGS,
                 handBend=0.0 if fold else 90.0)


def kneel_sit_anim(cue=0):
    """Thunderbolt / hero: kneel, then sit back onto the heels, hands on the
    thighs."""
    start = kneel(90.0, 90.0)
    hands_at(start, (start[P_X] + 6.0, start[P_Y] - 4.0), 1)
    pose = kneel(152.0, 90.0)
    pose[P_HEAD] = 90.0
    j = mm.fk(pose)
    kn = j[mm.J_KNEE_N]
    hands_at(pose, (lerp(pose[P_X], kn[0], 0.6), kn[1] + 8.0), 1)
    mids = []
    for th in (105.0, 121.0, 137.0):
        m = kneel(th, 90.0)
        m[P_HEAD] = 90.0
        km = mm.fk(m)[mm.J_KNEE_N]
        hands_at(m, (lerp(m[P_X], km[0], 0.6), km[1] + 8.0), 1)
        mids.append(m)
    for p in [start, pose] + mids:   # shins rest on the mat, not in it
        p[P_Y] = round(p[P_Y] + 0.3, 2)
    return _hold(start, pose, "SIT BACK", cue, M_QUAD, highlight=LEGS, handBend=0.0, mid=mids)


def table_anim(cue=0):
    """Table top: from kneeling up, hands down under the shoulders."""
    from patterns_d import quadruped
    start = kneel(90.0, 90.0)
    start[P_HEAD] = 90.0
    hands_at(start, (start[P_X] + 4.0, start[P_Y] - 6.0), 1)
    pose = quadruped()
    return _hold(start, pose, "SET UP", cue, M_ABS | M_SHLD, highlight=CORE, handBend=90.0)
