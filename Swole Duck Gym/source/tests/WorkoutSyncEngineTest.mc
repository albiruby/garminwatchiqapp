import Toybox.Activity;
import Toybox.Lang;
import Toybox.Test;

// BR-001: pemetaan olahraga dan XP

(:test)
function categoryMapping(logger as Logger) as Boolean {
    Test.assertEqual(WorkoutSyncEngine.categoryFor(Activity.SPORT_RUNNING), Category.CARDIO);
    Test.assertEqual(WorkoutSyncEngine.categoryFor(Activity.SPORT_TRAINING), Category.POWER);
    Test.assertEqual(WorkoutSyncEngine.categoryFor(Activity.SPORT_HIIT), Category.POWER);
    Test.assertEqual(WorkoutSyncEngine.categoryFor(Activity.SPORT_SWIMMING), Category.AGILITY);
    Test.assertEqual(WorkoutSyncEngine.categoryFor(Activity.SPORT_CYCLING), Category.AGILITY);
    Test.assertEqual(WorkoutSyncEngine.categoryFor(Activity.SPORT_WALKING), Category.AGILITY);
    Test.assertEqual(WorkoutSyncEngine.categoryFor(Activity.SPORT_GENERIC), Category.AGILITY);
    Test.assertEqual(WorkoutSyncEngine.categoryFor(null), Category.AGILITY);
    return true;
}

(:test)
function xpFromDuration(logger as Logger) as Boolean {
    Test.assertEqual(WorkoutSyncEngine.xpFor(null), 5);
    Test.assertEqual(WorkoutSyncEngine.xpFor(0), 5);
    Test.assertEqual(WorkoutSyncEngine.xpFor(359), 5);
    Test.assertEqual(WorkoutSyncEngine.xpFor(360), 6);
    Test.assertEqual(WorkoutSyncEngine.xpFor(2759), 45);
    return true;
}

// FR-001: klaim dan deduplikasi

(:test)
function strengthAndRunClaimedOnce(logger as Logger) as Boolean {
    var store = TestHelpers.syncedStore();
    var records = [
        TestHelpers.workout(2, 15, Activity.SPORT_TRAINING),
        TestHelpers.workout(26, 40, Activity.SPORT_RUNNING)
    ] as Array<WorkoutRecord>;

    var first = TestHelpers.applyAt(store, records, null, TestHelpers.NOW);
    Test.assertEqual(first.workouts, 2);
    Test.assertEqual(first.power, 15);
    Test.assertEqual(first.cardio, 40);
    Test.assertEqual(first.agility, 0);
    Test.assertEqual(store.powerXp, 15);
    Test.assertEqual(store.cardioXp, 40);

    var coins = store.quackCoins;
    var second = TestHelpers.applyAt(store, records, null, TestHelpers.NOW + 60);
    Test.assertEqual(second.workouts, 0);
    Test.assertEqual(second.coins, 0);
    Test.assertEqual(store.powerXp, 15);
    Test.assertEqual(store.cardioXp, 40);
    Test.assertEqual(store.quackCoins, coins);
    return true;
}

(:test)
function dedupIgnoresRecordOrder(logger as Logger) as Boolean {
    var older = TestHelpers.workout(30, 20, Activity.SPORT_RUNNING);
    var newer = TestHelpers.workout(3, 25, Activity.SPORT_TRAINING);
    var a = TestHelpers.syncedStore();
    var b = TestHelpers.syncedStore();
    TestHelpers.applyAt(a, [older, newer] as Array<WorkoutRecord>, null, TestHelpers.NOW);
    TestHelpers.applyAt(b, [newer, older] as Array<WorkoutRecord>, null, TestHelpers.NOW);

    Test.assertEqual(a.cardioXp, 20);
    Test.assertEqual(b.cardioXp, 20);
    Test.assertEqual(a.powerXp, 25);
    Test.assertEqual(b.powerXp, 25);
    Test.assertEqual(a.lastWorkoutEpoch, newer.startTime);
    Test.assertEqual(b.lastWorkoutEpoch, newer.startTime);
    Test.assertEqual(a.lastAnimationType, Category.POWER);
    Test.assertEqual(b.lastAnimationType, Category.POWER);
    return true;
}

(:test)
function dedupSurvivesReload(logger as Logger) as Boolean {
    var store = TestHelpers.syncedStore();
    var records = [TestHelpers.workout(2, 30, Activity.SPORT_RUNNING)] as Array<WorkoutRecord>;
    TestHelpers.applyAt(store, records, null, TestHelpers.NOW);
    Test.assert(store.save());

    var reopened = new StorageManager();
    reopened.load();
    TestHelpers.applyAt(reopened, records, null, TestHelpers.NOW + 60);
    Test.assertEqual(reopened.cardioXp, 30);
    reopened.reset();
    return true;
}

