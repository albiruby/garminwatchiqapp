import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;

//! Local date, Clear Night hours and the step counter.
module Clock {
    //! Local calendar day as YYYYMMDD.
    function today() as Number {
        var d = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return (d.year as Number) * 10000 + (d.month as Number) * 100 + (d.day as Number);
    }

    function isClearNight(hour as Number) as Boolean {
        return hour >= 19 || hour < 5;
    }

    function clearNow() as Boolean {
        return isClearNight(System.getClockTime().hour);
    }

    function steps() as Number or Null {
        return ActivityMonitor.getInfo().steps;
    }
}
