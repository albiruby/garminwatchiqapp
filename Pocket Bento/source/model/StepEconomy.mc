import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

//! BR-001: 100 steps = 1 Bento Coin.
module StepEconomy {
    const STEPS_PER_COIN = 100;

    //! Pure conversion, no device access.
    //! @param lastDate yyyymmdd of the last claim, 0 on first launch
    //! @param history finished days as [yyyymmdd, steps] pairs, any order
    //! @return [coins earned, new lastDate, new lastSteps, new carry]
    function convert(lastDate as Number, lastSteps as Number, carry as Number,
                     today as Number, todaySteps as Number?,
                     history as Array<Array<Number>>) as Array<Number> {
        if (todaySteps == null) {
            return [0, lastDate, lastSteps, carry] as Array<Number>;
        }
        var delta = 0;
        if (lastDate == 0) {
            delta = todaySteps;
        } else if (today == lastDate) {
            delta = positive(todaySteps - lastSteps);
        } else if (today > lastDate) {
            // Midnight passed: the counter restarted at 0. Recover the steps
            // walked between the last claim and midnight from the history.
            delta = todaySteps;
            for (var i = 0; i < history.size(); i++) {
                var day = history[i][0];
                if (day == lastDate) {
                    delta += positive(history[i][1] - lastSteps);
                } else if (day > lastDate && day < today) {
                    delta += positive(history[i][1]);
                }
            }
        }
        // today < lastDate (clock or time zone moved back): earn nothing, resync.
        var total = delta + carry;
        return [total / STEPS_PER_COIN, today, todaySteps, total % STEPS_PER_COIN] as Array<Number>;
    }

    //! Reads the device counters and adds the earned coins to the save.
    //! @return coins earned
    function claim() as Number {
        var result = convert(Store.lastStepDate, Store.lastRecordedSteps, Store.carrySteps,
                             dateKey(Time.now()), ActivityMonitor.getInfo().steps, readHistory());
        if (result[1] != Store.lastStepDate || result[2] != Store.lastRecordedSteps) {
            Store.saveSteps(result[1], result[2], result[3]);
        }
        if (result[0] > 0) {
            Store.addCoins(result[0]);
        }
        return result[0];
    }

    function readHistory() as Array<Array<Number>> {
        var out = [] as Array<Array<Number>>;
        var days = ActivityMonitor.getHistory();
        for (var i = 0; i < days.size(); i++) {
            var start = days[i].startOfDay;
            var steps = days[i].steps;
            if (start != null && steps != null) {
                out.add([dateKey(start), steps] as Array<Number>);
            }
        }
        return out;
    }

    function dateKey(moment as Time.Moment) as Number {
        var d = Gregorian.info(moment, Time.FORMAT_SHORT);
        return d.year * 10000 + (d.month as Number) * 100 + d.day;
    }

    function positive(n as Number) as Number {
        return n > 0 ? n : 0;
    }
}
