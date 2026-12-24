import Toybox.Application.Storage;
import Toybox.Lang;

// Semua data disimpan dalam satu key, jadi koin dan flag klaim selalu
// tertulis bersamaan (NFR-004).
module StorageManager {

    const SAVE_KEY = "save";
    const SCHEMA_VERSION = 1;

    function load() as SaveData {
        return decode(Storage.getValue(SAVE_KEY));
    }

    function save(data as SaveData) as Void {
        Storage.setValue(SAVE_KEY, encode(data));
    }

    function reset() as SaveData {
        Storage.deleteValue(SAVE_KEY);
        return new SaveData();
    }

    function encode(data as SaveData) as Dictionary<Storage.KeyType, Storage.ValueType> {
        return {
            "schemaVersion" => SCHEMA_VERSION,
            "carrotCoins" => data.carrotCoins,
            "escapeStreak" => data.escapeStreak,
            "lastDateKey" => data.lastDateKey,
            "lastStreakDateKey" => data.lastStreakDateKey,
            "chest50ClaimedToday" => data.chest50ClaimedToday,
            "chest100ClaimedToday" => data.chest100ClaimedToday,
            "activeRunnerId" => data.activeRunnerId,
            "activeMonsterId" => data.activeMonsterId,
            "chaseStartHour" => data.chaseStartHour,
            "chaseEndHour" => data.chaseEndHour,
            "ownedRunnersBitmask" => data.ownedRunnersBitmask,
            "ownedMonstersBitmask" => data.ownedMonstersBitmask,
            "hapticEnabled" => data.hapticEnabled
        };
    }

    // Field yang hilang atau rusak kembali ke nilai awal tanpa menghapus field lain.
    function decode(raw as Object?) as SaveData {
        var data = new SaveData();
        if (!(raw instanceof Dictionary)) {
            return data;
        }
        var d = raw as Dictionary<String, Object?>;

        data.carrotCoins = atLeastZero(numberOr(d["carrotCoins"], 0));
        data.escapeStreak = atLeastZero(numberOr(d["escapeStreak"], 0));
        data.lastDateKey = dateKeyOrNull(d["lastDateKey"]);
        data.lastStreakDateKey = dateKeyOrNull(d["lastStreakDateKey"]);
        data.chest50ClaimedToday = booleanOr(d["chest50ClaimedToday"], false);
        data.chest100ClaimedToday = booleanOr(d["chest100ClaimedToday"], false);
        data.hapticEnabled = booleanOr(d["hapticEnabled"], true);

        data.ownedRunnersBitmask = Ownership.sanitize(numberOr(d["ownedRunnersBitmask"], 0), Catalog.RUNNER_COUNT);
        data.ownedMonstersBitmask = Ownership.sanitize(numberOr(d["ownedMonstersBitmask"], 0), Catalog.MONSTER_COUNT);
        data.activeRunnerId = ownedIdOrStarter(d["activeRunnerId"], data.ownedRunnersBitmask, Catalog.RUNNER_COUNT);
        data.activeMonsterId = ownedIdOrStarter(d["activeMonsterId"], data.ownedMonstersBitmask, Catalog.MONSTER_COUNT);

        var startHour = numberOr(d["chaseStartHour"], ChaseMath.DEFAULT_START_HOUR);
        var endHour = numberOr(d["chaseEndHour"], ChaseMath.DEFAULT_END_HOUR);
        if (ChaseMath.isValidWindow(startHour, endHour)) {
            data.chaseStartHour = startHour;
            data.chaseEndHour = endHour;
        }
        return data;
    }

    function numberOr(value as Object?, fallback as Number) as Number {
        return value instanceof Number ? value as Number : fallback;
    }

    function booleanOr(value as Object?, fallback as Boolean) as Boolean {
        return value instanceof Boolean ? value as Boolean : fallback;
    }

    function atLeastZero(value as Number) as Number {
        return value < 0 ? 0 : value;
    }

    function dateKeyOrNull(value as Object?) as String? {
        if (value instanceof String && DateKey.toDayNumber(value as String) != null) {
            return value as String;
        }
        return null;
    }

    function ownedIdOrStarter(value as Object?, mask as Number, total as Number) as Number {
        var id = numberOr(value, Catalog.STARTER_ID);
        return (id >= 0 && id < total && Ownership.contains(mask, id)) ? id : Catalog.STARTER_ID;
    }
}
