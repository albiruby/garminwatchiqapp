import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;

class GameState {
    var coins as Number = 40;
    var activeBiome as Number = 0;
    var totalSteps as Number = 0;
    var totalHarvests as Number = 0;
    var totalWaters as Number = 0;
    var daysPlayed as Number = 1;
    var lastDayKey as Number = 0;
    var lastSteps as Number = 0;
    var lastActiveMin as Number = 0;

    // Bitmasks
    var storeOwnedMask as Number = 0;   // bits 0..6
    var storeActiveMask as Number = 0;  // bits 0..6 (for toggleable gear)
    var questClaimedMask as Number = 0; // bits 0..24
    // Settings flags: bit 0 = vibrate, bit 1 = nightMode, bit 2 = endingSeen
    var flags as Number = 3; // vibrate ON, nightMode ON, endingSeen OFF

    // 60 species status: 0 = undiscovered, 1 = discovered, 2 = variant discovered
    var dex as Array<Number> = new Array<Number>[GameConfig.TOTAL_SPECIES];

    // 4 pots x 4 fields packed into 16-element array:
    // [state, speciesIdx, growth(0..100), lastWaterEpoch]
    var pots as Array<Number> = new Array<Number>[GameConfig.POT_COUNT * 4];

    // Runtime only (not saved)
    var saveOk as Boolean = true;
    var lastHarvestSpecies as Number = -1;
    var lastHarvestCoins as Number = 0;
    var lastHarvestIsNew as Boolean = false;
    var lastHarvestVariant as Boolean = false;

    function initialize() {
        resetNewTale();
    }

    function resetNewTale() as Void {
        coins = 40;
        activeBiome = 0;
        totalSteps = 0;
        totalHarvests = 0;
        totalWaters = 0;
        daysPlayed = 1;
        lastDayKey = 0;
        lastSteps = 0;
        lastActiveMin = 0;
        storeOwnedMask = 0;
        storeActiveMask = 0;
        questClaimedMask = 0;
        flags = 3; // vibrate ON, nightMode ON

        for (var i = 0; i < GameConfig.TOTAL_SPECIES; i++) {
            dex[i] = 0;
        }

        // Start with Pot 0 (Sprout ready to water) and Pot 1 (Empty ready to plant); Pot 2 & 3 locked
        for (var p = 0; p < GameConfig.POT_COUNT; p++) {
            var base = p * 4;
            pots[base + 0] = (p < 2) ? GameConfig.POT_EMPTY : GameConfig.POT_LOCKED;
            pots[base + 1] = -1;
            pots[base + 2] = 0;
            pots[base + 3] = 0;
        }
        // Plant starter Mossbell in Pot 0 at stage SPROUT so first launch feels immediately alive
        pots[0] = GameConfig.POT_SPROUT;
        pots[1] = 0;
        pots[2] = 65;
        pots[3] = 0;
    }

    function loadFromStorage() as Void {
        var raw = SaveManager.load();
        if (raw == null) {
            saveOk = true;
            return;
        }
        coins = (raw["coins"] as Number);
        activeBiome = (raw["biome"] as Number);
        totalSteps = (raw["steps"] as Number);
        totalHarvests = (raw["harv"] as Number);
        totalWaters = (raw["wat"] as Number);
        daysPlayed = (raw["days"] as Number);
        lastDayKey = (raw["dayKey"] as Number);
        lastSteps = (raw["lSteps"] as Number);
        lastActiveMin = (raw["lMin"] as Number);
        storeOwnedMask = (raw["store"] as Number);
        storeActiveMask = (raw["sAct"] != null) ? (raw["sAct"] as Number) : storeOwnedMask;
        questClaimedMask = (raw["qMask"] != null) ? (raw["qMask"] as Number) : 0;
        flags = (raw["flags"] as Number);

        var loadedDex = raw["dex"] as Array<Number>;
        for (var i = 0; i < GameConfig.TOTAL_SPECIES && i < loadedDex.size(); i++) {
            dex[i] = loadedDex[i];
        }
        var loadedPots = raw["pots"] as Array<Number>;
        for (var i = 0; i < GameConfig.POT_COUNT * 4 && i < loadedPots.size(); i++) {
            pots[i] = loadedPots[i];
        }
        saveOk = true;
    }

