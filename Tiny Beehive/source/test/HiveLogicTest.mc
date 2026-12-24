import Toybox.Lang;
import Toybox.Test;

//! FR-003, FR-004, BR-003, BR-004: harvest, collections and shop.

(:test)
function testHarvestTakesOnlyFullCells(logger as Logger) as Boolean {
    var s = new GameState();
    s.cellProgress = [100, 40, 100, 0, 99, 100] as Array<Number>;
    var r = HiveLogic.harvest(s);
    Test.assertEqual(r.cells, 3);
    Test.assertEqual(s.cellProgress[0], 0);
    Test.assertEqual(s.cellProgress[1], 40);
    Test.assertEqual(s.cellProgress[4], 99);
    Test.assertEqual(s.honeyDrops, r.drops);
    Test.assertEqual(r.drops, r.newHoney.size() * 20 + (3 - r.newHoney.size()) * 10);
    return r.newHoney.size() > 0 && s.honeyCount() == r.newHoney.size();
}

//! Every roll value once: new honey must own 3 values, known honey 1.
(:test)
function testNewHoneyWeighsThreeTimes(logger as Logger) as Boolean {
    var s = new GameState();
    s.addHoney(9);
    s.addHoney(13);
    s.addHoney(17);
    var hits = [0, 0, 0, 0, 0, 0, 0, 0, 0] as Array<Number>;
    var weight = HiveLogic.honeyWeight(s, 1);
    Test.assertEqual(weight, 6 * 3 + 3);
    for (var roll = 0; roll < weight; roll++) {
        hits[HiveLogic.pickHoney(s, 1, roll) - 9] += 1;
    }
    for (var i = 0; i < 9; i++) {
        Test.assertEqual(hits[i], s.hasHoney(9 + i) ? 1 : 3);
    }
    return true;
}

(:test)
function testEveryHoneyIsReachable(logger as Logger) as Boolean {
    var s = new GameState();
    var cells = 0;
    for (var garden = 0; garden < GameState.GARDEN_COUNT; garden++) {
        s.activeGardenId = garden;
        while (s.countRange(true, garden * 9, garden * 9 + 9) < 9 && cells < 5000) {
            s.cellProgress[0] = 100;
            var r = HiveLogic.harvest(s);
            for (var i = 0; i < r.newHoney.size(); i++) {
                Test.assertEqual(r.newHoney[i] / 9, garden);
            }
            cells++;
        }
    }
    logger.debug("cells for 36 honeys: " + cells);
    return s.honeyCount() == GameState.HONEY_COUNT;
}

(:test)
function testBitmasksHoldEveryId(logger as Logger) as Boolean {
    var s = new GameState();
    for (var i = 0; i < GameState.HONEY_COUNT; i++) {
        Test.assert(!s.hasHoney(i));
        s.addHoney(i);
        s.addHoney(i);
        Test.assertEqual(s.honeyCount(), i + 1);
    }
    for (var i = 1; i < GameState.BEE_COUNT; i++) {
        Test.assert(!s.hasBee(i));
        s.addBee(i);
        Test.assertEqual(s.beeCount(), i + 1);
    }
    return s.isComplete();
}

(:test)
function testHatchIsAlwaysNewAndPaid(logger as Logger) as Boolean {
    var s = new GameState();
    Test.assertEqual(HiveLogic.hatch(s), -1);
    s.honeyDrops = 5 * 40 + 7;
    for (var i = 0; i < 5; i++) {
        var before = s.beeCount();
        var id = HiveLogic.hatch(s);
        Test.assert(id >= 1 && id < 6);
        Test.assertEqual(s.beeCount(), before + 1);
    }
    Test.assertEqual(s.honeyDrops, 7);
    Test.assertEqual(HiveLogic.beesLeft(s, 0), 0);
    s.honeyDrops = 1000;
    Test.assertEqual(HiveLogic.hatch(s), -1);
    return s.honeyDrops == 1000 && s.activeBeeIds.size() == 3;
}

(:test)
function testFlyingBeesStayBetweenOneAndThree(logger as Logger) as Boolean {
    var s = new GameState();
    s.beeBitmask = 0x1F;
    Test.assert(!HiveLogic.toggleBee(s, 0));
    Test.assert(!HiveLogic.toggleBee(s, 9));
    Test.assert(HiveLogic.toggleBee(s, 1));
    Test.assert(HiveLogic.toggleBee(s, 2));
    Test.assert(HiveLogic.toggleBee(s, 3));
    Test.assertEqual(s.activeBeeIds.size(), 3);
    Test.assert(s.activeBeeIds.indexOf(0) < 0);
    Test.assert(HiveLogic.toggleBee(s, 2));
    return s.activeBeeIds.size() == 2;
}

(:test)
function testGardenAndUpgradeCosts(logger as Logger) as Boolean {
    var s = new GameState();
    s.honeyDrops = 149;
    Test.assert(!HiveLogic.enterGarden(s, 1));
    Test.assertEqual(s.activeGardenId, 0);
    s.honeyDrops = 150;
    Test.assert(HiveLogic.enterGarden(s, 1));
    Test.assertEqual(s.honeyDrops, 0);
    Test.assert(HiveLogic.enterGarden(s, 0));
    Test.assert(HiveLogic.enterGarden(s, 1));
    s.honeyDrops = 750;
    for (var i = 0; i < GameState.MAX_UPGRADE; i++) {
        Test.assert(HiveLogic.upgrade(s));
    }
    Test.assertEqual(s.honeyDrops, 0);
    s.honeyDrops = 999;
    Test.assert(!HiveLogic.upgrade(s));
    return s.honeyDrops == 999 && s.nectarUpgradeLevel == 5;
}
