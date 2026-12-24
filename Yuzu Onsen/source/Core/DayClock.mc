import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Local time of day, date and season. Shared with the glance.
(:glance)
module DayClock {
    const MORNING = 0;   // 05:00-10:59
    const DAY = 1;       // 11:00-15:59
    const EVENING = 2;   // 16:00-18:59
    const NIGHT = 3;     // 19:00-04:59

    const SPRING = 0;
    const SUMMER = 1;
    const AUTUMN = 2;
    const WINTER = 3;

    // Special days, as bits
    const WEEKEND = 1;
    const NEW_YEAR = 2;

    function now() {
        return Time.now().value();
    }

    function period(hour) {
        if (hour >= 5 && hour < 11) { return MORNING; }
        if (hour >= 11 && hour < 16) { return DAY; }
        if (hour >= 16 && hour < 19) { return EVENING; }
        return NIGHT;
    }

    function currentPeriod() {
        return period(System.getClockTime().hour);
    }

    function season(month) {
        if (month >= 3 && month <= 5) { return SPRING; }
        if (month >= 6 && month <= 8) { return SUMMER; }
        if (month >= 9 && month <= 11) { return AUTUMN; }
        return WINTER;
    }

    // dayOfWeek: 1 = Sunday .. 7 = Saturday
    function special(month, day, dayOfWeek) {
        var bits = 0;
        if (dayOfWeek == 1 || dayOfWeek == 7) { bits = bits | WEEKEND; }
        if ((month == 12 && day == 31) || (month == 1 && day <= 3)) { bits = bits | NEW_YEAR; }
        return bits;
    }

    // Gregorian fields can come back as Number or String depending on the device.
    function toNum(v) {
        if (v instanceof Number) { return v; }
        if (v instanceof String) {
            var n = v.toNumber();
            return n == null ? 0 : n;
        }
        return 0;
    }

    // [year, month, day, dayOfWeek] in local time
    function today() {
        var i = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return [toNum(i.year), toNum(i.month), toNum(i.day), toNum(i.day_of_week)];
    }

    // "YYYY-MM-DD"
    function dateKey() {
        var t = today();
        return t[0].format("%04d") + "-" + t[1].format("%02d") + "-" + t[2].format("%02d");
    }
}
