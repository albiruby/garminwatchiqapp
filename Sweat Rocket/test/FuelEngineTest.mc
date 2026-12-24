import Toybox.Lang;
import Toybox.Test;
import Toybox.UserProfile;

(:test)
module FuelEngineTest {
    const DAY1 = 20261224;
    const DAY2 = 20261225;
    const DAY4 = 20261227;

    function day(key as Number, cm as Number?, kcal as Number?) as DayActivity {
        return new DayActivity(key, cm, kcal);
    }

    function opened(key as Number, cm as Number, kcal as Number) as GameState {
        var s = new GameState();
        s.lastStepDate = key;
        s.lastRecordedDistCm = cm;
        s.lastRecordedCalories = kcal;
        return s;
    }

    // BR-001: 5 km + 300 active kcal = 5.6 km
    (:test)
    function formulaMatchesPrdExample(logger as Logger) as Boolean {
        var s = new GameState();
        Test.assertEqual(FuelEngine.collect(s, day(DAY1, 500000, 300), []), 5600);
        Test.assertEqual(s.pendingFuelMeters, 5600);
        return true;
    }

    // FR-002: a 2,000 m delta on the same day
    (:test)
    function sameDayAddsOnlyDelta(logger as Logger) as Boolean {
        var s = opened(DAY1, 300000, 100);
        Test.assertEqual(FuelEngine.collect(s, day(DAY1, 500000, 100), []), 2000);
        Test.assertEqual(FuelEngine.collect(s, day(DAY1, 500000, 100), []), 0);
        return true;
    }

    (:test)
    function nullCaloriesUsesDistanceOnly(logger as Logger) as Boolean {
        var s = opened(DAY1, 0, 50);
        Test.assertEqual(FuelEngine.collect(s, day(DAY1, 200000, null), []), 2000);
        Test.assertEqual(s.lastRecordedCalories, 50);
        return true;
    }

    (:test)
    function allNullGivesZero(logger as Logger) as Boolean {
        var s = new GameState();
        Test.assertEqual(FuelEngine.collect(s, day(DAY1, null, null), []), 0);
        return true;
    }

    // Release blocker: midnight reset
    (:test)
    function midnightResetIsNeverNegative(logger as Logger) as Boolean {
        var s = opened(DAY1, 900000, 400);
        Test.assertEqual(FuelEngine.collect(s, day(DAY2, 10000, 5), []), 110);
        Test.assertEqual(s.lastRecordedDistCm, 10000);
        return true;
    }

    (:test)
    function sameDayDropIsNeverNegative(logger as Logger) as Boolean {
        var s = opened(DAY1, 500000, 200);
        Test.assertEqual(FuelEngine.collect(s, day(DAY1, 100000, 50), []), 0);
        Test.assertEqual(s.lastRecordedDistCm, 500000);
        return true;
    }

    // Rest of DAY1 (1 km), two full days (3 + 4 km), then today (0.5 km)
    (:test)
    function missedDaysAreCredited(logger as Logger) as Boolean {
        var s = opened(DAY1, 200000, 0);
        var history = [
            day(20261226, 400000, null),
            day(DAY2, 300000, null),
            day(DAY1, 300000, null),
            day(20261223, 999900, null)
        ] as Array<DayActivity>;
        Test.assertEqual(FuelEngine.collect(s, day(DAY4, 50000, null), history), 8500);
        Test.assertEqual(FuelEngine.collect(s, day(DAY4, 50000, null), history), 0);
        return true;
    }

    (:test)
    function firstLaunchIgnoresHistory(logger as Logger) as Boolean {
        var s = new GameState();
        var history = [day(DAY1, 900000, 500)] as Array<DayActivity>;
        Test.assertEqual(FuelEngine.collect(s, day(DAY2, 100000, 0), history), 1000);
        return true;
    }

    (:test)
    function clockMovedBackDoesNotDoubleCountOrStick(logger as Logger) as Boolean {
        var s = opened(DAY2, 100000, 0);
        Test.assertEqual(FuelEngine.collect(s, day(DAY1, 600000, 0), []), 0);
        Test.assertEqual(FuelEngine.collect(s, day(DAY1, 700000, 0), []), 1000);
        return true;
    }

    (:test)
    function subMeterRemainderIsKept(logger as Logger) as Boolean {
        var s = new GameState();
        Test.assertEqual(FuelEngine.collect(s, day(DAY1, 150, null), []), 1);
        Test.assertEqual(FuelEngine.collect(s, day(DAY1, 200, null), []), 1);
        return true;
    }

    (:test)
    function restingCaloriesGiveNoFuel(logger as Logger) as Boolean {
        // 70 kg, 175 cm, 30 years, male: 700 + 1093 - 150 + 5
        var resting = FuelEngine.restingCaloriesPerDay(70000, 175, 30, UserProfile.GENDER_MALE);
        Test.assertEqual(resting as Number, 1648);
        Test.assertEqual(FuelEngine.activeCalories(824, resting, 43200) as Number, 0);
        Test.assertEqual(FuelEngine.activeCalories(1124, resting, 43200) as Number, 300);
        Test.assertEqual(FuelEngine.activeCalories(500, resting, 43200) as Number, 0);
        return true;
    }

    (:test)
    function incompleteProfileOrCaloriesIsNull(logger as Logger) as Boolean {
        Test.assert(FuelEngine.restingCaloriesPerDay(null, 175, 30, null) == null);
        Test.assert(FuelEngine.restingCaloriesPerDay(70000, 0, 30, null) == null);
        Test.assert(FuelEngine.activeCalories(null, 1648, 43200) == null);
        Test.assert(FuelEngine.activeCalories(800, null, 43200) == null);
        return true;
    }

    (:test)
    function stepsReplaceMissingDistance(logger as Logger) as Boolean {
        Test.assertEqual(FuelEngine.distanceOrSteps(null, 1000) as Number, 70000);
        Test.assertEqual(FuelEngine.distanceOrSteps(12300, 1000) as Number, 12300);
        Test.assert(FuelEngine.distanceOrSteps(null, null) == null);
        return true;
    }

    (:test)
    function readingTheWatchDoesNotCrash(logger as Logger) as Boolean {
        Test.assert(FuelEngine.collectFromWatch(new GameState()) >= 0);
        return true;
    }
}
