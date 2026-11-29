import Toybox.Lang;

// MycoDex: discovery, variants, hidden species, hints.
module CollectionService {
    function dexCount(eng as GameEngine) as Number {
        var n = 0;
        for (var i = 0; i < eng.dex.size(); i++) { if (eng.dex[i] != 0) { n++; } }
        return n;
    }

    function p0Count(eng as GameEngine, b as Number) as Number {
        var n = 0;
        var pool = SpeciesData.pool(b, true);
        for (var i = 0; i < pool.size(); i++) { if (eng.dex[pool[i]] != 0) { n++; } }
        return n;
    }

    function p0Complete(eng as GameEngine, b as Number) as Boolean {
        return p0Count(eng, b) >= SpeciesData.pool(b, true).size();
    }

    // Ten launch species, plus the two hidden species after the launch set is complete.
    function poolFor(eng as GameEngine, b as Number) as Array<Number> {
        var out = [] as Array<Number>;
        var base = SpeciesData.pool(b, true);
        for (var i = 0; i < base.size(); i++) { out.add(base[i]); }
        if (p0Complete(eng, b)) {
            var all = SpeciesData.pool(b, false);
            for (var i = 0; i < all.size(); i++) {
                if (SpeciesData.LAUNCH[all[i]] == 1) { out.add(all[i]); }
            }
        }
        return out;
    }

    function biomeCount(eng as GameEngine, b as Number) as Number {
        var n = 0;
        var pool = poolFor(eng, b);
        for (var i = 0; i < pool.size(); i++) { if (eng.dex[pool[i]] != 0) { n++; } }
        return n;
    }

    function biomeComplete(eng as GameEngine, b as Number) as Boolean {
        return biomeCount(eng, b) >= poolFor(eng, b).size();
    }

    // Variant type for rendering: 0 none, 1 nocturnal, 2 seasonal.
    function variantCode(eng as GameEngine, sp as Number) as Number {
        if (eng.vars[sp] == 0) { return 0; }
        return SpeciesData.VAR[sp];
    }

    function checkBiomeReward(eng as GameEngine, b as Number) as Void {
        if (!p0Complete(eng, b)) { return; }
        if (eng.grant("dex" + b.toString(), 100, 0, 0)) {
            eng.biomeReward = BiomeData.name(b);
        }
    }

    function discoveryHint(sp as Number) as String {
        var d = SpeciesData.DISC[sp];
        if (d == 0) { return "Starter species"; }
        if (d == 1) { return "Appears near 100 EP"; }
        if (d == 2) { return "Appears near 250 EP"; }
        if (d == 3) { return "Appears near 400 EP"; }
        if (d == 4) { return "Appears after 19:00"; }
        if (d == 5) { return "Appears after the biome is cleared"; }
        return "Rare encounter only";
    }

    // Returns "new", "variant", or "dupe".
    function discover(eng as GameEngine, sp as Number, night as Boolean) as String {
        if (eng.dex[sp] == 0) {
            eng.dex[sp] = 1;
            eng.discoveries += 1;
            checkBiomeReward(eng, SpeciesData.BIOME[sp]);
            return "new";
        }
        if (eng.vars[sp] == 0 && SpeciesData.VAR[sp] > 0 &&
            (night || SpeciesData.VAR[sp] == 2)) {
            var chance = 25 + (eng.equip[0] == 1 ? 15 : 0);
            if (Util.rnd(100) < chance) {
                eng.vars[sp] = 1;
                eng.nightVars += 1;
                return "variant";
            }
        }
        return "dupe";
    }
}
