"""Conditioning moves for the custom-workout catalog: battle rope waves,
wood chops, burpees and loaded carries."""
import patterns as pt  # noqa: F401  (sets sys.path)
import motion_model as mm
from motion_model import (P_X, P_Y, P_TORSO, P_HEAD, A_REPETITION, EASE_LINEAR)
from patterns import (smooth, squat_pose, toes_pose, set_arms, grip,
                      M_ABS, M_BACK, M_SHLD, M_QUAD, M_GLUTE, M_CALF, M_CHEST, LEG_PARTS)
from patterns_c import _anim, hands_at, CORE, EIO, HAND_Y
from patterns_d import kneel

ARMS = mm.PART_ARM_N | mm.PART_ARM_F


def wave_anim(cue=0, double=False):
    """Battle rope: athletic half squat, hands at hip height whipping the
    ropes up and down (alternating, or both together)."""
    a = squat_pose(0.3)
    b = list(a)
    hi, lo = (-14.0, 4.0), (-46.0, -34.0)
    if double:
        set_arms(a, hi[0], hi[1], hi[0] - 3.0, hi[1] - 3.0)
        set_arms(b, lo[0], lo[1], lo[0] - 3.0, lo[1] - 3.0)
    else:
        set_arms(a, hi[0], hi[1], lo[0], lo[1])
        set_arms(b, lo[0], lo[1], hi[0], hi[1])
    ms = 230 if double else 180
    seq = [[0, 1, ms, EIO, "WAVE"], [1, 0, ms, EIO, "WAVE"]]
    return _anim(A_REPETITION, [a, b], seq, cue, M_SHLD | M_ABS | M_QUAD, highlight=ARMS, handBend=0.0)


def chop_anim(cue=0, reverse=False, kneeling=False, equip=None):
    """Wood chop: both hands travel from high and forward down to the outside
    of the knee (reverse: low to high). Standing with a small squat, or tall
    kneeling."""
    if kneeling:
        high = kneel(90.0, 90.0)
        low = kneel(90.0, 66.0)
        high[P_HEAD], low[P_HEAD] = 90.0, 74.0
        set_arms(high, 48.0, 54.0, 44.0, 50.0)
        set_arms(low, -60.0, -56.0, -64.0, -60.0)
    else:
        high = squat_pose(0.05)
        low = squat_pose(0.4)
        grip(high, "chop_high")
        grip(low, "chop_low")
    a, b = (low, high) if reverse else (high, low)
    label = "LIFT" if reverse else "CHOP"
    seq = [[0, 1, 520, EIO, label], [1, 0, 820, EIO, "RETURN"]]
    return _anim(A_REPETITION, [a, b], seq, cue, M_ABS | M_SHLD, highlight=CORE | ARMS, equip=equip, handBend=0.0)


def _clear(p, gap=1.2):
    """Lift a blended in-between pose until every joint clears the floor."""
    low = min(y for _, y in mm.fk(p))
    if low < gap:
        p[P_Y] = p[P_Y] + gap - low
    return [round(v, 2) for v in p]


def burpee_anim(cue=0, push=False, equip=None):
    """Squat, hands down, jump the feet back to a plank (push-up), jump the
    feet in, then jump up with the arms overhead."""
    stand = squat_pose(0.0)
    grip(stand, "sides")
    crouch = squat_pose(1.0, shin_b=-118.0, thigh_b=-14.0, bal=4.0, heel_up=20.0)
    crouch[P_TORSO] = 42.0
    crouch[P_HEAD] = 30.0
    j = mm.fk(crouch)
    hand = (j[mm.J_KNEE_N][0] + 5.0, HAND_Y)
    hands_at(crouch, hand, -1)
    from patterns_c import pushup_frames
    pf = pushup_frames("toes", depth=1.0, n=4)
    w = mm.fk(pf[0])[mm.J_WRIST_N]
    for q in pf:
        q[P_X] = round(q[P_X] + hand[0] - w[0], 2)
    plank = pf[0]
    mids = [_clear([c + (q - c) * k for c, q in zip(crouch, plank)]) for k in (0.35, 0.7)]
    frames = [stand, crouch, mids[0], mids[1], plank]
    seq = [[0, 1, 300, EIO, "DOWN"], [1, 2, 90, EASE_LINEAR, "JUMP BACK"], [2, 3, 90, EASE_LINEAR, "JUMP BACK"],
           [3, 4, 90, EASE_LINEAR, "JUMP BACK"]]
    if push:
        frames += pf[1:]
        k = len(pf) - 1
        seq += [[4 + i, 5 + i, 80, EASE_LINEAR, "PUSH"] for i in range(k)]
        seq += [[4 + k - i, 3 + k - i, 70, EASE_LINEAR, "PUSH"] for i in range(k)]
    air = toes_pose(36.0, lift=7.0)
    grip(air, "overhead")
    frames.append(air)
    n_air = len(frames) - 1
    seq += [[4, 3, 90, EASE_LINEAR, "JUMP IN"], [3, 2, 90, EASE_LINEAR, "JUMP IN"],
            [2, 1, 90, EASE_LINEAR, "JUMP IN"], [1, 0, 240, EIO, "JUMP"], [0, n_air, 200, EIO, "JUMP"],
            [n_air, 0, 260, EIO, "LAND"]]
    return _anim(A_REPETITION, frames, seq, cue, M_QUAD | M_GLUTE | M_CHEST | M_CALF,
                 highlight=LEG_PARTS | CORE, equip=equip, handBend=90.0)


def carry_anim(cue=0, hold="sides", equip=None):
    """Loaded walk: Restora's walking cycle with the load held by the sides,
    overhead or hugged at the chest."""
    import copy
    base = copy.deepcopy(mm.ANIMS["walk_cool"])
    frames = []
    for p in base["poses"]:
        q = list(p)
        q[P_TORSO], q[P_HEAD] = 90.0, 90.0
        grip(q, hold)
        frames.append(q)
    seq = [[0, 1, 420, EASE_LINEAR, "WALK"], [1, 2, 420, EASE_LINEAR, "WALK"], [2, 3, 420, EASE_LINEAR, "WALK"],
           [3, 0, 420, EASE_LINEAR, "WALK"]]
    a = _anim(A_REPETITION, frames, seq, cue, M_SHLD | M_ABS | M_BACK, highlight=CORE | ARMS, equip=equip,
              handBend=0.0)
    return a
