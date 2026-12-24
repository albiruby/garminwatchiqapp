import Toybox.Application;
import Toybox.Lang;

//! Loads and saves ClimbState. The whole state is one Storage value, so a
//! save can never leave coins, flags and progress out of step.
(:glance)
module StorageManager {
    const SCHEMA_VERSION = 1;
    const KEY = "state";

    function load() as ClimbState {
        return fromDictionary(Application.Storage.getValue(KEY));
    }

    //! Returns false when the watch refused the write (storage full).
    function save(state as ClimbState) as Boolean {
        try {
            Application.Storage.setValue(KEY, toDictionary(state));
            return true;
        } catch (e) {
            return false;
        }
    }

    //! "Reset Save": clears the game but keeps the haptic setting and the
    //! motion baseline, so today's steps are not paid out a second time.
    function resetProgress(state as ClimbState) as ClimbState {
        var fresh = new ClimbState();
        fresh.lastStepDate = state.lastStepDate;
        fresh.lastRecordedSteps = state.lastRecordedSteps;
        fresh.lastRecordedFloors = state.lastRecordedFloors;
        fresh.hapticEnabled = state.hapticEnabled;
        return fresh;
    }

    function toDictionary(state as ClimbState) as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType> {
        return {
            "schemaVersion" => SCHEMA_VERSION,
            "lastStepDate" => state.lastStepDate,
            "lastRecordedSteps" => state.lastRecordedSteps,
            "lastRecordedFloors" => state.lastRecordedFloors,
            "activePeakId" => state.activePeakId,
            "peakProgressMeters" => state.peakProgressMeters,
            "claimedCampMask" => state.claimedCampMask,
            "overflowMeters" => state.overflowMeters,
            "summitedPeaksBitmask" => state.summitedPeaksBitmask,
            "summitCoins" => state.summitCoins,
            "ownedGearBitmask" => state.ownedGearBitmask,
            "equippedGearIds" => state.equippedGearIds,
            "activeAnimalId" => state.activeAnimalId,
            "hapticEnabled" => state.hapticEnabled
        };
    }

    //! Any missing or out-of-range field falls back to its default, so a
    //! damaged save never crashes the app.
    function fromDictionary(raw as Application.Storage.ValueType) as ClimbState {
        var state = new ClimbState();
        if (!(raw instanceof Dictionary)) {
            return state;
        }
        var max = 0x7FFFFFFF;

        var day = raw["lastStepDate"];
        if (day instanceof Number) {
            state.lastStepDate = day;
        }
        state.lastRecordedSteps = numberIn(raw["lastRecordedSteps"], -3, max, 0);
        state.lastRecordedFloors = numberIn(raw["lastRecordedFloors"], 0, max, 0);

        state.activePeakId = numberIn(raw["activePeakId"], 0, PeakCatalog.COUNT - 1, 0);
        state.peakProgressMeters = numberIn(raw["peakProgressMeters"], 0,
            PeakCatalog.targetMeters(state.activePeakId), 0);
        state.claimedCampMask = numberIn(raw["claimedCampMask"], 0, 7, 0);
        state.overflowMeters = numberIn(raw["overflowMeters"], 0, max, 0);
        state.summitedPeaksBitmask = numberIn(raw["summitedPeaksBitmask"], 0,
            (1 << PeakCatalog.COUNT) - 1, 0);

        state.summitCoins = numberIn(raw["summitCoins"], 0, max, 0);
        state.ownedGearBitmask = numberIn(raw["ownedGearBitmask"], 0,
            (1 << GearCatalog.COUNT) - 1, 0);
        state.activeAnimalId = numberIn(raw["activeAnimalId"], 0, AnimalCatalog.COUNT - 1, 0);

        var equipped = raw["equippedGearIds"];
        if (equipped instanceof Array) {
            for (var slot = 0; slot < GearCatalog.SLOT_COUNT && slot < equipped.size(); slot++) {
                var gearId = numberIn(equipped[slot], 0, GearCatalog.COUNT - 1, -1);
                if (gearId >= 0 && GearCatalog.slotOf(gearId) == slot
                        && ClimbEconomy.ownsGear(state, gearId)) {
                    state.equippedGearIds[slot] = gearId;
                }
            }
        }

        var haptic = raw["hapticEnabled"];
        if (haptic instanceof Boolean) {
            state.hapticEnabled = haptic;
        }
        return state;
    }

    function numberIn(value as Object?, min as Number, max as Number, fallback as Number) as Number {
        if (value instanceof Number && value >= min && value <= max) {
            return value;
        }
        return fallback;
    }
}
