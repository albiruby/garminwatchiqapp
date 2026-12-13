import Toybox.Application;
import Toybox.Lang;

//! Custom routines, set up in the Garmin Connect app (Connect IQ settings):
//! a name, up to five moves and the seconds per move. Session ids are
//! "routine_1" and "routine_2", resolved by SessionLibrary.get. A routine is
//! played exactly as set: the adaptive changes do not apply to it.
module Routines {

    const PREFIX = "routine_";

    function key(n as Number, suffix as String) as String {
        return "r" + n.toString() + suffix;
    }

    function numberOf(id) {
        if (id == null || !(id instanceof String) || id.length() <= PREFIX.length()
            || !id.substring(0, PREFIX.length()).equals(PREFIX)) {
            return null;
        }
        var n = id.substring(PREFIX.length(), id.length()).toNumber();
        return (n != null && n >= 1 && n <= RoutineCatalog.ROUTINES) ? n : null;
    }

    //! [[exerciseId, seconds], ...] from catalog indexes; unknown or empty
    //! slots are skipped. Left/right moves get an even length.
    function stepsFrom(slots as Array, secs as Number) as Array {
        var ids = RoutineCatalog.ids();
        var steps = [];
        for (var i = 0; i < slots.size(); i++) {
            var k = slots[i];
            if (k == null || k <= 0 || k >= ids.size()) {
                continue;
            }
            var ex = ExerciseLibrary.get(ids[k]);
            if (ex == null) {
                continue;
            }
            var s = secs;
            if (ex[ExerciseLibrary.F_TYPE] == Models.TYPE_ALTERNATING && s % 2 != 0) {
                s += 1;
            }
            steps.add([ids[k], s]);
        }
        return steps;
    }

    function slots(n as Number) as Array {
        var out = [];
        for (var s = 1; s <= RoutineCatalog.STEPS; s++) {
            out.add(SettingsRepository.getNum(key(n, "m" + s.toString()), 0));
        }
        return out;
    }

    function name(n as Number) as String {
        var v = null;
        try {
            v = Application.Properties.getValue(key(n, "n"));
        } catch (e) {
        }
        if (v instanceof String && v.length() > 0) {
            return v;
        }
        return Tr.f(Rez.Strings.RoutineN, [n]);
    }

    //! Session definition for "routine_<n>", or null when it has no moves.
    function session(id) {
        var n = numberOf(id);
        if (n == null) {
            return null;
        }
        var secs = SettingsRepository.getNum(key(n, "s"), 45);
        if (secs < 10) {
            secs = 45;
        }
        var steps = stepsFrom(slots(n), secs);
        if (steps.size() == 0) {
            return null;
        }
        return [name(n), Models.CAT_MOBILITY, steps, Tr.s(Rez.Strings.RoutineDesc),
            SessionLibrary.safetyText(SessionLibrary.SAFETY_GENERAL)];
    }

    //! Routine numbers that have at least one move.
    function ready() as Array {
        var out = [];
        for (var n = 1; n <= RoutineCatalog.ROUTINES; n++) {
            if (session(PREFIX + n.toString()) != null) {
                out.add(n);
            }
        }
        return out;
    }
}
