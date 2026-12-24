import Toybox.Application;
import Toybox.Lang;

//! Saves GameState as one Dictionary under one key, so closing the app in the middle
//! of a save can never leave half of the progress behind.
(:glance)
module StorageManager {
    const SCHEMA_VERSION = 1;
    const SAVE_KEY = "save";

    function load() as GameState {
        var state = new GameState();
        readInto(state, Application.Storage.getValue(SAVE_KEY));
        return state;
    }

    //! @return false when the watch storage is full
    function save(state as GameState) as Boolean {
        try {
            Application.Storage.setValue(SAVE_KEY, toDictionary(state));
            return true;
        } catch (e instanceof Lang.StorageFullException) {
            return false;
        }
    }

    //! Deletes the save and puts `state` back to a new game.
    function reset(state as GameState) as Void {
        Application.Storage.deleteValue(SAVE_KEY);
        readInto(state, null);
    }

    function toDictionary(s as GameState) as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType> {
        return {
            "schemaVersion" => SCHEMA_VERSION,
            "starCoins" => s.starCoins,
            "lastStepDate" => s.lastStepDate,
            "lastRecordedDistCm" => s.lastRecordedDistCm,
            "lastRecordedCalories" => s.lastRecordedCalories,
            "pendingFuelMeters" => s.pendingFuelMeters,
            "overflowFuelMeters" => s.overflowFuelMeters,
            "activePlanetId" => s.activePlanetId,
            "missionProgressMeters" => s.missionProgressMeters,
            "activeRocketSkinId" => s.activeRocketSkinId,
            "activeFlameId" => s.activeFlameId,
            "activeHelmetId" => s.activeHelmetId,
            "activeCrewId" => s.activeCrewId,
            "visitedPlanetsBitmask" => s.visitedPlanetsBitmask,
            "souvenirsBitmask" => s.souvenirsBitmask,
            "ownedSkinsBitmask" => s.ownedSkinsBitmask,
            "hapticEnabled" => s.hapticEnabled
        };
    }

    //! Missing or damaged fields fall back to a new game's value; the rest still loads.
    function readInto(s as GameState, raw as Object?) as Void {
        var d = (raw instanceof Dictionary) ? raw as Dictionary : {} as Dictionary;
        s.starCoins = readNumber(d, "starCoins");
        s.lastStepDate = readNumber(d, "lastStepDate");
        s.lastRecordedDistCm = readNumber(d, "lastRecordedDistCm");
        s.lastRecordedCalories = readNumber(d, "lastRecordedCalories");
        s.pendingFuelMeters = readNumber(d, "pendingFuelMeters");
        s.overflowFuelMeters = readNumber(d, "overflowFuelMeters");
        s.activePlanetId = readNumber(d, "activePlanetId");
        if (s.activePlanetId >= MissionLogic.PLANET_COUNT) {
            s.activePlanetId = 0;
        }
        s.missionProgressMeters = readNumber(d, "missionProgressMeters");
        s.activeRocketSkinId = readNumber(d, "activeRocketSkinId");
        s.activeFlameId = readNumber(d, "activeFlameId");
        s.activeHelmetId = readNumber(d, "activeHelmetId");
        s.activeCrewId = readNumber(d, "activeCrewId");
        s.visitedPlanetsBitmask = readNumber(d, "visitedPlanetsBitmask");
        s.souvenirsBitmask = readNumber(d, "souvenirsBitmask");
        s.ownedSkinsBitmask = readNumber(d, "ownedSkinsBitmask");
        var haptic = d["hapticEnabled"];
        s.hapticEnabled = (haptic instanceof Boolean) ? haptic : true;
    }

    function readNumber(d as Dictionary, key as String) as Number {
        var value = d[key];
        return (value instanceof Number && value >= 0) ? value : 0;
    }
}
