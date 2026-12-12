import Toybox.Lang;

module DinoData {
    const TOTAL_LINES = 20;
    const TOTAL_DINOS = 60;
    const STRIDE_DINO = 9;
    const STRIDE_MOVE = 5;

    const ELEM_NAMES as Array<String> = ["FIRE", "WATER", "NATURE", "VOLT", "ROCK", "SHADOW", "STEEL"];
    const ELEM_SHORT as Array<String> = ["FIR", "WTR", "NAT", "VLT", "RCK", "SHD", "STL"];
    const ELEM_COLORS as Array<Number> = [0xFF5533, 0x33AAFF, 0x44CC55, 0xFFCC00, 0xCC8844, 0xAA55FF, 0x99BBCC];

    const EFF_NONE   = 0;
    const EFF_BURN   = 1;
    const EFF_POISON = 2;
    const EFF_STUN   = 3;
    const EFF_SHIELD = 4;
    const EFF_HEAL   = 5;
    const EFF_ATK_UP = 6;
    const EFF_DEF_UP = 7;
    const EFF_SPD_UP = 8;
    const EFF_ATK_DN = 9;
    const EFF_DEF_DN = 10;

    const STARTER_DEX_IDS as Array<Number> = [1, 4, 7, 10, 13, 25, 28];
    const LINE_SPECIES as Array<String> = ["T-REX", "PLESIOSAURUS", "TRICERATOPS", "VELOCIRAPTOR", "ANKYLOSAURUS", "PTERODACTYL", "SPINOSAURUS", "BRACHIOSAURUS", "STEGOSAURUS", "PARASAUROLOPHUS", "CARNOTAURUS", "MOSASAURUS", "IGUANODON", "DILOPHOSAURUS", "ALLOSAURUS", "DIMETRODON", "BARYONYX", "THERIZINOSAURUS", "OVIRAPTOR", "KENTROSAURUS"];
    const LINE_UNLOCK_COINS as Array<Number> = [100, 100, 100, 100, 100, 120, 150, 150, 100, 100, 150, 180, 120, 150, 150, 120, 150, 180, 120, 180];
    const LINE_EVO_BIAS as Array<Number> = [2, 1, 2, 1, 2, 1, 2, 0, 2, 1, 1, 1, 1, 1, 2, 0, 1, 2, 1, 2];

    const DINO_NAMES as Array<String> = [
        "Pyrex", "Ignirex", "Volcanorex", "Bubblesaur", "Tideples", "Abyssios", "Sproutops", "Fernatops", "Floratops", "Zaptor", "Sparktor", "Thundraptor", "Pebblos", "Bouldylos", "Quakylos", "Cinderwing", "Flarepteryx", "Solarodon", "Frostino", "Glacispin", "Cryospino", "Twiggy", "Canopios", "Yggdrasaur", "Gloomstego", "Duskstego", "Eclipsego", "Tinysaur", "Chromeloph", "Mechaloph", "Carnokit", "Magmataur", "Infernataur", "Mosapup", "Tidalsaur", "Leviamosa", "Iguabud", "Thornodon", "Floraguana", "Dilozap", "Voltophos", "Stormloph", "Allopeb", "Cragsaur", "Terrallos", "Dimetiny", "Flaresail", "Solardon", "Baryfrost", "Glacionyx", "Cryonyx", "Theribud", "Scythezino", "Sylvazino", "Ovishade", "Lunaptor", "Eclipraptor", "Kentrotin", "Chromekent", "Aegiskent"
    ];

