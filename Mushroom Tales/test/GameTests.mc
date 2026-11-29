import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;

function testEngine() as GameEngine {
    var e = new GameEngine();
    e.fromDict(SaveManager.defaults());
    e.onboarded = true;
    return e;
}

(:test)
function epStepDistance(logger as Logger) as Boolean {
    Test.assertEqual(EpMath.stepEp(1200), 30);
    Test.assertEqual(EpMath.distEp(60000), 12);
    Test.assertEqual(EpMath.baseEp(1200, 60000), 30);
    Test.assertEqual(EpMath.baseEp(100, 60000), 12);
    return true;
}

(:test)
function epActiveMinutes(logger as Logger) as Boolean {
    Test.assertEqual(EpMath.activeEp(3, 1), 10);
    Test.assertEqual(EpMath.activeEp(-5, 2), 8);
    return true;
}

(:test)
function epSoftCap(logger as Logger) as Boolean {
    Test.assertEqual(EpMath.applyCap(40, 0), 40);
    Test.assertEqual(EpMath.applyCap(40, 770), 32);
    Test.assertEqual(EpMath.applyCap(40, 800), 10);
    return true;
}

(:test)
function epTotalIsStable(logger as Logger) as Boolean {
    var a = EpMath.totalEp(1200, 60000, 3, 1, 0);
    var b = EpMath.totalEp(1200, 60000, 3, 1, 0);
    Test.assertEqual(a, b);
    Test.assertEqual(a, 40);
    return true;
}

(:test)
function negativeDeltasNeverPay(logger as Logger) as Boolean {
    Test.assertEqual(EpMath.stepEp(-100), 0);
    Test.assertEqual(EpMath.delta(500, 900), 0);
    Test.assertEqual(EpMath.activeEp(-1, -1), 0);
    return true;
}

(:test)
function rngIsDeterministic(logger as Logger) as Boolean {
    var a = new Rng(20000 * 31 + 7);
    var b = new Rng(20000 * 31 + 7);
    for (var i = 0; i < 8; i++) { Test.assertEqual(a.next(12), b.next(12)); }
    return true;
}

(:test)
function saveChecksumDetectsChange(logger as Logger) as Boolean {
    var d = SaveManager.defaults();
    var a = SaveManager.fingerprint(d);
    d.put("coins", 999);
    var b = SaveManager.fingerprint(d);
    Test.assert(a != b);
    return true;
}

(:test)
function migrateFillsMissing(logger as Logger) as Boolean {
    var d = SaveManager.defaults();
    d.remove("coins");
    d.put("dex", [1, 2, 3]);
    var m = SaveManager.migrate(d);
    Test.assertEqual(m["coins"], 50);
    Test.assertEqual(m["dex"].size(), SpeciesData.COUNT);
    Test.assertEqual(m["v"], SaveManager.VERSION);
    return true;
}

(:test)
function currencyMigration(logger as Logger) as Boolean {
    var old = {} as Dictionary;
    old.put("v", 1);
    old.put("coins", 100);
    old.put("spore", 5);
    old.put("dex", [1, 2, 3]);
    var m = SaveManager.migrate(old);
    Test.assertEqual(m["coins"], 150);
    Test.assertEqual(m["v"], SaveManager.VERSION);
    Test.assert(!m.hasKey("spore"));
    Test.assert(!m.hasKey("xp"));
    Test.assert(m.hasKey("nightMode"));
    Test.assertEqual(m["tickets"], 1);
    return true;
}

(:test)
function everySpriteBuilds(logger as Logger) as Boolean {
    Test.assertEqual(SpriteRuns.COUNT, 60);
    Test.assertEqual(SpriteRuns.DATA.size(), 60);
    Test.assertEqual(SpriteRuns.PAL.size(), 64);
    for (var sp = 0; sp < SpriteRuns.COUNT; sp++) {
        var bytes = (SpriteRuns.DATA[sp] as String).toUtf8Array();
        Test.assert(bytes.size() >= 100);
        Test.assertEqual(bytes.size() % 4, 0);
        for (var i = 0; i < bytes.size(); i += 4) {
            var x = bytes[i] - 48;
            var y = bytes[i + 1] - 48;
            var w = bytes[i + 2] - 47;
            var ci = bytes[i + 3] - 48;
            Test.assert(x >= 0 && x < SpriteRuns.W);
            Test.assert(y >= 0 && y < SpriteRuns.H);
            Test.assert(w >= 1 && x + w <= SpriteRuns.W);
            Test.assert(ci >= 0 && ci < SpriteRuns.PAL.size());
        }
    }
    return true;
}