(:test)
function firstSyncClaimsSevenDays(logger as Logger) as Boolean {
    var store = new StorageManager();
    var records = [
        TestHelpers.workout(24 * 30, 60, Activity.SPORT_RUNNING),
        TestHelpers.workout(24 * 8, 60, Activity.SPORT_RUNNING),
        TestHelpers.workout(24 * 5, 30, Activity.SPORT_RUNNING)
    ] as Array<WorkoutRecord>;
    var result = TestHelpers.applyAt(store, records, null, TestHelpers.NOW);
    Test.assertEqual(result.workouts, 1);
    Test.assertEqual(store.cardioXp, 30);
    return true;
}

(:test)
function longBreakStillClaimsEverythingUnclaimed(logger as Logger) as Boolean {
    var store = new StorageManager();
    store.lastWorkoutEpoch = TestHelpers.NOW - 30 * TestHelpers.DAY;
    Test.assertEqual(WorkoutSyncEngine.oldestNeeded(store.lastWorkoutEpoch, TestHelpers.NOW), store.lastWorkoutEpoch);
    var records = [TestHelpers.workout(24 * 20, 50, Activity.SPORT_CYCLING)] as Array<WorkoutRecord>;
    TestHelpers.applyAt(store, records, null, TestHelpers.NOW);
    Test.assertEqual(store.agilityXp, 50);
    return true;
}

(:test)
function futureWorkoutWaits(logger as Logger) as Boolean {
    var store = TestHelpers.syncedStore();
    var records = [TestHelpers.workout(-5, 30, Activity.SPORT_RUNNING)] as Array<WorkoutRecord>;
    TestHelpers.applyAt(store, records, null, TestHelpers.NOW);
    Test.assertEqual(store.cardioXp, 0);
    TestHelpers.applyAt(store, records, null, TestHelpers.NOW + 6 * TestHelpers.HOUR);
    Test.assertEqual(store.cardioXp, 30);
    return true;
}

(:test)
function garminEpochIsNormalized(logger as Logger) as Boolean {
    var unix = TestHelpers.NOW - TestHelpers.DAY;
    var garmin = unix - 631065600;
    Test.assertEqual(WorkoutSyncEngine.toUnixEpoch(unix, TestHelpers.NOW), unix);
    Test.assertEqual(WorkoutSyncEngine.toUnixEpoch(garmin, TestHelpers.NOW), unix);
    return true;
}

(:test)
function emptyHistoryGivesNothing(logger as Logger) as Boolean {
    var store = new StorageManager();
    var result = TestHelpers.applyAt(store, [] as Array<WorkoutRecord>, null, TestHelpers.NOW);
    Test.assertEqual(result.workouts, 0);
    Test.assertEqual(result.coins, 0);
    Test.assertEqual(store.quackCoins, 0);
    Test.assertEqual(store.lastAnimationType, Category.NONE);
    return true;
}

//! Riwayat asli perangkat/simulator (terisi maupun kosong) harus terbaca tanpa crash.
(:test)
function syncNowRunsOnDevice(logger as Logger) as Boolean {
    var store = new StorageManager();
    store.reset();
    WorkoutSyncEngine.syncNow(store);
    var cardio = store.cardioXp;
    var power = store.powerXp;
    var second = WorkoutSyncEngine.syncNow(store);
    logger.debug("cardio " + cardio + ", power " + power + ", agility " + store.agilityXp);
    Test.assertEqual(second.workouts, 0);
    Test.assertEqual(store.cardioXp, cardio);
    Test.assertEqual(store.powerXp, power);
    store.reset();
    return true;
}

// BR-002: Balanced Week

(:test)
function balancedWeekPaysOncePerSevenDays(logger as Logger) as Boolean {
    var store = TestHelpers.syncedStore();
    var records = [
        TestHelpers.workout(48, 30, Activity.SPORT_RUNNING),
        TestHelpers.workout(24, 30, Activity.SPORT_TRAINING)
    ] as Array<WorkoutRecord>;
    var first = TestHelpers.applyAt(store, records, null, TestHelpers.NOW);
    Test.assert(first.balancedBonus);
    Test.assertEqual(first.coins, 5 + 5 + 50);
    Test.assertEqual(store.weeklyCategoriesMask, 3);

    for (var day = 0; day < 7; day++) {
        records.add(new WorkoutRecord(TestHelpers.NOW + day * TestHelpers.DAY + 60, 1800, Activity.SPORT_SWIMMING));
        var again = TestHelpers.applyAt(store, records, null, TestHelpers.NOW + day * TestHelpers.DAY + 120);
        Test.assert(!again.balancedBonus);
    }

    // Hari ke-7: butuh dua kategori baru, workout lama tidak ikut dihitung.
    var nextWeek = TestHelpers.NOW + 7 * TestHelpers.DAY;
    Test.assert(!TestHelpers.applyAt(store, records, null, nextWeek).balancedBonus);
    records.add(new WorkoutRecord(nextWeek + 60, 1800, Activity.SPORT_RUNNING));
    Test.assert(TestHelpers.applyAt(store, records, null, nextWeek + 120).balancedBonus);
    return true;
}

