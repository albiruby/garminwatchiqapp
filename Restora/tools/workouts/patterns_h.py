"""Stage H movement patterns: shrugs, upright rows, calf raises, good
mornings and leg curls.

Same conventions as patterns.py: side view, +x is the direction the figure
faces."""
import patterns as pt  # noqa: F401  (sets sys.path)
import motion_model as mm
from motion_model import (P_X, P_Y, P_TORSO, P_HEAD, P_UAN, P_FAN, P_UAF, P_FAF,
                          P_THN, P_SHN, P_FTN, P_THF, P_SHF, P_FTF, POSE_LEN,
                          NEUTRAL_ANKLE, A_REPETITION, ik)
from patterns import (lerp, smooth, torso_axes, squat_pose, toes_pose, hinge_pose, grip, foot_on_floor,
                      M_SHLD, M_BACK, M_CALF, M_HAM, M_GLUTE)
from patterns_c import _anim, _surface, ARM
from patterns_d import PRONE_Y
from patterns_e import seated_base, SEAT_Y
from patterns_f import _reach, _rep

ARMS = mm.PART_ARM_N
LEGS = mm.PART_THIGH_N | mm.PART_SHIN_N


def _stand_hang(p):
    p[P_UAN], p[P_FAN], p[P_UAF], p[P_FAF] = -88.0, -86.0, -86.0, -84.0
    return p


def shrug_anim(cue=0, equip=None, n=2):
    """Arms long by the sides, the shoulders lift toward the ears. The side
    view shows it as the hands rising a little and the chin tucking."""
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        p = squat_pose(0.0)
        sh = torso_axes(p)[3]
        p[P_HEAD] = round(lerp(90.0, 84.0, d), 1)
        lift = lerp(0.6, 3.4, d)
        _reach(p, "n", (sh[0] + 1.2, sh[1] - ARM + lift), "down")
        _reach(p, "f", (sh[0] + 1.8, sh[1] - ARM + lift), "down")
        frames.append(p)
    return _anim(A_REPETITION, frames, _rep(frames, "LIFT", "LOWER", 300, 360, 400, 200), cue, M_SHLD | M_BACK,
                 highlight=mm.PART_TORSO | ARMS, equip=equip, handBend=0.0)


def upright_row_anim(cue=0, equip=None, n=3):
    """Hands slide up the front of the body to the chest, elbows lead high."""
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        p = squat_pose(0.0)
        sh = torso_axes(p)[3]
        hand = (sh[0] + lerp(3.0, 6.0, d), sh[1] - lerp(ARM - 1.2, 9.0, d))
        _reach(p, "n", hand, "up")
        _reach(p, "f", (hand[0] + 0.6, hand[1]), "up")
        frames.append(p)
    return _anim(A_REPETITION, frames, _rep(frames, "PULL", "LOWER"), cue, M_SHLD | M_BACK,
                 highlight=ARMS | mm.PART_TORSO, equip=equip, handBend=0.0)


def calf_anim(cue=0, equip=None, seated=False, bent=False, n=2):
    """Heels rise and lower over the balls of the feet. seated: on a bench,
    knees at 90 with the weight on the thighs. bent: standing, soft knees."""
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        heel = 30.0 * d
        if seated:
            p = seated_base(92.0)
            hip = (p[P_X], p[P_Y])
            for th_i, sh_i, side, dx in ((P_THN, P_SHN, "n", 0.0), (P_THF, P_SHF, "f", 0.6)):
                ankle = foot_on_floor(p, side, (22.0 + dx, mm.ANKLE_H), heel)
                p[th_i], p[sh_i] = ik(hip, ankle, mm.THIGH, mm.SHIN, 1)
            j = mm.fk(p)
            knee = j[7]
            _reach(p, "n", (knee[0] - 1.0, knee[1] + 2.4), "down")
            _reach(p, "f", (knee[0] - 0.4, knee[1] + 2.4), "down")
        elif bent:
            p = squat_pose(0.22, heel_up=heel / 0.22 if d > 0 else 0.0)
            p[P_TORSO], p[P_HEAD] = 88.0, 88.0
            _stand_hang(p)
        else:
            p = toes_pose(heel) if d > 0 else squat_pose(0.0)
            _stand_hang(p)
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames, "RISE", "LOWER", 300, 360, 300, 200), cue, M_CALF,
              highlight=mm.PART_SHIN_N | mm.PART_SHIN_F, equip=equip, handBend=0.0)
    if seated:
        _surface(a, -14.0, 12.0, SEAT_Y)
    return a


def good_morning_anim(cue=0, equip=None, hold="back_rack", n=3):
    """Bar on the back, soft knees, hinge until the torso is near level."""
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        p = hinge_pose(d, knee=14.0, torso_b=14.0)
        grip(p, hold, d)
        frames.append(p)
    return _anim(A_REPETITION, frames, _rep(frames, "HINGE", "RISE", 340, 300), cue, M_HAM | M_GLUTE | M_BACK,
                 highlight=mm.PART_TORSO | mm.PART_THIGH_N, equip=equip, handBend=0.0)


def leg_curl_anim(cue=0, n=3):
    """Lying face down on a bench, heels curl toward the glutes."""
    frames = []
    for i in range(n + 1):
        d = smooth(i / n)
        p = [0.0] * POSE_LEN
        p[P_X], p[P_Y] = 0.0, SEAT_Y + PRONE_Y
        p[P_TORSO], p[P_HEAD] = 0.0, 10.0
        p[P_THN] = p[P_THF] = 180.0
        shin = lerp(176.0, 72.0, d)
        p[P_SHN], p[P_SHF] = round(shin, 1), round(shin - 3.0, 1)
        p[P_FTN] = round(shin + NEUTRAL_ANKLE - 40.0, 1)
        p[P_FTF] = round(shin - 3.0 + NEUTRAL_ANKLE - 40.0, 1)
        p[P_UAN], p[P_FAN], p[P_UAF], p[P_FAF] = -62.0, 8.0, -60.0, 10.0
        frames.append(p)
    a = _anim(A_REPETITION, frames, _rep(frames, "CURL", "LOWER"), cue, M_HAM, highlight=LEGS, handBend=0.0)
    return _surface(a, -30.0, 24.0, SEAT_Y)
