import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Pawtrail v2.8 — Offline 4-Category Event, Holiday, Astronomy & Personal Milestone Engine
// Categories & Priority:
//   1. Personal & Garmin Activity (Daily Step Goal Reached, Sanctuary Anniversary 7/30/100/365d)
//   2. Global Holidays (Fixed + 2026-2032 Lunar/Hijri lookup tables: New Year, Lunar NY, Valentine, Eid, Easter, Halloween, Diwali, Christmas)
//   3. Cat Appreciation Days (Japan Cat Day, Hug Your Cat, International Cat Day, Black Cat Days, Ginger Cat Day, National Cat Day)
//   4. Astronomy & Natural Seasons (Full Moon formula + 4 Equinox/Solstice Seasons)
module EventManager {
    // Event Modes (Settings toggle): 0=All, 1=Cat Days & Personal Only, 2=Off
    const MODE_ALL = 0;
    const MODE_CAT_ONLY = 1;
    const MODE_OFF = 2;

    // Event Visual IDs (used by RoomRenderer, SanctuaryRenderer & Glance)
    const EV_NONE = 0;
    const EV_NEW_YEAR = 1;
    const EV_LUNAR_NY = 2;
    const EV_VALENTINE = 3;
    const EV_EID = 4;
    const EV_EASTER = 5;
    const EV_HALLOWEEN = 6;
    const EV_DIWALI = 7;
    const EV_CHRISTMAS = 8;
    const EV_CAT_DAY = 9;
    const EV_BLACK_CAT = 10;
    const EV_GINGER_CAT = 11;
    const EV_FULL_MOON = 12;
    const EV_STEP_GOAL = 13;
    const EV_ANNIVERSARY = 14;
    const EV_SEASON_SPRING = 15;
    const EV_SEASON_SUMMER = 16;
    const EV_SEASON_AUTUMN = 17;
    const EV_SEASON_WINTER = 18;

    // Compact Offline Lookup Tables (2026..2032) encoded as MMDD integers (~56 bytes total!)
    // Index = year - 2026 (0..6)
    const LUNAR_NY_MMDD = [217, 206, 126, 213, 203, 123, 211];
    const EID_FITR_MMDD = [320, 310, 227, 215, 205, 125, 114];
    const EASTER_MMDD   = [405, 328, 416, 401, 421, 413, 328];
    const DIWALI_MMDD   = [1108, 1029, 1017, 1105, 1026, 1114, 1102];

