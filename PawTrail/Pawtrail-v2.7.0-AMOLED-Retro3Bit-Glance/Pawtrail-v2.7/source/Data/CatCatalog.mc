import Toybox.Lang;

// 36 Real Cat Breeds across 5 Room Habitats (100% authentic breeds, including #36 Nebelung)
// Palette indices: [0=outline, 1=primary, 2=shade, 3=highlight/stripe, 4=belly/paws, 5=eyeWhite, 6=eyePupil]
module CatCatalog {
    const TOTAL_SPECIES = 36;
    const TOTAL_HABITATS = 5;

    const HABITAT_COST = [0, 180, 360, 600, 950];

    const NAMES = [
        // Habitat 0: Living Room (0..7)
        "Orange Tabby", "Tuxedo", "Calico", "Scottish Fold",
        "British Shorthair", "Ragdoll", "Persian", "Maine Coon",
        // Habitat 1: Sunroom (8..14)
        "Siamese", "Abyssinian", "Bengal", "Savannah",
        "Somali", "Burmese", "Tonkinese",
        // Habitat 2: Mystic Attic (15..21)
        "Bombay", "Russian Blue", "Sphynx", "Korat",
        "Chartreux", "Devon Rex", "Lykoi",
        // Habitat 3: Snowy Cabin (22..28)
        "Norwegian Forest", "Siberian", "Turkish Van", "Birman",
        "Himalayan", "Snowshoe", "Ragamuffin",
        // Habitat 4: Night Rooftop (29..35)
        "Japanese Bobtail", "Manx", "American Curl", "Singapura",
        "Ocicat", "Turkish Angora", "Nebelung"
    ];

    const HABITATS = [
        0, 0, 0, 0, 0, 0, 0, 0,
        1, 1, 1, 1, 1, 1, 1,
        2, 2, 2, 2, 2, 2, 2,
        3, 3, 3, 3, 3, 3, 3,
        4, 4, 4, 4, 4, 4, 4
    ];

    const RARITIES = [
        0, 0, 0, 1, 1, 1, 2, 3,
        0, 0, 1, 2, 1, 1, 2,
        0, 1, 2, 1, 1, 2, 3,
        0, 1, 1, 1, 2, 2, 3,
        0, 1, 1, 2, 2, 2, 3
    ];

    // 1 = Longhair/Fluffy animation build, 0 = Classic/Sleek animation build
    const FLUFFY_FLAG = [
        0, 0, 0, 0, 0, 1, 1, 1,
        0, 0, 0, 0, 1, 0, 0,
        0, 0, 0, 0, 0, 0, 0,
        1, 1, 1, 1, 1, 0, 1,
        0, 0, 0, 0, 0, 1, 1
    ];

    const IDLE_STYLE = [
        0, 0, 0, 2, 1, 1, 1, 1,
        2, 2, 3, 3, 1, 2, 2,
        0, 2, 2, 0, 1, 2, 3,
        1, 1, 1, 1, 1, 0, 1,
        3, 3, 2, 2, 3, 1, 1
    ];

