import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.UserProfile;

// Platform boundary. All Garmin API reads live here; game logic never touches them.
// Primary EP source: ActivityMonitor delta. Run history only gives bonus rewards.
module ActivityAdapter {
    const UNIX_2010 = 1262304000;
    const FIT_EPOCH = 631065600;
    const MAX_RUNS = 60;

    function motionSupported() as Boolean { return (Toybox has :ActivityMonitor); }
    function historySupported() as Boolean {
        return (Toybox has :ActivityMonitor) && (ActivityMonitor has :getHistory);
    }
    function runsSupported() as Boolean {
        return (Toybox has :UserProfile) && (UserProfile has :getUserActivityHistory);
    }

    function startOf(a) as Number {
        var st = a.startTime.value();
        if (st < UNIX_2010) { st += FIT_EPOCH; }  // some firmware reports FIT epoch
        return st;
    }

    // Today's totals plus up to 7 daily rows for backfill.
    function readMotion() as Dictionary {
        var out = {
            "steps" => 0, "distCm" => 0, "mod" => 0, "vig" => 0,
            "days" => [] as Array<Array<Number>>
        };
        try {
            if (Toybox has :ActivityMonitor) {
                var info = ActivityMonitor.getInfo();
                if (info != null) {
                    if (info.steps != null) { out["steps"] = info.steps; }
                    if (info.distance != null) { out["distCm"] = info.distance; }
                    try {
                        var am = info.activeMinutesDay;
                        if (am != null) {
                            if (am.moderate != null) { out["mod"] = am.moderate; }
                            if (am.vigorous != null) { out["vig"] = am.vigorous; }
                        }
                    } catch (e) {}
                }
            }
        } catch (e) {}
        try {
            if (historySupported()) {
                var h = ActivityMonitor.getHistory();
                if (h != null) {
                    var days = [] as Array<Array<Number>>;
                    for (var i = 0; i < h.size(); i++) {
                        var a = h[i];
                        if (a == null || a.startOfDay == null) { continue; }
                        var d = TimeUtil.dayOf(a.startOfDay.value() + 43200);
                        var st = a.steps == null ? 0 : a.steps;
                        var dc = a.distance == null ? 0 : a.distance;
                        days.add([d, st, dc]);
                    }
                    out["days"] = days;
                }
            }
        } catch (e) {}
        return out;
    }

    // [startTime, meters, seconds] for recent running activities, oldest first.
    // Filtered to running only, as Fish Tank does. Never used for EP.
    function readRuns() as Array<Array<Number>> {
        var out = [] as Array<Array<Number>>;
        if (!runsSupported()) { return out; }
        try {
            var it = UserProfile.getUserActivityHistory();
            var a = it.next();
            while (a != null && out.size() < MAX_RUNS) {
                if (a.type != null && a.type == Activity.SPORT_RUNNING &&
                    a.startTime != null && a.distance != null && a.duration != null) {
                    var st = startOf(a);
                    var m = a.distance.toNumber();
                    var sec = a.duration.value();
                    if (m >= 1000 && sec >= 300) { out.add([st, m, sec]); }
                }
                a = it.next();
            }
        } catch (e) {}
        // oldest first for streak and first-run-of-week order
        for (var i = 1; i < out.size(); i++) {
            var cur = out[i]; var j = i - 1;
            while (j >= 0 && out[j][0] > cur[0]) { out[j + 1] = out[j]; j--; }
            out[j + 1] = cur;
        }
        return out;
    }
}
