import Toybox.Lang;
import Toybox.WatchUi;

//! Garmin exercise catalog for custom workouts, read from the JSON
//! resources that tools/workouts/gen_workouts.py writes:
//!   c<i>.json  one category: [[name, short name or "", variant, approx], ...]
//!   v<i>.json  one animation variant (compact keys, see gen_workouts.compact)
//! Only one category list and one variant are kept in memory at a time.
module WorkoutCatalog {

    // category entry fields
    const E_NAME = 0;
    const E_SHORT = 1;
    const E_VARIANT = 2;
    const E_APPROX = 3;

    // how an exercise is animated
    const ANIM_OWN = 0;        // its own animation
    const ANIM_SIMILAR = 1;    // the closest animation of the same pattern
    const ANIM_BASIC = 2;      // basic standing figure (no animation yet)

    var _catIdx = -1;
    var _cat = null;
    var _varIdx = -1;
    var _var = null;

    //! Entries of category cat (loaded once, kept until another is read).
    function category(cat as Number) as Array {
        if (cat != _catIdx || _cat == null) {
            _cat = null;      // free the old list before loading the next
            _cat = WatchUi.loadResource(WorkoutData.catRez(cat)) as Array;
            _catIdx = cat;
        }
        return _cat;
    }

    function entry(cat as Number, idx as Number) {
        if (cat < 0 || cat >= WorkoutData.CAT_COUNT) {
            return null;
        }
        var list = category(cat);
        return (idx >= 0 && idx < list.size()) ? list[idx] : null;
    }

    //! Full Garmin name of an exercise ("" if the catalog has changed).
    function name(cat as Number, idx as Number) as String {
        var e = entry(cat, idx);
        return (e != null) ? e[E_NAME] : "";
    }

    //! Name for one line: the full name, or the abbreviated one when the
    //! generator made one ("DB" for dumbbell, "BB" for barbell ...).
    function shortName(cat as Number, idx as Number) as String {
        var e = entry(cat, idx);
        if (e == null) {
            return "";
        }
        return (e[E_SHORT].length() > 0) ? e[E_SHORT] : e[E_NAME];
    }

    function animKind(e as Array) as Number {
        if (e[E_VARIANT] == WorkoutData.PENDING) {
            return ANIM_BASIC;
        }
        return (e[E_APPROX] != 0) ? ANIM_SIMILAR : ANIM_OWN;
    }

    //! True when the animation has no reps (a held or static pose): such a
    //! move is counted by time by default.
    function isHold(cat as Number, idx as Number) as Boolean {
        var e = entry(cat, idx);
        if (e == null || e[E_VARIANT] == WorkoutData.PENDING) {
            return false;
        }
        return animDef(e[E_VARIANT])[:type] != PoseSampler.TYPE_REPETITION;
    }

    //! Animation def for the player (same shape as ExercisePoseData defs).
    function animFor(cat as Number, idx as Number) {
        var e = entry(cat, idx);
        return animDef((e != null) ? e[E_VARIANT] : WorkoutData.PENDING);
    }

    function animDef(v as Number) as Dictionary {
        if (v != _varIdx || _var == null) {
            _var = null;
            _var = toDef(WatchUi.loadResource(WorkoutData.variantRez(v)) as Dictionary);
            _varIdx = v;
        }
        return _var;
    }

    hidden function floats(a as Array) as Array {
        var out = new [a.size()];
        for (var i = 0; i < a.size(); i++) {
            out[i] = a[i].toFloat();
        }
        return out;
    }

    //! Compact JSON keys -> the symbol keys PoseSampler / FigureRenderer read.
    //! Numbers become Floats so no drawing maths runs in integers.
    function toDef(o as Dictionary) as Dictionary {
        var poses = o["p"] as Array;
        var p = new [poses.size()];
        for (var i = 0; i < poses.size(); i++) {
            p[i] = floats(poses[i]);
        }
        var def = {
            :type => o["t"],
            :poses => p,
            :seq => o["s"],
            :loop => o["l"] != 0,
            :cam => floats(o["c"]),
            :props => o["pr"],
            :highlight => o["h"],
            :cueId => o["q"]
        };
        if (o["wx"] != null) { def[:wallX] = o["wx"].toFloat(); }
        if (o["f"] != null) { def[:floorHalf] = o["f"].toFloat(); }
        if (o["hb"] != null) { def[:handBend] = o["hb"].toFloat(); }
        if (o["wy"] != null) { def[:wallY] = floats(o["wy"]); }
        if (o["ch"] != null) { def[:chair] = floats(o["ch"]); }
        if (o["m"] != null) { def[:muscle] = o["m"]; }
        if (o["hl"] != null) { def[:holdLabel] = o["hl"]; }
        if (o["e"] != null) { def[:equip] = o["e"]; }
        if (o["bn"] != null) { def[:bench] = floats(o["bn"]); }
        if (o["bk"] != null) { def[:benchLegs] = floats(o["bk"]); }
        if (o["bl"] != null) { def[:balls] = floats(o["bl"]); }
        // Restora session animations reused by the catalog (front view, partial figures)
        if (o["v"] != null) { def[:view] = o["v"]; }
        if (o["lg"] != null) { def[:legs] = true; }
        if (o["pv"] != null) { def[:pivot] = floats(o["pv"]); }
        if (o["pt"] != null) { def[:parts] = o["pt"]; }
        if (o["cl"] != null) { def[:clip] = o["cl"]; }
        if (o["rj"] != null) { def[:rangeJoint] = o["rj"]; }
        if (o["rg"] != null) { def[:range] = floats(o["rg"]); }
        return def;
    }

    //! Form cue of an animation, in the watch language.
    function cue(def as Dictionary) as String {
        var id = WorkoutData.cue(def[:cueId]);
        return (id != null) ? Tr.s(id) : "";
    }
}