    function persist() as Void {
        var payload = {
            "ver" => GameConfig.SAVE_VERSION,
            "coins" => coins,
            "biome" => activeBiome,
            "steps" => totalSteps,
            "harv" => totalHarvests,
            "wat" => totalWaters,
            "days" => daysPlayed,
            "dayKey" => lastDayKey,
            "lSteps" => lastSteps,
            "lMin" => lastActiveMin,
            "store" => storeOwnedMask,
            "sAct" => storeActiveMask,
            "qMask" => questClaimedMask,
            "flags" => flags,
            "dex" => dex,
            "pots" => pots
        };
        saveOk = SaveManager.save(payload);
    }

    // Settings helpers
    function isVibrateOn() as Boolean { return (flags & 1) != 0; }
    function toggleVibrate() as Void { flags = flags ^ 1; persist(); }
    function isNightModeOn() as Boolean { return (flags & 2) != 0; }
    function toggleNightMode() as Void { flags = flags ^ 2; persist(); }
    function hasSeenEnding() as Boolean { return (flags & 4) != 0; }
    function markEndingSeen() as Void { flags = flags | 4; persist(); }

    function isNightHour() as Boolean {
        var clk = System.getClockTime();
        return (clk.hour >= 19 || clk.hour < 6);
    }

    // Store helpers
    function ownsItem(itemIdx as Number) as Boolean {
        return (storeOwnedMask & (1 << itemIdx)) != 0;
    }

    function isItemActive(itemIdx as Number) as Boolean {
        return ownsItem(itemIdx) && ((storeActiveMask & (1 << itemIdx)) != 0);
    }

    function getOwnedStoreCount() as Number {
        var c = 0;
        for (var i = 0; i < GameConfig.STORE_COUNT; i++) {
            if (ownsItem(i)) { c++; }
        }
        return c;
    }

    // Collection & Biome helpers
    function getTotalUniqueSpecies() as Number {
        var c = 0;
        for (var i = 0; i < GameConfig.TOTAL_SPECIES; i++) {
            if (dex[i] > 0) { c++; }
        }
        return c;
    }

    function getBiomeUniqueCount(biomeIdx as Number) as Number {
        var start = biomeIdx * GameConfig.SPECIES_PER_BIOME;
        var c = 0;
        for (var i = 0; i < GameConfig.SPECIES_PER_BIOME; i++) {
            if (dex[start + i] > 0) { c++; }
        }
        return c;
    }

    function getBiomeLaunchCount(biomeIdx as Number) as Number {
        var start = biomeIdx * GameConfig.SPECIES_PER_BIOME;
        var c = 0;
        for (var i = 0; i < GameConfig.SPECIES_PER_BIOME; i++) {
            if (SpeciesData.IS_HIDDEN[start + i] == 0 && dex[start + i] > 0) { c++; }
        }
        return c;
    }

    function isBiomeUnlocked(biomeIdx as Number) as Boolean {
        if (biomeIdx <= 0) { return true; }
        if (biomeIdx >= GameConfig.BIOME_COUNT) { return false; }
        return getTotalUniqueSpecies() >= GameConfig.BIOME_UNLOCK_TOTAL[biomeIdx];
    }

    function getUnlockedBiomeCount() as Number {
        var c = 0;
        for (var b = 0; b < GameConfig.BIOME_COUNT; b++) {
            if (isBiomeUnlocked(b)) { c++; }
        }
        return c;
    }

    function isTaleComplete() as Boolean {
        return getTotalUniqueSpecies() >= GameConfig.TOTAL_SPECIES;
    }

    // Pot accessors
    function getPotState(p as Number) as Number { return pots[p * 4 + 0]; }
    function getPotSpecies(p as Number) as Number { return pots[p * 4 + 1]; }
    function getPotGrowth(p as Number) as Number { return pots[p * 4 + 2]; }

