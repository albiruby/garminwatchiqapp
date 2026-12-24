import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

(:test)
const DAY = 20261224;

(:test)
function stepsConvertAtHundredPerStardust(logger as Logger) as Boolean {
    var d = new SaveData();
    StepEconomy.claimSteps(d, 1000, DAY);
    var before = d.stardust;
    Test.assertEqual(StepEconomy.claimSteps(d, 1400, DAY), 4);
    return d.stardust == before + 4;
}

(:test)
function stepsCarryRemainder(logger as Logger) as Boolean {
    var d = new SaveData();
    Test.assertEqual(StepEconomy.claimSteps(d, 150, DAY), 1);
    Test.assertEqual(d.carrySteps, 50);
    Test.assertEqual(StepEconomy.claimSteps(d, 199, DAY), 0);
    Test.assertEqual(StepEconomy.claimSteps(d, 200, DAY), 1);
    return d.carrySteps == 0 && d.stardust == 2;
}

(:test)
function stepsSurviveMidnightNullAndRestart(logger as Logger) as Boolean {
    var d = new SaveData();
    StepEconomy.claimSteps(d, 9000, DAY);
    Test.assertEqual(StepEconomy.claimSteps(d, null, DAY), 0);
    Test.assertEqual(d.lastRecordedSteps, 9000);
    Test.assertEqual(StepEconomy.claimSteps(d, 300, DAY + 1), 3);
    Test.assertEqual(StepEconomy.claimSteps(d, 100, DAY + 1), 0);
    Test.assertEqual(StepEconomy.claimSteps(d, 200, DAY + 1), 1);
    return d.stardust == 94;
}

(:test)
function duplicateBonusStopsAtFivePerDay(logger as Logger) as Boolean {
    var d = new SaveData();
    var sum = 0;
    for (var i = 0; i < 9; i++) {
        sum += StepEconomy.duplicateBonus(d, DAY);
    }
    Test.assertEqual(sum, 25);
    return StepEconomy.duplicateBonus(d, DAY + 1) == 5;
}

(:test)
function lensesAreBoughtInOrder(logger as Logger) as Boolean {
    var d = new SaveData();
    d.stardust = 580;
    Test.assert(!StepEconomy.buyLens(d, 3));
    Test.assert(StepEconomy.buyLens(d, 2));
    Test.assert(StepEconomy.buyLens(d, 3));
    Test.assert(StepEconomy.buyLens(d, 4));
    Test.assert(!StepEconomy.buyLens(d, 5));
    Test.assert(!StepEconomy.buyRadar(d));
    return d.stardust == 0 && d.maxLensLevel == 4;
}

(:test)
function sectorsWrapBothWays(logger as Logger) as Boolean {
    Test.assertEqual(SkySectorEngine.wrap(12), 0);
    Test.assertEqual(SkySectorEngine.wrap(-1), 11);
    Test.assertEqual(SkySectorEngine.wrap(-13), 11);
    var g = new Game(new SaveData());
    for (var i = 0; i < 25; i++) {
        g.moveSector(-1);
    }
    return g.data.currentSector == 11;
}

(:test)
function atlasHoldsAll48(logger as Logger) as Boolean {
    var mask = [0, 0] as Array<Number>;
    for (var id = 1; id <= Atlas.TOTAL; id++) {
        Test.assert(!Atlas.contains(mask, id));
        Atlas.add(mask, id);
        Atlas.add(mask, id);
        Test.assertEqual(Atlas.count(mask), id);
    }
    Test.assertEqual(Atlas.layerOf(12), 1);
    Test.assertEqual(Atlas.layerOf(13), 2);
    return Atlas.layerOf(48) == 4 && Atlas.isRare(48) && !Atlas.isRare(37);
}

(:test)
function skyHasSixDistinctObjectsOfTheLens(logger as Logger) as Boolean {
    for (var n = 1; n <= 24; n++) {
        var lens = n % 4 + 1;
        var sky = SkySectorEngine.generate(lens, [0, 0] as Array<Number>, SkySectorEngine.seedFor(DAY + n, lens, n), false);
        var seen = [0, 0] as Array<Number>;
        for (var i = 0; i < SkySectorEngine.SECTORS; i++) {
            if (sky[i] != 0) {
                Test.assertEqual(Atlas.layerOf(sky[i]), lens);
                Test.assert(!Atlas.contains(seen, sky[i]));
                Atlas.add(seen, sky[i]);
            }
        }
        Test.assertEqual(Atlas.count(seen), 6);
    }
    return true;
}

(:test)
function skyIsDeterministic(logger as Logger) as Boolean {
    var a = SkySectorEngine.generate(1, [5, 0] as Array<Number>, 4242, true);
    var b = SkySectorEngine.generate(1, [5, 0] as Array<Number>, 4242, true);
    return a.toString().equals(b.toString());
}

