import Toybox.Lang;
import Toybox.Test;

(:test)
module DailyChestEngineTest {

    const GOAL = 8000;
    const NO_DROP = 99;

    function openOn(data as SaveData, key as String, steps as Number, hits as Array<String>) as Void {
        DailyChestEngine.sync(data, key, steps, GOAL, hits);
    }

    function claim(data as SaveData, chest as ChestType, steps as Number) as ChestReward? {
        return DailyChestEngine.claim(data, chest, steps, GOAL, NO_DROP, 0, 0);
    }

    (:test)
    function dayNumbersAreConsecutive(logger as Test.Logger) as Boolean {
        var pairs = [
            ["2026-12-31", "2027-01-01"],
            ["2027-02-28", "2027-03-01"],
            ["2028-02-28", "2028-02-29"],
            ["2028-02-29", "2028-03-01"],
            ["2027-07-31", "2027-08-01"]
        ] as Array<Array<String> >;
        for (var i = 0; i < pairs.size(); i++) {
            var a = DateKey.toDayNumber(pairs[i][0]) as Number;
            var b = DateKey.toDayNumber(pairs[i][1]) as Number;
            Test.assertEqual(b - a, 1);
        }
        Test.assert(DateKey.toDayNumber("rusak") == null);
        Test.assert(DateKey.toDayNumber("2027-13-01") == null);
        Test.assertEqual(DateKey.format(2027, 3, 5), "2027-03-05");
        return true;
    }

    (:test)
    function chestThresholds(logger as Test.Logger) as Boolean {
        var data = new SaveData();
        Test.assert(DailyChestEngine.claimable(data, 3999, GOAL) == null);
        Test.assert(DailyChestEngine.claimable(data, 4000, GOAL) == CHEST_50);
        Test.assert(DailyChestEngine.claimable(data, 3500, 7001) == null);
        Test.assert(DailyChestEngine.claimable(data, 3501, 7001) == CHEST_50);
        Test.assert(claim(data, CHEST_100, 7999) == null);
        Test.assertEqual(data.carrotCoins, 0);
        return true;
    }

    // Release blocker: peti tidak boleh diklaim dua kali
    (:test)
    function chestsPayOncePerDay(logger as Test.Logger) as Boolean {
        var data = new SaveData();
        openOn(data, "2027-01-10", 9000, []);
        Test.assert(claim(data, CHEST_50, 9000) != null);
        Test.assertEqual(data.carrotCoins, 30);
        Test.assert(DailyChestEngine.claimable(data, 9000, GOAL) == CHEST_100);
        Test.assert(claim(data, CHEST_100, 9000) != null);
        Test.assertEqual(data.carrotCoins, 100);

        openOn(data, "2027-01-10", 12000, []);
        Test.assert(claim(data, CHEST_50, 12000) == null);
        Test.assert(claim(data, CHEST_100, 12000) == null);
        Test.assert(DailyChestEngine.claimable(data, 12000, GOAL) == null);
        Test.assertEqual(data.carrotCoins, 100);

        openOn(data, "2027-01-11", 0, ["2027-01-10"]);
        Test.assert(DailyChestEngine.claimable(data, 4000, GOAL) == CHEST_50);
        return true;
    }

    // Klaim tetap tercatat setelah aplikasi ditutup dan dibuka lagi
    (:test)
    function claimSurvivesReload(logger as Test.Logger) as Boolean {
        var data = new SaveData();
        openOn(data, "2027-01-10", 9000, []);
        claim(data, CHEST_100, 9000);
        var reloaded = StorageManager.decode(StorageManager.encode(data));
        openOn(reloaded, "2027-01-10", 9500, []);
        Test.assert(claim(reloaded, CHEST_100, 9500) == null);
        Test.assertEqual(reloaded.carrotCoins, 70);
        Test.assertEqual(reloaded.escapeStreak, 1);
        return true;
    }

    // Memajukan lalu memundurkan jam tidak membuka peti lagi, dan tidak mengunci peti besok
    (:test)
    function clockChangesDoNotReopenChests(logger as Test.Logger) as Boolean {
        var data = new SaveData();
        openOn(data, "2027-01-10", 9000, []);
        claim(data, CHEST_100, 9000);

        openOn(data, "2027-01-09", 9000, []);
        Test.assert(claim(data, CHEST_100, 9000) == null);
        openOn(data, "2027-01-10", 9000, []);
        Test.assert(claim(data, CHEST_100, 9000) == null);

        openOn(data, "2030-01-01", 9000, []);
        Test.assert(claim(data, CHEST_100, 9000) != null);
        openOn(data, "2027-01-10", 9000, []);
        Test.assert(claim(data, CHEST_100, 9000) == null);
        openOn(data, "2027-01-11", 9000, []);
        Test.assert(claim(data, CHEST_100, 9000) != null);
        return true;
    }

