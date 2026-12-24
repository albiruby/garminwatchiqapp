import Toybox.Lang;
import Toybox.Test;

(:test)
module CoreTests {
    function fresh(chests as Number, carry as Number) as SaveState {
        var s = new SaveState();
        s.pendingChests = chests;
        s.carrySteps = carry;
        return s;
    }

    function ownAll(s as SaveState) as Void {
        for (var id = 0; id < GameData.GEAR_COUNT; id++) {
            s.addGear(id);
        }
    }
}

// ---------------------------------------------------------------- BR-001 / FR-002

(:test)
function stepsBecomeChestsAndCarry(logger as Logger) as Boolean {
    var s = new SaveState();
    StepEconomy.credit(s, StepEconomy.takeDelta(s, 20261224, 2500, []));
    Test.assertEqual(s.pendingChests, 2);
    Test.assertEqual(s.carrySteps, 500);
    Test.assertEqual(s.biomeStepsProgress[0], 2500);
    return true;
}

(:test)
function carryIsUsedByNextSync(logger as Logger) as Boolean {
    var s = CoreTests.fresh(0, 0);
    StepEconomy.credit(s, StepEconomy.takeDelta(s, 20261224, 2500, []));
    StepEconomy.credit(s, StepEconomy.takeDelta(s, 20261224, 3000, []));
    Test.assertEqual(s.pendingChests, 3);
    Test.assertEqual(s.carrySteps, 0);
    return true;
}

(:test)
function queueStopsAtTenWithoutLosingSteps(logger as Logger) as Boolean {
    var s = CoreTests.fresh(9, 0);
    StepEconomy.credit(s, 3400);
    Test.assertEqual(s.pendingChests, 10);
    Test.assertEqual(s.carrySteps, 2400);
    LootEngine.openChest(s);
    Test.assertEqual(s.pendingChests, 10);
    Test.assertEqual(s.carrySteps, 1400);
    LootEngine.openChest(s);
    LootEngine.openChest(s);
    Test.assertEqual(s.pendingChests, 9);
    Test.assertEqual(s.carrySteps, 400);
    return true;
}

(:test)
function midnightResetIsNeverNegative(logger as Logger) as Boolean {
    var s = new SaveState();
    s.lastStepDate = 20261224;
    s.lastRecordedSteps = 9000;
    Test.assertEqual(StepEconomy.takeDelta(s, 20261225, 120, []), 120);
    Test.assertEqual(s.lastRecordedSteps, 120);
    Test.assertEqual(s.lastStepDate, 20261225);
    return true;
}

(:test)
function missedDaysComeFromHistory(logger as Logger) as Boolean {
    var s = new SaveState();
    s.lastStepDate = 20261230;
    s.lastRecordedSteps = 4000;
    var history = [[20270101, 7000], [20261231, 5000], [20261230, 6500], [20261229, 8000]] as Array<StepEconomy.DaySteps>;
    // 2500 left from the 30th + 5000 + 7000 + 300 today; the 29th was already credited.
    Test.assertEqual(StepEconomy.takeDelta(s, 20270102, 300, history), 14800);
    return true;
}

(:test)
function firstLaunchIgnoresHistory(logger as Logger) as Boolean {
    var s = new SaveState();
    var history = [[20261223, 9000]] as Array<StepEconomy.DaySteps>;
    Test.assertEqual(StepEconomy.takeDelta(s, 20261224, 1500, history), 1500);
    return true;
}

(:test)
function lowerCounterOrOlderDateGivesZero(logger as Logger) as Boolean {
    var s = new SaveState();
    s.lastStepDate = 20261224;
    s.lastRecordedSteps = 5000;
    Test.assertEqual(StepEconomy.takeDelta(s, 20261224, 4000, []), 0);
    Test.assertEqual(StepEconomy.takeDelta(s, 20261220, 9000, []), 0);
    Test.assertEqual(s.lastStepDate, 20261220);
    return true;
}

// ---------------------------------------------------------------- BR-003 / FR-003

(:test)
function openingAChestUsesOneAndGivesGear(logger as Logger) as Boolean {
    var s = CoreTests.fresh(2, 0);
    var loot = LootEngine.openChest(s) as LootResult;
    Test.assertEqual(s.pendingChests, 1);
    Test.assert(loot.isNew && s.ownsGear(loot.gearId));
    Test.assertEqual(s.ownedCount(), 1);
    s.pendingChests = 0;
    Test.assert(LootEngine.openChest(s) == null);
    return true;
}