    // Packed [hp, atk, def, spd, elem, m0, m1, m2, m3] x 60
    const DINO_STATS as Array<Number> = [
        /* #1 Pyrex */         54, 62, 48, 52, 0, 0, 1, 16, 3,
        /* #2 Ignirex */         69, 79, 61, 67, 0, 0, 1, 16, 3,
        /* #3 Volcanorex */         85, 98, 76, 82, 0, 0, 28, 16, 3,
        /* #4 Bubblesaur */         60, 50, 56, 50, 1, 4, 5, 6, 7,
        /* #5 Tideples */         77, 64, 72, 64, 1, 4, 5, 6, 7,
        /* #6 Abyssios */         95, 79, 88, 79, 1, 4, 29, 6, 7,
        /* #7 Sproutops */         62, 54, 60, 40, 2, 8, 9, 16, 11,
        /* #8 Fernatops */         79, 69, 77, 51, 2, 8, 9, 16, 11,
        /* #9 Floratops */         98, 85, 95, 63, 2, 8, 30, 16, 11,
        /* #10 Zaptor */         48, 58, 42, 68, 3, 12, 13, 20, 15,
        /* #11 Sparktor */         61, 74, 54, 87, 3, 12, 13, 20, 15,
        /* #12 Thundraptor */         76, 92, 66, 107, 3, 12, 31, 20, 15,
        /* #13 Pebblos */         64, 54, 66, 32, 4, 16, 17, 24, 19,
        /* #14 Bouldylos */         82, 69, 84, 41, 4, 16, 17, 24, 19,
        /* #15 Quakylos */         101, 85, 104, 51, 4, 16, 32, 24, 19,
        /* #16 Cinderwing */         50, 56, 44, 66, 0, 0, 2, 12, 3,
        /* #17 Flarepteryx */         64, 72, 56, 84, 0, 0, 2, 12, 3,
        /* #18 Solarodon */         79, 88, 70, 104, 0, 0, 28, 12, 3,
        /* #19 Frostino */         56, 62, 50, 48, 1, 4, 6, 5, 3,
        /* #20 Glacispin */         72, 79, 64, 61, 1, 4, 6, 5, 3,
        /* #21 Cryospino */         88, 98, 79, 76, 1, 4, 29, 5, 3,
        /* #22 Twiggy */         70, 48, 60, 38, 2, 8, 10, 18, 11,
        /* #23 Canopios */         90, 61, 77, 49, 2, 8, 10, 18, 11,
        /* #24 Yggdrasaur */         111, 76, 95, 60, 2, 8, 30, 18, 11,
        /* #25 Gloomstego */         60, 54, 58, 44, 5, 20, 21, 16, 23,
        /* #26 Duskstego */         77, 69, 74, 56, 5, 20, 21, 16, 23,
        /* #27 Eclipsego */         95, 85, 92, 70, 5, 20, 33, 16, 23,
        /* #28 Tinysaur */         56, 52, 58, 50, 6, 24, 26, 25, 27,
        /* #29 Chromeloph */         72, 67, 74, 64, 6, 24, 26, 25, 27,
        /* #30 Mechaloph */         88, 82, 92, 79, 6, 24, 34, 25, 27,
        /* #31 Carnokit */         52, 64, 46, 56, 0, 0, 1, 20, 3,
        /* #32 Magmataur */         67, 82, 59, 72, 0, 0, 1, 20, 3,
        /* #33 Infernataur */         82, 101, 73, 88, 0, 0, 28, 20, 3,
        /* #34 Mosapup */         58, 60, 52, 50, 1, 4, 5, 20, 7,
        /* #35 Tidalsaur */         74, 77, 67, 64, 1, 4, 5, 20, 7,
        /* #36 Leviamosa */         92, 95, 82, 79, 1, 4, 29, 20, 7,
        /* #37 Iguabud */         56, 56, 52, 52, 2, 8, 9, 24, 11,
        /* #38 Thornodon */         72, 72, 67, 67, 2, 8, 9, 24, 11,
        /* #39 Floraguana */         88, 88, 82, 82, 2, 8, 30, 24, 11,
        /* #40 Dilozap */         50, 60, 44, 62, 3, 12, 14, 10, 15,
        /* #41 Voltophos */         64, 77, 56, 79, 3, 12, 14, 10, 15,
        /* #42 Stormloph */         79, 95, 70, 98, 3, 12, 31, 10, 15,
        /* #43 Allopeb */         58, 62, 54, 46, 4, 16, 17, 0, 19,
        /* #44 Cragsaur */         74, 79, 69, 59, 4, 16, 17, 0, 19,
        /* #45 Terrallos */         92, 98, 85, 73, 4, 16, 32, 0, 19,
        /* #46 Dimetiny */         58, 56, 54, 48, 0, 0, 2, 18, 3,
        /* #47 Flaresail */         74, 72, 69, 61, 0, 0, 2, 18, 3,
        /* #48 Solardon */         92, 88, 85, 76, 0, 0, 28, 18, 3,
        /* #49 Baryfrost */         54, 58, 48, 56, 1, 4, 6, 24, 7,
        /* #50 Glacionyx */         69, 74, 61, 72, 1, 4, 6, 24, 7,
        /* #51 Cryonyx */         85, 92, 76, 88, 1, 4, 29, 24, 7,
        /* #52 Theribud */         56, 64, 50, 48, 2, 8, 9, 20, 11,
        /* #53 Scythezino */         72, 82, 64, 61, 2, 8, 9, 20, 11,
        /* #54 Sylvazino */         88, 101, 79, 76, 2, 8, 30, 20, 11,
        /* #55 Ovishade */         48, 58, 44, 66, 5, 20, 22, 21, 23,
        /* #56 Lunaptor */         61, 74, 56, 84, 5, 20, 22, 21, 23,
        /* #57 Eclipraptor */         76, 92, 70, 104, 5, 20, 33, 21, 23,
        /* #58 Kentrotin */         60, 56, 66, 38, 6, 24, 25, 18, 27,
        /* #59 Chromekent */         77, 72, 84, 49, 6, 24, 25, 18, 27,
        /* #60 Aegiskent */         95, 88, 104, 60, 6, 24, 34, 18, 27,
    ];

