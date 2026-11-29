import Toybox.Lang;

// Expedition trails. EP is per biome and never lost when the active biome changes.
module ExpeditionEngine {
    const MS = [100, 250, 400, 600];

    function ticketCap(eng as GameEngine) as Number { return 5 + (eng.equip[1] == 1 ? 2 : 0); }

    function addTickets(eng as GameEngine, n as Number) as Void {
        eng.tickets = Util.clamp(eng.tickets + n, 0, ticketCap(eng));
    }

    function progress(eng as GameEngine) as Number {
        return Util.clamp(eng.ep[eng.biome] * 100 / MS[3], 0, 100);
    }

    function nextMs(eng as GameEngine) as Number {
        var e = eng.ep[eng.biome];
        for (var i = 0; i < MS.size(); i++) { if (e < MS[i]) { return MS[i]; } }
        return MS[3];
    }

    function addEp(eng as GameEngine, amount as Number) as Void {
        if (amount <= 0) { return; }
        var b = eng.biome;
        eng.ep[b] += amount;
        for (var i = 0; i < MS.size(); i++) {
            if (eng.ep[b] < MS[i]) { break; }
            var key = "ms" + b.toString() + "_" + MS[i].toString();
            if (!eng.grant(key, 0, 0, 0)) { continue; }
            if (i < 3) {
                addTickets(eng, 1);
                eng.card("MILESTONE", MS[i].toString() + " EP",
                    ["+1 encounter ticket"], 0, 0, MushroomPalette.AQUA);
            } else {
                eng.expDone[b] = 1;
                eng.expeditions += 1;
                addTickets(eng, 1);
                eng.grant("ex" + b.toString(), 80, 0, 0);
                eng.pityLegend += 10;
                eng.card("TRAIL COMPLETE", BiomeData.short(b) + " 600 EP",
                    ["+80 coins", "A rare light moves between the trees"],
                    0, 0, MushroomPalette.GOLD);
            }
        }
        if (eng.ep[b] > MS[3]) { eng.ep[b] = MS[3]; }
        checkUnlocks(eng);
    }

    function biomeCount(eng as GameEngine, b as Number) as Number { return CollectionService.biomeCount(eng, b); }

    function unlocked(eng as GameEngine, i as Number) as Boolean {
        if (i == 0) { return true; }
        if (i == 1) { return biomeCount(eng, 0) >= 6; }
        if (i == 2) { return eng.expDone[1] == 1; }
        if (i == 3) { return biomeCount(eng, 0) + biomeCount(eng, 1) >= 20; }
        return CollectionService.dexCount(eng) >= 40;
    }

    function maxUnlocked(eng as GameEngine) as Number {
        var n = 0;
        for (var i = 0; i < BiomeData.COUNT; i++) { if (unlocked(eng, i)) { n = i; } }
        return n;
    }

    // Per-trail requirement. The Field Compass unlocks the exact wording;
    // without it the locked rows stay deliberately vague.
    function hintFor(eng as GameEngine, i as Number) as String {
        if (i <= 0) { return "Open from the start"; }
        if (eng.equip[2] != 1) { return "Compass unlocks trail hints"; }
        if (i == 1) { return "Glowcap: 6 Mosswood species"; }
        if (i == 2) { return "Rainroot: finish Glowcap trail"; }
        if (i == 3) { return "Emberbark: 20 species in first two biomes"; }
        return "Moonveil: 40 species total";
    }

    function checkUnlocks(eng as GameEngine) as Void {
        for (var i = 1; i < BiomeData.COUNT; i++) {
            if (!unlocked(eng, i)) { continue; }
            if (eng.grant("ub" + i.toString(), 50, 0, 0)) {
                eng.card("NEW BIOME", BiomeData.name(i),
                    [BiomeData.desc(i), "+50 coins"], 0, 0, BiomeData.accent(i));
                Util.buzz(eng, 200);
            }
        }
    }
}
