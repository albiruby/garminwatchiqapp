import Toybox.Lang;
import Toybox.Math;

//! Unlocking dishes (BR-002).
module Cooking {
    const RANDOM_COST = 30;
    const DUPLICATE_REFUND = 15;
    const PICK_COST = 80;
    const NEW_WEIGHT = 3;

    //! Sum of the weights in one category: 3 per missing dish, 1 per owned dish.
    function totalWeight(mask as Array<Number>, category as Number) as Number {
        var first = category * GameData.PER_CATEGORY;
        var owned = Bits.count(mask, first, first + GameData.PER_CATEGORY);
        return owned + (GameData.PER_CATEGORY - owned) * NEW_WEIGHT;
    }

    //! @param roll 0 <= roll < totalWeight
    function pick(mask as Array<Number>, category as Number, roll as Number) as Number {
        var first = category * GameData.PER_CATEGORY;
        var last = first + GameData.PER_CATEGORY - 1;
        for (var id = first; id < last; id++) {
            roll -= Bits.test(mask, id) ? 1 : NEW_WEIGHT;
            if (roll < 0) {
                return id;
            }
        }
        return last;
    }

    function canCook(category as Number) as Boolean {
        return Store.coins >= RANDOM_COST && !isComplete(category);
    }

    function canPick(category as Number) as Boolean {
        return Store.coins >= PICK_COST && !isComplete(category);
    }

    function isComplete(category as Number) as Boolean {
        return Store.countCategory(category) == GameData.PER_CATEGORY;
    }

    //! Pays 30 coins for a random dish.
    //! @return [dish id, 1 if new else 0], or null if it is not allowed
    function cookRandom(category as Number) as Array<Number>? {
        if (!canCook(category)) {
            return null;
        }
        var roll = Math.rand() % totalWeight(Store.dishMask, category);
        return serve(pick(Store.dishMask, category, roll));
    }

    //! Books the result of a random cook.
    function serve(id as Number) as Array<Number> {
        var isNew = !Store.hasDish(id);
        Store.addCoins(isNew ? -RANDOM_COST : DUPLICATE_REFUND - RANDOM_COST);
        if (isNew) {
            Store.addDish(id);
        }
        return [id, isNew ? 1 : 0] as Array<Number>;
    }

    //! Pays 80 coins for one chosen dish.
    function buy(id as Number) as Boolean {
        if (Store.coins < PICK_COST || Store.hasDish(id)) {
            return false;
        }
        Store.addCoins(-PICK_COST);
        Store.addDish(id);
        return true;
    }
}
