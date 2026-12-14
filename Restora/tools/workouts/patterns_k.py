"""Cardio and plyo moves for the custom-workout catalog: jumping jacks (front
view), jump rope, punches (standing or seated) and the medicine ball slam."""
import math

import patterns as pt  # noqa: F401  (sets sys.path)
import motion_model as mm
from motion_model import (P_X, P_Y, P_TORSO, P_HEAD, P_UAN, P_FAN, P_UAF, P_FAF,
                          A_REPETITION, EASE_LINEAR, VIEW_BUST)
from patterns import (smooth, squat_pose, hinge_pose, toes_pose, set_arms, grip, split_pose,
                      M_ABS, M_BACK, M_SHLD, M_QUAD, M_GLUTE, M_CALF, M_CHEST, LEG_PARTS)
from patterns_c import _anim, _surface, CORE, EIO
from patterns_e import seated_base, SEAT_Y

ARMS = mm.PART_ARM_N | mm.PART_ARM_F


# ---------------------------------------------------------------------------
# Jumping jacks: front view with legs, arms sweep overhead as the feet jump out
# ---------------------------------------------------------------------------
def _front(abd, bend, arm):
    """Front pose: legs abducted by abd (deg each), knees bend, arms raised
    from the sides (arm 0) to overhead (arm 1)."""
    p = mm.bust_pose()
    la0, ra0 = mm.F_ARM_DEFAULT_L, mm.F_ARM_DEFAULT_R
    la1, ra1 = (-242.0, -258.0), (62.0, 78.0)   # left arm sweeps out over its own side
    p[3] = round(la0[0] + (la1[0] - la0[0]) * arm, 1)
    p[4] = round(la0[1] + (la1[1] - la0[1]) * arm, 1)
    p[5] = round(ra0[0] + (ra1[0] - ra0[0]) * arm, 1)
    p[6] = round(ra0[1] + (ra1[1] - ra0[1]) * arm, 1)
    p[8], p[9], p[10], p[11] = abd, bend, abd, bend
    return p


def jacks_anim(cue=0, seated=False):
    """Jump out with the arms overhead, jump back in. seated: arms only,
    front bust (wheelchair / chair jacks)."""
    if seated:
        frames = [_front(0.0, 0.0, smooth(i / 3)) for i in range(4)]
        seq = [[i, i + 1, 140, EASE_LINEAR, "OUT"] for i in range(3)]
        seq += [[3 - i, 2 - i, 140, EASE_LINEAR, "IN"] for i in range(3)]
        return dict(type=A_REPETITION, view=VIEW_BUST, poses=frames, seq=seq, loop=True,
                    cam=[0.0, 10.0, 0.95], props=0, highlight=2, muscle=M_SHLD, cue=cue)
    frames = []
    n = 3
    for i in range(n + 1):
        d = smooth(i / n)
        frames.append(_front(round(14.0 * d, 1), round(6.0 * math.sin(math.pi * d), 1), d))
    seq = [[i, i + 1, 120, EASE_LINEAR, "OUT"] for i in range(n)]
    seq += [[n - i, n - i - 1, 120, EASE_LINEAR, "IN"] for i in range(n)]
    return dict(type=A_REPETITION, view=VIEW_BUST, legs=True, poses=frames, seq=seq, loop=True,
                cam=[0.0, -3.0, 0.7], props=1, floorHalf=30.0, highlight=16,
                muscle=M_SHLD | M_CALF | M_GLUTE, cue=cue)


# ---------------------------------------------------------------------------
# Jump rope: small quick hops on the balls of the feet, wrists turning the
# rope beside the hips
# ---------------------------------------------------------------------------
def rope_anim(cue=0, high=4.0, ms=130, jog=False, cross=False):
    def stand(heel, lift, knee=0.0):
        p = toes_pose(heel, lift=lift)
        if knee:
            p[mm.P_THN] = round(p[mm.P_THN] + knee, 1)
            p[mm.P_SHN] = round(p[mm.P_SHN] - knee, 1)
        return p
    low = stand(26.0, 0.0)
    air = stand(34.0, high)
    if jog:
        air = stand(30.0, high * 0.6, knee=24.0)
    for p, w in ((low, 0.0), (air, 1.0)):
        # elbows in, forearms out to the side; the hands circle a little
        if cross:
            set_arms(p, -70.0 + 10.0 * w, -10.0 + 20.0 * w, -72.0 + 10.0 * w, 6.0 + 20.0 * w)
        else:
            set_arms(p, -78.0 + 6.0 * w, -42.0 + 26.0 * w, -76.0 + 6.0 * w, -40.0 + 26.0 * w)
    seq = [[0, 1, ms, EIO, "HOP"], [1, 0, ms, EIO, "HOP"]]
    return _anim(A_REPETITION, [low, air], seq, cue, M_CALF | M_SHLD, highlight=LEG_PARTS, handBend=30.0)


# ---------------------------------------------------------------------------
# Punches: guard at the chin, the near arm drives out (forward, up or down)
# and returns; the far arm stays on guard. Standing in a split stance, or
# seated on a bench for the seated / wheelchair versions.
# ---------------------------------------------------------------------------
PUNCH_DIR = {"forward": (2.0, 0.0), "up": (62.0, 60.0), "down": (-38.0, -40.0)}


def _guard(p):
    set_arms(p, -48.0, 90.0, -44.0, 94.0)


def punch_anim(cue=0, direction="forward", seated=False, double=False):
    if seated:
        base = seated_base(92.0)
    else:
        base = split_pose(0.0, front_x=10.0, rear_toe_x=-14.0, drop=0.0, rear_heel=24.0, lean=0.0)
        base[P_TORSO], base[P_HEAD] = 86.0, 88.0
    out = list(base)
    _guard(base)
    _guard(out)
    ua, fa = PUNCH_DIR[direction]
    out[P_UAN], out[P_FAN] = ua, fa
    if double:
        out[P_UAF], out[P_FAF] = ua + 3.0, fa + 3.0
    else:
        out[P_TORSO] = round(out[P_TORSO] - 4.0, 1)
    seq = [[0, 1, 160, EIO, "PUNCH"], [1, 0, 260, EIO, "GUARD"]]
    a = _anim(A_REPETITION, [base, out], seq, cue, M_SHLD | M_CHEST | M_ABS, highlight=ARMS, handBend=0.0)
    if seated:
        _surface(a, -14.0, 12.0, SEAT_Y)
    return a


# ---------------------------------------------------------------------------
# Medicine ball slam: reach the ball overhead on the toes, then hinge and
# squat to drive it into the floor
# ---------------------------------------------------------------------------
def slam_anim(cue=0, equip=None):
    top = toes_pose(18.0)
    grip(top, "overhead", 0.0)
    bottom = hinge_pose(1.0, knee=40.0, torso_b=20.0)
    set_arms(bottom, -96.0, -92.0, -92.0, -88.0)
    seq = [[0, 1, 320, mm.EASE_OUT_CUBIC, "SLAM"], [1, 0, 620, EIO, "REACH UP"]]
    return _anim(A_REPETITION, [top, bottom], seq, cue, M_ABS | M_SHLD | M_BACK | M_QUAD,
                 highlight=CORE | ARMS, equip=equip, handBend=0.0)
