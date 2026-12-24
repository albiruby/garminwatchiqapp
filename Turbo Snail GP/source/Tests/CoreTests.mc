import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

(:test)
module CoreTests {
    // Monday 2026-12-14, ISO week 2026-W51
    const MON = 20801;

    function reading(today as Number, week as Number?, day as Number?, steps as Number, history as Array<DayLog>) as FuelReading {
        return new FuelReading(today, week, day, steps, history);
    }

    // A player who has raced since Monday and last opened the app on `day`
    function racing(day as Number, week as Number, dayMinutes as Number) as SaveState {
        var s = new SaveState();
        RaceStandingsEngine.update(s, reading(MON, 0, 0, 0, []));
        RaceStandingsEngine.update(s, reading(day, week, dayMinutes, 0, []));
        return s;
    }

    // --- WeekClock ---

    (:test)
    function dayNumbers(logger as Test.Logger) as Boolean {
        Test.assertEqual(WeekClock.dayNumber(1970, 1, 1), 0);
        Test.assertEqual(WeekClock.dayNumber(2000, 2, 29), 11016);
        Test.assertEqual(WeekClock.dayNumber(2000, 3, 1), 11017);
        Test.assertEqual(WeekClock.dayNumber(2026, 12, 14), MON);
        Test.assertEqual(WeekClock.weekday(MON), 0);
        Test.assertEqual(WeekClock.weekday(MON + 6), 6);
        return true;
    }

    (:test)
    function isoWeekKeys(logger as Test.Logger) as Boolean {
        Test.assertEqual(WeekClock.weekKey(MON), "2026-W51");
        // 2026 has 53 weeks and its last one ends on 3 January 2027.
        Test.assertEqual(WeekClock.weekKey(WeekClock.mondayOf(WeekClock.dayNumber(2027, 1, 3))), "2026-W53");
        Test.assertEqual(WeekClock.weekKey(WeekClock.mondayOf(WeekClock.dayNumber(2027, 1, 4))), "2027-W01");
        // 30 December 2024 already belongs to 2025.
        Test.assertEqual(WeekClock.weekKey(WeekClock.dayNumber(2024, 12, 30)), "2025-W01");
        for (var m = MON; m < MON + 7 * 600; m += 7) {
            Test.assertEqual(WeekClock.mondayOfKey(WeekClock.weekKey(m)) as Number, m);
        }
        Test.assert(WeekClock.mondayOfKey("") == null);
        Test.assert(WeekClock.mondayOfKey("abcd-Wxy") == null);
        return true;
    }

    // --- BR-001: fuel ---

    (:test)
    function fuelUsesActiveMinutes(logger as Test.Logger) as Boolean {
        var r = reading(MON + 2, 80, 20, 99999, []);
        Test.assertEqual(FuelEconomy.currentMinutes(new SaveState(), r), 80);
        return true;
    }

    (:test)
    function fuelFallsBackToWeeklySteps(logger as Test.Logger) as Boolean {
        var history = [
            new DayLog(MON + 1, null, 8000),
            new DayLog(MON, null, null),
            new DayLog(MON - 1, null, 50000) // last week, not counted
        ] as Array<DayLog>;
        // floor((4100 + 8000) / 400)
        Test.assertEqual(FuelEconomy.currentMinutes(new SaveState(), reading(MON + 2, null, null, 4100, history)), 30);
        Test.assertEqual(FuelEconomy.currentMinutes(new SaveState(), reading(MON, null, null, 0, [])), 0);
        return true;
    }

    (:test)
    function fuelKeepsSeenMinutesWhenDataDisappears(logger as Test.Logger) as Boolean {
        var s = racing(MON + 2, 90, 30);
        RaceStandingsEngine.update(s, reading(MON + 3, null, null, 400, []));
        Test.assertEqual(s.lastSeenMinutes, 90);
        return true;
    }

