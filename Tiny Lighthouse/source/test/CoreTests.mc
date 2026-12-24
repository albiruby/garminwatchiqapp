import Toybox.Lang;
import Toybox.Test;

(:test)
module CoreTests {
    const DAY = 20261224;

    function fresh() as HarborState {
        return new HarborState(null);
    }

    function eq(actual as Object?, expected as Object?) as Void {
        Test.assertEqualMessage(actual as Object, expected as Object, "got " + actual + ", expected " + expected);
    }

    (:test) function br001_500StepsBringOneVisitor(logger as Test.Logger) as Boolean {
        var s = fresh();
        HarborSpawnEngine.sync(s, 1000, DAY);
        s = new HarborState({"lastStepDate" => DAY, "lastRecordedSteps" => 1000});
        Test.assert(HarborSpawnEngine.sync(s, 1500, DAY));
        eq(s.visitorCount(), 1);
        eq(s.shells, 5);
        return true;
    }

    (:test) function br001_capsAtThreeAndDropsTheRest(logger as Test.Logger) as Boolean {
        var s = fresh();
        HarborSpawnEngine.sync(s, 10250, DAY);
        eq(s.visitorCount(), 3);
        eq(s.shells, 102);
        eq(s.carrySteps, 250);
        eq(s.carryShellSteps, 50);
        HarborSpawnEngine.claim(s, 0);
        HarborSpawnEngine.sync(s, 10250, DAY);
        eq(s.visitorCount(), 2); // the overflow did not queue up
        return true;
    }

    (:test) function br001_carryAddsUpAcrossSyncs(logger as Test.Logger) as Boolean {
        var s = fresh();
        for (var steps = 60; steps <= 480; steps += 60) { HarborSpawnEngine.sync(s, steps, DAY); }
        eq(s.visitorCount(), 0);
        eq(s.shells, 4);
        HarborSpawnEngine.sync(s, 500, DAY);
        eq(s.visitorCount(), 1);
        eq(s.shells, 5);
        eq(s.carrySteps, 0);
        return true;
    }

    (:test) function br001_midnightReset(logger as Test.Logger) as Boolean {
        var s = new HarborState({"lastStepDate" => DAY, "lastRecordedSteps" => 9000, "carrySteps" => 300, "carryShellSteps" => 40});
        HarborSpawnEngine.sync(s, 260, DAY + 1);
        eq(s.shells, 3);          // 40 + 260
        eq(s.visitorCount(), 1);  // 300 + 260
        eq(s.carrySteps, 60);
        eq(s.lastSteps, 260);
        return true;
    }

    (:test) function br001_nullAndShrinkingCounterAreSafe(logger as Test.Logger) as Boolean {
        var s = new HarborState({"lastStepDate" => DAY, "lastRecordedSteps" => 5000, "seaShells" => 7});
        Test.assert(!HarborSpawnEngine.sync(s, null, DAY + 1));
        eq(s.stepDate, DAY);
        Test.assert(!HarborSpawnEngine.sync(s, 100, DAY));
        eq(s.shells, 7);
        eq(s.lastSteps, 5000); // a glitch cannot pay the same steps twice
        HarborSpawnEngine.sync(s, 5100, DAY);
        eq(s.shells, 8);
        return true;
    }

    (:test) function br003_newEntriesWeighThreeTimes(logger as Test.Logger) as Boolean {
        var s = fresh();
        Catalog.setLogged(s.log, 0);
        // Pool of 12 with one known entry: 1 + 11 x 3 = 34 tickets.
        var hits = 0;
        var other = 0;
        for (var roll = 0; roll < 34; roll++) {
            var id = HarborSpawnEngine.pick(s, roll);
            if (id == 0) { hits++; }
            if (id == 1) { other++; }
        }
        eq(hits, 1);
        eq(other, 3);
        return true;
    }

    (:test) function br003_duplicatePaysFifteen(logger as Test.Logger) as Boolean {
        var s = new HarborState({"activeSeaVisitors" => [3, 3, -1]});
        Test.assert(HarborSpawnEngine.claim(s, 0));
        eq(s.shells, 30);
        Test.assert(!HarborSpawnEngine.claim(s, 1));
        eq(s.shells, 45);
        eq(s.visitorCount(), 0);
        eq(s.logged(), 1);
        return true;
    }

