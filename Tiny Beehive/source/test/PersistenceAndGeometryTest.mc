import Toybox.Lang;
import Toybox.Test;

(:test)
function testSaveRoundTrip(logger as Logger) as Boolean {
    var s = new GameState();
    s.honeyDrops = 321;
    s.lastStepDate = 20261224;
    s.lastRecordedSteps = 7777;
    s.carrySteps = 27;
    s.beeBitmask = 0x800003;
    s.unlockedGardensBitmask = 0x5;
    s.activeGardenId = 2;
    s.nectarUpgradeLevel = 3;
    s.storedNectar = 250;
    s.cellProgress = [100, 90, 0, 14, 0, 28] as Array<Number>;
    s.addHoney(0);
    s.addHoney(29);
    s.addHoney(30);
    s.addHoney(35);
    s.activeBeeIds = [23, 1] as Array<Number>;
    s.hapticEnabled = false;
    s.hiveTheme = 2;
    s.goldenSeen = true;
    var back = StorageManager.fromDict(StorageManager.toDict(s));
    Test.assertEqual(back.honeyDrops, 321);
    Test.assertEqual(back.lastStepDate, 20261224);
    Test.assertEqual(back.lastRecordedSteps, 7777);
    Test.assertEqual(back.carrySteps, 27);
    Test.assertEqual(back.activeGardenId, 2);
    Test.assertEqual(back.nectarUpgradeLevel, 3);
    Test.assertEqual(back.storedNectar, 250);
    Test.assertEqual(back.cellProgress[1], 90);
    Test.assertEqual(back.cellProgress[5], 28);
    Test.assertEqual(back.honeyCount(), 4);
    Test.assert(back.hasHoney(29) && back.hasHoney(30) && back.hasHoney(35));
    Test.assertEqual(back.beeCount(), 3);
    Test.assertEqual(back.activeBeeIds[0], 23);
    Test.assertEqual(back.activeBeeIds.size(), 2);
    return !back.hapticEnabled && back.hiveTheme == 2 && back.goldenSeen;
}

(:test)
function testDamagedSaveFallsBack(logger as Logger) as Boolean {
    var s = StorageManager.fromDict({
        "honeyDrops" => "lots", "carrySteps" => 999, "activeGardenId" => 3, "nectarUpgradeLevel" => -4,
        "cellProgress" => [150, null, "x"], "activeBeeIds" => [5, 99, null], "honeyBitmask" => 7
    } as Dictionary);
    Test.assertEqual(s.honeyDrops, 0);
    Test.assertEqual(s.carrySteps, 49);
    Test.assertEqual(s.activeGardenId, 0);
    Test.assertEqual(s.nectarUpgradeLevel, 0);
    Test.assertEqual(s.cellProgress[0], 100);
    Test.assertEqual(s.cellProgress[1], 0);
    Test.assertEqual(s.activeBeeIds.size(), 1);
    Test.assertEqual(s.activeBeeIds[0], 0);
    return StorageManager.fromDict(null).beeCount() == 1;
}

//! Release blocker: cells must neither overlap nor touch the bezel at 390 px.
(:test)
function testHexagonsAreSymmetricAndInsideTheScreen(logger as Logger) as Boolean {
    var g = new HexGrid(195, 188, 48, 5);
    for (var i = 0; i < 7; i++) {
        for (var k = 0; k < 6; k++) {
            var dx = (g.walls[i][k][0] as Number) - 195;
            var dy = (g.walls[i][k][1] as Number) - 195;
            Test.assert(dx * dx + dy * dy < 185 * 185);
        }
    }
    for (var i = 1; i < 4; i++) {
        // Opposite cells mirror each other through the queen cell.
        Test.assertEqual(g.centers[i][0] + g.centers[i + 3][0], 390);
        Test.assertEqual(g.centers[i][1] + g.centers[i + 3][1], 376);
    }
    var right = g.centers[2][0] - g.centers[0][0];
    return right == 2 * HexGrid.halfWidth(48);
}

(:test)
function testLiquidStaysInsideItsCell(logger as Logger) as Boolean {
    var g = new HexGrid(195, 188, 48, 5);
    var previous = 9999;
    for (var level = 1; level <= 100; level++) {
        var points = g.liquid(1, level);
        Test.assert(points.size() >= 3 && points.size() <= 7);
        for (var i = 0; i < points.size(); i++) {
            var dx = (points[i][0] as Number) - g.centers[1][0];
            var dy = (points[i][1] as Number) - g.centers[1][1];
            Test.assert(dy <= 43 && dy >= -43);
            Test.assert((dx < 0 ? -dx : dx) <= g.halfWidthAt(dy) + 1);
        }
        var top = g.surface(1, level);
        Test.assert(top <= previous);
        previous = top;
    }
    return true;
}
