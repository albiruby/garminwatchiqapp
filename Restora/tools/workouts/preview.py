#!/usr/bin/env python3
"""Dev helper: build some variants, run the checks, write a 4-frame sheet.
    python3 tools/workouts/preview.py OUT.png key [key ...]"""
import sys
import os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import patterns  # noqa: F401,E402
import variants as V  # noqa: E402
import wk_lib  # noqa: E402

out, keys = sys.argv[1], sys.argv[2:]
anims = {}
for k in keys:
    a = V.VARIANTS[k]()
    wk_lib.fix_dips(a)
    wk_lib.fit_cam(a)
    anims[k] = a
probs = wk_lib.check(anims)
print("\n".join(probs) if probs else "check ok")
wk_lib.contact_sheet([(k, anims[k]) for k in keys], out, cols=2, frames=(0.0, 0.25, 0.5, 0.75), cell=150)
