import Toybox.Lang;
import Toybox.Test;

(:test)
function testCampsPayOnce(logger as Test.Logger) as Boolean {
    var state = new ClimbState();
    SummitLogic.addMeters(state, 124);
    var ok = TestHelp.check(logger, "below camp 1", SummitLogic.claimRewards(state), 0)
        && TestHelp.check(logger, "1 m left", SummitLogic.metersToNextGoal(0, state.peakProgressMeters), 1);
    SummitLogic.addMeters(state, 1);
    ok = ok && TestHelp.check(logger, "camp 1", SummitLogic.claimRewards(state), 1)
        && TestHelp.check(logger, "camp 1 again", SummitLogic.claimRewards(state), 0)
        && TestHelp.check(logger, "next is camp 2", SummitLogic.nextGoal(0, state.peakProgressMeters), 1);
    SummitLogic.addMeters(state, 250);
    return ok
        && TestHelp.check(logger, "camps 2 and 3", SummitLogic.claimRewards(state), 6)
        && TestHelp.check(logger, "next is summit", SummitLogic.nextGoal(0, state.peakProgressMeters), 3)
        && TestHelp.check(logger, "meters to summit", SummitLogic.metersToNextGoal(0, state.peakProgressMeters), 125)
        && TestHelp.check(logger, "coins", state.summitCoins, 60);
}

(:test)
function testSummitOverflowGoesToNextPeak(logger as Test.Logger) as Boolean {
    var state = new ClimbState();
    SummitLogic.addMeters(state, 700);
    var ok = TestHelp.check(logger, "stops at summit", state.peakProgressMeters, 500)
        && TestHelp.check(logger, "next still locked", SummitLogic.selectPeak(state, 1), false)
        && TestHelp.check(logger, "rewards", SummitLogic.claimRewards(state), 7 + 8)
        && TestHelp.check(logger, "coins", state.summitCoins, 160)
        && TestHelp.check(logger, "coins shown", SummitLogic.rewardCoins(7 + 8), 160)
        && TestHelp.check(logger, "open peak", SummitLogic.openPeak(state), 1);
    SummitLogic.addMeters(state, 100); // still walking before choosing
    ok = ok && TestHelp.check(logger, "overflow", state.overflowMeters, 300)
        && TestHelp.check(logger, "no bonus coins yet", state.summitCoins, 160)
        && TestHelp.check(logger, "cannot skip", SummitLogic.selectPeak(state, 2), false)
        && TestHelp.check(logger, "cannot redo", SummitLogic.selectPeak(state, 0), false)
        && TestHelp.check(logger, "select next", SummitLogic.selectPeak(state, 1), true);
    return ok
        && TestHelp.check(logger, "carried", state.peakProgressMeters, 300)
        && TestHelp.check(logger, "overflow spent", state.overflowMeters, 0)
        && TestHelp.check(logger, "camps reset", state.claimedCampMask, 0)
        && TestHelp.check(logger, "flag kept", SummitLogic.isSummited(state, 0), true);
}

(:test)
function testAll12Peaks(logger as Test.Logger) as Boolean {
    var state = new ClimbState();
    SummitLogic.addMeters(state, 56148 + 250); // all 12 peaks and 250 m extra
    for (var id = 0; id < PeakCatalog.COUNT; id++) {
        var expected = id == 11 ? 7 + 8 + 16 : 7 + 8;
        if (!TestHelp.check(logger, "peak " + id, SummitLogic.claimRewards(state), expected)) {
            return false;
        }
        if (id < 11 && !TestHelp.check(logger, "select " + (id + 1), SummitLogic.selectPeak(state, id + 1), true)) {
            return false;
        }
    }
    var ok = TestHelp.check(logger, "flags", state.summitedPeaksBitmask, 0xFFF)
        && TestHelp.check(logger, "coins + bonus", state.summitCoins, 1920 + 10)
        && TestHelp.check(logger, "rest", state.overflowMeters, 50);
    SummitLogic.addMeters(state, 50);
    return ok
        && TestHelp.check(logger, "next bonus", state.summitCoins, 1935)
        && TestHelp.check(logger, "no open peak", SummitLogic.openPeak(state), -1)
        && TestHelp.check(logger, "nothing more", SummitLogic.claimRewards(state), 0);
}

(:test)
function testNoMetersNoChange(logger as Test.Logger) as Boolean {
    var state = new ClimbState();
    SummitLogic.addMeters(state, 80);
    SummitLogic.addMeters(state, 0);
    SummitLogic.addMeters(state, -50);
    return TestHelp.check(logger, "never slides down", state.peakProgressMeters, 80);
}
