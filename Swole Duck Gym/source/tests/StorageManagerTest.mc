import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

(:test)
function storageRoundTrip(logger as Logger) as Boolean {
    var store = new StorageManager();
    store.quackCoins = 123;
    store.cardioXp = 11;
    store.powerXp = 22;
    store.agilityXp = 33;
    store.lastWorkoutEpoch = TestHelpers.NOW;
    store.lastAnimationType = Category.CARDIO;
    store.lastStepDate = 20811;
    store.lastRecordedSteps = 4321;
    store.balancedWeekKey = 20810;
    store.weeklyCategoriesMask = 5;
    store.hapticEnabled = false;
    store.equippedCostumeIds = [0, 9, 23] as Array<Number>;
    store.addMedal(0);
    store.addMedal(11);
    store.addCostume(0);
    store.addCostume(23);
    Test.assert(store.save());

    var loaded = new StorageManager();
    loaded.load();
    Test.assertEqual(loaded.quackCoins, 123);
    Test.assertEqual(loaded.cardioXp, 11);
    Test.assertEqual(loaded.powerXp, 22);
    Test.assertEqual(loaded.agilityXp, 33);
    Test.assertEqual(loaded.lastWorkoutEpoch, TestHelpers.NOW);
    Test.assertEqual(loaded.lastAnimationType, Category.CARDIO);
    Test.assertEqual(loaded.lastStepDate, 20811);
    Test.assertEqual(loaded.lastRecordedSteps, 4321);
    Test.assertEqual(loaded.balancedWeekKey, 20810);
    Test.assertEqual(loaded.weeklyCategoriesMask, 5);
    Test.assert(!loaded.hapticEnabled);
    Test.assertEqual(loaded.equippedCostumeIds[0], 0);
    Test.assertEqual(loaded.equippedCostumeIds[1], 9);
    Test.assertEqual(loaded.equippedCostumeIds[2], 23);
    Test.assert(loaded.hasMedal(0) && loaded.hasMedal(11) && !loaded.hasMedal(1));
    Test.assert(loaded.ownsCostume(0) && loaded.ownsCostume(23) && !loaded.ownsCostume(22));
    loaded.reset();
    return true;
}

(:test)
function loadWithoutSaveUsesDefaults(logger as Logger) as Boolean {
    var store = new StorageManager();
    store.quackCoins = 99;
    store.addMedal(3);
    store.reset();
    store.load();
    Test.assertEqual(store.quackCoins, 0);
    Test.assertEqual(store.medalsBitmask, 0);
    Test.assertEqual(store.lastWorkoutEpoch, 0);
    Test.assertEqual(store.equippedCostumeIds[0], StorageManager.NO_COSTUME);
    Test.assert(store.hapticEnabled);
    return true;
}

(:test)
function corruptSaveDoesNotCrash(logger as Logger) as Boolean {
    var store = new StorageManager();
    Application.Storage.setValue(StorageManager.STORAGE_KEY, "rusak");
    store.load();
    Test.assertEqual(store.quackCoins, 0);

    Application.Storage.setValue(StorageManager.STORAGE_KEY, {
        "quackCoins" => "banyak",
        "cardioXp" => -5,
        "powerXp" => 7,
        "lastAnimationType" => 42,
        "equippedCostumeIds" => [1]
    });
    store.load();
    Test.assertEqual(store.quackCoins, 0);
    Test.assertEqual(store.cardioXp, 0);
    Test.assertEqual(store.powerXp, 7);
    Test.assertEqual(store.lastAnimationType, Category.NONE);
    Test.assertEqual(store.equippedCostumeIds.size(), 3);
    store.reset();
    return true;
}
