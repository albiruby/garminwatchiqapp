import Toybox.Application;
import Toybox.Application.Storage;
import Toybox.Lang;

//! In-memory save data. Every change is written to Storage at once (NFR-004).
module Store {
    const SCHEMA_VERSION = 1;
    const PRESET_COUNT = 3;
    const SLOT_KEYS = ["slotCarbId", "slotMainId", "slotSideId"] as Array<String>;

    var coins as Number = 0;
    var lastStepDate as Number = 0;
    var lastRecordedSteps as Number = 0;
    var carrySteps as Number = 0;
    var slots as Array<Number> = [0, 0, 0] as Array<Number>;
    var boxThemeId as Number = 0;
    var dishMask as Array<Number> = [0, 0] as Array<Number>;
    var setMask as Array<Number> = [0] as Array<Number>;
    var hapticEnabled as Boolean = true;
    var masterShown as Boolean = false;
    //! Saved boxes, 3 dish ids each; -1 = empty.
    var presets as Array<Number> = [] as Array<Number>;

    function load() as Void {
        coins = number("bentoCoins", 0, 0, 0x7FFFFFFF);
        lastStepDate = number("lastStepDate", 0, 0, 0x7FFFFFFF);
        lastRecordedSteps = number("lastRecordedSteps", 0, 0, 0x7FFFFFFF);
        carrySteps = number("carrySteps", 0, 0, StepEconomy.STEPS_PER_COIN - 1);
        boxThemeId = number("boxThemeId", 0, 0, 2);
        dishMask = numbers("dishBitmask", 2, 0);
        setMask = [number("setComboBitmask", 0, 0, 0x3FFFFFFF)] as Array<Number>;
        hapticEnabled = flag("hapticEnabled", true);
        masterShown = flag("masterShown", false);
        presets = numbers("presets", PRESET_COUNT * 3, -1);
        for (var i = 0; i < 3; i++) {
            Bits.add(dishMask, GameData.STARTERS[i]);
            var id = number(SLOT_KEYS[i], GameData.STARTERS[i], i * 16, i * 16 + 15);
            slots[i] = hasDish(id) ? id : GameData.STARTERS[i];
        }
        if (!SCHEMA_VERSION.equals(Storage.getValue("schemaVersion"))) {
            Storage.setValue("schemaVersion", SCHEMA_VERSION);
            Storage.setValue("dishBitmask", dishMask as Storage.ValueType);
            saveSlots();
        }
    }

    function reset() as Void {
        Storage.clearValues();
        load();
    }

    // ---------------------------------------------------------------- coins

    function addCoins(amount as Number) as Void {
        coins += amount;
        Storage.setValue("bentoCoins", coins);
    }

    function saveSteps(date as Number, steps as Number, carry as Number) as Void {
        lastStepDate = date;
        lastRecordedSteps = steps;
        carrySteps = carry;
        Storage.setValue("lastStepDate", date);
        Storage.setValue("lastRecordedSteps", steps);
        Storage.setValue("carrySteps", carry);
    }

    // ---------------------------------------------------------------- box

    function setSlot(slot as Number, dishId as Number) as Void {
        slots[slot] = dishId;
        saveSlots();
    }

    function setSlots(carb as Number, main as Number, side as Number) as Void {
        slots = [carb, main, side] as Array<Number>;
        saveSlots();
    }

    function saveSlots() as Void {
        var colors = [0, 0, 0] as Array<Number>;
        for (var i = 0; i < 3; i++) {
            Storage.setValue(SLOT_KEYS[i], slots[i]);
            colors[i] = GameData.ACCENTS[slots[i]];
        }
        // Lets the glance draw the box without loading the dish table.
        Storage.setValue("glanceColors", colors as Storage.ValueType);
    }

    function setTheme(id as Number) as Void {
        boxThemeId = id;
        Storage.setValue("boxThemeId", id);
    }

    function setHaptic(enabled as Boolean) as Void {
        hapticEnabled = enabled;
        Storage.setValue("hapticEnabled", enabled);
    }

    // ---------------------------------------------------------------- collection

    function hasDish(id as Number) as Boolean {
        return Bits.test(dishMask, id);
    }

    function addDish(id as Number) as Void {
        Bits.add(dishMask, id);
        Storage.setValue("dishBitmask", dishMask as Storage.ValueType);
    }

    function countCategory(category as Number) as Number {
        return Bits.count(dishMask, category * 16, category * 16 + 16);
    }

    function countDishes() as Number {
        return Bits.count(dishMask, 0, GameData.DISH_COUNT);
    }

    function hasSet(index as Number) as Boolean {
        return Bits.test(setMask, index);
    }

    function addSet(index as Number) as Void {
        Bits.add(setMask, index);
        Storage.setValue("setComboBitmask", setMask[0]);
    }

    function countSets() as Number {
        return Bits.count(setMask, 0, GameData.SET_COUNT);
    }

    //! True once, when 48/48 dishes and 12/12 sets are complete.
    function shouldCelebrateMaster() as Boolean {
        return !masterShown && countSets() == GameData.SET_COUNT && countDishes() == GameData.DISH_COUNT;
    }

    function markMasterShown() as Void {
        masterShown = true;
        Storage.setValue("masterShown", true);
    }

    // ---------------------------------------------------------------- presets

    function hasPreset(index as Number) as Boolean {
        for (var i = 0; i < 3; i++) {
            var id = presets[index * 3 + i];
            if (id < i * 16 || id > i * 16 + 15 || !hasDish(id)) {
                return false;
            }
        }
        return true;
    }

    function savePreset(index as Number) as Void {
        for (var i = 0; i < 3; i++) {
            presets[index * 3 + i] = slots[i];
        }
        Storage.setValue("presets", presets as Storage.ValueType);
    }

    function usePreset(index as Number) as Void {
        setSlots(presets[index * 3], presets[index * 3 + 1], presets[index * 3 + 2]);
    }

    // ---------------------------------------------------------------- safe reads

    function number(key as String, fallback as Number, min as Number, max as Number) as Number {
        var v = Storage.getValue(key);
        if (v instanceof Number && v >= min && v <= max) {
            return v;
        }
        return fallback;
    }

    function flag(key as String, fallback as Boolean) as Boolean {
        var v = Storage.getValue(key);
        return v instanceof Boolean ? v : fallback;
    }

    function numbers(key as String, size as Number, fallback as Number) as Array<Number> {
        var out = new Array<Number>[size];
        var v = Storage.getValue(key);
        var ok = v instanceof Array && v.size() == size;
        for (var i = 0; i < size; i++) {
            var n = ok ? (v as Array)[i] : null;
            out[i] = n instanceof Number ? n : fallback;
        }
        return out;
    }
}
