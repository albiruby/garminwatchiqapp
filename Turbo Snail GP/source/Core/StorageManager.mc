import Toybox.Application;
import Toybox.Lang;

(:glance)
class SaveState {
    var turboCoins as Number = 0;
    var currentWeekKey as String = "";
    var lastClaimedMinutes as Number = 0;
    var weeklyTargetMinutes as Number = 150;
    var nextTargetMinutes as Number = 150;
    var lastSeenMinutes as Number = 0;
    var lastSeenDay as Number = 0;
    var lastSeenDayMinutes as Number = 0;
    var trophyGoldCount as Number = 0;
    var trophySilverCount as Number = 0;
    var trophyBronzeCount as Number = 0;
    var activeCarId as Number = 0;
    var activeTrackId as Number = 0;
    var ownedCarsBitmask as Number = 1;
    var ownedTracksBitmask as Number = 1;
    var hapticEnabled as Boolean = true;

    function initialize() {
    }
}

// The whole save is one Storage value, so a reward and the week change that
// earned it are always written together.
(:glance)
module StorageManager {
    const SCHEMA_VERSION = 1;
    const SAVE_KEY = "save";

    function load() as SaveState {
        var raw = Application.Storage.getValue(SAVE_KEY);
        if (raw instanceof Dictionary) {
            return fromDictionary(raw as Dictionary);
        }
        return new SaveState();
    }

    function save(state as SaveState) as Void {
        Application.Storage.setValue(SAVE_KEY, toDictionary(state) as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>);
    }

    function reset() as SaveState {
        Application.Storage.deleteValue(SAVE_KEY);
        return new SaveState();
    }

    function isValidTarget(minutes as Number) as Boolean {
        return minutes == 150 || minutes == 225 || minutes == 300;
    }

    function hasBit(mask as Number, id as Number) as Boolean {
        return (mask & (1 << id)) != 0;
    }

    function withBit(mask as Number, id as Number) as Number {
        return mask | (1 << id);
    }

    function toDictionary(s as SaveState) as Dictionary {
        return {
            "schemaVersion" => SCHEMA_VERSION,
            "turboCoins" => s.turboCoins,
            "currentWeekKey" => s.currentWeekKey,
            "lastClaimedMinutes" => s.lastClaimedMinutes,
            "weeklyTargetMinutes" => s.weeklyTargetMinutes,
            "nextTargetMinutes" => s.nextTargetMinutes,
            "lastSeenMinutes" => s.lastSeenMinutes,
            "lastSeenDay" => s.lastSeenDay,
            "lastSeenDayMinutes" => s.lastSeenDayMinutes,
            "trophyGoldCount" => s.trophyGoldCount,
            "trophySilverCount" => s.trophySilverCount,
            "trophyBronzeCount" => s.trophyBronzeCount,
            "activeCarId" => s.activeCarId,
            "activeTrackId" => s.activeTrackId,
            "ownedCarsBitmask" => s.ownedCarsBitmask,
            "ownedTracksBitmask" => s.ownedTracksBitmask,
            "hapticEnabled" => s.hapticEnabled
        };
    }

    // Any missing or invalid field falls back to its default.
    function fromDictionary(d as Dictionary) as SaveState {
        var s = new SaveState();
        if (count(d, "schemaVersion", 0) != SCHEMA_VERSION) {
            return s;
        }
        s.turboCoins = count(d, "turboCoins", 0);
        var key = d["currentWeekKey"];
        if (key instanceof String && WeekClock.mondayOfKey(key as String) != null) {
            s.currentWeekKey = key as String;
        }
        s.lastClaimedMinutes = count(d, "lastClaimedMinutes", 0);
        s.weeklyTargetMinutes = target(d, "weeklyTargetMinutes", 150);
        s.nextTargetMinutes = target(d, "nextTargetMinutes", s.weeklyTargetMinutes);
        s.lastSeenMinutes = count(d, "lastSeenMinutes", 0);
        s.lastSeenDay = count(d, "lastSeenDay", 0);
        s.lastSeenDayMinutes = count(d, "lastSeenDayMinutes", 0);
        s.trophyGoldCount = count(d, "trophyGoldCount", 0);
        s.trophySilverCount = count(d, "trophySilverCount", 0);
        s.trophyBronzeCount = count(d, "trophyBronzeCount", 0);

        // The starter car and track are always owned.
        s.ownedCarsBitmask = withBit(count(d, "ownedCarsBitmask", 1) & ((1 << Catalog.CAR_COUNT) - 1), 0);
        s.ownedTracksBitmask = withBit(count(d, "ownedTracksBitmask", 1) & ((1 << Catalog.TRACK_COUNT) - 1), 0);
        var car = count(d, "activeCarId", 0);
        if (Catalog.isCarId(car) && hasBit(s.ownedCarsBitmask, car)) {
            s.activeCarId = car;
        }
        var track = count(d, "activeTrackId", 0);
        if (Catalog.isTrackId(track) && hasBit(s.ownedTracksBitmask, track)) {
            s.activeTrackId = track;
        }
        var haptic = d["hapticEnabled"];
        if (haptic instanceof Boolean) {
            s.hapticEnabled = haptic as Boolean;
        }
        return s;
    }

    function count(d as Dictionary, key as String, fallback as Number) as Number {
        var value = d[key];
        if (value instanceof Number && (value as Number) >= 0) {
            return value as Number;
        }
        return fallback;
    }

    function target(d as Dictionary, key as String, fallback as Number) as Number {
        var value = count(d, key, fallback);
        return isValidTarget(value) ? value : fallback;
    }
}
