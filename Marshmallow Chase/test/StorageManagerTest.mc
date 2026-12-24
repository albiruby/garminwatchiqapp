import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.Test;

(:test)
module StorageManagerTest {

    (:test)
    function ownershipBitmask(logger as Test.Logger) as Boolean {
        var mask = 1;
        mask = Ownership.add(mask, 23);
        mask = Ownership.add(mask, 23);
        Test.assert(Ownership.contains(mask, 0));
        Test.assert(Ownership.contains(mask, 23));
        Test.assert(!Ownership.contains(mask, 22));
        Test.assertEqual(Ownership.count(mask, Catalog.RUNNER_COUNT), 2);
        Test.assertEqual(Ownership.sanitize(-1, Catalog.RUNNER_COUNT), 16777215);
        Test.assertEqual(Ownership.sanitize(-1, Catalog.MONSTER_COUNT), 63);
        Test.assertEqual(Ownership.sanitize(0, Catalog.MONSTER_COUNT), 1);
        return true;
    }

    (:test)
    function emptyStorageGivesDefaults(logger as Test.Logger) as Boolean {
        var data = StorageManager.decode(null);
        Test.assertEqual(data.carrotCoins, 0);
        Test.assertEqual(data.chaseStartHour, 6);
        Test.assertEqual(data.chaseEndHour, 22);
        Test.assertEqual(data.ownedRunnersBitmask, 1);
        Test.assert(data.hapticEnabled);
        return true;
    }

    (:test)
    function roundTripKeepsEveryField(logger as Test.Logger) as Boolean {
        var data = new SaveData();
        data.carrotCoins = 1234;
        data.escapeStreak = 7;
        data.lastDateKey = "2027-01-10";
        data.lastStreakDateKey = "2027-01-09";
        data.chest50ClaimedToday = true;
        data.chest100ClaimedToday = true;
        data.activeRunnerId = 23;
        data.activeMonsterId = 5;
        data.chaseStartHour = 9;
        data.chaseEndHour = 24;
        data.ownedRunnersBitmask = 8388609;
        data.ownedMonstersBitmask = 33;
        data.hapticEnabled = false;

        // Lewat Storage asli, lalu kembalikan isi sebelumnya.
        var before = Storage.getValue(StorageManager.SAVE_KEY);
        StorageManager.save(data);
        var copy = StorageManager.load();
        if (before == null) {
            StorageManager.reset();
        } else {
            Storage.setValue(StorageManager.SAVE_KEY, before);
        }

        Test.assertEqual(copy.carrotCoins, 1234);
        Test.assertEqual(copy.escapeStreak, 7);
        Test.assertEqual(copy.lastDateKey as String, "2027-01-10");
        Test.assertEqual(copy.lastStreakDateKey as String, "2027-01-09");
        Test.assert(copy.chest50ClaimedToday);
        Test.assert(copy.chest100ClaimedToday);
        Test.assertEqual(copy.activeRunnerId, 23);
        Test.assertEqual(copy.activeMonsterId, 5);
        Test.assertEqual(copy.chaseStartHour, 9);
        Test.assertEqual(copy.chaseEndHour, 24);
        Test.assertEqual(copy.ownedRunnersBitmask, 8388609);
        Test.assertEqual(copy.ownedMonstersBitmask, 33);
        Test.assert(!copy.hapticEnabled);
        return true;
    }

    (:test)
    function corruptFieldsFallBack(logger as Test.Logger) as Boolean {
        var data = StorageManager.decode({
            "carrotCoins" => 50,
            "escapeStreak" => "tujuh",
            "lastDateKey" => "kemarin",
            "activeRunnerId" => 9,
            "activeMonsterId" => 99,
            "chaseStartHour" => 10,
            "chaseEndHour" => 10
        });
        Test.assertEqual(data.carrotCoins, 50);
        Test.assertEqual(data.escapeStreak, 0);
        Test.assert(data.lastDateKey == null);
        Test.assertEqual(data.activeRunnerId, 0);
        Test.assertEqual(data.activeMonsterId, 0);
        Test.assertEqual(data.chaseStartHour, 6);
        Test.assertEqual(data.chaseEndHour, 22);
        return true;
    }

    (:test)
    function catalogMatchesPhase0(logger as Test.Logger) as Boolean {
        var runners = 0;
        for (var id = 0; id < Catalog.RUNNER_COUNT; id++) {
            runners += Catalog.runnerPrice(id);
        }
        var monsters = 0;
        for (var id = 0; id < Catalog.MONSTER_COUNT; id++) {
            monsters += Catalog.monsterPrice(id);
        }
        Test.assertEqual(runners, 8600);
        Test.assertEqual(monsters, 3100);
        return true;
    }
}
