import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

//! Steps and floors of one local day. A null value means "not available".
(:glance)
class DayMotion {
    var day as Number;
    var steps as Number?;
    var floors as Number?;

    function initialize(day as Number, steps as Number?, floors as Number?) {
        self.day = day;
        self.steps = steps;
        self.floors = floors;
    }
}

//! The only code that talks to ActivityMonitor. The rules in ClimbEconomy
//! work on DayMotion, so they can be tested without a watch.
(:glance)
module MotionSource {
    const HALF_DAY_SECONDS = 43200;

    function today() as DayMotion {
        var info = ActivityMonitor.getInfo();
        var floors = (info has :floorsClimbed) ? info.floorsClimbed : null;
        return new DayMotion(dayNumberOf(Time.now()), info.steps, floors);
    }

    //! Finished days, up to 7 (the most that Garmin keeps).
    function pastDays() as Array<DayMotion> {
        var days = [] as Array<DayMotion>;
        var history = ActivityMonitor.getHistory();
        for (var i = 0; i < history.size(); i++) {
            var entry = history[i];
            var start = entry.startOfDay;
            if (start == null) {
                continue;
            }
            // Midday keeps the date right after a time zone change.
            var midday = start.add(new Time.Duration(HALF_DAY_SECONDS));
            var floors = (entry has :floorsClimbed) ? entry.floorsClimbed : null;
            days.add(new DayMotion(dayNumberOf(midday), entry.steps, floors));
        }
        return days;
    }

    function dayNumberOf(moment as Time.Moment) as Number {
        var date = Gregorian.info(moment, Time.FORMAT_SHORT);
        return dayNumber(date.year as Number, date.month as Number, date.day as Number);
    }

    //! Days since 1970-01-01, so that "how many days ago" is a subtraction.
    function dayNumber(year as Number, month as Number, day as Number) as Number {
        var y = month <= 2 ? year - 1 : year;
        var shifted = month > 2 ? month - 3 : month + 9;   // March = 0
        var dayOfYear = (153 * shifted + 2) / 5 + day - 1;
        return y * 365 + y / 4 - y / 100 + y / 400 + dayOfYear - 719468;
    }
}
