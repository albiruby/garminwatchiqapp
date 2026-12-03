import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Lang;

module TinyReefSettings {
    // Aquarium themes
    const THEME_CLASSIC = 0;
    const THEME_BIOLUMINESCENT = 1;
    const THEME_TROPICAL = 2;
    const THEME_AUTO_DAY_NIGHT = 3;

    // Fish species
    const FISH_CLOWNFISH = 0;
    const FISH_BLUE_TANG = 1;
    const FISH_YELLOW_TANG = 2;
    const FISH_GOLDFISH = 3;
    const FISH_JELLYFISH = 4;
    const FISH_NEON_TETRA = 5;
    const FISH_NONE = 6;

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

    // Animation modes
    const ANIM_SMOOTH = 0; // 4 FPS short burst (6s) on wake
    const ANIM_ECO = 1;    // 1 FPS using system onUpdate(), no Timer
    const ANIM_STATIC = 2; // Updates every minute only

    // AOD styles
    const AOD_TIME_AND_FISH = 0;
    const AOD_TIME_ONLY = 1;

    // Bottom metrics bar
    const METRICS_HR_STEPS_BAT = 0;
    const METRICS_STEPS_BAT_CAL = 1;
    const METRICS_HIDDEN = 2;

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
    var animationMode as Number = ANIM_ECO;
    var aodStyle as Number = AOD_TIME_AND_FISH;
    var stepReactive as Boolean = true;
    var showSeconds as Boolean = true;
    var bottomMetricsMode as Number = METRICS_HR_STEPS_BAT;
    var seasonalEvents as Number = SEASONAL_ALL;

    function reload() as Void {
        aquariumTheme = readNumber("aquariumTheme", THEME_CLASSIC, 0, 3);
        fishSlot1 = readNumber("fishSlot1", FISH_CLOWNFISH, 0, 6);
        fishSlot2 = readNumber("fishSlot2", FISH_BLUE_TANG, 0, 6);
        fishSlot3 = readNumber("fishSlot3", FISH_NONE, 0, 6);
        leftOrnament = readNumber("leftOrnament", ORN_LEFT_SEAWEED, 0, 3);
        rightOrnament = readNumber("rightOrnament", ORN_RIGHT_PURPLE_CORAL, 0, 3);
        animationMode = readNumber("animationMode", ANIM_ECO, 0, 2);
        aodStyle = readNumber("aodStyle", AOD_TIME_AND_FISH, 0, 1);
        stepReactive = readBool("stepReactive", true);
        showSeconds = readBool("showSeconds", true);
        bottomMetricsMode = readNumber("bottomMetricsMode", METRICS_HR_STEPS_BAT, 0, 2);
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
