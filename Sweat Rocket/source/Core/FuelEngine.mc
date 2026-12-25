import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.UserProfile;

//! One calendar day of activity. null = the watch has no data for it.
(:glance)
class DayActivity {
    var dateKey as Number;
    var distanceCm as Number?;
    var activeKcal as Number?;

    function initialize(dateKey_ as Number, distanceCm_ as Number?, activeKcal_ as Number?) {
        dateKey = dateKey_;
        distanceCm = distanceCm_;
        activeKcal = activeKcal_;
    }
}

//! BR-001: fuelKm = distance(km) + active calories * 0.002.
(:glance)
module FuelEngine {
    const CM_PER_METER = 100;
    const METERS_PER_KCAL = 2;
    //! Only used when the watch gives no distance (assumption: 70 cm per step).
    const STEP_LENGTH_CM = 70;
    const SECONDS_PER_DAY = 86400;

    //! Reads the watch and adds any new fuel to `state`. Does not save; that is up to
    //! the caller (the glance never does).
    //! @return metres of fuel gained
    function collectFromWatch(state as GameState) as Number {
        return collect(state, readToday(), readHistory());
    }

    //! BR-001 without the sensors. Never returns a negative number.
    function collect(state as GameState, today as DayActivity, history as Array<DayActivity>) as Number {
        var gained = 0;

        if (state.lastStepDate > today.dateKey) {
            // The date moved back (time zone or clock change): restart from the current
            // totals, so nothing is paid twice and nothing gets stuck.
            state.lastStepDate = today.dateKey;
            state.lastRecordedDistCm = valueOr(today.distanceCm, state.lastRecordedDistCm);
            state.lastRecordedCalories = valueOr(today.activeKcal, state.lastRecordedCalories);
            return 0;
        }

        if (state.lastStepDate < today.dateKey) {
            if (state.lastStepDate > 0) {
                gained += missedDaysFuel(state, today.dateKey, history);
            }
            state.lastStepDate = today.dateKey;
            state.lastRecordedDistCm = 0;
            state.lastRecordedCalories = 0;
        }

        // Anything under 1 m stays unrecorded and counts at the next read.
        var distMeters = positiveDelta(today.distanceCm, state.lastRecordedDistCm) / CM_PER_METER;
        var kcal = positiveDelta(today.activeKcal, state.lastRecordedCalories);
        state.lastRecordedDistCm += distMeters * CM_PER_METER;
        state.lastRecordedCalories += kcal;
        gained += distMeters + kcal * METERS_PER_KCAL;

        state.pendingFuelMeters += gained;
        return gained;
    }

    //! The rest of the last day the app was opened, plus full days missed since then.
    function missedDaysFuel(state as GameState, todayKey as Number, history as Array<DayActivity>) as Number {
        var fuel = 0;
        for (var i = 0; i < history.size(); i++) {
            var day = history[i];
            if (day.dateKey < state.lastStepDate || day.dateKey >= todayKey) {
                continue;
            }
            var sameDay = day.dateKey == state.lastStepDate;
            var distCm = positiveDelta(day.distanceCm, sameDay ? state.lastRecordedDistCm : 0);
            var kcal = positiveDelta(day.activeKcal, sameDay ? state.lastRecordedCalories : 0);
            fuel += distCm / CM_PER_METER + kcal * METERS_PER_KCAL;
        }
        return fuel;
    }

    //! The watch's `calories` includes resting calories, so take off the resting share
    //! of the day so far. null when data is missing.
    function activeCalories(totalKcal as Number?, restingPerDay as Number?, elapsedSeconds as Number) as Number? {
        if (totalKcal == null || restingPerDay == null) {
            return null;
        }
        var active = totalKcal - restingPerDay * elapsedSeconds / SECONDS_PER_DAY;
        return active > 0 ? active : 0;
    }

    //! Mifflin-St Jeor estimate. null when the user profile is incomplete.
    function restingCaloriesPerDay(weightGrams as Number?, heightCm as Number?, age as Number?, gender as Number?) as Number? {
        if (weightGrams == null || heightCm == null || age == null
            || weightGrams <= 0 || heightCm <= 0 || age <= 0) {
            return null;
        }
        var offset = -78; // not specified: halfway between the two
        if (gender == UserProfile.GENDER_MALE) {
            offset = 5;
        } else if (gender == UserProfile.GENDER_FEMALE) {
            offset = -161;
        }
        var kcal = weightGrams / 100 + heightCm * 25 / 4 - 5 * age + offset;
        return kcal > 0 ? kcal : null;
    }

    function distanceOrSteps(distanceCm as Number?, steps as Number?) as Number? {
        if (distanceCm != null) {
            return distanceCm;
        }
        return steps != null ? steps * STEP_LENGTH_CM : null;
    }

    function readToday() as DayActivity {
        var info = ActivityMonitor.getInfo();
        var elapsed = Time.now().value() - Time.today().value();
        return new DayActivity(
            dateKeyOf(Time.now()),
            distanceOrSteps(info.distance, info.steps),
            activeCalories(info.calories, readRestingCalories(), elapsed)
        );
    }

    function readHistory() as Array<DayActivity> {
        var days = [] as Array<DayActivity>;
        var resting = readRestingCalories();
        var history = ActivityMonitor.getHistory();
        for (var i = 0; i < history.size(); i++) {
            var start = history[i].startOfDay;
            if (start == null) {
                continue;
            }
            // Noon keeps the date right across DST and time zone changes.
            var noon = start.add(new Time.Duration(SECONDS_PER_DAY / 2));
            days.add(new DayActivity(
                dateKeyOf(noon),
                distanceOrSteps(history[i].distance, history[i].steps),
                activeCalories(history[i].calories, resting, SECONDS_PER_DAY)
            ));
        }
        return days;
    }

    function readRestingCalories() as Number? {
        var profile = UserProfile.getProfile();
        var birthYear = profile.birthYear;
        var age = null;
        if (birthYear != null) {
            age = (Gregorian.info(Time.now(), Time.FORMAT_SHORT).year as Number) - birthYear;
        }
        return restingCaloriesPerDay(profile.weight, profile.height, age, profile.gender);
    }

    function dateKeyOf(moment as Time.Moment) as Number {
        var g = Gregorian.info(moment, Time.FORMAT_SHORT);
        return (g.year as Number) * 10000 + (g.month as Number) * 100 + (g.day as Number);
    }

    function positiveDelta(current as Number?, recorded as Number) as Number {
        return (current != null && current > recorded) ? current - recorded : 0;
    }

    function valueOr(value as Number?, fallback as Number) as Number {
        return value != null ? value : fallback;
    }
}
