import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Local calendar arithmetic. A "day number" counts days since 1970-01-01.
(:glance)
module WeekClock {
    const MINUTES_PER_WEEK = 10080;

    function dayNumber(year as Number, month as Number, day as Number) as Number {
        // Counting years from March puts the leap day last.
        var y = month <= 2 ? year - 1 : year;
        var m = month <= 2 ? month + 9 : month - 3;
        return 365 * y + y / 4 - y / 100 + y / 400 + (153 * m + 2) / 5 + day - 719469;
    }

    // 0 = Monday ... 6 = Sunday (day number 0 was a Thursday)
    function weekday(day as Number) as Number {
        return (day + 3) % 7;
    }

    function mondayOf(day as Number) as Number {
        return day - weekday(day);
    }

    function mondayOfIsoWeek(isoYear as Number, week as Number) as Number {
        // January 4th always falls in ISO week 1.
        return mondayOf(dayNumber(isoYear, 1, 4)) + 7 * (week - 1);
    }

    // "YYYY-Www" for the week starting on the given Monday
    function weekKey(monday as Number) as String {
        var year = 1970 + monday / 366;
        while (mondayOfIsoWeek(year + 1, 1) <= monday) {
            year += 1;
        }
        var week = (monday - mondayOfIsoWeek(year, 1)) / 7 + 1;
        return year.format("%04d") + "-W" + week.format("%02d");
    }

    // Inverse of weekKey; null when the text is not a week key
    function mondayOfKey(key as String) as Number? {
        if (key.length() != 8) {
            return null;
        }
        var yearText = key.substring(0, 4);
        var weekText = key.substring(6, 8);
        if (yearText == null || weekText == null) {
            return null;
        }
        var year = yearText.toNumber();
        var week = weekText.toNumber();
        if (year == null || week == null || year < 1970 || week < 1 || week > 53) {
            return null;
        }
        return mondayOfIsoWeek(year, week);
    }

    function localDay(moment as Time.Moment) as Number {
        var info = Gregorian.info(moment, Time.FORMAT_SHORT);
        return dayNumber(info.year as Number, info.month as Number, info.day as Number);
    }

    // Minutes since Monday 00:00 local time
    function elapsedMinutes(moment as Time.Moment) as Number {
        var info = Gregorian.info(moment, Time.FORMAT_SHORT);
        return weekday(localDay(moment)) * 1440 + (info.hour as Number) * 60 + (info.min as Number);
    }
}
