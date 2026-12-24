import Toybox.Application;
import Toybox.Lang;

// Storage keys and field names. The glance reads the same records.
(:glance)
module SaveKeys {
    const VERSION = "schemaVersion";
    const ECONOMY = "eco";
    const POOL = "pool";
    const COLLECTION = "col";
    const PREFS = "pref";

    function record(key) {
        var d = null;
        try {
            d = Application.Storage.getValue(key);
        } catch (e) {
            d = null;
        }
        return (d instanceof Dictionary) ? d : {};
    }

    // A Number inside lo..hi, or the default when the field is missing or damaged.
    function num(d, field, lo, hi, def) {
        var v = d.get(field);
        if (v instanceof Number && v >= lo && v <= hi) { return v; }
        return def;
    }
}

// Loads and saves OnsenState. Each record is repaired field by field, so one bad value
// never costs the player the rest of the save.
module StorageManager {
    const SCHEMA = 1;
    const MAX_INT = 2147483647;

    function load(st) {
        var eco = SaveKeys.record(SaveKeys.ECONOMY);
        st.yuzu = SaveKeys.num(eco, "yuzuCoins", 0, Config.MAX_YUZU, Config.START_YUZU);
        var date = eco.get("lastStepDate");
        st.stepDate = (date instanceof String) ? date : "";
        st.lastSteps = SaveKeys.num(eco, "lastRecordedSteps", 0, MAX_INT, 0);
        st.carrySteps = SaveKeys.num(eco, "carrySteps", 0, Config.STEPS_PER_YUZU - 1, 0);
        st.breatheToday = SaveKeys.num(eco, "breatheRewardCountToday", 0, 1000, 0);

        var now = DayClock.now();
        var pool = SaveKeys.record(SaveKeys.POOL);
        // Timestamps from the future (the clock was moved back) are pulled in to now.
        st.warmedAt = SaveKeys.num(pool, "waterLastWarmedEpoch", 0, now, now);
        st.lastSpawn = SaveKeys.num(pool, "lastSpawnEpoch", 0, now, 0);
        st.decor = [SaveKeys.num(pool, "activeDecorSlot1", -1, DecorData.COUNT - 1, -1),
                    SaveKeys.num(pool, "activeDecorSlot2", -1, DecorData.COUNT - 1, -1)];
        st.snackId = SaveKeys.num(pool, "activeSnackId", -1, SnackData.COUNT - 1, -1);
        st.snackUntil = SaveKeys.num(pool, "activeSnackExpiryEpoch", 0, now + Config.SNACK_SECS, 0);
        st.theme = SaveKeys.num(pool, "poolTheme", 0, ThemeData.COUNT - 1, 0);
        st.guests = guestIds(pool.get("activeGuestIds"));

        var col = SaveKeys.record(SaveKeys.COLLECTION);
        st.ownedDecor = SaveKeys.num(col, "ownedDecorBitmask", 0, (1 << DecorData.COUNT) - 1, 0);
        st.ownedThemes = SaveKeys.num(col, "ownedThemeBitmask", 0, (1 << ThemeData.COUNT) - 1, 1) | 1;
        st.snacks = counts(col.get("snackInventory"), Config.START_SNACKS, Config.MAX_STOCK);
        st.visits = counts(col.get("guestVisitCounts"), new [GuestData.COUNT], MAX_INT);
        st.rankPaid = SaveKeys.num(col, "rankRewarded", 0, 30000, 0);
        st.bookPaid = SaveKeys.num(col, "bookRewarded", 0, Config.BOOK_AT.size(), 0);

        var pref = SaveKeys.record(SaveKeys.PREFS);
        var h = pref.get("hapticEnabled");
        st.haptic = (h instanceof Boolean) ? h : true;
        st.breatheSec = (SaveKeys.num(pref, "breatheDurationSec", 60, 90, 60) == 90) ? 90 : 60;

        // Something placed must be owned.
        for (var i = 0; i < 2; i++) {
            if (st.decor[i] >= 0 && !st.ownsDecor(st.decor[i])) { st.decor[i] = -1; }
        }
        if (st.decor[0] >= 0 && st.decor[0] == st.decor[1]) { st.decor[1] = -1; }
        if (!st.ownsTheme(st.theme)) { st.theme = 0; }
        migrate();
    }

    // Schema 1 is the first release; later versions convert older records here.
    function migrate() {
        var v = null;
        try {
            v = Application.Storage.getValue(SaveKeys.VERSION);
        } catch (e) {
            v = null;
        }
        if (!(v instanceof Number) || v != SCHEMA) { put(SaveKeys.VERSION, SCHEMA); }
    }

    function guestIds(raw) {
        var out = [];
        if (raw instanceof Array) {
            for (var i = 0; i < raw.size() && out.size() < 2; i++) {
                var g = raw[i];
                if (g instanceof Number && g >= 0 && g < GuestData.COUNT && out.indexOf(g) < 0) { out.add(g); }
            }
        }
        return out;
    }

    // Fixed-length list of counters; missing or damaged entries fall back one by one.
    function counts(raw, defaults, hi) {
        var out = new [defaults.size()];
        for (var i = 0; i < out.size(); i++) {
            out[i] = (defaults[i] == null) ? 0 : defaults[i];
            if (raw instanceof Array && i < raw.size()) {
                var v = raw[i];
                if (v instanceof Number && v >= 0) { out[i] = (v > hi) ? hi : v; }
            }
        }
        return out;
    }

    function put(key, value) {
        try {
            Application.Storage.setValue(key, value);
            return true;
        } catch (e) {
            return false;
        }
    }

    function saveEconomy(st) {
        return put(SaveKeys.ECONOMY, {
            "yuzuCoins" => st.yuzu,
            "lastStepDate" => st.stepDate,
            "lastRecordedSteps" => st.lastSteps,
            "carrySteps" => st.carrySteps,
            "breatheRewardCountToday" => st.breatheToday
        });
    }

    function savePool(st) {
        return put(SaveKeys.POOL, {
            "waterLastWarmedEpoch" => st.warmedAt,
            "lastSpawnEpoch" => st.lastSpawn,
            "activeDecorSlot1" => st.decor[0],
            "activeDecorSlot2" => st.decor[1],
            "activeSnackId" => st.snackId,
            "activeSnackExpiryEpoch" => st.snackUntil,
            "activeGuestIds" => st.guests,
            "poolTheme" => st.theme
        });
    }

    function saveCollection(st) {
        return put(SaveKeys.COLLECTION, {
            "ownedDecorBitmask" => st.ownedDecor,
            "ownedThemeBitmask" => st.ownedThemes,
            "snackInventory" => st.snacks,
            "guestVisitCounts" => st.visits,
            "rankRewarded" => st.rankPaid,
            "bookRewarded" => st.bookPaid
        });
    }

    function savePrefs(st) {
        return put(SaveKeys.PREFS, {
            "hapticEnabled" => st.haptic,
            "breatheDurationSec" => st.breatheSec
        });
    }

    function saveAll(st) {
        saveEconomy(st);
        savePool(st);
        saveCollection(st);
        savePrefs(st);
    }

    function wipe() {
        var keys = [SaveKeys.ECONOMY, SaveKeys.POOL, SaveKeys.COLLECTION, SaveKeys.PREFS, SaveKeys.VERSION];
        for (var i = 0; i < keys.size(); i++) {
            Application.Storage.deleteValue(keys[i]);
        }
    }
}