    (:test)
    function boostClaimsOnlyNewMinutes(logger as Test.Logger) as Boolean {
        var s = racing(MON + 1, 40, 40);
        Test.assertEqual(FuelEconomy.claimBoost(s), 40);
        Test.assertEqual(FuelEconomy.claimBoost(s), 0);
        RaceStandingsEngine.update(s, reading(MON + 1, 60, 60, 0, []));
        Test.assertEqual(FuelEconomy.claimBoost(s), 20);
        Test.assertEqual(s.lastClaimedMinutes, 60);
        // A corrected, lower reading takes nothing away.
        RaceStandingsEngine.update(s, reading(MON + 1, 50, 50, 0, []));
        Test.assertEqual(FuelEconomy.claimBoost(s), 0);
        Test.assertEqual(s.lastClaimedMinutes, 60);
        return true;
    }

    // --- BR-002: rivals ---

    (:test)
    function rivalsMondayToSunday(logger as Test.Logger) as Boolean {
        for (var i = 0; i < 3; i++) {
            Test.assertEqual(RaceStandingsEngine.rivalMinutes(i, 150, 0), 0);
        }
        // End of each day, target 150
        var fastest = [20, 40, 61, 81, 101, 122, 142] as Array<Number>;
        var middle = [16, 32, 48, 64, 80, 96, 112] as Array<Number>;
        var slowest = [9, 19, 28, 38, 48, 57, 67] as Array<Number>;
        for (var d = 0; d < 7; d++) {
            var elapsed = (d + 1) * 1440;
            Test.assertEqual(RaceStandingsEngine.rivalMinutes(0, 150, elapsed), fastest[d]);
            Test.assertEqual(RaceStandingsEngine.rivalMinutes(1, 150, elapsed), middle[d]);
            Test.assertEqual(RaceStandingsEngine.rivalMinutes(2, 150, elapsed), slowest[d]);
        }
        // Largest target at the end of the week must not overflow.
        Test.assertEqual(RaceStandingsEngine.rivalMinutes(0, 300, 10080), 285);
        return true;
    }

    (:test)
    function ranksAndGaps(logger as Test.Logger) as Boolean {
        // End of week, target 150: rivals at 142, 112 and 67
        var minutes = [0, 66, 67, 111, 112, 141, 142, 500] as Array<Number>;
        var ranks = [4, 4, 3, 3, 2, 2, 1, 1] as Array<Number>;
        var gaps = [67, 1, 45, 1, 30, 1, 0, 0] as Array<Number>;
        for (var i = 0; i < minutes.size(); i++) {
            Test.assertEqual(RaceStandingsEngine.playerRank(minutes[i], 150, 10080), ranks[i]);
            Test.assertEqual(RaceStandingsEngine.minutesToNextRank(minutes[i], 150, 10080), gaps[i]);
        }
        // Monday 00:00: last on the grid until the first minute
        Test.assertEqual(RaceStandingsEngine.playerRank(0, 150, 0), 4);
        Test.assertEqual(RaceStandingsEngine.minutesToNextRank(0, 150, 0), 1);
        Test.assertEqual(RaceStandingsEngine.playerRank(1, 150, 0), 1);
        return true;
    }

    // --- BR-003: weekly reset and rewards ---

    (:test)
    function firstLaunchGivesNoReward(logger as Test.Logger) as Boolean {
        var s = new SaveState();
        Test.assert(RaceStandingsEngine.update(s, reading(MON + 6, 30, 30, 0, [])) == null);
        Test.assertEqual(s.currentWeekKey, "2026-W51");
        Test.assertEqual(s.turboCoins, 0);
        Test.assertEqual(s.lastSeenMinutes, 30);
        return true;
    }

    (:test)
    function rewardForEachRank(logger as Test.Logger) as Boolean {
        var minutes = [150, 120, 70, 10] as Array<Number>;
        var coins = [150, 100, 60, 30] as Array<Number>;
        for (var i = 0; i < 4; i++) {
            var s = racing(MON + 6, minutes[i], 0);
            FuelEconomy.claimBoost(s);
            var result = RaceStandingsEngine.update(s, reading(MON + 7, 0, 0, 0, []));
            if (result == null) {
                return false;
            }
            Test.assertEqual(result.rank, i + 1);
            Test.assertEqual(result.coins, coins[i]);
            Test.assertEqual(s.turboCoins, coins[i]);
            Test.assertEqual(s.trophyGoldCount, i == 0 ? 1 : 0);
            Test.assertEqual(s.trophySilverCount, i == 1 ? 1 : 0);
            Test.assertEqual(s.trophyBronzeCount, i == 2 ? 1 : 0);
            Test.assertEqual(s.currentWeekKey, "2026-W52");
            Test.assertEqual(s.lastClaimedMinutes, 0);
            Test.assertEqual(s.lastSeenMinutes, 0);
        }
        return true;
    }

