import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

//! Adaptive sessions (Settings > Adaptive, on by default).
//!  - Moves the user keeps skipping (>= 3 skips and at least twice as many
//!    skips as finishes) are left out of library sessions, except on every
//!    third day so they still come back now and then. A session never drops
//!    below two moves.
//!  - Hold, side and repetition steps grow 10 % after 6 completed sessions in
//!    the last 14 days, 20 % after 10. Breathing and rest steps never change.
//! The library definition is never changed: apply() returns a copy.
module Adapt {

    const KEY = "exs";
    const SKIP_MIN = 3;
    const KEEP_MIN = 2;

    function enabled() as Boolean {
        return SettingsRepository.getBool("adaptive", true);
    }

    function stats() as Dictionary {
        try {
            var s = Application.Storage.getValue(KEY);
            if (s instanceof Dictionary) {
                return s;
            }
        } catch (e) {
        }
        return {};
    }

    //! Count each step's outcome (done / skipped) from a finished session.
    function recordOutcomes(steps as Array, outcomes as Array) as Void {
        var s = stats();
        count(s, steps, outcomes);
        try {
            Application.Storage.setValue(KEY, s);
        } catch (e) {
        }
    }

    function count(s as Dictionary, steps as Array, outcomes as Array) as Void {
        for (var i = 0; i < steps.size() && i < outcomes.size(); i++) {
            var o = outcomes[i];
            if (o != SessionEngine.OUT_DONE && o != SessionEngine.OUT_SKIPPED) {
                continue;
            }
            var id = steps[i][0];
            var v = s.get(id);
            if (!(v instanceof Array)) {
                v = [0, 0];
            }
            v = [v[0], v[1]];
            if (o == SessionEngine.OUT_DONE) {
                v[0] += 1;
            } else {
                v[1] += 1;
            }
            s.put(id, v);
        }
    }

    function avoided(s as Dictionary, id as String) as Boolean {
        var v = s.get(id);
        return (v instanceof Array) && v[1] >= SKIP_MIN && v[1] >= 2 * v[0];
    }

    //! 0, 10 or 20 (% longer) from completed sessions in the last 14 days.
    function growth(history as Array, now as Number) as Number {
        var n = 0;
        for (var i = 0; i < history.size(); i++) {
            var st = history[i].get(Models.K_START);
            if (st != null && now - st < 14 * Models.SECONDS_PER_DAY && RecordUtil.isCompleted(history[i])) {
                n++;
            }
        }
        return (n >= 10) ? 20 : ((n >= 6) ? 10 : 0);
    }

    //! Step seconds after growth; rounded to 5 s (10 s for left/right steps
    //! so both sides stay equal).
    function grow(secs as Number, type as Number, pct as Number) as Number {
        if (pct <= 0 || (type != Models.TYPE_HOLD && type != Models.TYPE_ALTERNATING && type != Models.TYPE_REPETITION)) {
            return secs;
        }
        var unit = (type == Models.TYPE_ALTERNATING) ? 10 : 5;
        var v = (secs * (100 + pct) / 100 + unit / 2) / unit * unit;
        return (v < secs) ? secs : v;
    }

    //! Planned copy of a session definition. types: exercise id -> type.
    function applyWith(def as Array, s as Dictionary, pct as Number, day as Number, types as Dictionary) as Array {
        var steps = def[SessionLibrary.F_STEPS];
        var out = [];
        var comeBack = (day % 3 == 0);
        for (var i = 0; i < steps.size(); i++) {
            var id = steps[i][0];
            if (!comeBack && avoided(s, id)) {
                continue;
            }
            var t = types.get(id);
            out.add([id, grow(steps[i][1], (t == null) ? Models.TYPE_REST : t, pct)]);
        }
        if (out.size() < KEEP_MIN && out.size() < steps.size()) {
            // too few left: keep every move, only the growth applies
            out = [];
            for (var i = 0; i < steps.size(); i++) {
                var t2 = types.get(steps[i][0]);
                out.add([steps[i][0], grow(steps[i][1], (t2 == null) ? Models.TYPE_REST : t2, pct)]);
            }
        }
        return [def[SessionLibrary.F_NAME], def[SessionLibrary.F_CAT], out, def[SessionLibrary.F_DESC], def[SessionLibrary.F_SAFETY]];
    }

    //! The session as it will be played today.
    function apply(def as Array) as Array {
        var steps = def[SessionLibrary.F_STEPS];
        var types = {};
        for (var i = 0; i < steps.size(); i++) {
            var ex = ExerciseLibrary.get(steps[i][0]);
            if (ex != null) {
                types.put(steps[i][0], ex[ExerciseLibrary.F_TYPE]);
            }
        }
        var now = Time.now().value();
        return applyWith(def, stats(), growth(HistoryRepository.load(), now), RecordUtil.dayIndex(now,
            System.getClockTime().timeZoneOffset), types);
    }
}
