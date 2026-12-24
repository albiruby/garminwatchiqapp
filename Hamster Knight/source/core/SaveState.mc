import Toybox.Lang;

//! Gear slots; gear ids are grouped 15 per slot in this order.
(:glance)
module Slot {
    enum {
        WEAPON = 0,
        SHIELD = 1,
        HELM = 2,
        COUNT = 3
    }
}

//! In-memory copy of the save file (DR-001..DR-005).
(:glance)
class SaveState {
    // DR-002
    var acornCoins as Number = 0;
    var lastStepDate as Number = 0; // local date as yyyymmdd, 0 = never synced
    var lastRecordedSteps as Number = 0;
    var carrySteps as Number = 0;
    var pendingChests as Number = 0;
    // DR-003
    var activeBiomeId as Number = 0;
    var biomeStepsProgress as Array<Number>; // one counter per biome
    var unlockedBiomesBitmask as Number = 1; // bit n = biome n open, bit 5 = game finished
    var equippedWeaponId as Number = -1;
    var equippedShieldId as Number = -1;
    var equippedHelmId as Number = -1;
    // DR-004: 2 numbers x 30 bits
    var ownedGearBitmask as Array<Number>;
    // DR-005
    var hapticEnabled as Boolean = true;

    function initialize() {
        biomeStepsProgress = [0, 0, 0, 0, 0];
        ownedGearBitmask = [0, 0];
    }

    function ownsGear(gearId as Number) as Boolean {
        return (ownedGearBitmask[gearId / 30] & (1 << (gearId % 30))) != 0;
    }

    function addGear(gearId as Number) as Void {
        ownedGearBitmask[gearId / 30] |= 1 << (gearId % 30);
    }

    function ownedCount() as Number {
        var count = 0;
        for (var w = 0; w < 2; w++) {
            for (var bits = ownedGearBitmask[w]; bits != 0; bits &= bits - 1) {
                count++;
            }
        }
        return count;
    }

    function equippedId(slot as Number) as Number {
        if (slot == Slot.WEAPON) {
            return equippedWeaponId;
        }
        return slot == Slot.SHIELD ? equippedShieldId : equippedHelmId;
    }

    function equip(slot as Number, gearId as Number) as Void {
        if (slot == Slot.WEAPON) {
            equippedWeaponId = gearId;
        } else if (slot == Slot.SHIELD) {
            equippedShieldId = gearId;
        } else {
            equippedHelmId = gearId;
        }
    }

    function isBiomeUnlocked(biome as Number) as Boolean {
        return (unlockedBiomesBitmask & (1 << biome)) != 0;
    }

    //! Beating boss n sets bit n + 1.
    function isBiomeCleared(biome as Number) as Boolean {
        return isBiomeUnlocked(biome + 1);
    }

    //! The one biome whose boss is still standing, or 5 once the game is finished.
    function frontierBiome() as Number {
        var biome = 0;
        while (biome < 5 && isBiomeCleared(biome)) {
            biome++;
        }
        return biome;
    }
}
