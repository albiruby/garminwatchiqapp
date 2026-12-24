import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;

//! BR-001: daily steps -> Nectar -> cell progress. Shared with the Glance.
(:glance)
module StepEconomy {
    const STEPS_PER_NECTAR = 50;
    const NIGHT_GARDEN = 2;

    //! Cell percent that one Nectar fills, by nectarUpgradeLevel (level 0: 10 Nectar per cell).
    function gainPerNectar(level as Number) as Number {
        return ([10, 12, 14, 16, 20, 25] as Array<Number>)[level];
    }

    function stepsPerCell(level as Number) as Number {
        return STEPS_PER_NECTAR * 100 / gainPerNectar(level);
    }

    //! Steps walked since the last sync; moves the baseline forward.
    //! history holds [yyyymmdd, steps] pairs of finished days, in any order.
    function takeDelta(s as GameState, today as Number, steps as Number, history as Array<Array<Number> >) as Number {
        var delta = 0;
        if (s.lastStepDate == 0) {
            delta = steps;
        } else if (today == s.lastStepDate) {
            delta = steps - s.lastRecordedSteps;
        } else if (today > s.lastStepDate) {
            delta = steps;
            for (var i = 0; i < history.size(); i++) {
                var day = history[i][0];
                if (day == s.lastStepDate && history[i][1] > s.lastRecordedSteps) {
                    delta += history[i][1] - s.lastRecordedSteps;
                } else if (day > s.lastStepDate && day < today) {
                    delta += history[i][1];
                }
            }
        }
        // today < lastStepDate: the clock went back, only move the baseline.
        s.lastStepDate = today;
        s.lastRecordedSteps = steps;
        return delta > 0 ? delta : 0;
    }

    //! Converts steps to Nectar and pours it into the hive. Returns the Nectar earned.
    function addSteps(s as GameState, steps as Number, isNight as Boolean) as Number {
        var total = steps + s.carrySteps;
        var nectar = total / STEPS_PER_NECTAR;
        s.carrySteps = total % STEPS_PER_NECTAR;
        var points = nectar * gainPerNectar(s.nectarUpgradeLevel);
        if (isNight && s.activeGardenId == NIGHT_GARDEN) {
            points = points * 3 / 2;
        }
        s.storedNectar += points;
        pour(s);
        return nectar;
    }

    //! Moves stored Nectar into cells, one cell after the other, never above 100%.
    function pour(s as GameState) as Void {
        for (var i = 0; i < GameState.CELL_COUNT && s.storedNectar > 0; i++) {
            var room = 100 - s.cellProgress[i];
            var amount = room < s.storedNectar ? room : s.storedNectar;
            s.cellProgress[i] += amount;
            s.storedNectar -= amount;
        }
    }

    function isNightHour(hour as Number) as Boolean {
        return hour >= 20 || hour < 5;
    }

    function dateKey(moment as Time.Moment) as Number {
        var t = Gregorian.info(moment, Time.FORMAT_SHORT);
        return (t.year as Number) * 10000 + (t.month as Number) * 100 + (t.day as Number);
    }

    //! Reads the watch and applies new steps. Returns true when the state changed.
    function syncFromDevice(s as GameState) as Boolean {
        var steps = ActivityMonitor.getInfo().steps;
        if (steps == null) {
            return false;
        }
        var today = dateKey(Time.now());
        if (today == s.lastStepDate && steps == s.lastRecordedSteps) {
            return false;
        }
        var days = [] as Array<Array<Number> >;
        if (s.lastStepDate != 0 && today > s.lastStepDate) {
            var history = ActivityMonitor.getHistory();
            for (var i = 0; i < history.size(); i++) {
                var start = history[i].startOfDay;
                var walked = history[i].steps;
                if (start != null && walked != null) {
                    // Noon keeps the date stable when the time zone or DST moved.
                    days.add([dateKey(start.add(new Time.Duration(43200))), walked] as Array<Number>);
                }
            }
        }
        addSteps(s, takeDelta(s, today, steps, days), isNightHour(System.getClockTime().hour));
        return true;
    }
}
