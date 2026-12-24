import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

(:test)
module StorageManagerTest {
    // Deletes the save on the simulator or watch that runs the tests.
    (:test)
    function saveThenLoadRestoresEverything(logger as Logger) as Boolean {
        var s = new GameState();
        s.starCoins = 130;
        s.lastStepDate = 20261224;
        s.lastRecordedDistCm = 512300;
        s.lastRecordedCalories = 300;
        s.pendingFuelMeters = 700;
        s.overflowFuelMeters = 800;
        s.activePlanetId = 6;
        s.missionProgressMeters = 900;
        s.activeRocketSkinId = 2;
        s.activeFlameId = 3;
        s.activeHelmetId = 2;
        s.activeCrewId = 1;
        s.visitedPlanetsBitmask = 255;
        s.souvenirsBitmask = 0x800001;
        s.ownedSkinsBitmask = 5;
        s.hapticEnabled = false;
        Test.assert(StorageManager.save(s));

        var r = StorageManager.load();
        StorageManager.reset(new GameState());
        var expected = StorageManager.toDictionary(s);
        var actual = StorageManager.toDictionary(r);
        var keys = expected.keys();
        Test.assertEqual(keys.size(), 17);
        for (var i = 0; i < keys.size(); i++) {
            Test.assertEqualMessage(actual[keys[i]] as Object, expected[keys[i]] as Object, keys[i].toString());
        }
        return true;
    }

    (:test)
    function resetGivesNewGame(logger as Logger) as Boolean {
        var s = new GameState();
        s.starCoins = 99;
        s.lastStepDate = 20261224;
        s.activePlanetId = 5;
        s.hapticEnabled = false;
        StorageManager.reset(s);
        Test.assertEqual(s.starCoins, 0);
        Test.assert(s.hapticEnabled);
        s = StorageManager.load();
        Test.assertEqual(s.lastStepDate, 0);
        Test.assertEqual(s.activePlanetId, 0);
        Test.assert(s.hapticEnabled);
        return true;
    }

    (:test)
    function damagedFieldsFallBack(logger as Logger) as Boolean {
        var s = new GameState();
        StorageManager.readInto(s, {
            "starCoins" => "broken",
            "pendingFuelMeters" => -50,
            "activePlanetId" => 99,
            "souvenirsBitmask" => 9
        });
        Test.assertEqual(s.starCoins, 0);
        Test.assertEqual(s.pendingFuelMeters, 0);
        Test.assertEqual(s.activePlanetId, 0);
        Test.assertEqual(s.souvenirsBitmask, 9);
        return true;
    }
}
