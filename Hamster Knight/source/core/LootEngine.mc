import Toybox.Lang;
import Toybox.Math;

//! What a chest or a shop purchase gave.
class LootResult {
    var gearId as Number;
    var isNew as Boolean;
    var coins as Number;

    function initialize(gear as Number, fresh as Boolean, coinReward as Number) {
        gearId = gear;
        isNew = fresh;
        coins = coinReward;
    }
}

//! BR-003: weighted chest loot, duplicates and the Acorn Coin shop.
module LootEngine {
    //! Opens one pending chest. The caller saves the state right after.
    function openChest(state as SaveState) as LootResult? {
        if (state.pendingChests < 1) {
            return null;
        }
        state.pendingChests -= 1;
        StepEconomy.settleChests(state);
        return grant(state, pickByRoll(state, roll(totalWeight(state, false)), false));
    }

    //! Special chest: random, but always a missing gear.
    function buySpecialChest(state as SaveState) as LootResult? {
        var total = totalWeight(state, true);
        if (total == 0 || state.acornCoins < GameData.SPECIAL_CHEST_PRICE) {
            return null;
        }
        state.acornCoins -= GameData.SPECIAL_CHEST_PRICE;
        return grant(state, pickByRoll(state, roll(total), true));
    }

    //! Crafts one chosen missing gear.
    function craftGear(state as SaveState, gearId as Number) as LootResult? {
        var price = GameData.CRAFT_PRICE[GameData.gearTier(gearId)];
        if (state.ownsGear(gearId) || state.acornCoins < price) {
            return null;
        }
        state.acornCoins -= price;
        return grant(state, gearId);
    }

    function grant(state as SaveState, gearId as Number) as LootResult {
        if (state.ownsGear(gearId)) {
            var coins = GameData.DUPLICATE_COINS[GameData.gearTier(gearId)];
            state.acornCoins += coins;
            return new LootResult(gearId, false, coins);
        }
        state.addGear(gearId);
        return new LootResult(gearId, true, 0);
    }

    function weightOf(state as SaveState, gearId as Number, missingOnly as Boolean) as Number {
        var weight = GameData.TIER_WEIGHT[GameData.gearTier(gearId)];
        if (!state.ownsGear(gearId)) {
            return weight * GameData.NEW_GEAR_FACTOR;
        }
        return missingOnly ? 0 : weight;
    }

    function totalWeight(state as SaveState, missingOnly as Boolean) as Number {
        var total = 0;
        for (var id = 0; id < GameData.GEAR_COUNT; id++) {
            total += weightOf(state, id, missingOnly);
        }
        return total;
    }

    //! value is 0 <= value < totalWeight().
    function pickByRoll(state as SaveState, value as Number, missingOnly as Boolean) as Number {
        var picked = 0;
        for (var id = 0; id < GameData.GEAR_COUNT; id++) {
            var weight = weightOf(state, id, missingOnly);
            if (weight > 0) {
                picked = id;
                if (value < weight) {
                    break;
                }
                value -= weight;
            }
        }
        return picked;
    }

    function roll(total as Number) as Number {
        return (Math.rand() & 0x7FFFFFFF) % total;
    }
}
