import Toybox.Lang;
import Toybox.Test;

(:test)
module TestHelp {
    const DAY = 20000;

    //! A state that was last synced on DAY.
    function synced(steps as Number, floors as Number) as ClimbState {
        var state = new ClimbState();
        state.lastStepDate = DAY;
        state.lastRecordedSteps = steps;
        state.lastRecordedFloors = floors;
        return state;
    }

    function sync(state as ClimbState, day as Number, steps as Number?, floors as Number?) as Number {
        return ClimbEconomy.syncMotion(state, new DayMotion(day, steps, floors), [] as Array<DayMotion>);
    }

    function check(logger as Test.Logger, what as String, actual as Object?, expected as Object?) as Boolean {
        if (actual == null ? expected == null : actual.equals(expected)) {
            return true;
        }
        logger.error(what + ": got " + actual + ", expected " + expected);
        return false;
    }
}

(:test)
function testStepsAndFloorsToMeters(logger as Test.Logger) as Boolean {
    var state = TestHelp.synced(2000, 3);
    var meters = TestHelp.sync(state, TestHelp.DAY, 3000, 8);
    return TestHelp.check(logger, "1000 steps + 5 floors", meters, 250 + 250)
        && TestHelp.check(logger, "same data again", TestHelp.sync(state, TestHelp.DAY, 3000, 8), 0);
}

(:test)
function testNullFloorsAndSteps(logger as Test.Logger) as Boolean {
    var state = TestHelp.synced(0, 0);
    return TestHelp.check(logger, "null floors", TestHelp.sync(state, TestHelp.DAY, 4000, null), 1000)
        && TestHelp.check(logger, "null steps", TestHelp.sync(state, TestHelp.DAY, null, null), 0)
        && TestHelp.check(logger, "after nulls", TestHelp.sync(state, TestHelp.DAY, 4400, null), 100);
}

(:test)
function testFirstSyncCountsToday(logger as Test.Logger) as Boolean {
    var state = new ClimbState();
    var past = [new DayMotion(TestHelp.DAY - 1, 9000, 9)] as Array<DayMotion>;
    var meters = ClimbEconomy.syncMotion(state, new DayMotion(TestHelp.DAY, 400, 1), past);
    return TestHelp.check(logger, "today only", meters, 150)
        && TestHelp.check(logger, "date saved", state.lastStepDate, TestHelp.DAY);
}

(:test)
function testMidnightReset(logger as Test.Logger) as Boolean {
    var state = TestHelp.synced(8000, 10);
    return TestHelp.check(logger, "counter back to 0", TestHelp.sync(state, TestHelp.DAY + 1, 0, 0), 0)
        && TestHelp.check(logger, "new day", TestHelp.sync(state, TestHelp.DAY + 1, 400, 1), 150);
}

(:test)
function testMissedDaysComeFromHistory(logger as Test.Logger) as Boolean {
    var state = TestHelp.synced(1000, 1);
    var past = [
        new DayMotion(TestHelp.DAY + 2, 4000, null),
        new DayMotion(TestHelp.DAY + 1, null, 4),
        new DayMotion(TestHelp.DAY, 3000, 3),
        new DayMotion(TestHelp.DAY - 1, 9999, 99)
    ] as Array<DayMotion>;
    // steps 2000 + 4000 + 400, floors 2 + 4 + 1
    var meters = ClimbEconomy.syncMotion(state, new DayMotion(TestHelp.DAY + 3, 400, 1), past);
    var again = ClimbEconomy.syncMotion(state, new DayMotion(TestHelp.DAY + 3, 400, 1), past);
    return TestHelp.check(logger, "missed days", meters, 1600 + 350)
        && TestHelp.check(logger, "not paid twice", again, 0);
}