(:test)
function layoutFitsRoundScreen(logger as Logger) as Boolean {
    // Forest HUD, garden island and dock.
    Test.assert(Safe.fits(104, 42, 82, 28));
    Test.assert(Safe.fits(56, 80, 278, 28));
    Test.assert(Safe.fits(44, 118, 302, 174));
    Test.assert(Safe.fits(72, 306, 68, 36));
    Test.assert(Safe.fits(148, 302, 94, 44));
    Test.assert(Safe.fits(250, 306, 68, 36));
    Test.assert(Safe.fits(70, 304, 72, 40));
    Test.assert(Safe.fits(146, 300, 98, 48));
    Test.assert(Safe.fits(248, 304, 72, 40));
    // Menu, card and onboarding.
    Test.assert(Safe.fits(60, 112, 270, 218));
    Test.assert(Safe.fits(72, 48, 246, 294));
    Test.assert(Safe.fits(50, 220, 290, 104));
    Test.assert(Safe.fits(125, 334, 140, 30));
    Test.assert(Safe.fits(150, 292, 90, 32));
    // Encounter.
    Test.assert(Safe.fits(115, 300, 160, 40));
    Test.assert(Safe.fits(66, 120, 78, 88));
    Test.assert(Safe.fits(246, 120, 78, 88));
    Test.assert(Safe.fits(77, 242, 56, 40));
    Test.assert(Safe.fits(257, 242, 56, 40));
    // MycoDex grid, detail and buttons.
    Test.assert(Safe.fits(70, 102, 250, 152));
    Test.assert(Safe.fits(62, 80, 266, 246));
    Test.assert(Safe.fits(68, 308, 40, 32));
    Test.assert(Safe.fits(116, 308, 158, 32));
    Test.assert(Safe.fits(282, 308, 40, 32));
    Test.assert(Safe.fits(150, 308, 90, 30));
    Test.assert(Safe.fits(145, 308, 100, 30));
    // List selected and quiet rows.
    Test.assert(Safe.fits(40, 120, 310, 36));
    Test.assert(Safe.fits(48, 124, 294, 28));
    Test.assert(Safe.fits(354, 124, 2, 162));
    return true;
}

(:test)
function speciesTablesAligned(logger as Logger) as Boolean {
    var n = SpeciesData.COUNT;
    Test.assertEqual(SpeciesData.NAME.size(), n);
    Test.assertEqual(SpeciesData.BIOME.size(), n);
    Test.assertEqual(SpeciesData.RARITY.size(), n);
    Test.assertEqual(SpeciesData.CAP.size(), n);
    Test.assertEqual(SpeciesData.STEM.size(), n);
    Test.assertEqual(SpeciesData.PAL.size(), n);
    Test.assertEqual(SpeciesData.LORE.size(), n);
    Test.assertEqual(SpeciesData.countLaunch(), 50);
    return true;
}

(:test)
function rarityWeightsSumTo100(logger as Logger) as Boolean {
    var a = 0;
    var b = 0;
    for (var i = 0; i < 5; i++) {
        a += EncounterEngine.BASE_W[i];
        b += EncounterEngine.RARE_W[i];
    }
    Test.assertEqual(a, 100);
    Test.assertEqual(b, 100);
    return true;
}

(:test)
function encounterTypesAreMinimal(logger as Logger) as Boolean {
    Test.assertEqual(EncounterEngine.T_QUICK, 0);
    Test.assertEqual(EncounterEngine.T_PICK, 1);
    Test.assertEqual(EncounterEngine.TYPE_NAME.size(), 2);
    return true;
}