    // Returns Dictionary { "id", "name", "key", "mult", "catBoost", "skyCol", "isMajor" }
    function getActiveEvent(state as GameState) as Dictionary {
        if (state.eventMode == MODE_OFF) {
            return makeEvent(EV_NONE, "", 0, 1, -1, 0x5AB2FF, false);
        }

        var now = Time.now();
        var info = Gregorian.info(now, Time.FORMAT_SHORT);
        var yr = info.year;
        var mo = info.month;
        var dy = info.day;
        var mmdd = (mo * 100) + dy;
        var yIdx = yr - 2026;
        var dayKey = (yr * 10000) + mmdd;

        // Priority 1a: Sanctuary Anniversary (Day 7, 30, 100, 365)
        if (state.installEpoch > 0) {
            var daysInstalled = (now.value() - state.installEpoch) / 86400;
            if (daysInstalled == 7 || daysInstalled == 30 || daysInstalled == 100 || daysInstalled == 365) {
                return makeEvent(EV_ANNIVERSARY, "Sanctuary Day " + daysInstalled.toString(), dayKey, 2, -1, 0xFFE07D, true);
            }
        }

        // Priority 1b: Daily Step Goal Reached celebration (active if user hit Garmin step goal today)
        if (state.stepGoalToday) {
            // Still let major holidays take the room theme if one is live, otherwise celebrate Step Goal!
            var majCheck = checkMajorHolidays(yr, mmdd, yIdx, state.eventMode);
            if (majCheck != null) {
                return majCheck as Dictionary;
            }
            return makeEvent(EV_STEP_GOAL, "Step Goal Hero!", dayKey, 2, -1, 0x8CE6FF, true);
        }

        // Priority 2: Global Holidays (only when eventMode == MODE_ALL)
        if (state.eventMode == MODE_ALL) {
            var hol = checkMajorHolidays(yr, mmdd, yIdx, state.eventMode);
            if (hol != null) {
                return hol as Dictionary;
            }
        }

        // Priority 3: Cat Appreciation Days (always active in ALL and CAT_ONLY)
        if (mmdd == 222) {
            return makeEvent(EV_CAT_DAY, "Japan Cat Day", (yr * 100) + 21, 2, 29, 0xFFC2D4, true); // Japanese Bobtail boost
        }
        if (mmdd == 604) {
            return makeEvent(EV_CAT_DAY, "Hug Your Cat Day", (yr * 100) + 22, 2, 5, 0x80D4FF, true); // Ragdoll boost
        }
        if (mmdd == 808) {
            return makeEvent(EV_CAT_DAY, "Intl Cat Day", (yr * 100) + 23, 2, 7, 0xFFE066, true); // Maine Coon boost
        }
        if (mmdd == 817) {
            return makeEvent(EV_BLACK_CAT, "Black Cat Day", (yr * 100) + 24, 2, 15, 0x2B2452, true); // Bombay boost
        }
        if (mmdd == 1027) {
            return makeEvent(EV_BLACK_CAT, "Black Cat Day", (yr * 100) + 27, 2, 15, 0x2B2452, true); // Bombay boost
        }
        if (mmdd == 901) {
            return makeEvent(EV_GINGER_CAT, "Ginger Cat Day", (yr * 100) + 25, 2, 0, 0xFFB366, true); // Orange Tabby boost
        }
        if (mmdd == 1029) {
            return makeEvent(EV_CAT_DAY, "National Cat Day", (yr * 100) + 26, 2, 2, 0xFFCC80, true); // Calico boost
        }

        // Priority 4: Astronomy — Full Moon (29.53-day synodic cycle from known full moon Jan 3, 2026)
        if (state.eventMode == MODE_ALL && isFullMoon(now.value())) {
            return makeEvent(EV_FULL_MOON, "Full Moon Night", (yr * 1000) + (mo * 31) + dy, 2, 35, 0x1E2759, true); // Nebelung boost
        }

        // Priority 5: Subtle Natural 4 Seasons (ALL mode only; 1x ambiance, no quest)
        if (state.eventMode == MODE_ALL) {
            if (mmdd >= 320 && mmdd <= 620) {
                return makeEvent(EV_SEASON_SPRING, "", 0, 1, -1, 0x8CD4FF, false);
            }
            if (mmdd >= 621 && mmdd <= 921) {
                return makeEvent(EV_SEASON_SUMMER, "", 0, 1, -1, 0x5AB2FF, false);
            }
            if (mmdd >= 922 && mmdd <= 1220) {
                return makeEvent(EV_SEASON_AUTUMN, "", 0, 1, -1, 0xF0A868, false);
            }
            return makeEvent(EV_SEASON_WINTER, "", 0, 1, -1, 0x9AD0F5, false);
        }
        return makeEvent(EV_NONE, "", 0, 1, -1, 0x5AB2FF, false);
    }

    function checkMajorHolidays(yr as Number, mmdd as Number, yIdx as Number, mode as Number) as Dictionary or Null {
        if (mode != MODE_ALL) { return null; }
        // New Year (Dec 31 - Jan 2)
        if (mmdd >= 1231 || mmdd <= 102) {
            return makeEvent(EV_NEW_YEAR, "New Year Purr", (yr * 100) + 1, 2, -1, 0x1A1F47, true);
        }
        // Valentine's Day (Feb 13 - Feb 15)
        if (mmdd >= 213 && mmdd <= 215) {
            return makeEvent(EV_VALENTINE, "Valentine Paws", (yr * 100) + 3, 2, 6, 0xFF99B8, true);
        }
        // Halloween (Oct 29 - Oct 31)
        if (mmdd >= 1029 && mmdd <= 1031) {
            return makeEvent(EV_HALLOWEEN, "Spooky Cat Fest", (yr * 100) + 6, 2, 21, 0x331E54, true); // Lykoi boost
        }
        // Christmas & Holidays (Dec 23 - Dec 26)
        if (mmdd >= 1223 && mmdd <= 1226) {
            return makeEvent(EV_CHRISTMAS, "Cozy Christmas", (yr * 100) + 8, 2, 22, 0x264173, true); // Norwegian Forest boost
        }

        // Variable Lunar / Hijri / Religious Lookup (2026..2032, +-1 day window)
        if (yIdx >= 0 && yIdx < 7) {
            if (isWithinWindow(mmdd, LUNAR_NY_MMDD[yIdx] as Number, 2)) {
                return makeEvent(EV_LUNAR_NY, "Lunar New Year", (yr * 100) + 2, 2, 29, 0xB82929, true);
            }
            if (isWithinWindow(mmdd, EID_FITR_MMDD[yIdx] as Number, 2)) {
                return makeEvent(EV_EID, "Eid Mubarak", (yr * 100) + 4, 2, 24, 0x1D3B5E, true);
            }
            if (isWithinWindow(mmdd, EASTER_MMDD[yIdx] as Number, 1)) {
                return makeEvent(EV_EASTER, "Easter Paws", (yr * 100) + 5, 2, 25, 0x99E0FF, true);
            }
            if (isWithinWindow(mmdd, DIWALI_MMDD[yIdx] as Number, 1)) {
                return makeEvent(EV_DIWALI, "Diwali Lights", (yr * 100) + 7, 2, 10, 0x3B2459, true);
            }
        }
        return null;
    }

