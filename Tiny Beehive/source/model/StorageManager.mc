import Toybox.Application;
import Toybox.Lang;

//! Persists GameState as one dictionary, so a save is never half written.
(:glance)
module StorageManager {
    const SAVE_KEY = "save";
    const SCHEMA_VERSION = 1;

    function load() as GameState {
        return fromDict(Application.Storage.getValue(SAVE_KEY));
    }

    function save(state as GameState) as Void {
        Application.Storage.setValue(SAVE_KEY, toDict(state) as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>);
    }

    //! Wipes progress. Device preferences (haptic, theme) and the step baseline
    //! survive: today's already converted steps must not be paid out twice.
    function reset(old as GameState) as GameState {
        var fresh = new GameState();
        fresh.hapticEnabled = old.hapticEnabled;
        fresh.hiveTheme = old.hiveTheme;
        fresh.lastStepDate = old.lastStepDate;
        fresh.lastRecordedSteps = old.lastRecordedSteps;
        save(fresh);
        return fresh;
    }

    function toDict(s as GameState) as Dictionary {
        return {
            "schemaVersion" => SCHEMA_VERSION,
            "honeyDrops" => s.honeyDrops,
            "lastStepDate" => s.lastStepDate,
            "lastRecordedSteps" => s.lastRecordedSteps,
            "carrySteps" => s.carrySteps,
            "activeGardenId" => s.activeGardenId,
            "nectarUpgradeLevel" => s.nectarUpgradeLevel,
            "storedNectar" => s.storedNectar,
            "cellProgress" => s.cellProgress,
            "honeyBitmask" => s.honeyBitmask,
            "beeBitmask" => s.beeBitmask,
            "unlockedGardensBitmask" => s.unlockedGardensBitmask,
            "activeBeeIds" => s.activeBeeIds,
            "hapticEnabled" => s.hapticEnabled,
            "hiveTheme" => s.hiveTheme,
            "goldenSeen" => s.goldenSeen
        };
    }

    //! Tolerates missing or damaged fields: each falls back to its default.
    function fromDict(raw as Object?) as GameState {
        var s = new GameState();
        if (!(raw instanceof Dictionary)) {
            return s;
        }
        var d = raw as Dictionary;
        s.honeyDrops = num(d, "honeyDrops", 0, 0, 999999);
        s.lastStepDate = num(d, "lastStepDate", 0, 0, 99991231);
        s.lastRecordedSteps = num(d, "lastRecordedSteps", 0, 0, 9999999);
        s.carrySteps = num(d, "carrySteps", 0, 0, 49);
        s.nectarUpgradeLevel = num(d, "nectarUpgradeLevel", 0, 0, GameState.MAX_UPGRADE);
        s.storedNectar = num(d, "storedNectar", 0, 0, 99999999);
        s.beeBitmask = num(d, "beeBitmask", 1, 0, 0xFFFFFF) | 1;
        s.unlockedGardensBitmask = num(d, "unlockedGardensBitmask", 1, 0, 0xF) | 1;
        s.hiveTheme = num(d, "hiveTheme", 0, 0, GameState.THEME_COUNT - 1);
        s.activeGardenId = num(d, "activeGardenId", 0, 0, GameState.GARDEN_COUNT - 1);
        if (!s.hasGarden(s.activeGardenId)) {
            s.activeGardenId = 0;
        }
        s.hapticEnabled = flag(d, "hapticEnabled", true);
        s.goldenSeen = flag(d, "goldenSeen", false);
        fillNumbers(d["cellProgress"] as Object?, s.cellProgress, 100);
        fillNumbers(d["honeyBitmask"] as Object?, s.honeyBitmask, 0x3FFFFFFF);
        var bees = d["activeBeeIds"] as Object?;
        if (bees instanceof Array) {
            var active = [] as Array<Number>;
            for (var i = 0; i < bees.size() && active.size() < GameState.MAX_ACTIVE_BEES; i++) {
                var id = bees[i];
                if (id instanceof Number && id >= 0 && id < GameState.BEE_COUNT && s.hasBee(id) && active.indexOf(id) < 0) {
                    active.add(id);
                }
            }
            if (active.size() > 0) {
                s.activeBeeIds = active;
            }
        }
        return s;
    }

    function num(d as Dictionary, key as String, fallback as Number, min as Number, max as Number) as Number {
        var v = d[key] as Object?;
        if (!(v instanceof Number)) {
            return fallback;
        }
        if (v < min) {
            return min;
        }
        return v > max ? max : v;
    }

    function flag(d as Dictionary, key as String, fallback as Boolean) as Boolean {
        var v = d[key] as Object?;
        return v instanceof Boolean ? v : fallback;
    }

    function fillNumbers(raw as Object?, target as Array<Number>, max as Number) as Void {
        if (!(raw instanceof Array)) {
            return;
        }
        for (var i = 0; i < target.size() && i < raw.size(); i++) {
            var v = raw[i];
            if (v instanceof Number && v >= 0) {
                target[i] = v > max ? max : v;
            }
        }
    }
}