(:test)
function duplicatesPayCoinsByTier(logger as Logger) as Boolean {
    var s = new SaveState();
    CoreTests.ownAll(s);
    var ids = [0, 22, 44] as Array<Number>; // Common, Rare, Epic
    var coins = [15, 30, 60] as Array<Number>;
    for (var i = 0; i < 3; i++) {
        var before = s.acornCoins;
        var loot = LootEngine.grant(s, ids[i]);
        Test.assert(!loot.isNew);
        Test.assertEqual(loot.coins, coins[i]);
        Test.assertEqual(s.acornCoins - before, coins[i]);
    }
    return true;
}

(:test)
function missingGearWeighsThreeTimes(logger as Logger) as Boolean {
    var s = new SaveState();
    var missing = LootEngine.weightOf(s, 7, false);
    s.addGear(7);
    Test.assertEqual(missing, 3 * LootEngine.weightOf(s, 7, false));
    Test.assertEqual(LootEngine.weightOf(s, 7, true), 0);
    return true;
}

(:test)
function rollsCoverExactlyAllGear(logger as Logger) as Boolean {
    var s = new SaveState();
    s.addGear(0);
    var total = LootEngine.totalWeight(s, false);
    var seen = new SaveState();
    for (var r = 0; r < total; r++) {
        seen.addGear(LootEngine.pickByRoll(s, r, false));
    }
    Test.assertEqual(seen.ownedCount(), 45);
    Test.assertEqual(LootEngine.pickByRoll(s, total - 1, false), 44);
    return true;
}

(:test)
function shopSellsOnlyMissingGear(logger as Logger) as Boolean {
    var s = new SaveState();
    CoreTests.ownAll(s);
    s.ownedGearBitmask[1] &= ~(1 << 14); // gear 44 missing
    s.acornCoins = 199;
    Test.assert(LootEngine.buySpecialChest(s) == null);
    Test.assertEqual(s.acornCoins, 199);
    s.acornCoins = 200;
    var loot = LootEngine.buySpecialChest(s) as LootResult;
    Test.assertEqual(loot.gearId, 44);
    Test.assert(loot.isNew);
    Test.assertEqual(s.acornCoins, 0);
    s.acornCoins = 9999;
    Test.assert(LootEngine.buySpecialChest(s) == null);
    Test.assert(LootEngine.craftGear(s, 3) == null);
    Test.assertEqual(s.acornCoins, 9999);
    return true;
}

(:test)
function craftingPaysTierPrice(logger as Logger) as Boolean {
    var s = new SaveState();
    s.acornCoins = 400;
    Test.assert(LootEngine.craftGear(s, 14) != null);
    Test.assertEqual(s.acornCoins, 0);
    Test.assert(s.ownsGear(14));
    Test.assert(LootEngine.craftGear(s, 0) == null);
    return true;
}

// ---------------------------------------------------------------- BR-004 / FR-004

(:test)
function bossNeedsStepsAndPower(logger as Logger) as Boolean {
    var s = new SaveState();
    s.biomeStepsProgress[0] = 2999;
    Test.assert(!BossLogic.isBossReady(s));
    s.biomeStepsProgress[0] = 3000;
    Test.assert(BossLogic.isBossReady(s));
    s.addGear(5);
    s.equip(Slot.WEAPON, 5); // power 7, boss 1 needs 8
    Test.assertEqual(BossLogic.totalPower(s), 7);
    Test.assert(!BossLogic.clash(s));
    s.addGear(6);
    s.equip(Slot.WEAPON, 6); // power 8, exactly the threshold
    Test.assert(BossLogic.clash(s));
    return true;
}

(:test)
function losingCostsNothing(logger as Logger) as Boolean {
    var s = CoreTests.fresh(3, 450);
    s.biomeStepsProgress[0] = 3200;
    s.acornCoins = 77;
    var before = StorageManager.encode(s).toString();
    Test.assert(!BossLogic.clash(s));
    Test.assertEqual(StorageManager.encode(s).toString(), before);
    return true;
}

(:test)
function winningUnlocksNextBiomeAndPaysChests(logger as Logger) as Boolean {
    var s = CoreTests.fresh(9, 100);
    CoreTests.ownAll(s);
    for (var slot = 0; slot < 3; slot++) {
        s.equip(slot, slot * 15 + 14);
    }
    s.biomeStepsProgress[0] = 3700;
    Test.assert(BossLogic.clash(s));
    Test.assert(s.isBiomeUnlocked(1) && s.isBiomeCleared(0) && !s.isBiomeUnlocked(2));
    Test.assertEqual(s.activeBiomeId, 1);
    Test.assertEqual(s.biomeStepsProgress[1], 700);
    Test.assertEqual(s.pendingChests, 10);
    Test.assertEqual(s.carrySteps, 1100); // second bonus chest waits in carry
    return true;
}