    function canWaterPot(p as Number) as Boolean {
        var st = getPotState(p);
        if (st != GameConfig.POT_SPORE && st != GameConfig.POT_SPROUT) {
            return false;
        }
        var nowSec = Time.now().value();
        var lastSec = pots[p * 4 + 3];
        return (lastSec == 0) || ((nowSec - lastSec) >= GameConfig.WATER_COOLDOWN_SEC);
    }

    // Smart Anti-RNG Species Picker: ensures players always progress cleanly to 60/60!
    function pickSpeciesForBiome(biomeIdx as Number) as Number {
        var start = biomeIdx * GameConfig.SPECIES_PER_BIOME;
        var launchDone = (getBiomeLaunchCount(biomeIdx) >= GameConfig.LAUNCH_PER_BIOME);

        var undiscovered = [] as Array<Number>;
        var allPool = [] as Array<Number>;

        for (var i = 0; i < GameConfig.SPECIES_PER_BIOME; i++) {
            var idx = start + i;
            var isHidden = (SpeciesData.IS_HIDDEN[idx] == 1);
            if (isHidden && !launchDone) {
                continue;
            }
            allPool.add(idx);
            if (dex[idx] == 0) {
                // Avoid duplicating a species already growing in another pot if other undiscovered exist
                var inPot = false;
                for (var p = 0; p < GameConfig.POT_COUNT; p++) {
                    if (pots[p * 4 + 1] == idx) { inPot = true; break; }
                }
                if (!inPot) {
                    undiscovered.add(idx);
                }
            }
        }

        // Anti-RNG Guarantee: 80% base (95% with Compass) chance to sprout an undiscovered species!
        var newChance = isItemActive(4) ? 95 : 80;
        var roll = Math.rand() % 100;
        if (undiscovered.size() > 0 && roll < newChance) {
            return undiscovered[Math.rand() % undiscovered.size()];
        }
        if (allPool.size() > 0) {
            return allPool[Math.rand() % allPool.size()];
        }
        return start;
    }

    function plantPot(p as Number) as Boolean {
        if (p < 0 || p >= GameConfig.POT_COUNT) { return false; }
        if (getPotState(p) != GameConfig.POT_EMPTY) { return false; }
        var sp = pickSpeciesForBiome(activeBiome);
        var base = p * 4;
        pots[base + 0] = GameConfig.POT_SPORE;
        pots[base + 1] = sp;
        pots[base + 2] = 10;
        pots[base + 3] = 0;
        persist();
        return true;
    }

    function addGrowthToPot(p as Number, amount as Number) as Void {
        var base = p * 4;
        var st = pots[base + 0];
        if (st != GameConfig.POT_SPORE && st != GameConfig.POT_SPROUT) {
            return;
        }
        var mult = isItemActive(6) ? 125 : 100; // Rich Compost +25%
        var effective = (amount * mult) / 100;
        if (effective < 1) { effective = 1; }

        var g = pots[base + 2] + effective;
        if (g >= GameConfig.GROWTH_BLOOM) {
            pots[base + 2] = GameConfig.GROWTH_BLOOM;
            pots[base + 0] = GameConfig.POT_BLOOM;
        } else if (g >= GameConfig.GROWTH_SPROUT) {
            pots[base + 2] = g;
            pots[base + 0] = GameConfig.POT_SPROUT;
        } else {
            pots[base + 2] = g;
        }
    }

    function applyGrowthToAllActivePots(amount as Number) as Void {
        for (var p = 0; p < GameConfig.POT_COUNT; p++) {
            addGrowthToPot(p, amount);
        }
    }

    function waterPot(p as Number) as Boolean {
        if (!canWaterPot(p)) { return false; }
        var boost = isItemActive(2) ? GameConfig.WATER_UPGRADE_BOOST : GameConfig.WATER_BASE_BOOST;
        addGrowthToPot(p, boost);
        pots[p * 4 + 3] = Time.now().value();
        totalWaters += 1;
        persist();
        return true;
    }

