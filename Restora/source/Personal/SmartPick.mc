import Toybox.ActivityMonitor;
import Toybox.Activity;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.UserProfile;

//! Today's pick: one library session chosen from what the watch knows right
//! now (last run, recovery time, stress, Body Battery, hour of day).
//! Every reading is optional. A watch that gives none of them still gets a
//! pick from the clock alone. Runs in the glance too, so it uses no other
//! RESTORA module and keeps its own small session table.
(:glance)
module SmartPick {

    // ctx keys
    const C_HOUR = "h";
    const C_DAY = "d";
    const C_BB = "bb";        // Body Battery 0..100 (SensorHistory, API 3.3)
    const C_STRESS = "st";    // stress 0..100 (SensorHistory, API 3.3)
    const C_RUN_AGO = "ra";   // minutes since the last run ended (UserProfile, API 3.3)
    const C_RUN_MIN = "rm";   // that run's duration, minutes
    const C_RECOVERY = "rc";  // hours of recovery left (ActivityMonitor, API 3.3)

    // reasons (index into the Why* strings)
    const WHY_LONG_RUN = 0;
    const WHY_RUN = 1;
    const WHY_SHORT_RUN = 2;
    const WHY_RECOVERY = 3;
    const WHY_STRESS = 4;
    const WHY_STRESS_NIGHT = 5;
    const WHY_LATE = 6;
    const WHY_LOW_BB = 7;
    const WHY_FRESH = 8;
    const WHY_MORNING = 9;
    const WHY_MIDDAY = 10;
    const WHY_EVENING = 11;

    const R_CAT = 0;
    const R_MIN = 1;
    const R_ALT = 2;

    //! session id -> [category, planned minutes, alternate when already done today].
    //! Minutes are checked against SessionLibrary in PersonalTests.
    function table() as Dictionary {
        return {
            "long_run_20" => [5, 20, "full_recovery_15"],
            "full_recovery_15" => [5, 15, "easy_day_12"],
            "post_run_15" => [5, 15, "hips_post_run_8"],
            "hips_post_run_8" => [12, 8, "lower_reset_10"],
            "cooldown_5" => [5, 5, "lower_reset_10"],
            "lower_reset_10" => [5, 10, "cooldown_5"],
            "easy_day_12" => [5, 12, "legs_rest_10"],
            "legs_rest_10" => [4, 10, "easy_day_12"],
            "resonance_10" => [0, 10, "extexh_5"],
            "extexh_5" => [0, 5, "resonance_10"],
            "bedtime_breath_6" => [4, 6, "b478_4"],
            "b478_4" => [0, 4, "bedtime_breath_6"],
            "wind_down_5" => [4, 5, "sleep_relax_10"],
            "sleep_relax_10" => [4, 10, "wind_down_5"],
            "warmup_mobile_6" => [6, 6, "morning_runner_8"],
            "morning_runner_8" => [13, 8, "warmup_mobile_6"],
            "morning_flow_6" => [13, 6, "morning_3"],
            "morning_3" => [13, 3, "morning_flow_6"],
            "desk_standup_5" => [11, 5, "desk_full_6"],
            "desk_full_6" => [11, 6, "desk_standup_5"],
            "hips_open_6" => [12, 6, "hips_deep_10"],
            "hips_deep_10" => [12, 10, "hips_open_6"],
            "core_5" => [10, 5, "core_runner_8"],
            "core_runner_8" => [10, 8, "core_5"],
            "neck_shoulder_5" => [3, 5, "upper_body_6"],
            "upper_body_6" => [3, 6, "neck_shoulder_5"],
            "spine_6" => [3, 6, "full_mobility_10"],
            "full_mobility_10" => [3, 10, "spine_6"]
        };
    }

    //! Today's pick from the live watch readings: [id, category, minutes, why].
    function today() as Array {
        return choose(context(), ProgressStore.todayIds());
    }

