import Toybox.Lang;
import Toybox.Test;

// BR-001 steps to Yuzu, BR-004 breathing bonus, FR-006 shop, stamps, ranks and milestones.

// A new game with an empty save
function freshState() {
    StorageManager.wipe();
    return new OnsenState();
}

(:test)
function testConvertCarriesTheRest(logger as Test.Logger) as Boolean {
    var r = StepEconomy.convert(1000, 0, 1450);
    Test.assertEqual(r[0], 4);
    Test.assertEqual(r[1], 50);
    r = StepEconomy.convert(1450, 50, 1500);
    Test.assertEqual(r[0], 1);
    Test.assertEqual(r[1], 0);
    return true;
}

(:test)
function testConvertNeverGoesNegative(logger as Test.Logger) as Boolean {
    var r = StepEconomy.convert(5000, 30, 200);
    Test.assertEqual(r[0], 0);
    Test.assertEqual(r[1], 30);
    return true;
}

(:test)
function testSyncCreditsOnlyNewSteps(logger as Test.Logger) as Boolean {
    var st = freshState();
    var start = st.yuzu;
    Test.assertEqual(StepEconomy.sync(st, "2026-04-14", 1000), 10);
    Test.assertEqual(StepEconomy.sync(st, "2026-04-14", 1000), 0);
    Test.assertEqual(StepEconomy.sync(st, "2026-04-14", 1450), 4);
    Test.assertEqual(st.yuzu, start + 14);
    Test.assertEqual(st.carrySteps, 50);
    return true;
}

(:test)
function testNewDayStartsFromZero(logger as Test.Logger) as Boolean {
    var st = freshState();
    StepEconomy.sync(st, "2026-04-14", 9000);
    st.breatheToday = 3;
    Test.assertEqual(StepEconomy.sync(st, "2026-04-15", 300), 3);
    Test.assertEqual(st.lastSteps, 300);
    Test.assertEqual(st.breatheToday, 0);
    return true;
}

// No reading: nothing is earned and nothing is forgotten.
(:test)
function testMissingStepsChangeNothing(logger as Test.Logger) as Boolean {
    var st = freshState();
    StepEconomy.sync(st, "2026-04-14", 1020);
    var before = st.yuzu;
    Test.assertEqual(StepEconomy.sync(st, "2026-04-14", null), 0);
    Test.assertEqual(st.yuzu, before);
    Test.assertEqual(st.lastSteps, 1020);
    Test.assertEqual(st.carrySteps, 20);
    return true;
}

(:test)
function testBreatheBonusThreeTimesADay(logger as Test.Logger) as Boolean {
    var st = freshState();
    var now = DayClock.now();
    var start = st.yuzu;
    for (var i = 0; i < 3; i++) { Test.assertEqual(st.finishBreathe("2026-04-14", now), 5); }
    Test.assertEqual(st.finishBreathe("2026-04-14", now), 0);
    Test.assertEqual(st.yuzu, start + 15);
    Test.assertEqual(st.finishBreathe("2026-04-15", now), 5);
    return true;
}

// Balance 50, Wooden Bucket 40: 10 left, owned, and it can go in either place.
(:test)
function testBuyAndPlaceDecor(logger as Test.Logger) as Boolean {
    var st = freshState();
    st.yuzu = 50;
    Test.assert(st.buyDecor(1));
    Test.assertEqual(st.yuzu, 10);
    Test.assert(st.ownsDecor(1));
    Test.assert(!st.buyDecor(1));
    Test.assert(!st.buyDecor(0));
    Test.assertEqual(st.yuzu, 10);
    Test.assert(st.placeDecor(0, 1));
    Test.assert(st.placeDecor(1, 1));
    Test.assertEqual(st.decor[0], -1);
    Test.assertEqual(st.decor[1], 1);
    Test.assert(!st.placeDecor(0, 4));
    st.removeDecor(1);
    Test.assertEqual(st.decor[1], -1);
    Test.assertEqual(st.yuzu, 10);
    return true;
}

(:test)
function testTossUsesStockThenYuzu(logger as Test.Logger) as Boolean {
    var st = freshState();
    var now = DayClock.now();
    st.snacks = [1, 0, 0, 0];
    st.yuzu = 5;
    st.warmedAt = now - 90000;
    Test.assertEqual(st.warmth(now), 0);
    Test.assert(st.toss(0, now));
    Test.assertEqual(st.snacks[0], 0);
    Test.assertEqual(st.yuzu, 5);
    Test.assertEqual(st.warmth(now), 100);
    Test.assert(st.toss(0, now));
    Test.assertEqual(st.yuzu, 0);
    Test.assert(!st.toss(0, now));
    Test.assertEqual(st.yuzu, 0);
    Test.assertEqual(st.activeSnack(now + 7199), 0);
    Test.assertEqual(st.activeSnack(now + 7200), -1);
    return true;
}

(:test)
function testStampsAndRanks(logger as Test.Logger) as Boolean {
    Test.assertEqual(Milestones.stamps(0), 0);
    Test.assertEqual(Milestones.stamps(1), 1);
    Test.assertEqual(Milestones.stamps(4), 1);
    Test.assertEqual(Milestones.stamps(5), 2);
    Test.assertEqual(Milestones.stamps(15), 3);
    Test.assertEqual(Milestones.stamps(500), 4);
    Test.assertEqual(Milestones.rankOf(9), 0);
    Test.assertEqual(Milestones.rankOf(10), 1);
    Test.assertEqual(Milestones.rankOf(29), 1);
    Test.assertEqual(Milestones.rankOf(30), 2);
    Test.assertEqual(Milestones.rankOf(1000000), 446);
    return true;
}

// Each milestone is paid and celebrated exactly once.
(:test)
function testMilestonesPayOnce(logger as Test.Logger) as Boolean {
    var st = freshState();
    st.yuzu = 0;
    for (var i = 0; i < 9; i++) { st.visits[i] = 1; }
    Milestones.settle(st);
    Test.assertEqual(st.yuzu, 25);
    Test.assertEqual(st.parties.size(), 1);
    Milestones.settle(st);
    Test.assertEqual(st.yuzu, 25);
    st.visits[0] = 2;
    Milestones.settle(st);
    Test.assertEqual(st.yuzu, 40);
    Test.assertEqual(st.parties.size(), 2);
    return true;
}

(:test)
function testBreathGuide(logger as Test.Logger) as Boolean {
    Test.assertEqual(BreathGuide.phaseAt(0), BreathGuide.IN);
    Test.assertEqual(BreathGuide.phaseAt(3999), BreathGuide.IN);
    Test.assertEqual(BreathGuide.phaseAt(4000), BreathGuide.HOLD);
    Test.assertEqual(BreathGuide.phaseAt(6000), BreathGuide.OUT);
    Test.assertEqual(BreathGuide.phaseAt(10000), BreathGuide.IN);
    Test.assertEqual(BreathGuide.levelAt(0), 0);
    Test.assertEqual(BreathGuide.levelAt(5000), 100);
    Test.assertEqual(BreathGuide.secondsLeft(0), 4);
    Test.assertEqual(BreathGuide.secondsLeft(5999), 1);
    Test.assertEqual(60000 / BreathGuide.CYCLE_MS, 6);
    return true;
}
