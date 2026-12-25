import Toybox.Lang;
import Toybox.Test;

//! BR-001 / FR-002: steps, Nectar and cells.

(:test)
function testAcceptance1200Steps(logger as Logger) as Boolean {
    var s = new GameState();
    StepEconomy.addSteps(s, StepEconomy.takeDelta(s, 20261224, 1200, [] as Array<Array<Number> >), false);
    Test.assertEqual(s.cellProgress[0], 100);
    Test.assertEqual(s.cellProgress[1], 100);
    Test.assertEqual(s.cellProgress[2], 40);
    Test.assertEqual(s.cellProgress[3], 0);
    Test.assertEqual(s.storedNectar, 0);
    return s.readyCells() == 2;
}

(:test)
function testCarryStepsAreKept(logger as Logger) as Boolean {
    var s = new GameState();
    Test.assertEqual(StepEconomy.addSteps(s, 49, false), 0);
    Test.assertEqual(s.carrySteps, 49);
    Test.assertEqual(StepEconomy.addSteps(s, 1, false), 1);
    return s.carrySteps == 0 && s.cellProgress[0] == 10;
}

//! Release blocker: Nectar must not get lost when all cells are full.
(:test)
function testSurplusIsStoredNotLost(logger as Logger) as Boolean {
    var s = new GameState();
    StepEconomy.addSteps(s, 10000, false);
    Test.assertEqual(s.readyCells(), 6);
    Test.assertEqual(s.storedNectar, 1400);
    var cells = 0;
    while (s.readyCells() > 0) {
        cells += HiveLogic.harvest(s).cells;
    }
    return cells == 20 && s.storedNectar == 0;
}

(:test)
function testNoCellAbove100AtAnyLevel(logger as Logger) as Boolean {
    for (var level = 0; level <= GameState.MAX_UPGRADE; level++) {
        var s = new GameState();
        s.nectarUpgradeLevel = level;
        StepEconomy.addSteps(s, 2350, false);
        var total = s.storedNectar;
        for (var i = 0; i < GameState.CELL_COUNT; i++) {
            Test.assert(s.cellProgress[i] >= 0 && s.cellProgress[i] <= 100);
            total += s.cellProgress[i];
        }
        Test.assertEqual(total, 47 * StepEconomy.gainPerNectar(level));
    }
    return true;
}

(:test)
function testSameDayCountsOnlyNewSteps(logger as Logger) as Boolean {
    var s = new GameState();
    var none = [] as Array<Array<Number> >;
    Test.assertEqual(StepEconomy.takeDelta(s, 20261224, 1000, none), 1000);
    Test.assertEqual(StepEconomy.takeDelta(s, 20261224, 1000, none), 0);
    return StepEconomy.takeDelta(s, 20261224, 1600, none) == 600;
}

(:test)
function testMidnightResetIsNeverNegative(logger as Logger) as Boolean {
    var s = new GameState();
    s.lastStepDate = 20261231;
    s.lastRecordedSteps = 8000;
    Test.assertEqual(StepEconomy.takeDelta(s, 20270101, 300, [] as Array<Array<Number> >), 300);
    // A counter that shrinks within one day must not pay out or go negative.
    Test.assertEqual(StepEconomy.takeDelta(s, 20270101, 100, [] as Array<Array<Number> >), 0);
    return StepEconomy.takeDelta(s, 20270101, 150, [] as Array<Array<Number> >) == 50;
}

(:test)
function testDaysWithoutOpeningAreCredited(logger as Logger) as Boolean {
    var s = new GameState();
    s.lastStepDate = 20261221;
    s.lastRecordedSteps = 4000;
    var history = [
        [20261223, 7000], [20261222, 6000], [20261221, 9000], [20261220, 5000]
    ] as Array<Array<Number> >;
    // 9000 - 4000 on the last day, 6000 + 7000 on the missed days, 500 today.
    return StepEconomy.takeDelta(s, 20261224, 500, history) == 18500;
}

(:test)
function testClockMovedBackPaysNothing(logger as Logger) as Boolean {
    var s = new GameState();
    s.lastStepDate = 20261225;
    s.lastRecordedSteps = 5000;
    Test.assertEqual(StepEconomy.takeDelta(s, 20261224, 9000, [] as Array<Array<Number> >), 0);
    return s.lastStepDate == 20261224 && s.lastRecordedSteps == 9000;
}

(:test)
function testNightNectarOnlyInNightGarden(logger as Logger) as Boolean {
    var day = new GameState();
    StepEconomy.addSteps(day, 100, true);
    Test.assertEqual(day.cellProgress[0], 20);
    var night = new GameState();
    night.activeGardenId = StepEconomy.NIGHT_GARDEN;
    StepEconomy.addSteps(night, 100, true);
    Test.assertEqual(night.cellProgress[0], 30);
    Test.assert(StepEconomy.isNightHour(20) && StepEconomy.isNightHour(4));
    return !StepEconomy.isNightHour(5) && !StepEconomy.isNightHour(19);
}
