import Toybox.Application;
import Toybox.Lang;

//! Custom workouts, kept on the watch (Application.Storage "wk").
//! A workout is {"n" => name or null, "s" => [step, ...]} and a step is
//! [category, exercise index, sets, mode, reps, seconds, rest seconds]
//! with mode 0 = count reps, 1 = timed. Exercise indexes point into the
//! catalog lists (WorkoutCatalog), which only ever grow at the end of a
//! category when the generator adds exercises.
module WorkoutStore {

    const KEY = "wk";
    const MAX_WORKOUTS = 10;
    const MAX_STEPS = 20;

    const S_CAT = 0;
    const S_IDX = 1;
    const S_SETS = 2;
    const S_MODE = 3;
    const S_REPS = 4;
    const S_SECS = 5;
    const S_REST = 6;

    const MODE_REPS = 0;
    const MODE_TIME = 1;

    // defaults for a new step
    const DEF_SETS = 3;
    const DEF_REPS = 10;
    const DEF_SECS = 30;
    const DEF_REST = 60;

    // choices offered in the step menus
    const SETS_CHOICES = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
    const REPS_CHOICES = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 18, 20, 25, 30, 35, 40, 50];
    const SECS_CHOICES = [10, 15, 20, 30, 40, 45, 60, 75, 90, 120, 150, 180, 240, 300];
    const REST_CHOICES = [0, 10, 15, 20, 30, 45, 60, 75, 90, 120, 150, 180, 240, 300];

    function all() as Array {
        var v = null;
        try {
            v = Application.Storage.getValue(KEY);
        } catch (e) {
            v = null;
        }
        return (v instanceof Array) ? v : [];
    }

    hidden function put(list as Array) as Boolean {
        try {
            Application.Storage.setValue(KEY, list);
            return true;
        } catch (e) {
            return false;   // storage full: the last change is not kept
        }
    }

    function count() as Number {
        return all().size();
    }

    function get(i as Number) {
        var list = all();
        return (i >= 0 && i < list.size()) ? list[i] : null;
    }

    function steps(w as Dictionary) as Array {
        var s = w["s"];
        return (s instanceof Array) ? s : [];
    }

    //! Display name: the user's name, or "Workout N".
    function displayName(i as Number) as String {
        var w = get(i);
        if (w != null && w["n"] != null && (w["n"] as String).length() > 0) {
            return w["n"];
        }
        return Tr.f(Rez.Strings.WorkoutN, [i + 1]);
    }

    function totalSets(w as Dictionary) as Number {
        var n = 0;
        var s = steps(w);
        for (var i = 0; i < s.size(); i++) {
            n += s[i][S_SETS];
        }
        return n;
    }

    //! New empty workout; returns its index, or -1 when the list is full.
    function create() as Number {
        var list = all();
        if (list.size() >= MAX_WORKOUTS) {
            return -1;
        }
        list.add({"n" => null, "s" => []});
        return put(list) ? list.size() - 1 : -1;
    }

    function save(i as Number, w as Dictionary) as Boolean {
        var list = all();
        if (i < 0 || i >= list.size()) {
            return false;
        }
        list[i] = w;
        return put(list);
    }

    function remove(i as Number) as Boolean {
        var list = all();
        if (i < 0 || i >= list.size()) {
            return false;
        }
        var out = [];
        for (var k = 0; k < list.size(); k++) {
            if (k != i) {
                out.add(list[k]);
            }
        }
        return put(out);
    }

    function rename(i as Number, name as String) as Boolean {
        var w = get(i);
        if (w == null) {
            return false;
        }
        var n = name;
        if (n.length() > 24) {
            n = n.substring(0, 24);
        }
        w["n"] = (n.length() > 0) ? n : null;
        return save(i, w);
    }

    //! A new step with defaults (timed for held poses).
    function newStep(cat as Number, idx as Number, timed as Boolean) as Array {
        return [cat, idx, DEF_SETS, timed ? MODE_TIME : MODE_REPS, DEF_REPS, DEF_SECS, DEF_REST];
    }

    //! Append a step; false when the workout already has MAX_STEPS.
    function addStep(i as Number, step as Array) as Boolean {
        var w = get(i);
        if (w == null) {
            return false;
        }
        var s = steps(w);
        if (s.size() >= MAX_STEPS) {
            return false;
        }
        s.add(step);
        w["s"] = s;
        return save(i, w);
    }

    function setStepField(i as Number, si as Number, field as Number, value as Number) as Boolean {
        var w = get(i);
        if (w == null) {
            return false;
        }
        var s = steps(w);
        if (si < 0 || si >= s.size()) {
            return false;
        }
        s[si][field] = value;
        w["s"] = s;
        return save(i, w);
    }

    //! Move a step by delta (-1 up, +1 down); returns its new index.
    function moveStep(i as Number, si as Number, delta as Number) as Number {
        var w = get(i);
        if (w == null) {
            return si;
        }
        var s = steps(w);
        var to = si + delta;
        if (si < 0 || si >= s.size() || to < 0 || to >= s.size()) {
            return si;
        }
        var t = s[si];
        s[si] = s[to];
        s[to] = t;
        w["s"] = s;
        return save(i, w) ? to : si;
    }

    function removeStep(i as Number, si as Number) as Boolean {
        var w = get(i);
        if (w == null) {
            return false;
        }
        var s = steps(w);
        var out = [];
        for (var k = 0; k < s.size(); k++) {
            if (k != si) {
                out.add(s[k]);
            }
        }
        w["s"] = out;
        return save(i, w);
    }

    //! Position of v in choices (nearest lower), for focusing a value menu.
    function choiceIndex(choices as Array, v as Number) as Number {
        var best = 0;
        for (var k = 0; k < choices.size(); k++) {
            if (choices[k] <= v) {
                best = k;
            }
        }
        return best;
    }
}