    (:test) function br004_lampsSplitFortyEightEvenly(logger as Test.Logger) as Boolean {
        var count = [0, 0, 0, 0] as Array<Number>;
        for (var id = 0; id < Catalog.ENTRY_COUNT; id++) { count[Catalog.lampOf(id)]++; }
        for (var i = 0; i < 4; i++) { eq(count[i], 12); }
        return true;
    }

    (:test) function br004_visitorsMatchTheLampWithoutRepeats(logger as Test.Logger) as Boolean {
        var s = new HarborState({"unlockedLampsBitmask" => 15, "activeLampId" => 3});
        for (var n = 0; n < 40; n++) {
            HarborSpawnEngine.spawn(s, 3);
            for (var i = 0; i < 3; i++) {
                eq(Catalog.lampOf(s.sea[i]), 3);
                Test.assert(s.sea[i] != s.sea[(i + 1) % 3]);
            }
            for (var i = 0; i < 3; i++) { HarborSpawnEngine.claim(s, i); }
        }
        eq(s.logged(), 12);
        return true;
    }

    (:test) function log_all48BitsRoundTrip(logger as Test.Logger) as Boolean {
        var s = fresh();
        for (var id = 0; id < Catalog.ENTRY_COUNT; id++) {
            Test.assert(!Catalog.isLogged(s.log, id));
            Catalog.setLogged(s.log, id);
            eq(s.logged(), id + 1);
            s = new HarborState(s.toDictionary() as Dictionary);
        }
        eq(Catalog.countLogged(s.log, Catalog.tabStart(2), Catalog.tabStart(3)), 12);
        return true;
    }

    (:test) function claim_onlyInsideTheLight(logger as Test.Logger) as Boolean {
        var s = new HarborState({"activeSeaVisitors" => [1, 2, -1]});
        eq(HarborSpawnEngine.litSlot(s, 27), 0);
        eq(HarborSpawnEngine.litSlot(s, 30), 0);
        eq(HarborSpawnEngine.litSlot(s, 31), -1);
        eq(HarborSpawnEngine.litSlot(s, 0), 1);
        eq(HarborSpawnEngine.litSlot(s, 35), -1);
        eq(HarborSpawnEngine.litSlot(s, 15), -1); // empty berth
        return true;
    }

    (:test) function shop_buySwitchAndRefuse(logger as Test.Logger) as Boolean {
        var s = new HarborState({"seaShells" => 420});
        eq(KeeperShop.choose(s, 1), KeeperShop.BOUGHT);
        eq(s.shells, 120);
        eq(s.lamp, 1);
        eq(KeeperShop.choose(s, 2), KeeperShop.TOO_POOR);
        eq(s.shells, 120);
        eq(KeeperShop.choose(s, 0), KeeperShop.SWITCHED);
        eq(s.lamp, 0);
        eq(KeeperShop.choose(s, 4), KeeperShop.BOUGHT);
        Test.assert(KeeperShop.isActive(s, 4));
        KeeperShop.choose(s, 4);
        Test.assert(!KeeperShop.isActive(s, 4) && KeeperShop.isOwned(s, 4));
        eq(s.shells, 0);
        return true;
    }

    (:test) function save_damagedFieldsFallBack(logger as Test.Logger) as Boolean {
        var s = new HarborState({"seaShells" => "x", "activeLampId" => 3, "activeSeaVisitors" => [99, 5],
            "harborLogBitmask" => [1], "carrySteps" => -4, "hapticEnabled" => false});
        eq(s.shells, 0);
        eq(s.lamp, 0); // lamp 3 is not unlocked
        eq(s.sea[0], -1);
        eq(s.sea[1], 5);
        eq(s.logged(), 0);
        eq(s.carrySteps, 0);
        Test.assert(!s.haptic);
        return true;
    }

    (:test) function save_survivesStorage(logger as Test.Logger) as Boolean {
        var before = StorageManager.load();
        var s = new HarborState({"seaShells" => 321, "activeSeaVisitors" => [47, -1, 12], "harborLogBitmask" => [5, 9]});
        Test.assert(StorageManager.save(s));
        var t = StorageManager.load();
        StorageManager.save(before);
        eq(t.shells, 321);
        eq(t.sea[0], 47);
        eq(t.sea[2], 12);
        eq(t.logged(), 4);
        return true;
    }
}
