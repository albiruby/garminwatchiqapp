import Toybox.Application;
import Toybox.Lang;

//! Satu-satunya pintu ke Application.Storage. Field rusak dipulihkan satu per satu (PRD 10.3).
module StorageManager {
    const SCHEMA_VERSION = 1;
    const SHOWCASE_MAX = 10;
    const MAX_INT = 0x3FFFFFFF;

    var _state as GameState? = null;

    function state() as GameState {
        if (_state == null) {
            _state = load();
        }
        return _state as GameState;
    }

    function load() as GameState {
        var s = new GameState();
        if (read("schemaVersion") == null && read("slimeBitmask") == null) {
            starterPack(s);
            saveAll(s);
            return s;
        }
        s.jellyCoins = number("jellyCoins", 0, MAX_INT, 0);
        s.luckyCharms = number("luckyCharms", 0, MAX_INT, 0);
        s.lastRecordedSteps = number("lastRecordedSteps", 0, MAX_INT, 0);
        s.carryDropSteps = number("carryDropSteps", 0, ForageDrop.STEPS - 1, 0);
        s.carryCoinSteps = number("carryCoinSteps", 0, StepEconomy.STEPS_PER_COIN - 1, 0);
        s.nonShinyStreak = number("nonShinyStreak", 0, BrewEngine.PITY, 0);
        s.streakDays = number("streakDays", 0, StepEconomy.STREAK_DAYS - 1, 0);
        var date = read("lastStepDate");
        if (date instanceof Lang.String) {
            s.lastStepDate = date;
        }
        counts("elementStock", s.stock[0]);
        counts("shapeStock", s.stock[1]);
        counts("toppingStock", s.stock[2]);
        s.slimeBitmask = BitmaskStore.sanitize(read("slimeBitmask"), SlimeCodec.TOTAL);
        s.shinyBitmask = BitmaskStore.sanitize(read("shinyBitmask"), SlimeCodec.TOTAL);
        // totalDiscoveredCount hanya cache; sumber benarnya bitmask
        s.totalDiscoveredCount = BitmaskStore.countRange(s.slimeBitmask, 0, SlimeCodec.TOTAL);
        s.buddySlimeId = number("buddySlimeId", -1, SlimeCodec.TOTAL - 1, -1);
        if (s.buddySlimeId >= 0 && !s.owns(s.buddySlimeId)) {
            s.buddySlimeId = -1;
        }
        var pins = read("showcaseIds");
        if (pins instanceof Lang.Array) {
            for (var i = 0; i < pins.size() && s.showcaseIds.size() < SHOWCASE_MAX; i++) {
                var id = pins[i];
                if (id instanceof Lang.Number && id >= 0 && id < SlimeCodec.TOTAL
                    && s.owns(id) && s.showcaseIds.indexOf(id) < 0) {
                    s.showcaseIds.add(id);
                }
            }
        }
        s.hapticEnabled = read("hapticEnabled") != false;
        s.cauldronTheme = number("cauldronTheme", 0, 2, 0);
        return s;
    }

    //! BR-008: 3 bahan acak tiap kategori + 30 koin.
    function starterPack(s as GameState) as Void {
        s.jellyCoins = 30;
        StepEconomy.addDrops(s, 3, 12);
    }

    function saveEconomy(s as GameState) as Void {
        write("jellyCoins", s.jellyCoins);
        write("luckyCharms", s.luckyCharms);
        write("nonShinyStreak", s.nonShinyStreak);
    }

    function saveSteps(s as GameState) as Void {
        write("lastStepDate", s.lastStepDate);
        write("lastRecordedSteps", s.lastRecordedSteps);
        write("carryDropSteps", s.carryDropSteps);
        write("carryCoinSteps", s.carryCoinSteps);
        write("streakDays", s.streakDays);
    }

    function saveInventory(s as GameState) as Void {
        write("elementStock", s.stock[0]);
        write("shapeStock", s.stock[1]);
        write("toppingStock", s.stock[2]);
    }

    function saveCollection(s as GameState) as Void {
        write("slimeBitmask", s.slimeBitmask);
        write("shinyBitmask", s.shinyBitmask);
        write("totalDiscoveredCount", s.totalDiscoveredCount);
    }

    function saveShowcase(s as GameState) as Void {
        write("buddySlimeId", s.buddySlimeId);
        write("showcaseIds", s.showcaseIds);
    }

    function savePreferences(s as GameState) as Void {
        write("hapticEnabled", s.hapticEnabled);
        write("cauldronTheme", s.cauldronTheme);
    }

    function saveAll(s as GameState) as Void {
        saveCollection(s);
        saveInventory(s);
        saveEconomy(s);
        saveSteps(s);
        saveShowcase(s);
        savePreferences(s);
        write("schemaVersion", SCHEMA_VERSION);
    }

    function reset() as Void {
        Application.Storage.clearValues();
        _state = null;
    }

    //! Jadikan Buddy; ikut masuk Showcase selama masih ada tempat (maks 10 pin + 1 Buddy).
    function pinBuddy(s as GameState, id as Number) as Void {
        s.buddySlimeId = id;
        if (s.showcaseIds.indexOf(id) < 0 && s.showcaseIds.size() < SHOWCASE_MAX) {
            s.showcaseIds.add(id);
        }
        saveShowcase(s);
    }

    //! Tambah atau lepas favorit. false bila rak sudah penuh.
    function toggleShowcase(s as GameState, id as Number) as Boolean {
        if (s.showcaseIds.indexOf(id) >= 0) {
            s.showcaseIds.remove(id);
        } else if (s.showcaseIds.size() < SHOWCASE_MAX) {
            s.showcaseIds.add(id);
        } else {
            return false;
        }
        saveShowcase(s);
        return true;
    }

    function read(key as String) as Object? {
        return Application.Storage.getValue(key);
    }

    function write(key as String, value) as Void {
        Application.Storage.setValue(key, value);
    }

    function number(key as String, min as Number, max as Number, fallback as Number) as Number {
        var v = read(key);
        if (v instanceof Lang.Number && v >= min && v <= max) {
            return v;
        }
        return fallback;
    }

    function counts(key as String, into as Array<Number>) as Void {
        var raw = read(key);
        if (!(raw instanceof Lang.Array)) {
            return;
        }
        for (var i = 0; i < into.size() && i < raw.size(); i++) {
            var v = raw[i];
            if (v instanceof Lang.Number && v >= 0 && v <= MAX_INT) {
                into[i] = v;
            }
        }
    }
}
