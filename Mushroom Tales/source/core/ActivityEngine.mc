import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

module ActivityEngine {
    function getTodayKey() as Number {
        var now = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return (now.year * 10000) + (now.month * 100) + now.day;
    }

    function computeDelta(
        lastDayKey as Number,
        lastSteps as Number,
        lastActiveMin as Number,
        todayKey as Number,
        curSteps as Number,
        curActiveMin as Number
    ) as Dictionary {
        var deltaSteps = 0;
        var deltaMin = 0;
        var isNewDay = (lastDayKey != 0 && todayKey > lastDayKey);

        if (lastDayKey == 0) {
            // First launch: start baseline from current counter so we don't award pre-install steps twice
            deltaSteps = 0;
            deltaMin = 0;
        } else if (todayKey > lastDayKey) {
            // Midnight passed: all of today's steps & minutes are new
            deltaSteps = (curSteps > 0) ? curSteps : 0;
            deltaMin = (curActiveMin > 0) ? curActiveMin : 0;
        } else if (todayKey == lastDayKey) {
            deltaSteps = (curSteps > lastSteps) ? (curSteps - lastSteps) : 0;
            deltaMin = (curActiveMin > lastActiveMin) ? (curActiveMin - lastActiveMin) : 0;
        } else {
            // Clock moved backward: protect against exploit, award 0
            deltaSteps = 0;
            deltaMin = 0;
        }

        // Soft cap per sync to prevent sensor glitches
        if (deltaSteps > 30000) { deltaSteps = 30000; }
        if (deltaMin > 240) { deltaMin = 240; }

        var growthGain = (deltaSteps / GameConfig.STEPS_PER_GROWTH) + (deltaMin * GameConfig.ACTIVE_MIN_GROWTH);
        return {
            "deltaSteps" => deltaSteps,
            "deltaMin" => deltaMin,
            "growthGain" => growthGain,
            "newDay" => isNewDay,
            "nextDayKey" => (todayKey >= lastDayKey) ? todayKey : lastDayKey,
            "nextSteps" => (curSteps > 0) ? curSteps : 0,
            "nextMin" => (curActiveMin > 0) ? curActiveMin : 0
        };
    }

    function syncFromWatch(state as GameState) as Number {
        var info = null;
        try {
            info = ActivityMonitor.getInfo();
        } catch (ex) {
            return 0;
        }
        var curSteps = (info.steps != null) ? (info.steps as Number) : 0;
        var curMin = 0;
        if (info has :activeMinutesDay && info.activeMinutesDay != null && info.activeMinutesDay.total != null) {
            curMin = info.activeMinutesDay.total as Number;
        }

        var todayKey = getTodayKey();
        var res = computeDelta(state.lastDayKey, state.lastSteps, state.lastActiveMin, todayKey, curSteps, curMin);

        state.lastDayKey = res["nextDayKey"] as Number;
        state.lastSteps = res["nextSteps"] as Number;
        state.lastActiveMin = res["nextMin"] as Number;

        var dSteps = res["deltaSteps"] as Number;
        var gain = res["growthGain"] as Number;
        if (res["newDay"] as Boolean) {
            state.daysPlayed += 1;
        }
        if (dSteps > 0) {
            state.totalSteps += dSteps;
        }
        if (gain > 0) {
            state.applyGrowthToAllActivePots(gain);
        }
        return gain;
    }
}