(:test)
function testLeftoverStepsAreKept(logger as Test.Logger) as Boolean {
    var state = TestHelp.synced(0, 0);
    var total = 0;
    for (var steps = 3; steps <= 300; steps += 3) {
        total += TestHelp.sync(state, TestHelp.DAY, steps, 0);
    }
    var kept = TestHelp.check(logger, "300 steps, 3 at a time", total, 75);

    // 3 steps left over from yesterday, then 1 step today = 1 m
    state = TestHelp.synced(1000, 0);
    var past = [new DayMotion(TestHelp.DAY, 1003, 0)] as Array<DayMotion>;
    var atMidnight = ClimbEconomy.syncMotion(state, new DayMotion(TestHelp.DAY + 1, 0, 0), past);
    var later = ClimbEconomy.syncMotion(state, new DayMotion(TestHelp.DAY + 1, 1, 0), past);
    return kept
        && TestHelp.check(logger, "at midnight", atMidnight, 0)
        && TestHelp.check(logger, "over midnight", later, 1);
}

(:test)
function testCounterAndClockGoingBack(logger as Test.Logger) as Boolean {
    var state = TestHelp.synced(1000, 5);
    var ok = TestHelp.check(logger, "count drops", TestHelp.sync(state, TestHelp.DAY, 900, 4), 0)
        && TestHelp.check(logger, "no double pay", TestHelp.sync(state, TestHelp.DAY, 1040, 5), 10);
    return ok
        && TestHelp.check(logger, "date goes back", TestHelp.sync(state, TestHelp.DAY - 1, 5000, 9), 0)
        && TestHelp.check(logger, "goes on from there", TestHelp.sync(state, TestHelp.DAY - 1, 5400, 9), 100);
}

(:test)
function testDayNumber(logger as Test.Logger) as Boolean {
    return TestHelp.check(logger, "epoch", MotionSource.dayNumber(1970, 1, 1), 0)
        && TestHelp.check(logger, "leap day", MotionSource.dayNumber(2024, 2, 29), 19782)
        && TestHelp.check(logger, "after leap day", MotionSource.dayNumber(2024, 3, 1), 19783)
        && TestHelp.check(logger, "year end", MotionSource.dayNumber(2026, 12, 31), 20818)
        && TestHelp.check(logger, "new year", MotionSource.dayNumber(2027, 1, 1), 20819);
}

(:test)
function testMotionSourceReadsWatch(logger as Test.Logger) as Boolean {
    var today = MotionSource.today();
    var past = MotionSource.pastDays();
    logger.debug("day " + today.day + ", steps " + today.steps + ", floors " + today.floors
        + ", past days " + past.size());
    return today.day > 20000;
}

(:test)
function testAll24GearBits(logger as Test.Logger) as Boolean {
    var state = new ClimbState();
    state.summitCoins = 1920;
    for (var id = 0; id < GearCatalog.COUNT; id++) {
        if (!TestHelp.check(logger, "owned before " + id, ClimbEconomy.ownsGear(state, id), false)
                || !TestHelp.check(logger, "buy " + id, ClimbEconomy.buyGear(state, id), true)
                || !TestHelp.check(logger, "equip " + id, ClimbEconomy.equipGear(state, id), true)
                || !TestHelp.check(logger, "slot " + id, state.equippedGearIds[id / 8], id)) {
            return false;
        }
    }
    return TestHelp.check(logger, "mask", state.ownedGearBitmask, 0xFFFFFF)
        && TestHelp.check(logger, "coins", state.summitCoins, 0);
}

(:test)
function testGearRefusals(logger as Test.Logger) as Boolean {
    var state = new ClimbState();
    state.summitCoins = 19;
    var ok = TestHelp.check(logger, "too expensive", ClimbEconomy.buyGear(state, 0), false);
    state.summitCoins = 60;
    ok = ok && TestHelp.check(logger, "buy", ClimbEconomy.buyGear(state, 0), true)
        && TestHelp.check(logger, "buy twice", ClimbEconomy.buyGear(state, 0), false)
        && TestHelp.check(logger, "not owned", ClimbEconomy.equipGear(state, 1), false)
        && TestHelp.check(logger, "bad id", ClimbEconomy.buyGear(state, 24), false);
    ClimbEconomy.equipGear(state, 0);
    ClimbEconomy.unequipSlot(state, 0);
    return ok
        && TestHelp.check(logger, "unequipped", state.equippedGearIds[0], -1)
        && TestHelp.check(logger, "coins", state.summitCoins, 40);
}
