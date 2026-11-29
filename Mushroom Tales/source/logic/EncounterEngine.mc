import Toybox.Lang;

// Minimal encounter engine: Quick Find and Pick 1 of 3. Rare is a modifier.
module EncounterEngine {
    const T_QUICK = 0;
    const T_PICK = 1;
    const TYPE_NAME = ["Quick Find", "Pick 1 of 3"];

    const BASE_W = [55, 25, 12, 6, 2];
    const RARE_W = [0, 0, 45, 40, 15];
    const BASE_W_EQUIP = [45, 25, 17, 9, 4];
    const RARE_W_EQUIP = [0, 0, 40, 42, 18];

    function weights(eng as GameEngine, rare as Boolean) as Array<Number> {
        if (eng.equip[3] == 1) { return rare ? RARE_W_EQUIP : BASE_W_EQUIP; }
        return rare ? RARE_W : BASE_W;
    }

    function rollType() as Number {
        return Util.rnd(100) < 55 ? T_QUICK : T_PICK;
    }

    function rollRarity(eng as GameEngine, rare as Boolean) as Number {
        var r;
        if (eng.pityLegend >= 50) {
            r = 4;
        } else if (eng.pityEpic >= 25) {
            r = 3 + Util.rnd(2);
        } else if (eng.pityRare >= 8) {
            r = 2 + Util.rnd(3);
        } else {
            var w = weights(eng, rare);
            var x = Util.rnd(100);
            r = 0;
            for (var i = 0; i < w.size(); i++) {
                if (x < w[i]) { r = i; break; }
                x -= w[i];
            }
        }
        eng.pityRare = (r >= 2) ? 0 : eng.pityRare + 1;
        eng.pityEpic = (r >= 3) ? 0 : eng.pityEpic + 1;
        eng.pityLegend = (r >= 4) ? 0 : eng.pityLegend + 1;
        return r;
    }

    function pickSpecies(eng as GameEngine, b as Number, rarity as Number, night as Boolean) as Number {
        var pool = CollectionService.poolFor(eng, b);
        var candidates = [] as Array<Number>;
        for (var r = rarity; r >= 0 && candidates.size() == 0; r--) {
            candidates = [] as Array<Number>;
            for (var i = 0; i < pool.size(); i++) {
                if (SpeciesData.RARITY[pool[i]] == r && eng.dex[pool[i]] == 0) {
                    candidates.add(pool[i]);
                }
            }
        }
        if (candidates.size() == 0) {
            for (var i = 0; i < pool.size(); i++) {
                if (SpeciesData.RARITY[pool[i]] == rarity) { candidates.add(pool[i]); }
            }
        }
        if (candidates.size() == 0) { candidates = pool; }
        if (night) {
            var nightPool = [] as Array<Number>;
            for (var i = 0; i < candidates.size(); i++) {
                var sp = candidates[i];
                if (SpeciesData.VAR[sp] == 1 && eng.vars[sp] == 0) { nightPool.add(sp); }
            }
            if (nightPool.size() > 0) { candidates = nightPool; }
        }
        return candidates[Util.rnd(candidates.size())];
    }

    function reward(rarity as Number) as Array<Number> {
        var c = [8, 12, 20, 35, 60];
        var s = [1, 2, 4, 8, 15];
        var x = [5, 8, 12, 20, 40];
        return [c[rarity], s[rarity], x[rarity]];
    }

    function duplicateCoins(rarity as Number) as Number {
        var c = [5, 10, 18, 30, 50];
        return c[rarity];
    }
}
