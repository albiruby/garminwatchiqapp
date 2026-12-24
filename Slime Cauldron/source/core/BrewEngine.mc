import Toybox.Lang;
import Toybox.Math;

class BrewResult {
    var id as Number;
    var isShiny as Boolean;
    var isNew as Boolean;      // slimeId baru di SlimeDex
    var isNewShiny as Boolean; // Shiny pertama untuk slimeId ini
    var coins as Number;

    function initialize(slimeId as Number, shiny as Boolean, fresh as Boolean, freshShiny as Boolean, reward as Number) {
        id = slimeId;
        isShiny = shiny;
        isNew = fresh;
        isNewShiny = freshShiny;
        coins = reward;
    }
}

//! FR-003, FR-004, FR-005 dan BR-004, BR-005, BR-009. Tidak pernah gagal (BR-007).
module BrewEngine {
    const PITY = 10;
    const CHANCE_BASE = 10;  // persen
    const CHANCE_CHARM = 50;

    function canBrew(s as GameState, element as Number, shape as Number, topping as Number) as Boolean {
        return s.stock[0][element] > 0 && s.stock[1][shape] > 0 && s.stock[2][topping] > 0;
    }

    //! Indikator resep: berapa dari 4 ekspresi yang sudah tercatat.
    function ownedCount(s as GameState, element as Number, shape as Number, topping as Number) as Number {
        var base = SlimeCodec.encode(element, shape, topping, 0);
        return BitmaskStore.countRange(s.slimeBitmask, base, base + SlimeCodec.EXPRESSIONS);
    }

    function isPity(s as GameState) as Boolean {
        return s.nonShinyStreak >= PITY;
    }

    function brew(s as GameState, element as Number, shape as Number, topping as Number, useCharm as Boolean) as BrewResult {
        return resolve(s, element, shape, topping, useCharm, Math.rand() % 100, Math.rand());
    }

    //! Inti brew dengan angka acak dari luar supaya bisa diuji.
    function resolve(s as GameState, element as Number, shape as Number, topping as Number,
                     useCharm as Boolean, shinyRoll as Number, expressionRoll as Number) as BrewResult {
        s.stock[0][element] -= 1;
        s.stock[1][shape] -= 1;
        s.stock[2][topping] -= 1;

        var chance = CHANCE_BASE;
        if (isPity(s)) {
            chance = 100;
        } else if (useCharm && s.luckyCharms > 0) {
            s.luckyCharms -= 1;
            chance = CHANCE_CHARM;
        }
        var shiny = shinyRoll < chance;
        s.nonShinyStreak = shiny ? 0 : s.nonShinyStreak + 1;

        var base = SlimeCodec.encode(element, shape, topping, 0);
        var id = base + pickExpression(s, base, shiny, expressionRoll);
        var fresh = !s.owns(id);
        var freshShiny = shiny && !s.ownsShiny(id);
        if (fresh) {
            BitmaskStore.set(s.slimeBitmask, id);
            s.totalDiscoveredCount += 1;
        }
        if (freshShiny) {
            BitmaskStore.set(s.shinyBitmask, id);
        }
        var coins = reward(fresh, shiny, freshShiny);
        s.jellyCoins += coins;
        return new BrewResult(id, shiny, fresh, freshShiny, coins);
    }

    //! BR-005
    function reward(fresh as Boolean, shiny as Boolean, freshShiny as Boolean) as Number {
        if (freshShiny) {
            return 40;
        }
        if (shiny) {
            return 30;
        }
        return fresh ? 15 : 10;
    }

    //! BR-009: ekspresi yang belum dimiliki didahulukan.
    function pickExpression(s as GameState, base as Number, shiny as Boolean, roll as Number) as Number {
        var pool = missing(s.slimeBitmask, base);
        if (pool.size() == 0 && shiny) {
            pool = missing(s.shinyBitmask, base);
        }
        return pool.size() == 0 ? roll % SlimeCodec.EXPRESSIONS : pool[roll % pool.size()];
    }

    function missing(words as Array<Number>, base as Number) as Array<Number> {
        var pool = [] as Array<Number>;
        for (var x = 0; x < SlimeCodec.EXPRESSIONS; x++) {
            if (!BitmaskStore.isSet(words, base + x)) {
                pool.add(x);
            }
        }
        return pool;
    }
}