    (:test)
    function rewardIsNeverPaidTwice(logger as Test.Logger) as Boolean {
        var s = racing(MON + 6, 150, 0);
        Test.assert(RaceStandingsEngine.update(s, reading(MON + 7, 0, 0, 0, [])) != null);
        // Reopen, reload from the save, fly back to Sunday, land on Monday again
        Test.assert(RaceStandingsEngine.update(s, reading(MON + 7, 0, 0, 0, [])) == null);
        s = StorageManager.fromDictionary(StorageManager.toDictionary(s));
        Test.assert(RaceStandingsEngine.update(s, reading(MON + 6, 150, 0, 0, [])) == null);
        Test.assertEqual(s.currentWeekKey, "2026-W52");
        Test.assertEqual(s.lastSeenMinutes, 0); // last week's minutes stay out
        Test.assert(RaceStandingsEngine.update(s, reading(MON + 7, 5, 5, 0, [])) == null);
        Test.assertEqual(s.turboCoins, 150);
        Test.assertEqual(s.trophyGoldCount, 1);
        return true;
    }

    (:test)
    function lateActivityCountsForLastWeek(logger as Test.Logger) as Boolean {
        // Seen on Saturday at 100 (20 of them that day), then 10 more that
        // evening and a 35 minute run on Sunday without opening the app.
        var s = racing(MON + 5, 100, 20);
        var history = [
            new DayLog(MON + 7, 25, 0), // Monday, belongs to the new week
            new DayLog(MON + 6, 35, 0),
            new DayLog(MON + 5, 30, 0),
            new DayLog(MON + 4, 80, 0)  // already in the 100
        ] as Array<DayLog>;
        var result = RaceStandingsEngine.update(s, reading(MON + 8, 25, 0, 0, history));
        if (result == null) {
            return false;
        }
        Test.assertEqual(result.minutes, 145);
        Test.assertEqual(result.rank, 1);
        Test.assertEqual(s.lastSeenMinutes, 25);
        return true;
    }

    (:test)
    function emptyDayIsNotGuessedFromSteps(logger as Test.Logger) as Boolean {
        var s = racing(MON + 5, 100, 20);
        var history = [new DayLog(MON + 6, null, 20000)] as Array<DayLog>;
        var result = RaceStandingsEngine.update(s, reading(MON + 7, 0, 0, 0, history));
        Test.assert(result != null && result.minutes == 100);
        // The same day does count when the watch has no active minutes.
        s = racing(MON + 5, 100, 20);
        result = RaceStandingsEngine.update(s, reading(MON + 7, null, null, 0, history));
        Test.assert(result != null && result.minutes == 150);
        return true;
    }

    (:test)
    function skippedWeeksAndBadClock(logger as Test.Logger) as Boolean {
        var s = racing(MON + 6, 150, 0);
        Test.assert(RaceStandingsEngine.update(s, reading(MON + 35, 0, 0, 0, [])) != null);
        Test.assertEqual(s.turboCoins, 150);
        // Clock set to 2030 and back: start again, no reward for going back
        s = new SaveState();
        RaceStandingsEngine.update(s, reading(WeekClock.dayNumber(2030, 1, 1), 0, 0, 0, []));
        Test.assert(RaceStandingsEngine.update(s, reading(MON, 0, 0, 0, [])) == null);
        Test.assertEqual(s.currentWeekKey, "2026-W51");
        Test.assertEqual(s.turboCoins, 0);
        return true;
    }

    (:test)
    function targetChangesNextWeek(logger as Test.Logger) as Boolean {
        var s = racing(MON + 6, 145, 0);
        Test.assert(RaceStandingsEngine.setNextTarget(s, 300));
        Test.assert(!RaceStandingsEngine.setNextTarget(s, 10));
        Test.assertEqual(s.weeklyTargetMinutes, 150);
        var result = RaceStandingsEngine.update(s, reading(MON + 7, 0, 0, 0, []));
        Test.assert(result != null && result.rank == 1);
        Test.assertEqual(s.weeklyTargetMinutes, 300);
        return true;
    }

