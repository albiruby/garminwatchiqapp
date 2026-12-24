import Toybox.Lang;
import Toybox.SensorHistory;

// Reads Stress and Body Battery when the watch offers them. A missing reading is always
// "unavailable", never zero (BR-006), and only sets the mood of the pool.
module Biometrics {
    const UNAVAILABLE = 0;
    const RELAXED = 1;
    const TENSE = 2;

    function mood() {
        return moodOf(stress(), bodyBattery());
    }

    function moodOf(stressScore, battery) {
        if (stressScore == null && battery == null) { return UNAVAILABLE; }
        if (stressScore != null && stressScore >= Config.STRESS_HIGH) { return TENSE; }
        if (battery != null && battery <= Config.BODY_BATTERY_LOW) { return TENSE; }
        return RELAXED;
    }

    function stress() {
        try {
            if ((Toybox has :SensorHistory) && (SensorHistory has :getStressHistory)) {
                return newest(SensorHistory.getStressHistory({:period => 1}));
            }
        } catch (e) {
        }
        return null;
    }

    function bodyBattery() {
        try {
            if ((Toybox has :SensorHistory) && (SensorHistory has :getBodyBatteryHistory)) {
                return newest(SensorHistory.getBodyBatteryHistory({:period => 1}));
            }
        } catch (e) {
        }
        return null;
    }

    // Newest valid sample, 0..100, or null
    function newest(it) {
        if (it == null) { return null; }
        var s = it.next();
        if (s == null || s.data == null) { return null; }
        var v = s.data.toNumber();
        return (v < 0 || v > 100) ? null : v;
    }
}
