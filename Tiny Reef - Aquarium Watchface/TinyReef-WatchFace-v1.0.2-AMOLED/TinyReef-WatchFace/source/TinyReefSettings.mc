import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Lang;

module TinyReefSettings {
    // Aquarium themes
    const THEME_CLASSIC = 0;
    const THEME_BIOLUMINESCENT = 1;
    const THEME_TROPICAL = 2;
    const THEME_AUTO_DAY_NIGHT = 3;

    // Fish species (12 varied silhouettes + None)
    const FISH_CLOWNFISH = 0;
    const FISH_BLUE_TANG = 1;
    const FISH_YELLOW_TANG = 2;
    const FISH_GOLDFISH = 3;
    const FISH_JELLYFISH = 4;
    const FISH_NEON_TETRA = 5;
    const FISH_ANGELFISH = 6;
    const FISH_PUFFERFISH = 7;
    const FISH_BETTA = 8;
    const FISH_SEAHORSE = 9;
    const FISH_SHARK = 10;
    const FISH_KOI = 11;
    const FISH_NONE = 12;

    // Left ornaments
    const ORN_LEFT_SEAWEED = 0;
    const ORN_LEFT_TREASURE = 1;
    const ORN_LEFT_GLOW_GRASS = 2;
    const ORN_LEFT_NONE = 3;

    // Right ornaments
    const ORN_RIGHT_PURPLE_CORAL = 0;
    const ORN_RIGHT_KELP_ORANGE = 1;
    const ORN_RIGHT_GLOW_CORAL = 2;
    const ORN_RIGHT_NONE = 3;

    // Custom bottom metric types (selectable per Left / Center / Right slot)
    const METRIC_HR = 0;
    const METRIC_STEPS = 1;
    const METRIC_BATTERY = 2;
    const METRIC_CALORIES = 3;
    const METRIC_DISTANCE = 4;
    const METRIC_FLOORS = 5;
    const METRIC_ACTIVE_MIN = 6;
    const METRIC_NOTIF = 7;
    const METRIC_STRESS = 8;
    const METRIC_NONE = 9;

    // Animation modes
    const ANIM_SMOOTH = 0;
    const ANIM_ECO = 1;
    const ANIM_STATIC = 2;

    // AOD styles
    const AOD_TIME_AND_FISH = 0;
    const AOD_TIME_ONLY = 1;

    // Seasonal events
    const SEASONAL_ALL = 0;
    const SEASONAL_OCEAN_ONLY = 1;
    const SEASONAL_OFF = 2;

    var aquariumTheme as Number = THEME_CLASSIC;
    var fishSlot1 as Number = FISH_CLOWNFISH;
    var fishSlot2 as Number = FISH_BLUE_TANG;
    var fishSlot3 as Number = FISH_NONE;
    var leftOrnament as Number = ORN_LEFT_SEAWEED;
    var rightOrnament as Number = ORN_RIGHT_PURPLE_CORAL;
    var metricLeft as Number = METRIC_HR;
    var metricCenter as Number = METRIC_STEPS;
    var metricRight as Number = METRIC_BATTERY;
    var animationMode as Number = ANIM_ECO;
    var aodStyle as Number = AOD_TIME_AND_FISH;
    var stepReactive as Boolean = true;
    var showSeconds as Boolean = true;
    var seasonalEvents as Number = SEASONAL_ALL;

    function reload() as Void {
        aquariumTheme = readNumber("aquariumTheme", THEME_CLASSIC, 0, 3);
        fishSlot1 = readNumber("fishSlot1", FISH_CLOWNFISH, 0, 12);
        fishSlot2 = readNumber("fishSlot2", FISH_BLUE_TANG, 0, 12);
        fishSlot3 = readNumber("fishSlot3", FISH_NONE, 0, 12);
        leftOrnament = readNumber("leftOrnament", ORN_LEFT_SEAWEED, 0, 3);
        rightOrnament = readNumber("rightOrnament", ORN_RIGHT_PURPLE_CORAL, 0, 3);
        metricLeft = readNumber("metricLeft", METRIC_HR, 0, 9);
        metricCenter = readNumber("metricCenter", METRIC_STEPS, 0, 9);
        metricRight = readNumber("metricRight", METRIC_BATTERY, 0, 9);
        animationMode = readNumber("animationMode", ANIM_ECO, 0, 2);
        aodStyle = readNumber("aodStyle", AOD_TIME_AND_FISH, 0, 1);
        stepReactive = readBool("stepReactive", true);
        showSeconds = readBool("showSeconds", true);
        seasonalEvents = readNumber("seasonalEvents", SEASONAL_ALL, 0, 2);
    }

    function readNumber(key as String, defVal as Number, minVal as Number, maxVal as Number) as Number {
        try {
            var val = Properties.getValue(key);
            if (val != null && val instanceof Number) {
                var num = val as Number;
                if (num < minVal || num > maxVal) {
                    return defVal;
                }
                return num;
            }
        } catch (ex) {
            return defVal;
        }
        return defVal;
    }

    function readBool(key as String, defVal as Boolean) as Boolean {
        try {
            var val = Properties.getValue(key);
            if (val != null && val instanceof Boolean) {
                return val as Boolean;
            }
        } catch (ex) {
            return defVal;
        }
        return defVal;
    }
}
