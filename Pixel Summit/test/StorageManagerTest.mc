import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

(:test)
function testSaveAndLoad(logger as Test.Logger) as Boolean {
    var before = Application.Storage.getValue(StorageManager.KEY);
    var state = new ClimbState();
    state.lastStepDate = 20811;
    state.lastRecordedSteps = -3;
    state.lastRecordedFloors = 7;
    state.activePeakId = 11;
    state.peakProgressMeters = 8848;
    state.claimedCampMask = 5;
    state.overflowMeters = 42;
    state.summitedPeaksBitmask = 0x7FF;
    state.summitCoins = 321;
    state.ownedGearBitmask = 0x800001;
    state.equippedGearIds = [0, -1, 23];
    state.activeAnimalId = 3;
    state.hapticEnabled = false;
    var saved = StorageManager.save(state);
    var loaded = StorageManager.load();
    if (before == null) {
        Application.Storage.deleteValue(StorageManager.KEY);
    } else {
        Application.Storage.setValue(StorageManager.KEY, before);
    }
    return TestHelp.check(logger, "saved", saved, true)
        && TestHelp.check(logger, "round trip", StorageManager.toDictionary(loaded).toString(),
            StorageManager.toDictionary(state).toString());
}

(:test)
function testDamagedSaveFallsBack(logger as Test.Logger) as Boolean {
    var state = StorageManager.fromDictionary({
        "activePeakId" => 99,
        "peakProgressMeters" => 501,
        "summitCoins" => "many",
        "ownedGearBitmask" => 1,
        "equippedGearIds" => [8, 1, 16, 5],
        "hapticEnabled" => null
    });
    var empty = StorageManager.fromDictionary(null);
    return TestHelp.check(logger, "peak", state.activePeakId, 0)
        && TestHelp.check(logger, "progress", state.peakProgressMeters, 0)
        && TestHelp.check(logger, "coins", state.summitCoins, 0)
        && TestHelp.check(logger, "slot 0", state.equippedGearIds[0], -1)
        && TestHelp.check(logger, "slot 1", state.equippedGearIds[1], -1)
        && TestHelp.check(logger, "slot 2", state.equippedGearIds[2], -1)
        && TestHelp.check(logger, "haptic", state.hapticEnabled, true)
        && TestHelp.check(logger, "no save yet", empty.lastStepDate, null);
}

(:test)
function testResetKeepsBaseline(logger as Test.Logger) as Boolean {
    var state = TestHelp.synced(6000, 4);
    state.summitCoins = 500;
    state.hapticEnabled = false;
    var fresh = StorageManager.resetProgress(state);
    return TestHelp.check(logger, "coins", fresh.summitCoins, 0)
        && TestHelp.check(logger, "haptic", fresh.hapticEnabled, false)
        && TestHelp.check(logger, "steps not paid again", TestHelp.sync(fresh, TestHelp.DAY, 6000, 4), 0);
}
