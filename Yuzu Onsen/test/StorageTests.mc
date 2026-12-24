import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

// NFR-004: saves survive a restart, and damaged ones are repaired field by field.

(:test)
function testFirstLaunch(logger as Test.Logger) as Boolean {
    var st = freshState();
    Test.assertEqual(st.yuzu, Config.START_YUZU);
    Test.assertEqual(st.visits.size(), GuestData.COUNT);
    Test.assertEqual(st.met(), 0);
    Test.assert(st.haptic);
    Test.assertEqual(st.breatheSec, 60);
    Test.assertEqual(st.warmth(DayClock.now()), 100);
    Test.assertEqual(Application.Storage.getValue(SaveKeys.VERSION), StorageManager.SCHEMA);
    return true;
}

(:test)
function testSaveAndLoad(logger as Test.Logger) as Boolean {
    var st = freshState();
    st.yuzu = 777;
    st.stepDate = "2026-04-14";
    st.lastSteps = 4520;
    st.carrySteps = 20;
    st.snacks = [1, 2, 3, 4];
    st.ownedDecor = 5;
    st.decor = [0, 2];
    st.ownedThemes = 3;
    st.theme = 1;
    st.guests = [3, 20];
    st.visits[35] = 9;
    st.haptic = false;
    st.breatheSec = 90;
    StorageManager.saveAll(st);
    var b = new OnsenState();
    Test.assertEqual(b.yuzu, 777);
    Test.assert(b.stepDate.equals("2026-04-14"));
    Test.assertEqual(b.lastSteps, 4520);
    Test.assertEqual(b.carrySteps, 20);
    Test.assertEqual(b.snacks[3], 4);
    Test.assertEqual(b.decor[1], 2);
    Test.assertEqual(b.theme, 1);
    Test.assertEqual(b.guests.size(), 2);
    Test.assertEqual(b.visits[35], 9);
    Test.assert(!b.haptic);
    Test.assertEqual(b.breatheSec, 90);
    StorageManager.wipe();
    return true;
}

(:test)
function testDamagedSaveIsRepaired(logger as Test.Logger) as Boolean {
    StorageManager.wipe();
    Application.Storage.setValue(SaveKeys.ECONOMY, {
        "yuzuCoins" => "lots", "lastStepDate" => 5, "lastRecordedSteps" => -20, "carrySteps" => 4000
    });
    Application.Storage.setValue(SaveKeys.POOL, {
        "activeGuestIds" => [3, 99, "x", 3, 7, 9], "activeDecorSlot1" => 4, "activeSnackId" => 50,
        "poolTheme" => 2, "waterLastWarmedEpoch" => 2147483000
    });
    Application.Storage.setValue(SaveKeys.COLLECTION, {
        "guestVisitCounts" => [2, -1, "x"], "snackInventory" => 8, "ownedDecorBitmask" => 1
    });
    Application.Storage.setValue(SaveKeys.PREFS, "broken");
    Application.Storage.setValue(SaveKeys.VERSION, "old");
    var st = new OnsenState();
    Test.assertEqual(st.yuzu, Config.START_YUZU);
    Test.assert(st.stepDate.equals(""));
    Test.assertEqual(st.lastSteps, 0);
    Test.assertEqual(st.carrySteps, 0);
    Test.assertEqual(st.guests.size(), 2);
    Test.assertEqual(st.guests[1], 7);
    Test.assertEqual(st.decor[0], -1);
    Test.assertEqual(st.snackId, -1);
    Test.assertEqual(st.theme, 0);
    Test.assert(st.warmth(DayClock.now()) == 100);
    Test.assertEqual(st.visits.size(), GuestData.COUNT);
    Test.assertEqual(st.visits[0], 2);
    Test.assertEqual(st.visits[1], 0);
    Test.assertEqual(st.snacks[0], Config.START_SNACKS[0]);
    Test.assertEqual(st.breatheSec, 60);
    Test.assertEqual(Application.Storage.getValue(SaveKeys.VERSION), StorageManager.SCHEMA);
    StorageManager.wipe();
    return true;
}

(:test)
function testResetStartsOver(logger as Test.Logger) as Boolean {
    var st = freshState();
    st.yuzu = 5000;
    st.visits[4] = 12;
    st.buyDecor(6);
    StorageManager.saveAll(st);
    st.reset();
    Test.assertEqual(st.yuzu, Config.START_YUZU);
    Test.assertEqual(st.met(), 0);
    Test.assertEqual(st.ownedDecor, 0);
    var b = new OnsenState();
    Test.assertEqual(b.yuzu, Config.START_YUZU);
    return true;
}

// The Yuzu balance never leaves 0..MAX_YUZU.
(:test)
function testBalanceLimits(logger as Test.Logger) as Boolean {
    var st = freshState();
    st.yuzu = 3;
    Test.assert(!st.pay(5));
    Test.assertEqual(st.yuzu, 3);
    st.addYuzu(Config.MAX_YUZU);
    Test.assertEqual(st.yuzu, Config.MAX_YUZU);
    return true;
}
