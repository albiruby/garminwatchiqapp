import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

module TinyReefThemes {
    // Seasonal / Ocean Event IDs
    const EVENT_NONE = 0;
    const EVENT_NEW_YEAR = 1;
    const EVENT_VALENTINE = 2;
    const EVENT_WORLD_WATER = 3;
    const EVENT_EARTH_DAY = 4;
    const EVENT_TURTLE_DAY = 5;
    const EVENT_OCEANS_DAY = 6;
    const EVENT_HALLOWEEN = 7;
    const EVENT_WINTER_HOLIDAY = 8;
    const EVENT_FULL_MOON = 9;

    // Resolves active theme palette dictionary based on setting, local hour, and step stage
    function getPalette(themeSetting as Number, hour as Number, stage as Number, eventId as Number) as Dictionary<Symbol, Number> {
        var activeTheme = themeSetting;
        if (activeTheme == TinyReefSettings.THEME_AUTO_DAY_NIGHT) {
            if (hour >= 19 || hour < 6) {
                activeTheme = TinyReefSettings.THEME_BIOLUMINESCENT;
            } else {
                activeTheme = TinyReefSettings.THEME_CLASSIC;
            }
        }

        // Full Moon event subtly switches Classic Reef into Bioluminescent at night
        if (eventId == EVENT_FULL_MOON && (hour >= 19 || hour < 6) && activeTheme == TinyReefSettings.THEME_CLASSIC) {
            activeTheme = TinyReefSettings.THEME_BIOLUMINESCENT;
        }

        if (activeTheme == TinyReefSettings.THEME_BIOLUMINESCENT) {
            return {
                :sky => 0x0A1A30,
                :wave => 0x2AD4D9,
                :band0 => 0x0F1E42,
                :band1 => 0x0B1533,
                :band2 => 0x070E24,
                :band3 => 0x040814,
                :ray => 0x1A3D6E,
                :gravelTop => 0x353159,
                :gravelMid => 0x231F3D,
                :gravelDark => 0x151226,
                :gravelSpark => 0x45F2FF,
                :pocketBg => 0x050914,
                :dateColor => 0x5CE6F0,
                :timeColor => 0xFFFFFF,
                :secColor => 0x3DF5FF,
                :bubbleColor => 0x5CE6F0,
                :outlineColor => 0x040712
            };
        }

        if (activeTheme == TinyReefSettings.THEME_TROPICAL) {
            return {
                :sky => 0x3CD2DC,
                :wave => 0x7FF0F5,
                :band0 => 0x1CA3B5,
                :band1 => 0x147D8F,
                :band2 => 0x0D5766,
                :band3 => 0x083440,
                :ray => 0x34C2CE,
                :gravelTop => 0xD9B46F,
                :gravelMid => 0xB38B4D,
                :gravelDark => 0x7D5D2E,
                :gravelSpark => 0xFFE394,
                :pocketBg => 0x07242E,
                :dateColor => 0xB8F3F7,
                :timeColor => 0xFFFFFF,
                :secColor => 0x64E8FF,
                :bubbleColor => 0xB8F7FF,
                :outlineColor => 0x062028
            };
        }

        // Default: Classic Reef (dimmer water in Stage 1 Quiet Morning)
        if (stage == 1) {
            return {
                :sky => 0x16424F,
                :wave => 0x4A8C99,
                :band0 => 0x0E5A68,
                :band1 => 0x0B4152,
                :band2 => 0x09293D,
                :band3 => 0x061626,
                :ray => 0x196D7D,
                :gravelTop => 0x724891,
                :gravelMid => 0x52316B,
                :gravelDark => 0x3B214F,
                :gravelSpark => 0x9F6BC4,
                :pocketBg => 0x081C34,
                :dateColor => 0x6FA8B5,
                :timeColor => 0xFFFFFF,
                :secColor => 0x64D2FF,
                :bubbleColor => 0x7CC7D9,
                :outlineColor => 0x0A1424
            };
        }

        return {
            :sky => 0x215E6B,
            :wave => 0x5EB5C4,
            :band0 => 0x127A8A,
            :band1 => 0x0E556B,
            :band2 => 0x0B344D,
            :band3 => 0x081E33,
            :ray => 0x2694A6,
            :gravelTop => 0x8A56AD,
            :gravelMid => 0x6A3E8A,
            :gravelDark => 0x4B2A63,
            :gravelSpark => 0xC468D9,
            :pocketBg => 0x081C34,
            :dateColor => 0x7ABAC7,
            :timeColor => 0xFFFFFF,
            :secColor => 0x64D2FF,
            :bubbleColor => 0x9BE3F5,
            :outlineColor => 0x0A1424
        };
    }

    // Lightweight offline seasonal & ocean event detector
    function getActiveEvent(info as Gregorian.Info, mode as Number) as Number {
        if (mode == TinyReefSettings.SEASONAL_OFF) {
            return EVENT_NONE;
        }

        // FORMAT_MEDIUM returns month/day names; get the numeric month separately
        var monthNum = Gregorian.info(Time.now(), Time.FORMAT_SHORT).month as Number;
        var md = monthNum * 100 + info.day;

        // Ocean & Nature Days (enabled in ALL and OCEAN_ONLY)
        if (md == 322) { return EVENT_WORLD_WATER; }
        if (md == 422) { return EVENT_EARTH_DAY; }
        if (md == 523) { return EVENT_TURTLE_DAY; }
        if (md == 608) { return EVENT_OCEANS_DAY; }

        if (mode == TinyReefSettings.SEASONAL_ALL) {
            if (md == 1231 || md == 101) { return EVENT_NEW_YEAR; }
            if (md == 214) { return EVENT_VALENTINE; }
            if (md >= 1029 && md <= 1031) { return EVENT_HALLOWEEN; }
            if (md >= 1224 && md <= 1226) { return EVENT_WINTER_HOLIDAY; }
        }

        // Approximate Full Moon check (synodic period 29.53 days from ref new moon 2026-01-18)
        var nowSec = Time.now().value();
        var refSec = 1768765980; // 2026-01-18 19:53 UTC approx new moon
        var diffDays = ((nowSec - refSec) / 86400.0);
        var cycles = (diffDays / 29.530588);
        var frac = cycles - cycles.toNumber();
        if (frac < 0) {
            frac += 1.0;
        }
        if (frac >= 0.47 && frac <= 0.53) {
            return EVENT_FULL_MOON;
        }

        return EVENT_NONE;
    }
}
