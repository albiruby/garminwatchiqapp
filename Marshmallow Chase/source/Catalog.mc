import Toybox.Lang;

// Data koleksi dan ekonomi yang dikunci di Fase 0 (docs/FASE-0.md).
module Catalog {

    const RUNNER_COUNT = 24;
    const MONSTER_COUNT = 6;
    const STARTER_ID = 0;

    // Runner ID = spesies * 6 + kostum.
    // Spesies: 0 Kelinci, 1 Rubah, 2 Bebek, 3 Hamster.
    // Kostum: 0 Polos, 1 Syal, 2 Piyama, 3 Jas Hujan, 4 Astronaut, 5 Mahkota.
    const OUTFITS_PER_SPECIES = 6;

    enum Tier {
        TIER_COMMON = 0,
        TIER_RARE = 1,
        TIER_EPIC = 2
    }

    const CHEST_50_COINS = 30;
    const CHEST_100_COINS = 70;

    // Persen. Hanya peti 100% yang bisa menjatuhkan skin.
    const DROP_CHANCE = 15;
    const DROP_COMMON = 70;
    const DROP_RARE = 25;

    function runnerTier(id as Number) as Tier {
        var outfit = id % OUTFITS_PER_SPECIES;
        if (outfit <= 2) {
            return TIER_COMMON;
        }
        return outfit <= 4 ? TIER_RARE : TIER_EPIC;
    }

    function runnerPrice(id as Number) as Number {
        if (id == STARTER_ID) {
            return 0;
        }
        return [200, 400, 800][runnerTier(id)];
    }

    // 0 Putih, 1 Choco Puff, 2 Matcha Mochi, 3 Rainbow, 4 Ghost, 5 Golden.
    function monsterPrice(id as Number) as Number {
        return [0, 300, 400, 600, 800, 1000][id];
    }
}

// Kepemilikan disimpan sebagai bitmask dalam satu Number (DR-004).
module Ownership {

    function contains(mask as Number, id as Number) as Boolean {
        return (mask & (1 << id)) != 0;
    }

    function add(mask as Number, id as Number) as Number {
        return mask | (1 << id);
    }

    function count(mask as Number, total as Number) as Number {
        var n = 0;
        for (var id = 0; id < total; id++) {
            if (contains(mask, id)) {
                n++;
            }
        }
        return n;
    }

    // Buang bit di luar katalog dan pastikan karakter awal selalu dimiliki.
    function sanitize(mask as Number, total as Number) as Number {
        return add(mask & ((1 << total) - 1), Catalog.STARTER_ID);
    }
}
