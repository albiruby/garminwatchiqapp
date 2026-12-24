import Toybox.Application;
import Toybox.Lang;

//! Shape accepted by Application.Storage.
typedef SaveDictionary as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>;

//! Everything that is persisted (DR-001..DR-005).
class SaveData {
    static const SCHEMA_VERSION = 1;

    var stardust as Number = 0;
    var lastStepDate as Number = 0;
    var lastRecordedSteps as Number = 0;
    var carrySteps as Number = 0;

    var maxLensLevel as Number = 1;
    var activeLensLevel as Number = 1;
    var currentSector as Number = 0;
    var radarCharges as Number = 0;
    //! Object id per sector, 0 = empty sky.
    var sectorObjectIds as Array<Number> = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] as Array<Number>;
    var skyDate as Number = 0;
    var skyCount as Number = 0;
    var snapsInSky as Number = 0;

    var atlasBitmask as Array<Number> = [0, 0] as Array<Number>;
    var pinnedObjectId as Number = 0;
    var lastObjectId as Number = 0;
    var bonusDate as Number = 0;
    var bonusCount as Number = 0;
    var masterSeen as Boolean = false;

    var hapticEnabled as Boolean = true;

    function initialize() {
    }

    function toDictionary() as SaveDictionary {
        return {
            "schemaVersion" => SCHEMA_VERSION,
            "stardust" => stardust,
            "lastStepDate" => lastStepDate,
            "lastRecordedSteps" => lastRecordedSteps,
            "carrySteps" => carrySteps,
            "maxLensLevel" => maxLensLevel,
            "activeLensLevel" => activeLensLevel,
            "currentSector" => currentSector,
            "radarCharges" => radarCharges,
            "sectorObjectIds" => sectorObjectIds as Array<Application.Storage.ValueType>,
            "skyDate" => skyDate,
            "skyCount" => skyCount,
            "snapsInSky" => snapsInSky,
            "atlasBitmask" => atlasBitmask as Array<Application.Storage.ValueType>,
            "pinnedObjectId" => pinnedObjectId,
            "lastObjectId" => lastObjectId,
            "bonusDate" => bonusDate,
            "bonusCount" => bonusCount,
            "masterSeen" => masterSeen,
            "hapticEnabled" => hapticEnabled
        } as SaveDictionary;
    }

    //! Rebuild from storage. Missing or damaged fields fall back to safe values.
    static function fromDictionary(raw as SaveDictionary) as SaveData {
        var s = new SaveData();
        var big = 0x7FFFFFFF;
        s.stardust = number(raw, "stardust", 0, 0, big);
        s.lastStepDate = number(raw, "lastStepDate", 0, 0, big);
        s.lastRecordedSteps = number(raw, "lastRecordedSteps", 0, 0, big);
        s.carrySteps = number(raw, "carrySteps", 0, 0, StepEconomy.STEPS_PER_STARDUST - 1);
        s.maxLensLevel = number(raw, "maxLensLevel", 1, 1, 4);
        s.activeLensLevel = number(raw, "activeLensLevel", 1, 1, s.maxLensLevel);
        s.currentSector = number(raw, "currentSector", 0, 0, SkySectorEngine.SECTORS - 1);
        s.radarCharges = number(raw, "radarCharges", 0, 0, big);
        s.skyDate = number(raw, "skyDate", 0, 0, big);
        s.skyCount = number(raw, "skyCount", 0, 0, big);
        s.snapsInSky = number(raw, "snapsInSky", 0, 0, SkySectorEngine.SNAPS_PER_SKY);
        s.pinnedObjectId = number(raw, "pinnedObjectId", 0, 0, Atlas.TOTAL);
        s.lastObjectId = number(raw, "lastObjectId", 0, 0, Atlas.TOTAL);
        s.bonusDate = number(raw, "bonusDate", 0, 0, big);
        s.bonusCount = number(raw, "bonusCount", 0, 0, StepEconomy.DUPLICATE_BONUS_PER_DAY);
        s.masterSeen = flag(raw, "masterSeen", false);
        s.hapticEnabled = flag(raw, "hapticEnabled", true);

        var mask = raw["atlasBitmask"];
        if (mask instanceof Array && mask.size() == 2 && mask[0] instanceof Number && mask[1] instanceof Number) {
            s.atlasBitmask = [mask[0] as Number, mask[1] as Number] as Array<Number>;
        }
        var ids = raw["sectorObjectIds"];
        var valid = ids instanceof Array && ids.size() == SkySectorEngine.SECTORS;
        if (valid) {
            for (var i = 0; i < SkySectorEngine.SECTORS; i++) {
                var id = (ids as Array)[i];
                if (id instanceof Number && id > 0 && id <= Atlas.TOTAL && Atlas.layerOf(id) == s.activeLensLevel) {
                    s.sectorObjectIds[i] = id;
                } else if (!(id instanceof Number) || id != 0) {
                    valid = false;
                }
            }
        }
        if (!valid) {
            s.skyDate = 0; // forces a fresh sky
        }
        return s;
    }

    private static function number(raw as SaveDictionary, key as String, fallback as Number, lo as Number, hi as Number) as Number {
        var v = raw[key];
        if (!(v instanceof Number)) {
            return fallback;
        }
        return v < lo ? lo : (v > hi ? hi : v);
    }

    private static function flag(raw as SaveDictionary, key as String, fallback as Boolean) as Boolean {
        var v = raw[key];
        return v instanceof Boolean ? v : fallback;
    }
}