(:test)
function newObjectsWeighThreeTimes(logger as Logger) as Boolean {
    Test.assertEqual(SkySectorEngine.weight(1, false, false), 3 * SkySectorEngine.weight(1, true, false));
    Test.assertEqual(SkySectorEngine.weight(10, true, true), 2 * SkySectorEngine.weight(10, true, false));
    // Objects 1..6 found, 7..9 not: the new ones must show up clearly more often.
    var known = 0;
    var fresh = 0;
    for (var n = 1; n <= 50; n++) {
        var sky = SkySectorEngine.generate(1, [63, 0] as Array<Number>, SkySectorEngine.seedFor(DAY, 1, n), false);
        for (var i = 0; i < sky.size(); i++) {
            if (sky[i] >= 1 && sky[i] <= 3) {
                known++;
            } else if (sky[i] >= 7 && sky[i] <= 9) {
                fresh++;
            }
        }
    }
    logger.debug("known=" + known + " new=" + fresh);
    return fresh > known * 3 / 2;
}

(:test)
function radarFindsClosestNewObject(logger as Logger) as Boolean {
    var sky = [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0] as Array<Number>;
    Test.assert(SkySectorEngine.stepsToNew(sky, [0, 0] as Array<Number>, 0) == 1);
    Test.assert(SkySectorEngine.stepsToNew(sky, [1, 0] as Array<Number>, 0) == -2);
    return SkySectorEngine.stepsToNew(sky, [3, 0] as Array<Number>, 0) == null;
}

(:test)
function saveRoundTripAndRepair(logger as Logger) as Boolean {
    var d = new SaveData();
    d.stardust = 77;
    d.maxLensLevel = 3;
    d.activeLensLevel = 2;
    d.sectorObjectIds[4] = 15;
    d.skyDate = DAY;
    Atlas.add(d.atlasBitmask, 48);
    d.hapticEnabled = false;
    var r = SaveData.fromDictionary(d.toDictionary());
    Test.assertEqual(r.stardust, 77);
    Test.assertEqual(r.activeLensLevel, 2);
    Test.assertEqual(r.sectorObjectIds[4], 15);
    Test.assertEqual(r.skyDate, DAY);
    Test.assert(Atlas.contains(r.atlasBitmask, 48) && !r.hapticEnabled);

    var bad = SaveData.fromDictionary({"stardust" => "x", "activeLensLevel" => 9, "currentSector" => 40, "sectorObjectIds" => [1, 2]});
    return bad.stardust == 0 && bad.activeLensLevel == 1 && bad.currentSector == 11 && bad.skyDate == 0;
}

//! Plays one lens until its 12 objects are found, with the earlier lenses already complete.
//! One lens per test keeps each run inside the watchdog limit.
(:test)
module LensRun {
    function playLens(lens as Number, logger as Logger) as Boolean {
        var backup = Application.Storage.getValue(StorageManager.KEY);
        var g = new Game(new SaveData());
        var target = lens * Atlas.PER_LAYER;
        for (var id = 1; id <= target - Atlas.PER_LAYER; id++) {
            Atlas.add(g.data.atlasBitmask, id);
        }
        g.data.maxLensLevel = lens;
        g.data.activeLensLevel = lens;
        var snaps = 0;
        var day = DAY;
        while (g.foundCount() < target && snaps < 200) {
            g.refreshSky(day, false);
            for (var s = 0; s < SkySectorEngine.SECTORS; s++) {
                if (g.snap(day, false) != null) {
                    snaps++;
                }
                g.moveSector(1);
            }
            day++;
        }
        var filled = 0;
        for (var s = 0; s < SkySectorEngine.SECTORS; s++) {
            filled += g.objectAt(s) > 0 ? 1 : 0;
        }
        logger.debug("snaps=" + snaps + " filled=" + filled);
        var saved = StorageManager.load();
        var last = lens == StepEconomy.MAX_LENS;
        var ok = filled >= 4 && g.foundCount() == target && Atlas.count(saved.atlasBitmask) == target;
        ok = ok && g.takeMasterMoment() == last && !g.takeMasterMoment();
        if (backup != null) {
            Application.Storage.setValue(StorageManager.KEY, backup);
        } else {
            StorageManager.reset();
        }
        return ok;
    }
}

(:test)
function lens1CanBeCompleted(logger as Logger) as Boolean {
    return LensRun.playLens(1, logger);
}

(:test)
function lens2CanBeCompleted(logger as Logger) as Boolean {
    return LensRun.playLens(2, logger);
}

(:test)
function lens3CanBeCompleted(logger as Logger) as Boolean {
    return LensRun.playLens(3, logger);
}

(:test)
function lens4CanBeCompleted(logger as Logger) as Boolean {
    return LensRun.playLens(4, logger);
}
