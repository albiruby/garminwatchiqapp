import Toybox.Lang;

module GameConfig {
    const SAVE_VERSION = 1;
    const TOTAL_SPECIES = 60;
    const SPECIES_PER_BIOME = 12;
    const LAUNCH_PER_BIOME = 10;
    const BIOME_COUNT = 5;
    const POT_COUNT = 4;

    // Pot states
    const POT_LOCKED = 0;
    const POT_EMPTY  = 1;
    const POT_SPORE  = 2;
    const POT_SPROUT = 3;
    const POT_BLOOM  = 4;

    // Rarity IDs
    const RARITY_COMMON    = 0;
    const RARITY_UNCOMMON  = 1;
    const RARITY_RARE      = 2;
    const RARITY_EPIC      = 3;
    const RARITY_LEGENDARY = 4;

    // Growth thresholds (points needed to reach BLOOM = 100)
    // 1 step = 0.05 growth (2,000 steps blooms all active pots), 1 active min = 2 growth
    // 1 manual water tap = 25 growth (35 with Water Can +)
    const GROWTH_SPROUT = 40;
    const GROWTH_BLOOM  = 100;
    const STEPS_PER_GROWTH = 20;
    const ACTIVE_MIN_GROWTH = 2;
    const WATER_BASE_BOOST = 25;
    const WATER_UPGRADE_BOOST = 35;
    const WATER_COOLDOWN_SEC = 180; // 3 minutes between free water taps per pot (keeps it cozy, non-spammy)

    // Biome names
    const BIOME_NAMES = [
        "MOSSWOOD",
        "GLOWCAP",
        "RAINROOT",
        "EMBERBARK",
        "MOONVEIL"
    ];

    // Species required in previous biome (or total) to unlock next biome
    // Biome 0: 0, Biome 1: 6 total, Biome 2: 16 total, Biome 3: 28 total, Biome 4: 42 total
    const BIOME_UNLOCK_TOTAL = [0, 6, 16, 28, 42];

    // Coin rewards by rarity
    const RARITY_COINS = [12, 18, 28, 45, 75];
    const RARITY_NAMES = ["COMMON", "UNCOMMON", "RARE", "EPIC", "LEGEND"];

    // Store items: [id, label, cost, isToggleable]
    // 0: Pot #3, 1: Pot #4, 2: Water Can +, 3: Night Lantern, 4: Biome Compass, 5: Rare Magnifier, 6: Rich Compost
    const STORE_COUNT = 7;
    const STORE_NAMES = [
        "POT #3",
        "POT #4",
        "CAN +",
        "LANTERN",
        "COMPASS",
        "MAGNIFIER",
        "COMPOST"
    ];
    const STORE_COSTS = [80, 180, 120, 100, 160, 220, 140];
    const STORE_DESC = [
        "3RD POT",
        "4TH POT",
        "WATER +10",
        "NIGHT VAR",
        "NEW ODDS+",
        "RARE +15%",
        "GROW +25%"
    ];

    // 25 One-Time Milestone Quests: [type, target, rewardCoins, label]
    // Types: 0=totalHarvests, 1=uniqueSpecies, 2=totalWaters, 3=totalSteps, 4=storeOwnedCount, 5=biomesUnlocked
    const QUEST_COUNT = 25;
    const QUEST_TYPES = [
        0, 2, 1, 4, 3,
        1, 0, 5, 2, 3,
        1, 4, 0, 5, 1,
        2, 3, 4, 5, 1,
        0, 3, 5, 1, 1
    ];
    const QUEST_TARGETS = [
        1, 3, 3, 1, 2000,
        6, 8, 2, 12, 10000,
        12, 2, 18, 3, 20,
        25, 25000, 4, 4, 30,
        35, 50000, 5, 48, 60
    ];
    const QUEST_REWARDS = [
        25, 20, 30, 40, 30,
        40, 35, 50, 35, 50,
        60, 50, 50, 65, 70,
        55, 75, 80, 90, 90,
        85, 100, 120, 150, 250
    ];
    const QUEST_LABELS = [
        "HARVEST 1", "WATER 3X", "FIND 3 SP", "BUY 1 ITEM", "2K STEPS",
        "FIND 6 SP", "HARVEST 8", "2 BIOMES", "WATER 12X", "10K STEPS",
        "FIND 12 SP", "BUY 2 ITEM", "HARVEST 18", "3 BIOMES", "FIND 20 SP",
        "WATER 25X", "25K STEPS", "BUY 4 ITEM", "4 BIOMES", "FIND 30 SP",
        "HARVEST 35", "50K STEPS", "5 BIOMES", "FIND 48 SP", "ALL 60 SP"
    ];
}