    const PALETTES = [
        // 0..7 Living Room
        [0x1A1008, 0xEB8A34, 0xB85D19, 0xFFC067, 0xFFF0DC, 0xFFFFFF, 0x261B14],
        [0x1A1008, 0x2B2F3A, 0x1A1D26, 0x474E5E, 0xF5F7FA, 0xE8F5B0, 0x14181E],
        [0x1A1008, 0xF4ECE1, 0xD46A28, 0x352924, 0xFFF9F2, 0xFFF2B2, 0x1E1510],
        [0x1A1008, 0x9CA6B4, 0x6F7A8A, 0xC4CDD8, 0xEAEFF5, 0xFFD97D, 0x241B14],
        [0x1A1008, 0x6B7D96, 0x4A5A70, 0x8FA3BD, 0xCBD6E6, 0xFFB84D, 0x1E1916],
        [0x1A1008, 0xEFE6DA, 0x7A6657, 0xCBBAA8, 0xFFFFFF, 0x8AD8FF, 0x1C3B5E],
        [0x1A1008, 0xF6D9B4, 0xCFA778, 0xFFECCF, 0xFFF9F0, 0xFFCC66, 0x241B14],
        [0x1A1008, 0x8A6343, 0x593C25, 0xB88A60, 0xE8D4BE, 0xB9F27C, 0x1C140E],
        // 8..14 Sunroom
        [0x1A1008, 0xEFE3CE, 0x4C3B32, 0xD1BE9F, 0xFFF8EC, 0x70C8FF, 0x173A5E],
        [0x1A1008, 0xC46A34, 0x8A3F18, 0xE69255, 0xF5CFA4, 0xC2F279, 0x211812],
        [0x1A1008, 0xD99238, 0x6B3C14, 0xF5BC62, 0xFAE5C0, 0xA8EB70, 0x1E1610],
        [0x1A1008, 0xD4AC64, 0x5E421B, 0xF0CE86, 0xFAF0D7, 0xE0F584, 0x1C1610],
        [0x1A1008, 0xBD5328, 0x7D2D12, 0xE37C46, 0xF7CE9E, 0xD4F57A, 0x201510],
        [0x1A1008, 0x6B4B3B, 0x442D22, 0x8F6A56, 0xC2A492, 0xFFD966, 0x1E1510],
        [0x1A1008, 0xB8A694, 0x69594D, 0xD9CBB9, 0xF0E6DA, 0x7CE6E0, 0x163838],
        // 15..21 Mystic Attic
        [0x1A1008, 0x23242E, 0x14151C, 0x3E4152, 0x303240, 0xFFD447, 0x1A120A],
        [0x1A1008, 0x6D8299, 0x4A5D73, 0x99B2CC, 0xB8CCE0, 0x7CF59A, 0x14331C],
        [0x1A1008, 0xE3B7A8, 0xB88778, 0xF5D2C6, 0xFCE6DF, 0x94E0FF, 0x1F2B38],
        [0x1A1008, 0x7A8BA3, 0x526178, 0xA8BAD1, 0xCFDCEB, 0x9DF57A, 0x193314],
        [0x1A1008, 0x5E6F85, 0x3D4B5E, 0x8295AD, 0xADBDCE, 0xFFAE42, 0x24160A],
        [0x1A1008, 0xD9C2AD, 0x9E846D, 0xF2E2D0, 0xFFF7EE, 0xA3F5B4, 0x1E1A16],
        [0x1A1008, 0x4E5057, 0x2C2E33, 0x7D808A, 0x9EA2AD, 0xFFE36E, 0x1A1612],
        // 22..28 Snowy Cabin
        [0x1A1008, 0xB8A696, 0x6E5D4E, 0xDDD0C3, 0xFFFFFF, 0x98F088, 0x1A2918],
        [0x1A1008, 0x9E8774, 0x5E4B3C, 0xC9B4A1, 0xF7F1EB, 0xB5F084, 0x1E1A14],
        [0x1A1008, 0xF5F5F7, 0xD16B34, 0xE6955A, 0xFFFFFF, 0x7CCEFF, 0x1B354A],
        [0x1A1008, 0xF2EAD8, 0x6E5544, 0xD4C3A8, 0xFFFFFF, 0x6CC4FF, 0x153554],
        [0x1A1008, 0xEFECE6, 0x594A42, 0xC9BFB5, 0xFFFFFF, 0x75D1FF, 0x163959],
        [0x1A1008, 0xA8886F, 0x543E30, 0xCCAFA0, 0xFFFFFF, 0x7ACFFF, 0x193654],
        [0x1A1008, 0xD6B494, 0x8C6B4F, 0xF0D7BE, 0xFFF7F0, 0x94F0C8, 0x1A2E26],
        // 29..35 Night Rooftop
        [0x1A1008, 0xF7F2EA, 0xD44D2C, 0x332B29, 0xFFFFFF, 0xFFD966, 0x1E1612],
        [0x1A1008, 0x877463, 0x57483B, 0xB09B87, 0xE6DACF, 0xD9F07A, 0x1E1A14],
        [0x1A1008, 0xE0B88A, 0xA3794E, 0xF7D7B0, 0xFFF5E8, 0x8AD8FF, 0x1B3147],
        [0x1A1008, 0xD4B996, 0x8F7352, 0xEBD4B7, 0xFAF0E4, 0xB4F57A, 0x1F1A14],
        [0x1A1008, 0xC78F52, 0x6E421B, 0xE8B474, 0xF7E4C8, 0xFFE066, 0x211710],
        [0x1A1008, 0xF7F9FC, 0xCBD4E0, 0xFFFFFF, 0xFFFFFF, 0x82D4FF, 0x1B3957],
        [0x1A1008, 0x728399, 0x4A596E, 0xA5B6CC, 0xC8D6E6, 0x63E686, 0x10331A]
    ];

    function getName(sp as Number) as String {
        return NAMES[clampSp(sp)] as String;
    }

    function getShortName(sp as Number) as String {
        return getName(sp);
    }

    function getHabitat(sp as Number) as Number {
        return HABITATS[clampSp(sp)] as Number;
    }

    function getRarity(sp as Number) as Number {
        return RARITIES[clampSp(sp)] as Number;
    }

    function isFluffy(sp as Number) as Boolean {
        return (FLUFFY_FLAG[clampSp(sp)] as Number) == 1;
    }

    function getRarityLabel(r as Number) as String {
        if (r == 3) { return "LEG"; }
        if (r == 2) { return "EPIC"; }
        if (r == 1) { return "RARE"; }
        return "COM";
    }

    function getIdleStyle(sp as Number) as Number {
        return IDLE_STYLE[clampSp(sp)] as Number;
    }

    function getPalette(sp as Number) as Array {
        return PALETTES[clampSp(sp)] as Array;
    }

    function clampSp(sp as Number) as Number {
        if (sp < 0) { return 0; }
        if (sp >= TOTAL_SPECIES) { return TOTAL_SPECIES - 1; }
        return sp;
    }

    function pickSpeciesForHabitat(hab as Number, tier as Number, seed as Number) as Number {
        var candidates = [];
        for (var i = 0; i < TOTAL_SPECIES; i++) {
            var h = HABITATS[i] as Number;
            var r = RARITIES[i] as Number;
            if (h == hab) {
                if (tier >= 2 && r >= 1) { candidates.add(i); }
                else if (tier == 1 && r <= 2) { candidates.add(i); }
                else if (tier == 0 && r <= 1) { candidates.add(i); }
            }
        }
        if (candidates.size() == 0) {
            return (seed % TOTAL_SPECIES);
        }
        return candidates[seed % candidates.size()] as Number;
    }
}
