#!/usr/bin/env python3
"""Build the custom-workout exercise catalog and its animations.

Input : tools/workouts/garmin-fit-exercises.csv (Garmin FIT exercise list,
        51 categories, ~1,850 exercises)
Output: resources/workouts/      jsonData: one file per category (exercise
                                 names + animation index) and one per
                                 animation variant (poses, segments, camera)
        source/Workouts/WorkoutData.mc   resource ids, counts, cue ids
        docs/workouts-coverage.csv       which animation every exercise uses
        docs/mockups/workout-*.png       preview sheets

Every animation passes motion_model's pose validation and the HUD ring
check before anything is written. Run from anywhere:
    python3 tools/workouts/gen_workouts.py [--gif DIR]
"""
import csv
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "tools", "l10n"))

import patterns  # noqa: E402,F401  (sets sys.path for motion_model)
import motion_model as mm  # noqa: E402
import variants as V  # noqa: E402
import wk_lib  # noqa: E402
import wk_text  # noqa: E402
import l10n  # noqa: E402

CSV = os.path.join(HERE, "garmin-fit-exercises.csv")
RES_DIR = os.path.join(ROOT, "resources", "workouts")
MC_PATH = os.path.join(ROOT, "source", "Workouts", "WorkoutData.mc")

# player title: the body-font fallback of Theme.fitLine at y54 (l10n.check)
TITLE_W = l10n.line_w(54, l10n.LH["title"], 160) - 8
FALLBACK = "pending"


def fits_title(s):
    return l10n.width("body", s) <= TITLE_W


def fits_small(s):
    return l10n.width("small", s) <= TITLE_W


def short_for(name):
    """Name for the player title (WorkoutPlayerView fits title, body, then
    small font): abbreviate only as far as needed for the body font, else
    as far as needed for the small font."""
    s = wk_text.short_name(name, fits_title)
    if fits_title(s):
        return s
    return wk_text.short_name(name, fits_small)


def read_catalog():
    cats, rows = [], []
    with open(CSV, encoding="utf-8") as f:
        for r in csv.DictReader(f):
            if r["Kategori"] not in cats:
                cats.append(r["Kategori"])
            rows.append(r)
    return cats, rows


def r1(v):
    v = round(float(v), 1)
    return int(v) if v == int(v) else v


def compact(a):
    """Anim def -> compact JSON object (keys read by WorkoutCatalog.mc)."""
    o = {"t": a["type"], "p": [[r1(v) for v in p] for p in a["poses"]],
         "s": [[s[0], s[1], int(s[2]), s[3], s[4]] for s in a["seq"]],
         "l": 1 if a["loop"] else 0, "c": [r1(a["cam"][0]), r1(a["cam"][1]), round(a["cam"][2], 3)],
         "pr": a["props"], "h": a["highlight"], "q": a["cue"]}
    for k, j in (("wallX", "wx"), ("floorHalf", "f"), ("handBend", "hb")):
        if k in a:
            o[j] = r1(a[k])
    for k, j in (("wallY", "wy"), ("chair", "ch"), ("bench", "bn"), ("benchLegs", "bk"), ("balls", "bl"),
                 ("pivot", "pv"), ("range", "rg")):
        if k in a:
            o[j] = [r1(v) for v in a[k]]
    for k, j in (("view", "v"), ("parts", "pt"), ("rangeJoint", "rj")):
        if a.get(k):
            o[j] = a[k]
    if a.get("legs"):
        o["lg"] = 1
    if a.get("clip"):
        o["cl"] = [int(v) for v in a["clip"]]
    if a.get("muscle"):
        o["m"] = a["muscle"]
    if a.get("holdLabel"):
        o["hl"] = a["holdLabel"]
    if a.get("equip"):
        o["e"] = [list(e) for e in a["equip"]] if isinstance(a["equip"][0], (list, tuple)) else list(a["equip"])
    return o


def build_variants(keys):
    anims = {}
    for k in keys:
        a = V.VARIANTS[k]()
        wk_lib.prepare(a)
        anims[k] = a
    return anims


