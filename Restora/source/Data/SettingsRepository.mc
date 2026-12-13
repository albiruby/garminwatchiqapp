import Toybox.Application;
import Toybox.Lang;

//! User settings stored in Application.Properties (editable from the phone
//! via Connect IQ settings, or on the watch via SettingsView).
module SettingsRepository {

    function getBool(key as String, dflt as Boolean) as Boolean {
        try {
            var v = Application.Properties.getValue(key);
            return (v == null) ? dflt : (v as Boolean);
        } catch (e) {
            return dflt;
        }
    }

    function getNum(key as String, dflt as Number) as Number {
        try {
            var v = Application.Properties.getValue(key);
            return (v == null) ? dflt : (v as Number);
        } catch (e) {
            return dflt;
        }
    }

    function set(key as String, value) as Void {
        try {
            Application.Properties.setValue(key, value);
        } catch (e) {
            // Keep running with the previous value.
        }
    }

    function hapticsEnabled() as Boolean { return getBool("haptics", true); }
    function autoAdvance() as Boolean { return getBool("autoAdvance", true); }
    function hrSnapshot() as Boolean { return getBool("hrSnapshot", false); }
    //! Save each session as a Garmin Connect activity (FIT). On by default.
    function recordActivity() as Boolean { return getBool("recordActivity", true); }
    //! Sound cues next to vibration (needs a watch that plays tones).
    function tonesEnabled() as Boolean { return getBool("tones", false); }
    function countdownSec() as Number { return getNum("countdown", 3); }
    function restSec() as Number { return getNum("restSec", 0); }
    //! Exercise figure style: natural (default) or anatomy X-ray.
    function figureXray() as Boolean { return getBool("figXray", false); }

    // Custom breathing: [in, hold, out, pause] seconds and session minutes.
    function customPattern() as Array {
        return [getNum("cbIn", 4), getNum("cbHold", 2), getNum("cbOut", 6), getNum("cbPause", 0)];
    }
    function customMinutes() as Number { return getNum("cbMin", 5); }
}