    // --- Garage and storage ---

    (:test)
    function allCarsAndTracksFitTheBitmask(logger as Test.Logger) as Boolean {
        var s = new SaveState();
        Test.assert(!FuelEconomy.buyCar(s, 1)); // no coins
        s.turboCoins = 3690;
        Test.assert(!FuelEconomy.buyCar(s, 0)); // starter
        for (var i = 1; i < Catalog.CAR_COUNT; i++) {
            Test.assert(!StorageManager.hasBit(s.ownedCarsBitmask, i));
            Test.assert(FuelEconomy.buyCar(s, i));
            Test.assert(!FuelEconomy.buyCar(s, i)); // already owned
        }
        for (var i = 1; i < Catalog.TRACK_COUNT; i++) {
            Test.assert(FuelEconomy.buyTrack(s, i));
        }
        Test.assert(!FuelEconomy.buyCar(s, 24) && !FuelEconomy.buyCar(s, -1) && !FuelEconomy.buyTrack(s, 6));
        Test.assertEqual(s.ownedCarsBitmask, 0xFFFFFF);
        Test.assertEqual(s.ownedTracksBitmask, 0x3F);
        Test.assertEqual(s.turboCoins, 0);
        return true;
    }

    (:test)
    function saveSurvivesRoundTrip(logger as Test.Logger) as Boolean {
        var s = racing(MON + 3, 77, 7);
        s.turboCoins = 500;
        FuelEconomy.claimBoost(s);
        FuelEconomy.buyCar(s, 23);
        s.activeCarId = 23;
        s.hapticEnabled = false;
        RaceStandingsEngine.setNextTarget(s, 225);
        var before = Application.Storage.getValue(StorageManager.SAVE_KEY);
        StorageManager.save(s);
        var t = StorageManager.load();
        // Put back whatever was saved before the test.
        if (before == null) {
            Application.Storage.deleteValue(StorageManager.SAVE_KEY);
        } else {
            Application.Storage.setValue(StorageManager.SAVE_KEY, before);
        }
        Test.assertEqual(StorageManager.toDictionary(t).toString(), StorageManager.toDictionary(s).toString());
        Test.assertEqual(t.turboCoins, 300);
        Test.assertEqual(t.activeCarId, 23);
        Test.assertEqual(t.lastSeenDay, MON + 3);
        Test.assert(!t.hapticEnabled);
        return true;
    }

    (:test)
    function damagedSaveFallsBackToDefaults(logger as Test.Logger) as Boolean {
        var s = StorageManager.fromDictionary({});
        Test.assertEqual(s.ownedCarsBitmask, 1);
        s = StorageManager.fromDictionary({
            "schemaVersion" => 1,
            "turboCoins" => -5,
            "currentWeekKey" => "junk",
            "weeklyTargetMinutes" => 7,
            "activeCarId" => 9,
            "ownedCarsBitmask" => 4,
            "hapticEnabled" => "yes"
        });
        Test.assertEqual(s.turboCoins, 0);
        Test.assertEqual(s.currentWeekKey, "");
        Test.assertEqual(s.weeklyTargetMinutes, 150);
        Test.assertEqual(s.activeCarId, 0); // car 9 is not owned
        Test.assertEqual(s.ownedCarsBitmask, 5);
        Test.assert(s.hapticEnabled);
        return true;
    }

    // --- TrackLut ---

    (:test)
    function trackPositions(logger as Test.Logger) as Boolean {
        Test.assertEqual(TrackLut.x(0, 160, 195), 195);
        Test.assertEqual(TrackLut.y(0, 160, 195), 35);
        Test.assertEqual(TrackLut.x(90, 160, 195), 355);
        Test.assertEqual(TrackLut.y(180, 160, 195), 355);
        Test.assertEqual(TrackLut.x(270, 160, 195), 35);
        Test.assertEqual(TrackLut.degreeFor(0, 150), 8);
        Test.assertEqual(TrackLut.degreeFor(75, 150), 180);
        Test.assertEqual(TrackLut.degreeFor(150, 150), 352);
        Test.assertEqual(TrackLut.degreeFor(999, 150), 352);
        return true;
    }
}
