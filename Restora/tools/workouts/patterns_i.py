"""Stage I: the custom-workout catalog reuses Restora's own guided-session
animations (tools/motion/motion_model.py ANIMS) for warm-ups, stretches and
mobility drills, so a stretch looks the same in a session and in a workout."""
import copy

import patterns as pt  # noqa: F401  (sets sys.path)
import motion_model as mm


def restora(name):
    """A fresh copy of a session animation, in the variant format. It keeps
    its own camera (wk_lib.prepare skips the refit); arrows are a session-only
    overlay the workout player does not draw."""
    a = copy.deepcopy(mm.ANIMS[name])
    a.pop("arrows", None)
    if isinstance(a.get("pivot"), tuple):
        a["pivot"] = list(a["pivot"])
    a["session"] = True
    return a