    function harvestPot(p as Number) as Boolean {
        if (p < 0 || p >= GameConfig.POT_COUNT) { return false; }
        if (getPotState(p) != GameConfig.POT_BLOOM) { return false; }

        var base = p * 4;
        var sp = pots[base + 1];
        if (sp < 0 || sp >= GameConfig.TOTAL_SPECIES) { sp = 0; }

        var rarity = SpeciesData.RARITIES[sp];
        var reward = GameConfig.RARITY_COINS[rarity];
        var isNew = (dex[sp] == 0);
        var gotVariant = false;

        // Variant check (Nocturnal after 19:00 or Seasonal anytime; Lantern boosts odds)
        var vType = SpeciesData.VARIANT_TYPE[sp];
        if (vType == 2 || (vType == 1 && isNightHour())) {
            var vChance = isItemActive(3) ? 55 : 25;
            if ((Math.rand() % 100) < vChance) {
                gotVariant = true;
            }
        }

        if (isNew) {
            dex[sp] = gotVariant ? 2 : 1;
            reward += 8; // First discovery bonus
        } else if (gotVariant && dex[sp] < 2) {
            dex[sp] = 2;
            reward += 10;
        }

        // Magnifier bonus coins on Rare+
        if (isItemActive(5) && rarity >= GameConfig.RARITY_RARE) {
            reward += 6;
        }

        coins += reward;
        totalHarvests += 1;

        lastHarvestSpecies = sp;
        lastHarvestCoins = reward;
        lastHarvestIsNew = isNew;
        lastHarvestVariant = gotVariant;

        // Clear pot back to EMPTY ready to plant again
        pots[base + 0] = GameConfig.POT_EMPTY;
        pots[base + 1] = -1;
        pots[base + 2] = 0;
        pots[base + 3] = 0;

        persist();
        return true;
    }

    // Store purchase / toggle
    function buyOrToggleStore(itemIdx as Number) as Boolean {
        if (itemIdx < 0 || itemIdx >= GameConfig.STORE_COUNT) { return false; }
        if (ownsItem(itemIdx)) {
            // Pots #3 and #4 are permanent unlocks, not toggleable
            if (itemIdx >= 2) {
                storeActiveMask = storeActiveMask ^ (1 << itemIdx);
                persist();
                return true;
            }
            return false;
        }
        var cost = GameConfig.STORE_COSTS[itemIdx];
        if (coins < cost) { return false; }

        coins -= cost;
        storeOwnedMask = storeOwnedMask | (1 << itemIdx);
        storeActiveMask = storeActiveMask | (1 << itemIdx);

        if (itemIdx == 0 && pots[2 * 4] == GameConfig.POT_LOCKED) {
            pots[2 * 4] = GameConfig.POT_EMPTY;
        } else if (itemIdx == 1 && pots[3 * 4] == GameConfig.POT_LOCKED) {
            pots[3 * 4] = GameConfig.POT_EMPTY;
        }
        persist();
        return true;
    }

    // Quests
    function getQuestProgress(qIdx as Number) as Number {
        var qType = GameConfig.QUEST_TYPES[qIdx];
        switch (qType) {
            case 0: return totalHarvests;
            case 1: return getTotalUniqueSpecies();
            case 2: return totalWaters;
            case 3: return totalSteps;
            case 4: return getOwnedStoreCount();
            case 5: return getUnlockedBiomeCount();
            default: return 0;
        }
    }

    function isQuestClaimed(qIdx as Number) as Boolean {
        return (questClaimedMask & (1 << qIdx)) != 0;
    }

    function isQuestClaimable(qIdx as Number) as Boolean {
        return !isQuestClaimed(qIdx) && (getQuestProgress(qIdx) >= GameConfig.QUEST_TARGETS[qIdx]);
    }

    function getClaimedQuestCount() as Number {
        var c = 0;
        for (var i = 0; i < GameConfig.QUEST_COUNT; i++) {
            if (isQuestClaimed(i)) { c++; }
        }
        return c;
    }

    function claimQuest(qIdx as Number) as Boolean {
        if (!isQuestClaimable(qIdx)) { return false; }
        questClaimedMask = questClaimedMask | (1 << qIdx);
        coins += GameConfig.QUEST_REWARDS[qIdx];
        persist();
        return true;
    }
}
