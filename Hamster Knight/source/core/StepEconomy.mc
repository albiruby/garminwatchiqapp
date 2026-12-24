import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

//! BR-001 / BR-002: turns daily steps into chests and biome distance.
(:glance)
module StepEconomy {
    const STEPS_PER_CHEST = 1000;
    const MAX_CHESTS = 10;

    //! One finished day from the watch history: [yyyymmdd, steps].
    typedef DaySteps as [Number, Number];

    //! Reads the step counter and credits everything new. Returns the credited steps.
    function sync(state as SaveState) as Number {
        var steps = ActivityMonitor.getInfo().steps;
        if (steps == null) {
            return 0;
        }
        var today = dateKey(Time.now());
        var history = [] as Array<DaySteps>;
        if (state.lastStepDate != 0 && state.lastStepDate < today) {
            history = readHistory();
        }
        var delta = takeDelta(state, today, steps, history);
        credit(state, delta);
        return delta;
    }

    //! Steps walked since the last call; never negative. Moves the recorded baseline.
    function takeDelta(state as SaveState, today as Number, steps as Number, history as Array<DaySteps>) as Number {
        var last = state.lastStepDate;
        var delta = 0;
        if (last == today) {
            delta = positive(steps - state.lastRecordedSteps);
        } else if (last < today) {
            // New day (or first launch): the counter restarted at midnight.
            delta = positive(steps);
            for (var i = 0; last != 0 && i < history.size(); i++) {
                var day = history[i][0];
                if (day == last) {
                    delta += positive(history[i][1] - state.lastRecordedSteps);
                } else if (day > last && day < today) {
                    delta += positive(history[i][1]);
                }
            }
        }
        // last > today means the clock was moved back: only reset the baseline.
        state.lastStepDate = today;
        state.lastRecordedSteps = positive(steps);
        return delta;
    }

    function credit(state as SaveState, delta as Number) as Void {
        var biome = state.frontierBiome();
        if (biome < 5) {
            state.biomeStepsProgress[biome] += delta;
        }
        state.carrySteps += delta;
        settleChests(state);
    }

    //! Moves whole chests from carry into the queue. Steps that do not fit stay in carry.
    function settleChests(state as SaveState) as Void {
        var earned = state.carrySteps / STEPS_PER_CHEST;
        var room = MAX_CHESTS - state.pendingChests;
        var granted = earned < room ? earned : room;
        state.pendingChests += granted;
        state.carrySteps -= granted * STEPS_PER_CHEST;
    }

    //! Bonus chests follow the same rule: what does not fit waits in carry.
    function addChests(state as SaveState, count as Number) as Void {
        state.carrySteps += count * STEPS_PER_CHEST;
        settleChests(state);
    }

    function stepsToNextChest(state as SaveState) as Number {
        return STEPS_PER_CHEST - state.carrySteps % STEPS_PER_CHEST;
    }

    function dateKey(moment as Time.Moment) as Number {
        var d = Gregorian.info(moment, Time.FORMAT_SHORT);
        return d.year * 10000 + (d.month as Number) * 100 + d.day;
    }

    function readHistory() as Array<DaySteps> {
        var out = [] as Array<DaySteps>;
        var days = ActivityMonitor.getHistory();
        for (var i = 0; i < days.size(); i++) {
            var start = days[i].startOfDay;
            var steps = days[i].steps;
            if (start != null && steps != null) {
                // Noon keeps the date right even after a time-zone change.
                out.add([dateKey(start.add(new Time.Duration(43200))), steps] as DaySteps);
            }
        }
        return out;
    }

    function positive(value as Number) as Number {
        return value > 0 ? value : 0;
    }
}
