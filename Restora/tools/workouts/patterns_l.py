"""Stability work for the custom-workout catalog: shoulder rotation (front
view), prone Y raise, quadruped leg lifts (donkey kick, hip extension)."""
import patterns as pt  # noqa: F401  (sets sys.path)
import motion_model as mm
from motion_model import (P_THN, P_SHN, P_FTN, NEUTRAL_ANKLE, A_REPETITION, EASE_LINEAR, VIEW_BUST)
from patterns import M_BACK, M_SHLD, M_GLUTE, M_ABS
from patterns_c import _anim, CORE, EIO
from patterns_d import prone, quadruped

HIPF = mm.PART_THIGH_N


def rotation_anim(cue=0, internal=False, abducted=False):
    """Front view, one arm works. Elbow at the side: the forearm swings
    from across the belly out to the side (external) or back in (internal).
    abducted: upper arm out at shoulder height, forearm from forward-down
    to straight up."""
    # the left (screen-left) arm works: it is drawn in front of the torso
    # and carries the shoulder highlight
    if abducted:
        a = mm.bust_pose(la=(-174.0, -96.0))
        b = mm.bust_pose(la=(-174.0, -264.0))
    else:
        a = mm.bust_pose(la=(-96.0, -10.0))
        b = mm.bust_pose(la=(-100.0, -166.0))
    if internal:
        a, b = b, a
    label = "ROTATE IN" if internal else "ROTATE OUT"
    seq = [[0, 1, 700, EIO, label], [1, 1, 250, EASE_LINEAR, label], [1, 0, 700, EIO, "RETURN"],
           [0, 0, 200, EASE_LINEAR, "RETURN"]]
    return dict(type=A_REPETITION, view=VIEW_BUST, poses=[a, b], seq=seq, loop=True,
                cam=[0.0, 12.0, 1.0], props=0, highlight=2, muscle=M_SHLD, cue=cue)


def prone_raise_anim(cue=0, equip=None):
    """Face down, arms long overhead: lift the arms off the floor, chest and
    legs stay down (Y / I raise)."""
    flat = prone(0.0, 0.0, 0.0)
    up = prone(2.0, 0.0, 14.0)
    seq = [[0, 1, 700, EIO, "LIFT"], [1, 1, 400, EASE_LINEAR, "LIFT"], [1, 0, 700, EIO, "LOWER"],
           [0, 0, 200, EASE_LINEAR, "LOWER"]]
    return _anim(A_REPETITION, [flat, up], seq, cue, M_SHLD | M_BACK, highlight=mm.PART_ARM_N,
                 equip=equip, handBend=0.0)


def quad_leg_anim(cue=0, straight=False):
    """Hands and knees: the near leg lifts behind until the thigh is level.
    Bent knee (donkey kick, sole to the ceiling) or straight leg."""
    a = quadruped(0.0, 4.0)
    b = list(a)
    b[P_THN] = 176.0
    if straight:
        b[P_SHN] = 178.0
        b[P_FTN] = round(178.0 + NEUTRAL_ANKLE - 50.0, 1)
    else:
        b[P_SHN] = 86.0
        b[P_FTN] = round(86.0 + NEUTRAL_ANKLE + 10.0, 1)
    seq = [[0, 1, 600, EIO, "LIFT"], [1, 1, 250, EASE_LINEAR, "LIFT"], [1, 0, 600, EIO, "LOWER"],
           [0, 0, 150, EASE_LINEAR, "LOWER"]]
    return _anim(A_REPETITION, [a, b], seq, cue, M_GLUTE | M_ABS, highlight=CORE | HIPF)