    function isWithinWindow(curMmdd as Number, targetMmdd as Number, spanDays as Number) as Boolean {
        var cMo = curMmdd / 100;
        var cDy = curMmdd % 100;
        var tMo = targetMmdd / 100;
        var tDy = targetMmdd % 100;
        if (cMo == tMo) {
            return (cDy - tDy).abs() <= spanDays;
        }
        return false;
    }

    // Simple synodic Full Moon check (Reference Full Moon: 2026-01-03 10:03 UTC = epoch 1767434580)
    function isFullMoon(nowEpoch as Number) as Boolean {
        var synodicSec = 2551443; // 29.53059 days
        var diff = nowEpoch - 1767434580;
        if (diff < 0) { diff = -diff; }
        var rem = diff % synodicSec;
        // Within +-14 hours of full moon peak
        return (rem < 50400 || rem > (synodicSec - 50400));
    }

    function makeEvent(id as Number, name as String, key as Number, mult as Number, catBoost as Number, skyCol as Number, isMajor as Boolean) as Dictionary {
        return {
            "id" => id,
            "name" => name,
            "key" => key,
            "mult" => mult,
            "catBoost" => catBoost,
            "skyCol" => skyCol,
            "isMajor" => isMajor
        };
    }

    function getActiveEventName(state as GameState) as String or Null {
        var ev = getActiveEvent(state);
        var nm = ev.get("name") as String;
        if (nm.length() > 0) {
            return nm;
        }
        return null;
    }

    function getCoinMultiplier(state as GameState) as Number {
        var ev = getActiveEvent(state);
        return ev.get("mult") as Number;
    }

    function getEventModeLabel(mode as Number) as String {
        if (mode == MODE_CAT_ONLY) { return L.s(Rez.Strings.EvModeCatOnly); }
        if (mode == MODE_OFF) { return L.s(Rez.Strings.EvModeOff); }
        return L.s(Rez.Strings.EvModeAll);
    }

    // Calendar schedule summary for Menu 9 (Yearly Events)
    function getUpcomingSchedule() as Array {
        return [
            { "title" => "New Year Purr",    "sub" => "Dec 31 - Jan 2 (2x)" },
            { "title" => "Lunar New Year",   "sub" => "Jan/Feb Lunar (2x)" },
            { "title" => "Valentine Paws",   "sub" => "Feb 13 - 15 (2x)" },
            { "title" => "Japan Cat Day",    "sub" => "Feb 22 - Bobtail 2x" },
            { "title" => "Eid Mubarak",      "sub" => "Hijri Calendar (2x)" },
            { "title" => "Easter Paws",      "sub" => "Mar/Apr Lunar (2x)" },
            { "title" => "Hug Your Cat Day", "sub" => "Jun 4 - Ragdoll 2x" },
            { "title" => "Intl Cat Day",     "sub" => "Aug 8 - Maine Coon 2x" },
            { "title" => "Black Cat Days",   "sub" => "Aug 17 & Oct 27 (2x)" },
            { "title" => "Ginger Cat Day",   "sub" => "Sep 1 - Oyen 2x" },
            { "title" => "Diwali Lights",    "sub" => "Oct/Nov Lunar (2x)" },
            { "title" => "Halloween Fest",   "sub" => "Oct 29 - 31 (2x)" },
            { "title" => "Cozy Christmas",   "sub" => "Dec 23 - 26 (2x)" },
            { "title" => "Full Moon Night",  "sub" => "Auto Lunar Cycle (2x)" },
            { "title" => "Step Goal & Anniv","sub" => "Daily Goal / 7,30,100d" }
        ];
    }
}