def main():
    gif_dir = None
    if "--gif" in sys.argv:
        gif_dir = sys.argv[sys.argv.index("--gif") + 1]
    cats, rows = read_catalog()
    assert len(cats) == len(wk_text.CAT_ID), "category list changed"

    # every exercise -> (variant, approx flag); unmapped -> fallback
    mapping = []
    for r in rows:
        cmap = V.CATEGORY_MAPS.get(r["Kategori"], {})
        var, approx = cmap.get(r["Nama FIT"], (FALLBACK, False))
        if var not in V.VARIANTS:
            sys.exit("unknown variant %s for %s" % (var, r["Nama FIT"]))
        mapping.append((r, var, approx))
    for cat, cmap in V.CATEGORY_MAPS.items():
        names = {r["Nama FIT"] for r in rows if r["Kategori"] == cat}
        extra = set(cmap) - names
        if extra:
            sys.exit("%s map names not in the catalog: %s" % (cat, sorted(extra)))

    used = [FALLBACK] + sorted({v for _, v, _ in mapping} - {FALLBACK}, key=list(V.VARIANTS).index)
    print("building %d animation variants ..." % len(used))
    anims = build_variants(used)
    problems = wk_lib.check(anims)
    if problems:
        print("WORKOUT ANIMATION CHECK FAILED:")
        for p in problems:
            print("  " + p)
        sys.exit(1)
    print("pose validation + ring check: ok (%d variants)" % len(anims))

    vidx = {k: i for i, k in enumerate(used)}
    cues_used = sorted({a["cue"] for a in anims.values()})
    for q in cues_used:
        text = V.CUES[q]
        if text not in wk_text.CUE_ID:
            sys.exit("cue without Indonesian: %s" % text)
        if l10n.width("small", text) > l10n.line_w(286, l10n.LH["small"], 160) - 8:
            sys.exit("cue too wide for the HUD: %s" % text)

    # ---- resources
    os.makedirs(RES_DIR, exist_ok=True)
    for f in os.listdir(RES_DIR):
        if f.endswith(".json") or f.endswith(".xml"):
            os.remove(os.path.join(RES_DIR, f))
    xml = ["<resources>"]
    for k, i in vidx.items():
        with open(os.path.join(RES_DIR, "v%d.json" % i), "w") as f:
            json.dump(compact(anims[k]), f, separators=(",", ":"))
        xml.append('    <jsonData id="WkV%d" filename="v%d.json"/>' % (i, i))
    cut = []
    for ci, cat in enumerate(cats):
        items = []
        for r, var, approx in mapping:
            if r["Kategori"] != cat:
                continue
            name = r["Gerakan"]
            short = short_for(name)
            if not fits_small(short):
                cut.append(short)
            items.append([name, "" if short == name else short, vidx[var], 1 if approx else 0])
        with open(os.path.join(RES_DIR, "c%d.json" % ci), "w") as f:
            json.dump(items, f, separators=(",", ":"), ensure_ascii=False)
        xml.append('    <jsonData id="WkC%d" filename="c%d.json"/>' % (ci, ci))
    xml.append("</resources>")
    with open(os.path.join(RES_DIR, "workouts.xml"), "w") as f:
        f.write("\n".join(xml) + "\n")

    # ---- Monkey C index
    os.makedirs(os.path.dirname(MC_PATH), exist_ok=True)
    counts = [sum(1 for r, _, _ in mapping if r["Kategori"] == c) for c in cats]
    animated = [sum(1 for r, v, _ in mapping if r["Kategori"] == c and v != FALLBACK) for c in cats]
    mc = ["// GENERATED by tools/workouts/gen_workouts.py - do not edit by hand.",
          "import Toybox.Lang;", "",
          "//! Garmin exercise catalog for custom workouts: %d exercises in %d" % (len(rows), len(cats)),
          "//! categories, %d animation variants (resources/workouts/*.json)." % len(used),
          "module WorkoutData {", "",
          "    const CAT_COUNT = %d;" % len(cats),
          "    const VARIANT_COUNT = %d;" % len(used),
          "    const EXERCISE_COUNT = %d;" % len(rows),
          "    //! variant shown for an exercise without its own animation yet",
          "    const PENDING = %d;" % vidx[FALLBACK], "",
          "    //! exercises per category (menus page through these)",
          "    const CAT_SIZE = %s;" % json.dumps(counts).replace(" ", ""),
          "    //! exercises with their own animation, per category",
          "    const CAT_ANIMATED = %s;" % json.dumps(animated).replace(" ", ""), "",
          "    function catRez(i as Number) {",
          "        return [%s][i];" % ", ".join("Rez.JsonData.WkC%d" % i for i in range(len(cats))),
          "    }", "",
          "    function variantRez(i as Number) {",
          "        return [%s][i];" % ", ".join("Rez.JsonData.WkV%d" % i for i in range(len(used))),
          "    }", "",
          "    //! category name string (translated)",
          "    function catName(i as Number) {",
          "        return [%s][i];" % ", ".join("Rez.Strings.WkCat%d" % i for i in range(len(cats))),
          "    }", "",
          "    //! animation cue string (translated), by the variant's cue index",
          "    function cue(q as Number) {",
          "        var ids = {%s};" % ", ".join("%d => Rez.Strings.WkQ%d" % (q, q) for q in cues_used),
          "        return ids.get(q);",
          "    }",
          "}", ""]
    with open(MC_PATH, "w") as f:
        f.write("\n".join(mc))

    # ---- strings for l10n.py (categories, cues, phase labels)
    text = {"cats": [[c, wk_text.CAT_ID[c]] for c in cats],
            "cues": [[q, V.CUES[q], wk_text.CUE_ID[V.CUES[q]]] for q in cues_used],
            "phases": wk_text.PHASE_ID}
    with open(os.path.join(HERE, "wk_strings.json"), "w") as f:
        json.dump(text, f, indent=1, ensure_ascii=False)

    # ---- coverage report
    with open(os.path.join(ROOT, "docs", "workouts-coverage.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["No", "Category", "Exercise", "FIT name", "Short name", "Animation", "Status"])
        for r, var, approx in mapping:
            short = short_for(r["Gerakan"])
            status = "pending" if var == FALLBACK else ("approximate" if approx else "exact")
            w.writerow([r["No"], r["Kategori"], r["Gerakan"], r["Nama FIT"], short, var, status])

    # ---- previews
    sheets = os.path.join(ROOT, "docs", "mockups")
    for cat, cmap in V.CATEGORY_MAPS.items():
        keys = [k for k in used if k in set(v for v, _ in cmap.values())]
        for i in range(0, len(keys), 16):
            wk_lib.contact_sheet([(k, anims[k]) for k in keys[i:i + 16]],
                                 os.path.join(sheets, "workout-%s-%d.png" % (cat.lower().replace(" ", "-"), i // 16 + 1)),
                                 cols=4, frames=(0.0, 0.5))
    if gif_dir:
        os.makedirs(gif_dir, exist_ok=True)
        for k in used:
            wk_lib.gif(anims[k], os.path.join(gif_dir, "%s.gif" % k), title=k)

    total = len(rows)
    exact = sum(1 for _, v, a in mapping if v != FALLBACK and not a)
    approx = sum(1 for _, v, a in mapping if v != FALLBACK and a)
    sizes = [os.path.getsize(os.path.join(RES_DIR, "v%d.json" % i)) for i in range(len(used))]
    print("exercises: %d  exact: %d  approximate: %d  pending: %d" % (total, exact, approx, total - exact - approx))
    print("variant json: max %d B, total %d B" % (max(sizes), sum(sizes)))
    if cut:
        print("%d names still cut with an ellipsis on the player title, e.g. %s" % (len(cut), cut[:5]))


if __name__ == "__main__":
    main()
