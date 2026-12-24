import Toybox.Application;
import Toybox.Lang;

//! In-memory save data (DR-001..DR-005). Every field is range-checked on load, so a
//! damaged or partial save falls back to defaults field by field.
(:glance)
class HarborState {
    const SCHEMA_VERSION = 1;

    var shells as Number;
    var stepDate as Number;
    var lastSteps as Number;
    var carrySteps as Number;
    var carryShellSteps as Number;
    var lamp as Number;
    var lamps as Number;
    var sea as Array<Number>;
    var log as Array<Number>;
    var haptic as Boolean;
    // Shop extras (beach decor, tower looks) and the one-time ending.
    var decorOwned as Number;
    var decorPlaced as Number;
    var tower as Number;
    var towers as Number;
    var keeperSeen as Boolean;

    function initialize(saved as Dictionary?) {
        var d = saved != null ? saved : {} as Dictionary;
        shells = num(d, "seaShells", 0, 0, 9999999);
        stepDate = num(d, "lastStepDate", 0, 0, 99991231);
        lastSteps = num(d, "lastRecordedSteps", 0, 0, 9999999);
        carrySteps = num(d, "carrySteps", 0, 0, StepEconomy.STEPS_PER_VISITOR - 1);
        carryShellSteps = num(d, "carryShellSteps", 0, 0, StepEconomy.STEPS_PER_SHELL - 1);

        lamps = num(d, "unlockedLampsBitmask", 1, 0, 15) | 1;
        lamp = num(d, "activeLampId", 0, 0, 3);
        if ((lamps & (1 << lamp)) == 0) { lamp = 0; }

        decorOwned = num(d, "ownedDecorBitmask", 0, 0, 15);
        decorPlaced = num(d, "placedDecorBitmask", 0, 0, 15) & decorOwned;
        towers = num(d, "unlockedTowersBitmask", 1, 0, 7) | 1;
        tower = num(d, "activeTowerId", 0, 0, 2);
        if ((towers & (1 << tower)) == 0) { tower = 0; }

        haptic = flag(d["hapticEnabled"] as Object?, true);
        keeperSeen = flag(d["keeperSeen"] as Object?, false);

        sea = [Catalog.EMPTY, Catalog.EMPTY, Catalog.EMPTY] as Array<Number>;
        var rawSea = d["activeSeaVisitors"] as Object?;
        if (rawSea instanceof Array) {
            for (var i = 0; i < sea.size() && i < rawSea.size(); i++) {
                sea[i] = inRange(rawSea[i] as Object?, Catalog.EMPTY, Catalog.EMPTY, Catalog.ENTRY_COUNT - 1);
            }
        }
        log = [0, 0] as Array<Number>;
        var rawLog = d["harborLogBitmask"] as Object?;
        if (rawLog instanceof Array && rawLog.size() == 2) {
            log[0] = inRange(rawLog[0] as Object?, 0, 0, (1 << Catalog.BITS_PER_WORD) - 1);
            log[1] = inRange(rawLog[1] as Object?, 0, 0, (1 << (Catalog.ENTRY_COUNT - Catalog.BITS_PER_WORD)) - 1);
        }
    }

    function toDictionary() as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType> {
        return {
            "schemaVersion" => SCHEMA_VERSION,
            "seaShells" => shells,
            "lastStepDate" => stepDate,
            "lastRecordedSteps" => lastSteps,
            "carrySteps" => carrySteps,
            "carryShellSteps" => carryShellSteps,
            "activeLampId" => lamp,
            "unlockedLampsBitmask" => lamps,
            "activeSeaVisitors" => sea,
            "harborLogBitmask" => log,
            "hapticEnabled" => haptic,
            "ownedDecorBitmask" => decorOwned,
            "placedDecorBitmask" => decorPlaced,
            "activeTowerId" => tower,
            "unlockedTowersBitmask" => towers,
            "keeperSeen" => keeperSeen
        } as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>;
    }

    function logged() as Number {
        return Catalog.countLogged(log, 0, Catalog.ENTRY_COUNT);
    }

    function visitorCount() as Number {
        var n = 0;
        for (var i = 0; i < sea.size(); i++) {
            if (sea[i] != Catalog.EMPTY) { n++; }
        }
        return n;
    }

    private function num(d as Dictionary, key as String, fallback as Number, min as Number, max as Number) as Number {
        return inRange(d[key] as Object?, fallback, min, max);
    }

    private function flag(v as Object?, fallback as Boolean) as Boolean {
        return v instanceof Boolean ? v : fallback;
    }

    private function inRange(v as Object?, fallback as Number, min as Number, max as Number) as Number {
        return (v instanceof Number && v >= min && v <= max) ? v : fallback;
    }
}
