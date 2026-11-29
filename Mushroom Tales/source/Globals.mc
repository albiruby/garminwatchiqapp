import Toybox.Lang;
import Toybox.Math;
import Toybox.Attention;
import Toybox.System;
import Toybox.Time;

module Globals {
    var engine = null;
    var view = null;
}

module Modes {
    const FOREST = 0;
    const CARD = 1;
    const ENCOUNTER = 2;
    const ONBOARD = 3;
    const MENU = 4;
}

// Local calendar days. Day markers only move forward, so a wrong clock cannot pay twice.
module TimeUtil {
    function tzOffset() as Number { return System.getClockTime().timeZoneOffset; }
    function now() as Number { return Time.now().value(); }
    function dayOf(sec as Number) as Number { return (sec + tzOffset()) / 86400; }
    function today() as Number { return dayOf(now()); }
    function weekOf(day as Number) as Number { return (day + 3) / 7; }
    function weekday(day as Number) as Number { return (day + 3) % 7; }
    function isNight() as Boolean {
        var h = System.getClockTime().hour;
        return (h >= 19 || h < 5);
    }
}

module Util {
    function clamp(v, lo, hi) { if (v < lo) { return lo; } if (v > hi) { return hi; } return v; }
    function rnd(n as Number) as Number { if (n <= 0) { return 0; } return Math.rand() % n; }
    function rf(a as Float, b as Float) as Float { return a + (Math.rand() % 10000) / 10000.0 * (b - a); }
    function thousands(n as Number) as String {
        if (n < 1000) { return n.toString(); }
        return (n / 1000).toString() + "," + (n % 1000).format("%03d");
    }
    function buzz(eng, ms as Number) as Void {
        if (eng != null && !eng.haptics) { return; }
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(60, ms)]);
        }
    }
}

// Deterministic generator: daily quests, encounter rolls and scenery are identical
// for a given day on every watch, without a server.
class Rng {
    var s as Number;
    function initialize(seed as Number) { s = seed * 7919 + 13; }
    function next(n as Number) as Number {
        s = (s * 1103515245 + 12345) & 0x7FFFFFFF;
        if (n <= 0) { return 0; }
        return (s >> 7) % n;
    }
}