    (:test)
    function streakCountsEachDayOnce(logger as Test.Logger) as Boolean {
        var data = new SaveData();
        openOn(data, "2027-01-10", 100, ["2027-01-08", "2027-01-09"]);
        Test.assertEqual(data.escapeStreak, 0);
        openOn(data, "2027-01-10", 8000, []);
        openOn(data, "2027-01-10", 9000, []);
        Test.assertEqual(data.escapeStreak, 1);
        openOn(data, "2027-01-11", 0, ["2027-01-10"]);
        Test.assertEqual(data.escapeStreak, 1);
        openOn(data, "2027-01-11", 8000, ["2027-01-10"]);
        Test.assertEqual(data.escapeStreak, 2);
        openOn(data, "2027-01-11", 9000, ["2027-01-10"]);
        Test.assertEqual(data.escapeStreak, 2);
        return true;
    }

    // Target tercapai tanpa membuka aplikasi tetap dihitung dari riwayat
    (:test)
    function streakIsRecoveredFromHistory(logger as Test.Logger) as Boolean {
        var data = new SaveData();
        openOn(data, "2027-01-10", 100, []);
        openOn(data, "2027-01-13", 0, ["2027-01-09", "2027-01-10", "2027-01-11", "2027-01-12"]);
        Test.assertEqual(data.escapeStreak, 3);
        openOn(data, "2027-01-13", 8000, []);
        Test.assertEqual(data.escapeStreak, 4);
        return true;
    }

    (:test)
    function missedDayRestartsStreakOnly(logger as Test.Logger) as Boolean {
        var data = new SaveData();
        openOn(data, "2027-01-10", 8000, []);
        claim(data, CHEST_100, 8000);
        data.ownedRunnersBitmask = 5;
        openOn(data, "2027-01-12", 0, ["2027-01-10"]);
        Test.assertEqual(data.escapeStreak, 0);
        Test.assertEqual(data.carrotCoins, 70);
        Test.assertEqual(data.ownedRunnersBitmask, 5);
        openOn(data, "2027-01-12", 8000, []);
        Test.assertEqual(data.escapeStreak, 1);
        return true;
    }

    (:test)
    function dropsRespectChance(logger as Test.Logger) as Boolean {
        var data = new SaveData();
        var reward = DailyChestEngine.claim(data, CHEST_100, GOAL, GOAL, 15, 0, 0) as ChestReward;
        Test.assert(reward.runnerId == null);
        Test.assertEqual(data.ownedRunnersBitmask, 1);

        data.chest100ClaimedToday = false;
        reward = DailyChestEngine.claim(data, CHEST_100, GOAL, GOAL, 14, 0, 0) as ChestReward;
        Test.assertEqual(reward.runnerId as Number, 1);
        Test.assert(Ownership.contains(data.ownedRunnersBitmask, 1));
        return true;
    }

    // Undian tidak pernah memberi duplikat, dan berhenti saat koleksi lengkap
    (:test)
    function dropsNeverDuplicate(logger as Test.Logger) as Boolean {
        var mask = 1;
        for (var i = 0; i < Catalog.RUNNER_COUNT - 1; i++) {
            var id = DailyChestEngine.pickRunner(mask, (i * 37) % 100, i * 13) as Number;
            Test.assert(!Ownership.contains(mask, id));
            mask = Ownership.add(mask, id);
        }
        Test.assertEqual(Ownership.count(mask, Catalog.RUNNER_COUNT), 24);
        Test.assert(DailyChestEngine.pickRunner(mask, 0, 0) == null);
        return true;
    }

    (:test)
    function tierRollsMatchTable(logger as Test.Logger) as Boolean {
        Test.assertEqual(Catalog.runnerTier(DailyChestEngine.pickRunner(1, 69, 0) as Number), Catalog.TIER_COMMON);
        Test.assertEqual(Catalog.runnerTier(DailyChestEngine.pickRunner(1, 70, 0) as Number), Catalog.TIER_RARE);
        Test.assertEqual(Catalog.runnerTier(DailyChestEngine.pickRunner(1, 95, 0) as Number), Catalog.TIER_EPIC);
        return true;
    }
}
