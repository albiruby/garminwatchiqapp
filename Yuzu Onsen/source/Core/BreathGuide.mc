import Toybox.Lang;
import Toybox.Math;

// Timing of one breath: 4 s in, 2 s hold, 4 s out.
module BreathGuide {
    const IN = 0;
    const HOLD = 1;
    const OUT = 2;
    const IN_MS = 4000;
    const HOLD_MS = 6000;    // end of the hold
    const CYCLE_MS = 10000;

    function phaseAt(ms) {
        var t = ms % CYCLE_MS;
        if (t < IN_MS) { return IN; }
        return (t < HOLD_MS) ? HOLD : OUT;
    }

    // Lung level 0..100, eased at both ends
    function levelAt(ms) {
        var t = ms % CYCLE_MS;
        if (t >= IN_MS && t < HOLD_MS) { return 100; }
        var part = (t < IN_MS) ? t : CYCLE_MS - t;
        return (50 - 50 * Math.cos(Math.PI * part / IN_MS)).toNumber();
    }

    // Countdown shown for the current phase
    function secondsLeft(ms) {
        var t = ms % CYCLE_MS;
        var end = (t < IN_MS) ? IN_MS : ((t < HOLD_MS) ? HOLD_MS : CYCLE_MS);
        return (end - t + 999) / 1000;
    }
}
