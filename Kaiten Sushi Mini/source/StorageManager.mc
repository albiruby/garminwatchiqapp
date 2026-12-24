import Toybox.Application;
import Toybox.Lang;

//! Simpan/muat GameState sebagai satu entri supaya penulisan selalu utuh.
module StorageManager {
    const SCHEMA_VERSION = 1;

    function toSave(s as GameState) as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType> {
        return {
            "schemaVersion" => SCHEMA_VERSION,
            "sushiCoins" => s.sushiCoins,
            "lastStepDate" => s.lastStepDate,
            "lastRecordedSteps" => s.lastRecordedSteps,
            "carrySteps" => s.carrySteps,
            "carryCoinSteps" => s.carryCoinSteps,
            "packCursor" => s.packCursor,
            "ingredientStock" => s.ingredientStock,
            "activeBeltPlates" => s.activeBeltPlates,
            "activeGuestIds" => s.activeGuestIds,
            "visitDishes" => s.visitDishes,
            DexBits.DEX_KEY => s.discoveredSushi,
            "servedCount" => s.servedCount,
            "discoveredGuestsBitmask" => s.discoveredGuests,
            "ownedDecorBitmask" => s.ownedDecor,
            "shownDecorBitmask" => s.shownDecor,
            "hapticEnabled" => s.hapticEnabled,
            "masterSeen" => s.masterSeen
        } as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>;
    }

    //! Kolom yang hilang atau rusak memakai nilai awal, bukan membuat aplikasi jatuh.
    function fromSave(d as Dictionary) as GameState {
        var s = new GameState();
        s.sushiCoins = num(d, "sushiCoins", 0);
        s.lastStepDate = num(d, "lastStepDate", 0);
        s.lastRecordedSteps = num(d, "lastRecordedSteps", 0);
        s.carrySteps = num(d, "carrySteps", 0);
        s.carryCoinSteps = num(d, "carryCoinSteps", 0);
        s.packCursor = num(d, "packCursor", 0);
        s.ingredientStock = nums(d, "ingredientStock", s.ingredientStock);
        s.activeBeltPlates = nums(d, "activeBeltPlates", s.activeBeltPlates);
        s.activeGuestIds = nums(d, "activeGuestIds", s.activeGuestIds);
        s.visitDishes = nums(d, "visitDishes", s.visitDishes);
        s.discoveredSushi = nums(d, DexBits.DEX_KEY, s.discoveredSushi);
        s.servedCount = nums(d, "servedCount", s.servedCount);
        s.discoveredGuests = nums(d, "discoveredGuestsBitmask", s.discoveredGuests);
        s.ownedDecor = nums(d, "ownedDecorBitmask", s.ownedDecor);
        s.shownDecor = nums(d, "shownDecorBitmask", s.shownDecor);
        s.hapticEnabled = flag(d, "hapticEnabled", true);
        s.masterSeen = flag(d, "masterSeen", false);
        return s;
    }

    function load() as GameState {
        var d = Application.Storage.getValue(DexBits.SAVE_KEY);
        if (d instanceof Dictionary) {
            return fromSave(d as Dictionary);
        }
        var s = new GameState();
        StepEconomy.addPacks(s, StepEconomy.STARTER_PACKS);
        return s;
    }

    function save(s as GameState) as Void {
        Application.Storage.setValue(DexBits.SAVE_KEY, toSave(s));
    }

    function erase() as Void {
        Application.Storage.deleteValue(DexBits.SAVE_KEY);
    }

    function num(d as Dictionary, key as String, def as Number) as Number {
        var v = d[key];
        return v instanceof Number ? v as Number : def;
    }

    function flag(d as Dictionary, key as String, def as Boolean) as Boolean {
        var v = d[key];
        return v instanceof Boolean ? v as Boolean : def;
    }

    function nums(d as Dictionary, key as String, def as Array<Number>) as Array<Number> {
        var v = d[key];
        if (!(v instanceof Array)) {
            return def;
        }
        var a = v as Array<Number>;
        if (a.size() != def.size()) {
            return def;
        }
        for (var i = 0; i < a.size(); i++) {
            if (!(a[i] instanceof Number)) {
                return def;
            }
        }
        return a;
    }
}