(:test)
function biomeUnlocksStartClosed(logger as Logger) as Boolean {
    var e = testEngine();
    Test.assert(ExpeditionEngine.unlocked(e, 0));
    Test.assert(!ExpeditionEngine.unlocked(e, 4));
    var p0 = SpeciesData.pool(0, true);
    for (var i = 0; i < 6; i++) { e.dex[p0[i]] = 1; }
    Test.assert(ExpeditionEngine.unlocked(e, 1));
    return true;
}

(:test)
function hiddenSpeciesUnlockAfterBiome(logger as Logger) as Boolean {
    var e = testEngine();
    var p0 = SpeciesData.pool(0, true);
    Test.assertEqual(CollectionService.poolFor(e, 0).size(), p0.size());
    for (var i = 0; i < p0.size(); i++) { e.dex[p0[i]] = 1; }
    Test.assert(CollectionService.p0Complete(e, 0));
    Test.assertEqual(CollectionService.poolFor(e, 0).size(), p0.size() + 2);
    Test.assert(!CollectionService.biomeComplete(e, 0));
    return true;
}

(:test)
function magnifierRaisesRareWeight(logger as Logger) as Boolean {
    var e = testEngine();
    e.equip[3] = 0;
    var base = EncounterEngine.weights(e, false);
    var sumA = 0;
    for (var i = 0; i < 5; i++) { sumA += base[i]; }
    Test.assertEqual(sumA, 100);
    e.equip[3] = 1;
    var boosted = EncounterEngine.weights(e, false);
    var sumB = 0;
    for (var i = 0; i < 5; i++) { sumB += boosted[i]; }
    Test.assertEqual(sumB, 100);
    Test.assert(boosted[4] > base[4]);
    Test.assert(boosted[0] < base[0]);
    return true;
}

(:test)
function minimalContentCounts(logger as Logger) as Boolean {
    Test.assertEqual(SpeciesData.COUNT, 60);
    Test.assertEqual(BiomeData.COUNT, 5);
    Test.assertEqual(ItemData.EQUIP_COUNT, 4);
    Test.assertEqual(ItemData.DECOR_COUNT, 20);
    Test.assertEqual(ItemData.DECOR_X.size(), 20);
    Test.assertEqual(ItemData.DECOR_Y.size(), 20);
    for (var b = 0; b < BiomeData.COUNT; b++) {
        Test.assertEqual(SpeciesData.pool(b, false).size(), 12);
        Test.assertEqual(SpeciesData.pool(b, true).size(), 10);
    }
    return true;
}


(:test)
function epTrailCapsAt600(logger as Logger) as Boolean {
    var e = testEngine();
    ExpeditionEngine.addEp(e, 700);
    Test.assertEqual(e.ep[0], 600);
    return true;
}

(:test)
function compassGatesTrailHints(logger as Logger) as Boolean {
    var e = testEngine();
    Test.assert(ExpeditionEngine.hintFor(e, 1).find("Compass") != null);
    e.equip[2] = 1;
    Test.assert(ExpeditionEngine.hintFor(e, 1).find("Glowcap") != null);
    Test.assert(ExpeditionEngine.hintFor(e, 4).find("Moonveil") != null);
    return true;
}

(:test)
function variantCodeKeepsItsType(logger as Logger) as Boolean {
    var e = testEngine();
    Test.assertEqual(CollectionService.variantCode(e, 0), 0);
    e.vars[0] = 1;
    Test.assertEqual(CollectionService.variantCode(e, 0), SpeciesData.VAR[0]);
    e.vars[45] = 1;
    Test.assertEqual(CollectionService.variantCode(e, 45), 2);
    return true;
}

(:test)
function saveDefaultsAreMinimal(logger as Logger) as Boolean {
    var d = SaveManager.defaults();
    Test.assert(d.hasKey("coins"));
    Test.assert(d.hasKey("tickets"));
    Test.assert(d.hasKey("nightMode"));
    Test.assert(!d.hasKey("spore"));
    Test.assert(!d.hasKey("xp"));
    Test.assert(!d.hasKey("lv"));
    Test.assert(!d.hasKey("lab"));
    Test.assert(!d.hasKey("placed"));
    return true;
}
