import Toybox.Lang;

//! BR-002 / BR-004: boss readiness, the power check and its zero-penalty outcome.
module BossLogic {
    function totalPower(state as SaveState) as Number {
        return GameData.gearPower(state.equippedWeaponId)
            + GameData.gearPower(state.equippedShieldId)
            + GameData.gearPower(state.equippedHelmId);
    }

    //! The BOSS! button shows only in the biome whose boss is still standing.
    function isBossReady(state as SaveState) as Boolean {
        var biome = state.activeBiomeId;
        return biome == state.frontierBiome()
            && state.biomeStepsProgress[biome] >= GameData.BIOME_TARGETS[biome];
    }

    //! Resolves the clash. A win unlocks the next biome and pays bonus chests;
    //! a loss changes nothing at all.
    function clash(state as SaveState) as Boolean {
        var biome = state.activeBiomeId;
        if (!isBossReady(state) || totalPower(state) < GameData.BOSS_POWER[biome]) {
            return false;
        }
        var target = GameData.BIOME_TARGETS[biome];
        var extra = state.biomeStepsProgress[biome] - target;
        state.biomeStepsProgress[biome] = target;
        state.unlockedBiomesBitmask |= 1 << (biome + 1);
        if (biome < 4) {
            state.biomeStepsProgress[biome + 1] += extra;
            state.activeBiomeId = biome + 1;
        }
        StepEconomy.addChests(state, GameData.BONUS_CHESTS);
        return true;
    }

    function strongestOwned(state as SaveState, slot as Number) as Number {
        for (var id = slot * 15 + 14; id >= slot * 15; id--) {
            if (state.ownsGear(id)) {
                return id;
            }
        }
        return -1;
    }

    //! A slot where the player owns something stronger than what is worn, or -1.
    function upgradeSlot(state as SaveState) as Number {
        for (var slot = 0; slot < 3; slot++) {
            if (GameData.gearPower(strongestOwned(state, slot)) > GameData.gearPower(state.equippedId(slot))) {
                return slot;
            }
        }
        return -1;
    }

    function weakestSlot(state as SaveState) as Number {
        var weakest = 0;
        for (var slot = 1; slot < 3; slot++) {
            if (GameData.gearPower(state.equippedId(slot)) < GameData.gearPower(state.equippedId(weakest))) {
                weakest = slot;
            }
        }
        return weakest;
    }
}
