import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;

// One finished day from the watch's history
(:glance)
class DayLog {
    var day as Number;
    var minutes as Number?;
    var steps as Number?;

    function initialize(day as Number, minutes as Number?, steps as Number?) {
        self.day = day;
        self.minutes = minutes;
        self.steps = steps;
    }
}

// Everything the race needs to know about the player's activity right now
(:glance)
class FuelReading {
    var today as Number;
    var weekMinutes as Number?; // null when the watch has no active minutes
    var dayMinutes as Number?;
    var daySteps as Number;
    var history as Array<DayLog>;

    function initialize(today as Number, weekMinutes as Number?, dayMinutes as Number?, daySteps as Number, history as Array<DayLog>) {
        self.today = today;
        self.weekMinutes = weekMinutes;
        self.dayMinutes = dayMinutes;
        self.daySteps = daySteps;
        self.history = history;
    }
}

// BR-001 (fuel) and spending Turbo Coins
(:glance)
module FuelEconomy {
    const STEPS_PER_MINUTE = 400;

    function read() as FuelReading {
        var info = ActivityMonitor.getInfo();
        var steps = info.steps;
        var logs = [] as Array<DayLog>;
        var past = ActivityMonitor.getHistory();
        for (var i = 0; i < past.size(); i++) {
            var start = past[i].startOfDay;
            if (start != null) {
                // Midday, so a time zone change cannot shift the date.
                var midday = start.add(new Time.Duration(43200));
                logs.add(new DayLog(WeekClock.localDay(midday), totalOf(past[i].activeMinutes), past[i].steps));
            }
        }
        return new FuelReading(
            WeekClock.localDay(Time.now()),
            totalOf(info.activeMinutesWeek),
            totalOf(info.activeMinutesDay),
            steps != null ? steps : 0,
            logs
        );
    }

    function totalOf(active as ActivityMonitor.ActiveMinutes?) as Number? {
        return active != null ? active.total : null;
    }

    // Active minutes of a single day. Steps stand in only when the watch
    // reports no active minutes at all, never for one empty day.
    function dayFuel(r as FuelReading, minutes as Number?, steps as Number?) as Number {
        if (minutes != null) {
            return minutes;
        }
        return r.weekMinutes == null && steps != null ? steps / STEPS_PER_MINUTE : 0;
    }

    function weeklySteps(r as FuelReading) as Number {
        var monday = WeekClock.mondayOf(r.today);
        var sum = r.daySteps;
        for (var i = 0; i < r.history.size(); i++) {
            var log = r.history[i];
            var steps = log.steps;
            if (steps != null && log.day >= monday && log.day < r.today) {
                sum += steps;
            }
        }
        return sum;
    }

    // This week's minutes. Without active minutes, the step estimate is used
    // but never drops below what was already seen this week.
    function currentMinutes(state as SaveState, r as FuelReading) as Number {
        var minutes = r.weekMinutes;
        if (minutes != null) {
            return minutes;
        }
        var estimate = weeklySteps(r) / STEPS_PER_MINUTE;
        return estimate > state.lastSeenMinutes ? estimate : state.lastSeenMinutes;
    }

    // Remembers the reading; the weekly result is built on it.
    function noteSeen(state as SaveState, r as FuelReading) as Void {
        state.lastSeenMinutes = currentMinutes(state, r);
        state.lastSeenDay = r.today;
        state.lastSeenDayMinutes = dayFuel(r, r.dayMinutes, r.daySteps);
    }

    function unclaimedMinutes(state as SaveState) as Number {
        var delta = state.lastSeenMinutes - state.lastClaimedMinutes;
        return delta > 0 ? delta : 0;
    }

    // BOOST: returns the minutes burned. The caller saves the state.
    function claimBoost(state as SaveState) as Number {
        var delta = unclaimedMinutes(state);
        state.lastClaimedMinutes += delta;
        return delta;
    }

    function buyCar(state as SaveState, id as Number) as Boolean {
        if (!Catalog.isCarId(id) || StorageManager.hasBit(state.ownedCarsBitmask, id) || !spend(state, Catalog.CAR_PRICES[id])) {
            return false;
        }
        state.ownedCarsBitmask = StorageManager.withBit(state.ownedCarsBitmask, id);
        return true;
    }

    function buyTrack(state as SaveState, id as Number) as Boolean {
        if (!Catalog.isTrackId(id) || StorageManager.hasBit(state.ownedTracksBitmask, id) || !spend(state, Catalog.TRACK_PRICES[id])) {
            return false;
        }
        state.ownedTracksBitmask = StorageManager.withBit(state.ownedTracksBitmask, id);
        return true;
    }

    function spend(state as SaveState, price as Number) as Boolean {
        if (state.turboCoins < price) {
            return false;
        }
        state.turboCoins -= price;
        return true;
    }
}
