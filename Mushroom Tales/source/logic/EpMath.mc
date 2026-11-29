import Toybox.Lang;

// Pure EP math. Unit-testable without a simulator.
// Distance is in centimeters: 50 m = 5,000 cm.
module EpMath {
    const CAP = 800;
    const STEP = 40;
    const DIST = 5000;

    function clamp0(v) { return v > 0 ? v : 0; }
    function delta(cur, last) as Number { return clamp0(cur - last); }
    function stepEp(steps as Number) as Number { return clamp0(steps) / STEP; }
    function distEp(distanceCm as Number) as Number { return clamp0(distanceCm) / DIST; }
    function activeEp(mod as Number, vig as Number) as Number {
        return 2 * clamp0(mod) + 4 * clamp0(vig);
    }
    // Steps and distance describe the same movement. Take the larger, never the sum.
    function baseEp(steps as Number, distanceCm as Number) as Number {
        var s = stepEp(steps);
        var d = distEp(distanceCm);
        return s > d ? s : d;
    }
    // Full EP up to CAP, then 25 percent of the remainder.
    function applyCap(raw as Number, epToday as Number) as Number {
        if (epToday >= CAP) { return raw / 4; }
        if (epToday + raw <= CAP) { return raw; }
        var full = CAP - epToday;
        return full + (raw - full) / 4;
    }
    function totalEp(steps as Number, distanceCm as Number, mod as Number,
                     vig as Number, epToday as Number) as Number {
        var raw = baseEp(steps, distanceCm) + activeEp(mod, vig);
        return applyCap(raw, epToday);
    }
}