    //! Readings the watch has right now. A missing reading is simply absent.
    function context() as Dictionary {
        var c = {};
        var clock = System.getClockTime();
        var now = Time.now().value();
        c.put(C_HOUR, clock.hour);
        c.put(C_DAY, (now + clock.timeZoneOffset) / 86400);
        try {
            if ((Toybox has :SensorHistory) && (SensorHistory has :getBodyBatteryHistory)) {
                var v = newest(SensorHistory.getBodyBatteryHistory({:period => 1}));
                if (v != null) {
                    c.put(C_BB, v);
                }
            }
        } catch (e) {
        }
        try {
            if ((Toybox has :SensorHistory) && (SensorHistory has :getStressHistory)) {
                var v = newest(SensorHistory.getStressHistory({:period => 1}));
                if (v != null) {
                    c.put(C_STRESS, v);
                }
            }
        } catch (e) {
        }
        try {
            var info = ActivityMonitor.getInfo();
            if (info != null && (info has :timeToRecovery) && info.timeToRecovery != null) {
                c.put(C_RECOVERY, info.timeToRecovery);
            }
        } catch (e) {
        }
        try {
            if ((Toybox has :UserProfile) && (UserProfile has :getUserActivityHistory)) {
                lastRun(UserProfile.getUserActivityHistory(), now, c);
            }
        } catch (e) {
        }
        return c;
    }

    //! Newest valid sample of a SensorHistory iterator, 0..100, or null.
    function newest(it) {
        if (it == null) {
            return null;
        }
        var s = it.next();
        if (s == null || s.data == null) {
            return null;
        }
        var v = s.data.toNumber();
        return (v >= 0 && v <= 100) ? v : null;
    }

    //! Most recent running activity in the user's history (looks at 20 at most).
    function lastRun(it, now as Number, c as Dictionary) as Void {
        if (it == null) {
            return;
        }
        var bestEnd = null;
        var bestMin = 0;
        for (var i = 0; i < 20; i++) {
            var a = it.next();
            if (a == null) {
                break;
            }
            if (a.type != Activity.SPORT_RUNNING || a.startTime == null) {
                continue;
            }
            var dur = (a.duration != null) ? a.duration.value() : 0;
            var end = a.startTime.value() + dur;
            if (bestEnd == null || end > bestEnd) {
                bestEnd = end;
                bestMin = dur / 60;
            }
        }
        if (bestEnd != null && bestEnd <= now + 60) {
            c.put(C_RUN_AGO, (now - bestEnd) / 60);
            c.put(C_RUN_MIN, bestMin);
        }
    }

    //! Pure rule table, so it can be unit-tested. done = ids finished today.
    function choose(c as Dictionary, done as Array) as Array {
        var p = rule(c);
        var id = p[0];
        var t = table();
        if (done.indexOf(id) >= 0) {
            var alt = t.get(id)[R_ALT];
            if (done.indexOf(alt) < 0) {
                id = alt;
            }
        }
        var row = t.get(id);
        return [id, row[R_CAT], row[R_MIN], p[1]];
    }

    //! [sessionId, why] before the "already done today" swap.
    function rule(c as Dictionary) as Array {
        var hour = c.get(C_HOUR);
        if (hour == null) {
            hour = 12;
        }
        var day = c.get(C_DAY);
        if (day == null) {
            day = 0;
        }
        var ago = c.get(C_RUN_AGO);
        var runMin = c.get(C_RUN_MIN);
        if (ago != null && ago <= 180) {
            if (runMin != null && runMin >= 75) {
                return ["long_run_20", WHY_LONG_RUN];
            }
            if (runMin != null && runMin >= 40) {
                return ["post_run_15", WHY_RUN];
            }
            return ["cooldown_5", WHY_SHORT_RUN];
        }
        var rec = c.get(C_RECOVERY);
        if (rec != null && rec >= 36) {
            return ["full_recovery_15", WHY_RECOVERY];
        }
        var night = (hour >= 21 || hour < 4);
        var stress = c.get(C_STRESS);
        if (stress != null && stress >= 50) {
            return night ? ["bedtime_breath_6", WHY_STRESS_NIGHT] : ["resonance_10", WHY_STRESS];
        }
        if (night) {
            return ["wind_down_5", WHY_LATE];
        }
        var bb = c.get(C_BB);
        if (bb != null && bb <= 25) {
            return ["easy_day_12", WHY_LOW_BB];
        }
        if (hour >= 5 && hour <= 10) {
            return (bb != null && bb >= 70) ? ["warmup_mobile_6", WHY_FRESH] : ["morning_flow_6", WHY_MORNING];
        }
        if (hour >= 11 && hour <= 17) {
            var rot = ["desk_standup_5", "hips_open_6", "core_5", "neck_shoulder_5"];
            return [rot[day % rot.size()], WHY_MIDDAY];
        }
        return ["spine_6", WHY_EVENING];
    }
}