(:test)
function allFiveBossesAreBeatable(logger as Logger) as Boolean {
    var s = new SaveState();
    CoreTests.ownAll(s);
    for (var slot = 0; slot < 3; slot++) {
        s.equip(slot, slot * 15 + 14);
    }
    for (var biome = 0; biome < 5; biome++) {
        Test.assertEqual(s.frontierBiome(), biome);
        StepEconomy.credit(s, GameData.BIOME_TARGETS[biome]);
        Test.assert(BossLogic.clash(s));
    }
    Test.assertEqual(s.frontierBiome(), 5);
    Test.assertEqual(s.activeBiomeId, 4);
    Test.assert(!BossLogic.isBossReady(s));
    StepEconomy.credit(s, 5000); // steps still pay chests after the ending
    return true;
}

(:test)
function hintsPointAtTheRightSlot(logger as Logger) as Boolean {
    var s = new SaveState();
    s.addGear(3);
    s.equip(Slot.WEAPON, 3);
    Test.assertEqual(BossLogic.upgradeSlot(s), -1);
    Test.assertEqual(BossLogic.weakestSlot(s), Slot.SHIELD);
    s.addGear(40);
    Test.assertEqual(BossLogic.upgradeSlot(s), Slot.HELM);
    return true;
}

// ---------------------------------------------------------------- DR-004 / NFR-004

(:test)
function bitmaskHoldsAll45Gear(logger as Logger) as Boolean {
    var s = new SaveState();
    for (var id = 0; id < 45; id++) {
        Test.assert(!s.ownsGear(id));
        s.addGear(id);
        Test.assert(s.ownsGear(id));
        Test.assertEqual(s.ownedCount(), id + 1);
    }
    Test.assertEqual(s.ownedGearBitmask[0], 0x3FFFFFFF);
    Test.assertEqual(s.ownedGearBitmask[1], 0x7FFF);
    return true;
}

(:test)
function saveSurvivesEncodeDecode(logger as Logger) as Boolean {
    var s = CoreTests.fresh(4, 321);
    s.acornCoins = 95;
    s.addGear(2);
    s.addGear(31);
    s.equip(Slot.WEAPON, 2);
    s.equip(Slot.HELM, 31);
    s.unlockedBiomesBitmask = 7;
    s.activeBiomeId = 2;
    s.biomeStepsProgress = [3000, 5000, 640, 0, 0];
    s.hapticEnabled = false;
    var copy = StorageManager.decode(StorageManager.encode(s));
    Test.assertEqual(StorageManager.encode(copy).toString(), StorageManager.encode(s).toString());
    return true;
}

(:test)
function damagedSaveFallsBackSafely(logger as Logger) as Boolean {
    var s = StorageManager.decode({
        "pendingChests" => -4,
        "carrySteps" => "oops",
        "activeBiomeId" => 3,
        "equippedWeaponId" => 9,
        "ownedGearBitmask" => [1]
    });
    Test.assertEqual(s.pendingChests, 0);
    Test.assertEqual(s.carrySteps, 0);
    Test.assertEqual(s.activeBiomeId, 0); // biome 3 is locked
    Test.assertEqual(s.equippedWeaponId, -1); // gear 9 is not owned
    Test.assert(s.ownsGear(0) && !s.ownsGear(30));
    return true;
}

(:test)
function everyGearStaysAttachedToTheHamster(logger as Logger) as Boolean {
    // Release blocker "floating gear": each gear box must overlap the 24x24 body in all frames.
    for (var frame = 0; frame < 4; frame++) {
        for (var slot = 0; slot < 3; slot++) {
            var x = GameData.ANCHORS[frame * 6 + slot * 2] - GameData.PIVOTS[slot * 2];
            var y = GameData.ANCHORS[frame * 6 + slot * 2 + 1] - GameData.PIVOTS[slot * 2 + 1];
            Test.assert(x < 23 && x + GameData.GEAR_SIZE[slot * 2] > 1);
            Test.assert(y < 23 && y + GameData.GEAR_SIZE[slot * 2 + 1] > 1);
        }
    }
    return true;
}
