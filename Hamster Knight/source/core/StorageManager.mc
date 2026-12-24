import Toybox.Application;
import Toybox.Lang;

//! Loads and saves the whole state as one dictionary, so a save is never half written.
(:glance)
module StorageManager {
    const SCHEMA_VERSION = 1;
    const KEY = "save";

    function load() as SaveState {
        var raw = null;
        try {
            raw = Application.Storage.getValue(KEY);
        } catch (e) {
            raw = null;
        }
        return raw instanceof Dictionary ? decode(raw as Dictionary) : new SaveState();
    }

    function save(state as SaveState) as Void {
        Application.Storage.setValue(KEY, encode(state) as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>);
    }

    function clear() as Void {
        Application.Storage.deleteValue(KEY);
    }

    function encode(s as SaveState) as Dictionary {
        return {
            "schemaVersion" => SCHEMA_VERSION,
            "acornCoins" => s.acornCoins,
            "lastStepDate" => s.lastStepDate,
            "lastRecordedSteps" => s.lastRecordedSteps,
            "carrySteps" => s.carrySteps,
            "pendingChests" => s.pendingChests,
            "activeBiomeId" => s.activeBiomeId,
            "biomeStepsProgress" => s.biomeStepsProgress,
            "unlockedBiomesBitmask" => s.unlockedBiomesBitmask,
            "equippedWeaponId" => s.equippedWeaponId,
            "equippedShieldId" => s.equippedShieldId,
            "equippedHelmId" => s.equippedHelmId,
            "ownedGearBitmask" => s.ownedGearBitmask,
            "hapticEnabled" => s.hapticEnabled
        };
    }

    //! Every field is range-checked: a damaged value falls back instead of crashing.
    function decode(d as Dictionary) as SaveState {
        var s = new SaveState();
        s.acornCoins = readInt(d, "acornCoins", 0, 0, 0x3FFFFFFF);
        s.lastStepDate = readInt(d, "lastStepDate", 0, 0, 99991231);
        s.lastRecordedSteps = readInt(d, "lastRecordedSteps", 0, 0, 0x3FFFFFFF);
        s.carrySteps = readInt(d, "carrySteps", 0, 0, 0x3FFFFFFF);
        s.pendingChests = readInt(d, "pendingChests", 0, 0, 10);
        s.unlockedBiomesBitmask = readInt(d, "unlockedBiomesBitmask", 1, 0, 0x3F) | 1;
        s.ownedGearBitmask = readArray(d, "ownedGearBitmask", 2, 0x3FFFFFFF);
        s.ownedGearBitmask[1] &= 0x7FFF; // 45 gear = 30 + 15 bits
        s.biomeStepsProgress = readArray(d, "biomeStepsProgress", 5, 0x3FFFFFFF);
        s.activeBiomeId = readInt(d, "activeBiomeId", 0, 0, 4);
        if (!s.isBiomeUnlocked(s.activeBiomeId)) {
            s.activeBiomeId = 0;
        }
        var keys = ["equippedWeaponId", "equippedShieldId", "equippedHelmId"] as Array<String>;
        for (var slot = 0; slot < 3; slot++) {
            var id = readInt(d, keys[slot], -1, slot * 15, slot * 15 + 14);
            s.equip(slot, id >= 0 && s.ownsGear(id) ? id : -1);
        }
        var haptic = d["hapticEnabled"];
        s.hapticEnabled = haptic instanceof Boolean ? haptic as Boolean : true;
        return s;
    }

    function readInt(d as Dictionary, key as String, fallback as Number, min as Number, max as Number) as Number {
        return checkInt(d[key] as Object?, fallback, min, max);
    }

    function checkInt(value as Object?, fallback as Number, min as Number, max as Number) as Number {
        if (value instanceof Number) {
            var n = value as Number;
            if (n >= min && n <= max) {
                return n;
            }
        }
        return fallback;
    }

    function readArray(d as Dictionary, key as String, size as Number, max as Number) as Array<Number> {
        var out = new Array<Number>[size];
        var value = d[key];
        var source = value instanceof Array ? value as Array<Object?> : [] as Array<Object?>;
        for (var i = 0; i < size; i++) {
            out[i] = i < source.size() ? checkInt(source[i], 0, 0, max) : 0;
        }
        return out;
    }
}
