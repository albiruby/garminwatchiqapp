import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

//! Small running totals kept next to the history, so streaks and badges do
//! not depend on the 100-record history window, and the glance can read
//! them without loading the history. Stored as one Dictionary "prog":
//!   n    completed sessions          sec  active seconds (all saved sessions)
//!   c    completed sessions per module (Array, Models.CAT_COUNT)
//!   sd   local day of the last saved session   sn  streak ending that day
//!   best longest streak               b    unlocked badge bits
//!   td   today's local day            ti   session ids completed that day
(:glance)
module ProgressStore {

    const KEY = "prog";

    function load() as Dictionary {
        try {
            var p = Application.Storage.getValue(KEY);
            if (p instanceof Dictionary) {
                return p;
            }
        } catch (e) {
        }
        return {"n" => 0, "sec" => 0, "c" => [], "sd" => -1, "sn" => 0, "best" => 0, "b" => 0, "td" => -1, "ti" => []};
    }

    function save(p as Dictionary) as Boolean {
        try {
            Application.Storage.setValue(KEY, p);
            return true;
        } catch (e) {
            return false;
        }
    }

    function localDay() as Number {
        return (Time.now().value() + System.getClockTime().timeZoneOffset) / 86400;
    }

    //! Current streak: days in a row with a saved session, ending today or
    //! yesterday (so it does not reset in the morning).
    function streakOn(p as Dictionary, today as Number) as Number {
        var sd = p.get("sd");
        var sn = p.get("sn");
        if (sd == null || sn == null || today - sd > 1) {
            return 0;
        }
        return sn;
    }

    function streak() as Number {
        return streakOn(load(), localDay());
    }

    //! Session ids completed today.
    function todayIds() as Array {
        var p = load();
        var ti = p.get("ti");
        return (p.get("td") == localDay() && ti instanceof Array) ? ti : [];
    }
}