    const MOVE_NAMES as Array<String> = [
        "Ember Bite", "Magma Fang", "Flame Burst", "Roar Up", "Aqua Jet", "Tidal Crash", "Frost Claw", "Bubble Guard", "Leaf Slash", "Vine Whip", "Spore Cloud", "Bloom Heal", "Spark Dash", "Thunder Bolt", "Static Fang", "Overcharge", "Pebble Toss", "Quake Slam", "Crystal Tail", "Stone Shell", "Dusk Swipe", "Eclipse Pulse", "Hex Gaze", "Shadow Veil", "Iron Claw", "Mecha Smash", "Sonic Horn", "Chrome Guard", "Solar Flare", "Abyss Surge", "Forest Wrath", "Storm Nova", "Meteor Crash", "Eclipse Void", "Titan Cannon"
    ];

    // Packed [elem, power, acc, eff, eff_chance] x 35
    const MOVE_DATA as Array<Number> = [
        /* 0 Ember Bite */         0, 45, 100, 0, 0,
        /* 1 Magma Fang */         0, 75, 90, 1, 25,
        /* 2 Flame Burst */         0, 60, 95, 1, 20,
        /* 3 Roar Up */         0, 0, 100, 6, 100,
        /* 4 Aqua Jet */         1, 45, 100, 0, 0,
        /* 5 Tidal Crash */         1, 75, 90, 9, 25,
        /* 6 Frost Claw */         1, 60, 95, 3, 20,
        /* 7 Bubble Guard */         1, 0, 100, 4, 100,
        /* 8 Leaf Slash */         2, 45, 100, 0, 0,
        /* 9 Vine Whip */         2, 70, 95, 10, 25,
        /* 10 Spore Cloud */         2, 50, 95, 2, 35,
        /* 11 Bloom Heal */         2, 0, 100, 5, 100,
        /* 12 Spark Dash */         3, 45, 100, 0, 0,
        /* 13 Thunder Bolt */         3, 75, 90, 3, 25,
        /* 14 Static Fang */         3, 60, 95, 3, 20,
        /* 15 Overcharge */         3, 0, 100, 8, 100,
        /* 16 Pebble Toss */         4, 45, 100, 0, 0,
        /* 17 Quake Slam */         4, 80, 85, 10, 25,
        /* 18 Crystal Tail */         4, 65, 95, 0, 0,
        /* 19 Stone Shell */         4, 0, 100, 7, 100,
        /* 20 Dusk Swipe */         5, 45, 100, 0, 0,
        /* 21 Eclipse Pulse */         5, 75, 90, 2, 25,
        /* 22 Hex Gaze */         5, 55, 95, 9, 35,
        /* 23 Shadow Veil */         5, 0, 100, 4, 100,
        /* 24 Iron Claw */         6, 45, 100, 0, 0,
        /* 25 Mecha Smash */         6, 80, 88, 10, 20,
        /* 26 Sonic Horn */         6, 60, 95, 3, 15,
        /* 27 Chrome Guard */         6, 0, 100, 7, 100,
        /* 28 Solar Flare */         0, 95, 85, 1, 30,
        /* 29 Abyss Surge */         1, 95, 85, 9, 30,
        /* 30 Forest Wrath */         2, 95, 85, 2, 30,
        /* 31 Storm Nova */         3, 95, 85, 3, 30,
        /* 32 Meteor Crash */         4, 100, 80, 10, 30,
        /* 33 Eclipse Void */         5, 95, 85, 9, 30,
        /* 34 Titan Cannon */         6, 100, 80, 10, 30,
    ];

    // 7x7 Type Chart in percent (67, 100, 150)
    const TYPE_CHART as Array<Number> = [
        /* FIRE */         67, 67, 150, 100, 67, 100, 150,
        /* WATER */         150, 67, 67, 100, 150, 100, 100,
        /* NATURE */         67, 150, 67, 100, 150, 100, 67,
        /* VOLT */         100, 150, 67, 67, 67, 100, 150,
        /* ROCK */         150, 67, 67, 150, 100, 100, 67,
        /* SHADOW */         100, 100, 100, 100, 100, 150, 67,
        /* STEEL */         67, 67, 100, 67, 150, 150, 67,
    ];

    function getName(dexId as Number) as String { return DINO_NAMES[dexId - 1]; }
    function getLineId(dexId as Number) as Number { return ((dexId - 1) / 3) + 1; }
    function getStage(dexId as Number) as Number { return ((dexId - 1) % 3) + 1; }
    function getDexId(lineId as Number, stage as Number) as Number { return ((lineId - 1) * 3) + stage; }
    function getSpecies(lineId as Number) as String { return LINE_SPECIES[lineId - 1]; }
    function getStat(dexId as Number, offset as Number) as Number { return DINO_STATS[(dexId - 1) * STRIDE_DINO + offset]; }
    function getMoveName(moveId as Number) as String { return MOVE_NAMES[moveId]; }
    function getMoveField(moveId as Number, offset as Number) as Number { return MOVE_DATA[moveId * STRIDE_MOVE + offset]; }
    function getTypeMult(atkElem as Number, defElem as Number) as Number { return TYPE_CHART[atkElem * 7 + defElem]; }

}