(:test)
function singleCategoryIsNotBalanced(logger as Logger) as Boolean {
    var store = TestHelpers.syncedStore();
    var records = [
        TestHelpers.workout(48, 30, Activity.SPORT_SWIMMING),
        TestHelpers.workout(24, 30, Activity.SPORT_CYCLING)
    ] as Array<WorkoutRecord>;
    Test.assert(!TestHelpers.applyAt(store, records, null, TestHelpers.NOW).balancedBonus);
    Test.assertEqual(store.weeklyCategoriesMask, 4);
    return true;
}

(:test)
function balancedWindowIsSevenLocalDays(logger as Logger) as Boolean {
    var strength = TestHelpers.workout(2, 30, Activity.SPORT_TRAINING);
    var sevenDaysAgo = [TestHelpers.workout(24 * 7, 30, Activity.SPORT_RUNNING), strength] as Array<WorkoutRecord>;
    var sixDaysAgo = [TestHelpers.workout(24 * 6, 30, Activity.SPORT_RUNNING), strength] as Array<WorkoutRecord>;
    Test.assert(!TestHelpers.applyAt(TestHelpers.syncedStore(), sevenDaysAgo, null, TestHelpers.NOW).balancedBonus);
    Test.assert(TestHelpers.applyAt(TestHelpers.syncedStore(), sixDaysAgo, null, TestHelpers.NOW).balancedBonus);
    return true;
}

// BR-003: Zero-Punishment

(:test)
function statsNeverDropOnRestDays(logger as Logger) as Boolean {
    var store = TestHelpers.syncedStore();
    store.cardioXp = 100;
    store.powerXp = 80;
    store.agilityXp = 60;
    store.quackCoins = 40;
    for (var day = 1; day <= 60; day++) {
        TestHelpers.applyAt(store, [] as Array<WorkoutRecord>, 0, TestHelpers.NOW + day * TestHelpers.DAY);
    }
    store.addXp(Category.CARDIO, -10);
    Test.assertEqual(store.cardioXp, 100);
    Test.assertEqual(store.powerXp, 80);
    Test.assertEqual(store.agilityXp, 60);
    Test.assertEqual(store.quackCoins, 40);
    return true;
}

// BR-004: langkah di hari tanpa workout

(:test)
function stepsRewardedPerTwoThousand(logger as Logger) as Boolean {
    var store = TestHelpers.syncedStore();
    var none = [] as Array<WorkoutRecord>;
    TestHelpers.applyAt(store, none, 1999, TestHelpers.NOW);
    Test.assertEqual(store.agilityXp, 0);
    TestHelpers.applyAt(store, none, 4100, TestHelpers.NOW + 60);
    Test.assertEqual(store.agilityXp, 4);
    Test.assertEqual(store.quackCoins, 20);
    TestHelpers.applyAt(store, none, 4100, TestHelpers.NOW + 120);
    Test.assertEqual(store.agilityXp, 4);
    TestHelpers.applyAt(store, none, 6000, TestHelpers.NOW + 180);
    Test.assertEqual(store.agilityXp, 6);

    // Hari lokal baru menghitung dari nol (NOW = 19:00 WIB).
    TestHelpers.applyAt(store, none, 2500, TestHelpers.NOW + 6 * TestHelpers.HOUR);
    Test.assertEqual(store.agilityXp, 8);
    Test.assertEqual(store.quackCoins, 40);
    return true;
}

(:test)
function stepsIgnoredOnWorkoutDay(logger as Logger) as Boolean {
    var store = TestHelpers.syncedStore();
    var records = [TestHelpers.workout(3, 30, Activity.SPORT_RUNNING)] as Array<WorkoutRecord>;
    var result = TestHelpers.applyAt(store, records, 9000, TestHelpers.NOW);
    Test.assertEqual(result.stepAgility, 0);
    Test.assertEqual(store.agilityXp, 0);
    // Tetap berlaku saat app dibuka ulang di hari yang sama.
    TestHelpers.applyAt(store, records, 12000, TestHelpers.NOW + TestHelpers.HOUR);
    Test.assertEqual(store.agilityXp, 0);
    Test.assertEqual(store.quackCoins, 5);
    return true;
}
