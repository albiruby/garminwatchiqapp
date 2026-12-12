import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Application.Storage;
import Toybox.Lang;

module StorageManager {

    const KEY_QB_REPS = "qb_reps";
    const KEY_QB_DIST = "qb_dist";
    const KEY_QB_REST = "qb_rest";
    const KEY_QB_WUCD = "qb_wucd";

    // Pool length codes: 0=20m, 1=25m, 2=33.3m, 3=50m
    public function getPoolLengthCode() as Number {
        var val = readPropNumber("poolLengthCode", 1);
        if (val < 0 || val > 3) {
            return 1;
        }
        return val;
    }

    public function setPoolLengthCode(code as Number) as Void {
        if (code < 0 || code > 3) {
            code = 1;
        }
        writeProp("poolLengthCode", code);
    }

    public function getPoolLengthMeters() as Float {
        var code = getPoolLengthCode();
        if (code == 0) { return 20.0f; }
        if (code == 2) { return 33.33f; }
        if (code == 3) { return 50.0f; }
        return 25.0f;
    }

    public function getPoolLengthLabel() as String {
        var code = getPoolLengthCode();
        if (code == 0) { return "20m POOL"; }
        if (code == 2) { return "33.3m POOL"; }
        if (code == 3) { return "50m POOL"; }
        return "25m POOL";
    }

    // Active preset index: 0..3 built-in, 4=Custom Phone DSL, 5=Quick Builder
    public function getActivePresetIdx() as Number {
        var val = readPropNumber("activePresetIdx", 0);
        if (val < 0 || val > 5) {
            return 0;
        }
        return val;
    }

    public function setActivePresetIdx(idx as Number) as Void {
        if (idx < 0 || idx > 5) {
            idx = 0;
        }
        writeProp("activePresetIdx", idx);
    }

    public function getCustomWorkoutName() as String {
        var name = readPropString("customWorkoutName", "LANEPILOT SET");
        if (name.length() == 0) {
            return "LANEPILOT SET";
        }
        return name;
    }

    public function getCustomWorkoutDsl() as String {
        return readPropString("customWorkoutDsl", "WU 200 R20 | 8x100 FREE R20 | CD 200");
    }

    public function isAutoTouchLockEnabled() as Boolean {
        return readPropBool("autoTouchLock", true);
    }

    public function setAutoTouchLockEnabled(enabled as Boolean) as Void {
        writeProp("autoTouchLock", enabled);
    }

    public function isAlertsEnabled() as Boolean {
        return readPropBool("enableAlerts", true);
    }

    public function setAlertsEnabled(enabled as Boolean) as Void {
        writeProp("enableAlerts", enabled);
    }

    public function loadQuickBuilder() as SwimModels.QuickBuilderConfig {
        var reps = readStorageNumber(KEY_QB_REPS, 8);
        var dist = readStorageNumber(KEY_QB_DIST, 100);
        var rest = readStorageNumber(KEY_QB_REST, 20);
        var wucd = readStorageBool(KEY_QB_WUCD, true);

        if (reps < 1 || reps > 30) { reps = 8; }
        if (dist < 25 || dist > 1000) { dist = 100; }
        if (rest < 0 || rest > 120) { rest = 20; }

        return new SwimModels.QuickBuilderConfig(reps, dist, rest, wucd);
    }

    public function saveQuickBuilder(cfg as SwimModels.QuickBuilderConfig) as Void {
        Storage.setValue(KEY_QB_REPS, cfg.reps);
        Storage.setValue(KEY_QB_DIST, cfg.repDistance);
        Storage.setValue(KEY_QB_REST, cfg.restSeconds);
        Storage.setValue(KEY_QB_WUCD, cfg.includeWuCd);
    }

    // --- Safe property & storage helpers ---

    function readPropNumber(key as String, fallback as Number) as Number {
        try {
            var v = Properties.getValue(key);
            if (v instanceof Number) {
                return v as Number;
            }
            if (v instanceof Float) {
                return (v as Float).toNumber();
            }
        } catch (ex) {
        }
        return fallback;
    }

    function readPropString(key as String, fallback as String) as String {
        try {
            var v = Properties.getValue(key);
            if (v instanceof String) {
                return v as String;
            }
        } catch (ex) {
        }
        return fallback;
    }

    function readPropBool(key as String, fallback as Boolean) as Boolean {
        try {
            var v = Properties.getValue(key);
            if (v instanceof Boolean) {
                return v as Boolean;
            }
        } catch (ex) {
        }
        return fallback;
    }

    function writeProp(key as String, value as Application.PropertyValueType) as Void {
        try {
            Properties.setValue(key, value);
        } catch (ex) {
        }
    }

    function readStorageNumber(key as String, fallback as Number) as Number {
        var v = Storage.getValue(key);
        if (v instanceof Number) {
            return v as Number;
        }
        return fallback;
    }

    function readStorageBool(key as String, fallback as Boolean) as Boolean {
        var v = Storage.getValue(key);
        if (v instanceof Boolean) {
            return v as Boolean;
        }
        return fallback;
    }
}
