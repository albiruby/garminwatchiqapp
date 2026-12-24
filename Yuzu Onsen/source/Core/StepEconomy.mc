import Toybox.ActivityMonitor;
import Toybox.Lang;

// Daily steps become Yuzu Coins (BR-001).
module StepEconomy {
    // Steps today, or null when the watch has no reading.
    function readSteps() {
        var info = ActivityMonitor.getInfo();
        if (info == null || !(info has :steps)) { return null; }
        return info.steps;
    }

    // [coins earned, steps carried over]
    function convert(last, carry, current) {
        var pot = current - last + carry;
        if (current < last || pot < 0) { return [0, carry]; }
        return [pot / Config.STEPS_PER_YUZU, pot % Config.STEPS_PER_YUZU];
    }

    // A new local date starts the step count and the breathing bonus again.
    function rollDay(st, today) {
        if (today.equals(st.stepDate)) { return false; }
        st.stepDate = today;
        st.lastSteps = 0;
        st.breatheToday = 0;
        return true;
    }

    // Credits new steps and returns the coins earned.
    function sync(st, today, steps) {
        var changed = rollDay(st, today);
        var coins = 0;
        if (steps != null && steps != st.lastSteps) {
            var r = convert(st.lastSteps, st.carrySteps, steps);
            coins = r[0];
            st.carrySteps = r[1];
            st.lastSteps = steps;
            st.addYuzu(coins);
            changed = true;
        }
        if (changed) { StorageManager.saveEconomy(st); }
        return coins;
    }
}
