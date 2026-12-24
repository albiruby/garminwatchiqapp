import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

//! Unit test PRD 13.1. Jalankan: monkeyc -t ... lalu monkeydo <prg> fr165 -t
(:test)
module EngineTest {
    function stocked() as GameState {
        var s = new GameState();
        for (var k = 0; k < 3; k++) {
            for (var i = 0; i < s.stock[k].size(); i++) {
                s.stock[k][i] = 50;
            }
        }
        return s;
    }

    //! encode dan decode saling membalik untuk dua album mulai dari first.
    function codec(first as Number) as Boolean {
        var n = first * SlimeCodec.PER_ALBUM;
        for (var e = first; e < first + 2; e++) {
            for (var s = 0; s < 6; s++) {
                for (var t = 0; t < 12; t++) {
                    for (var x = 0; x < 4; x++) {
                        var id = SlimeCodec.encode(e, s, t, x);
                        if (id != n || SlimeCodec.elementOf(id) != e || SlimeCodec.shapeOf(id) != s
                            || SlimeCodec.toppingOf(id) != t || SlimeCodec.expressionOf(id) != x) {
                            return false;
                        }
                        n++;
                    }
                }
            }
        }
        return n == (first + 2) * SlimeCodec.PER_ALBUM;
    }
}

// 3.456 nilai dibagi 6 uji: watchdog simulator membatasi kerja satu fungsi uji.
(:test)
function codecAlbums0and1(logger as Test.Logger) as Boolean { return EngineTest.codec(0); }
(:test)
function codecAlbums2and3(logger as Test.Logger) as Boolean { return EngineTest.codec(2); }
(:test)
function codecAlbums4and5(logger as Test.Logger) as Boolean { return EngineTest.codec(4); }
(:test)
function codecAlbums6and7(logger as Test.Logger) as Boolean { return EngineTest.codec(6); }
(:test)
function codecAlbums8and9(logger as Test.Logger) as Boolean { return EngineTest.codec(8); }
(:test)
function codecAlbums10and11(logger as Test.Logger) as Boolean { return EngineTest.codec(10); }

(:test)
function bitmaskWordBoundaries(logger as Test.Logger) as Boolean {
    var words = BitmaskStore.create(SlimeCodec.TOTAL);
    Test.assertEqualMessage(words.size(), 116, "116 kata");
    var ids = [0, 29, 30, 59, 3455];
    for (var i = 0; i < ids.size(); i++) {
        Test.assertMessage(!BitmaskStore.isSet(words, ids[i]), "belum menyala: " + ids[i]);
        BitmaskStore.set(words, ids[i]);
        BitmaskStore.set(words, ids[i]); // set ulang tidak mengubah apa pun
        Test.assertMessage(BitmaskStore.isSet(words, ids[i]), "menyala: " + ids[i]);
        Test.assertEqualMessage(BitmaskStore.countRange(words, 0, 3456), i + 1, "jumlah setelah " + ids[i]);
    }
    // seluruh 3.456 bit: hanya lima id tadi yang menyala dan sign bit tidak pernah tersentuh
    for (var w = 0; w < words.size(); w++) {
        var expected = w < 2 ? 0x20000001 : w == 115 ? 32 : 0;
        Test.assertEqualMessage(words[w], expected, "kata " + w);
    }
    return true;
}

(:test)
function bitmaskCountsPerAlbum(logger as Test.Logger) as Boolean {
    var words = BitmaskStore.create(SlimeCodec.TOTAL);
    for (var w = 0; w < words.size(); w++) {
        words[w] = w < 115 ? BitmaskStore.FULL : 63; // 115 x 30 + 6 = 3.456 bit
    }
    for (var e = 0; e < 12; e++) {
        Test.assertEqualMessage(BitmaskStore.countRange(words, e * 288, (e + 1) * 288), 288, "album " + e);
    }
    Test.assertEqualMessage(BitmaskStore.countRange(words, 27, 33), 6, "rentang melintasi kata");
    Test.assertEqualMessage(BitmaskStore.countRange(words, 5, 5), 0, "rentang kosong");
    return true;
}

(:test)
function bitmaskSurvivesCorruptWords(logger as Test.Logger) as Boolean {
    var raw = [1, null, "rusak", -5, 8] as Array;
    var words = BitmaskStore.sanitize(raw, SlimeCodec.TOTAL);
    Test.assertEqualMessage(words.size(), 116, "ukuran dipulihkan");
    Test.assertEqualMessage(words[0], 1, "kata sehat pertama tetap");
    Test.assertEqualMessage(words[4], 8, "kata sehat terakhir tetap");
    Test.assertEqualMessage(BitmaskStore.countRange(words, 0, 3456), 2, "kata rusak menjadi 0");
    Test.assertEqualMessage(BitmaskStore.countRange(BitmaskStore.sanitize(null, 3456), 0, 3456), 0, "null aman");
    return true;
}

(:test)
function stepsConvertAndCarry(logger as Test.Logger) as Boolean {
    var s = new GameState();
    var got = StepEconomy.claim(s, 600, "2026-12-24", "2026-12-23", 12);
    Test.assertEqualMessage(got[0], 3, "600 langkah = 3 drop");
    Test.assertEqualMessage(got[1], 6, "600 langkah = 6 koin");
    Test.assertEqualMessage(s.ingredientCount(), 9, "3 drop = 9 bahan");
    got = StepEconomy.claim(s, 799, "2026-12-24", "2026-12-23", 12);
    Test.assertEqualMessage(got[0], 0, "199 langkah belum jadi drop");
    Test.assertEqualMessage(s.carryDropSteps, 199, "sisa langkah disimpan");
    Test.assertEqualMessage(ForageDrop.ready(1200, "2026-12-24", s.lastStepDate, s.lastRecordedSteps, s.carryDropSteps), 3, "Glance: 401 + sisa 199 = 3 drop");
    Test.assertEqualMessage(ForageDrop.ready(450, "2026-12-25", s.lastStepDate, s.lastRecordedSteps, 0), 2, "Glance: hari baru dari 0");
    got = StepEconomy.claim(s, 800, "2026-12-24", "2026-12-23", 12);
    Test.assertEqualMessage(got[0], 1, "sisa 199 + 1 = 1 drop");
    got = StepEconomy.claim(s, 800, "2026-12-24", "2026-12-23", 12);
    Test.assertEqualMessage(got[0] + got[1], 0, "klaim ulang tidak memberi apa-apa");
    return true;
}

(:test)
function stepsHandleMidnightAndNull(logger as Test.Logger) as Boolean {
    var s = new GameState();
    StepEconomy.claim(s, 8000, "2026-12-24", "2026-12-23", 12);
    var got = StepEconomy.claim(s, 500, "2026-12-25", "2026-12-24", 0);
    Test.assertEqualMessage(got[0], 2, "hari baru dihitung dari 0");
    Test.assertEqualMessage(s.lastRecordedSteps, 500, "acuan hari baru");
    got = StepEconomy.claim(s, null, "2026-12-25", "2026-12-24", 0);
    Test.assertEqualMessage(got[0] + got[1], 0, "null = 0 delta");
    Test.assertEqualMessage(s.lastRecordedSteps, 500, "null tidak mengubah acuan");
    got = StepEconomy.claim(s, 100, "2026-12-25", "2026-12-24", 0);
    Test.assertEqualMessage(got[0] + got[1], 0, "langkah turun di hari sama tidak memberi bonus ganda");
    return true;
}

(:test)
function streakGivesCharmEveryThirdDay(logger as Test.Logger) as Boolean {
    var s = new GameState();
    StepEconomy.claim(s, 0, "2026-12-24", "2026-12-23", 12);
    StepEconomy.claim(s, 0, "2026-12-25", "2026-12-24", 12);
    Test.assertEqualMessage(s.luckyCharms, 0, "hari ke-2 belum");
    Test.assertEqualMessage(StepEconomy.claim(s, 0, "2026-12-26", "2026-12-25", 12)[2], 1, "hari ke-3 bonus");
    Test.assertEqualMessage(s.luckyCharms, 1, "charm masuk");
    StepEconomy.claim(s, 0, "2026-12-30", "2026-12-29", 12);
    Test.assertEqualMessage(s.streakDays, 1, "bolong hari memulai dari 1");
    return true;
}

(:test)
function dropsFollowTimeOfDay(logger as Test.Logger) as Boolean {
    for (var roll = 0; roll < 12; roll++) {
        Test.assertEqualMessage(StepEconomy.elementFor(roll, 13), roll, "siang merata");
    }
    Test.assertEqualMessage(StepEconomy.elementFor(12, 6), 2, "pagi: Matcha");
    Test.assertEqualMessage(StepEconomy.elementFor(12, 22), 4, "malam: Galaxy");
    Test.assertEqualMessage(StepEconomy.elementFor(14, 3), 9, "dini hari: Ghost");
    return true;
}

(:test)
function pityGuaranteesShiny(logger as Test.Logger) as Boolean {
    var s = EngineTest.stocked();
    s.luckyCharms = 1;
    for (var i = 0; i < 10; i++) {
        var plain = BrewEngine.resolve(s, 0, 0, 0, false, 99, 0);
        Test.assertMessage(!plain.isShiny, "roll 99 bukan Shiny");
    }
    Test.assertEqualMessage(s.nonShinyStreak, 10, "streak 10");
    var r = BrewEngine.resolve(s, 0, 0, 0, true, 99, 0);
    Test.assertMessage(r.isShiny, "brew ke-11 dijamin Shiny");
    Test.assertEqualMessage(s.nonShinyStreak, 0, "streak kembali 0");
    Test.assertEqualMessage(s.luckyCharms, 1, "charm tidak terbuang saat Shiny dijamin");
    return true;
}

(:test)
function charmRaisesShinyChance(logger as Test.Logger) as Boolean {
    var s = EngineTest.stocked();
    s.luckyCharms = 1;
    Test.assertMessage(BrewEngine.resolve(s, 1, 0, 0, false, 9, 0).isShiny, "10%: roll 9 Shiny");
    Test.assertMessage(!BrewEngine.resolve(s, 1, 0, 0, false, 10, 0).isShiny, "10%: roll 10 tidak");
    Test.assertMessage(BrewEngine.resolve(s, 1, 0, 0, true, 49, 0).isShiny, "charm 50%: roll 49 Shiny");
    Test.assertEqualMessage(s.luckyCharms, 0, "charm terpakai");
    Test.assertMessage(!BrewEngine.resolve(s, 1, 0, 0, true, 49, 0).isShiny, "tanpa stok charm kembali 10%");
    return true;
}

(:test)
function recipeCompletesInFourBrews(logger as Test.Logger) as Boolean {
    var s = EngineTest.stocked();
    for (var i = 0; i < 4; i++) {
        Test.assertEqualMessage(BrewEngine.ownedCount(s, 4, 2, 7), i, "indikator resep");
        var r = BrewEngine.resolve(s, 4, 2, 7, false, 99, 1000003 * i);
        Test.assertMessage(r.isNew, "ekspresi baru di brew ke-" + (i + 1));
        Test.assertEqualMessage(r.coins, 15, "slime baru +15");
    }
    Test.assertEqualMessage(s.totalDiscoveredCount, 4, "4 slime tercatat");
    Test.assertEqualMessage(s.stock[0][4], 46, "stok elemen berkurang 1 per brew");
    Test.assertEqualMessage(s.stock[1][2], 46, "stok cetakan berkurang 1 per brew");
    Test.assertEqualMessage(s.stock[2][7], 46, "stok topping berkurang 1 per brew");
    return true;
}

(:test)
function duplicatesPayCoins(logger as Test.Logger) as Boolean {
    var s = EngineTest.stocked();
    for (var i = 0; i < 4; i++) {
        BrewEngine.resolve(s, 0, 0, 0, false, 99, 0);
    }
    var coins = s.jellyCoins;
    var r = BrewEngine.resolve(s, 0, 0, 0, false, 99, 2);
    Test.assertMessage(!r.isNew, "resep lengkap = duplikat");
    Test.assertEqualMessage(s.jellyCoins - coins, 10, "duplikat normal +10");
    Test.assertEqualMessage(s.totalDiscoveredCount, 4, "koleksi tidak berubah");
    for (var x = 0; x < 4; x++) {
        r = BrewEngine.resolve(s, 0, 0, 0, false, 0, 0);
        Test.assertMessage(r.isNewShiny && r.coins == 40, "Shiny pertama +40");
    }
    r = BrewEngine.resolve(s, 0, 0, 0, false, 0, 0);
    Test.assertMessage(!r.isNewShiny && r.coins == 30, "duplikat Shiny +30");
    return true;
}

(:test)
function shopChecksBalance(logger as Test.Logger) as Boolean {
    var s = new GameState();
    s.jellyCoins = 89;
    Test.assertMessage(ShopEngine.buy(s, 2, 11), "beli topping");
    Test.assertEqualMessage(s.stock[2][11], 1, "stok bertambah");
    Test.assertEqualMessage(s.jellyCoins, 59, "saldo berkurang 30");
    Test.assertMessage(!ShopEngine.buy(s, ShopEngine.CHARM, 0), "59 koin tidak cukup untuk charm");
    Test.assertEqualMessage(s.jellyCoins, 59, "saldo tetap saat gagal");
    s.jellyCoins = 60;
    Test.assertMessage(ShopEngine.buy(s, ShopEngine.CHARM, 0), "60 koin pas");
    Test.assertEqualMessage(s.luckyCharms + s.jellyCoins, 1, "1 charm, 0 koin");
    return true;
}

(:test)
function rankThresholds(logger as Test.Logger) as Boolean {
    Test.assertEqualMessage(Ranks.reached(49), -1, "49");
    Test.assertEqualMessage(Ranks.reached(50), 0, "50");
    Test.assertEqualMessage(Ranks.reached(3455), 4, "3455");
    Test.assertEqualMessage(Ranks.reached(3456), 5, "3456");
    return true;
}

(:test)
function newPlayerCanBrewThreeTimes(logger as Test.Logger) as Boolean {
    StorageManager.reset();
    var s = StorageManager.state();
    Test.assertEqualMessage(s.jellyCoins, 30, "30 koin awal");
    for (var n = 0; n < 3; n++) {
        var pick = [-1, -1, -1];
        for (var k = 0; k < 3; k++) {
            for (var i = 0; i < s.stock[k].size(); i++) {
                if (s.stock[k][i] > 0) {
                    pick[k] = i;
                }
            }
            Test.assertMessage(pick[k] >= 0, "stok kategori " + k + " di brew ke-" + (n + 1));
        }
        BrewEngine.brew(s, pick[0], pick[1], pick[2], false);
    }
    Test.assertEqualMessage(s.ingredientCount(), 0, "9 bahan habis");
    StorageManager.reset();
    return true;
}

(:test)
function storageRecoversPerField(logger as Test.Logger) as Boolean {
    StorageManager.reset();
    var s = StorageManager.state();
    s.jellyCoins = 77;
    BitmaskStore.set(s.slimeBitmask, 412);
    BitmaskStore.set(s.slimeBitmask, 3455);
    StorageManager.pinBuddy(s, 412);
    StorageManager.saveAll(s);

    Application.Storage.deleteValue("schemaVersion");
    Application.Storage.setValue("jellyCoins", "rusak");
    Application.Storage.deleteValue("elementStock");
    Application.Storage.setValue("totalDiscoveredCount", 999);
    Application.Storage.setValue("showcaseIds", [412, 412, -3, 9999, 7]);
    var back = StorageManager.load();
    Test.assertEqualMessage(back.jellyCoins, 0, "koin rusak kembali ke nilai aman");
    Test.assertEqualMessage(back.stock[0].size(), 12, "stok elemen dibuat ulang");
    Test.assertMessage(back.owns(412) && back.owns(3455), "bitmask koleksi selamat");
    Test.assertEqualMessage(back.totalDiscoveredCount, 2, "cache dihitung ulang dari bitmask");
    Test.assertEqualMessage(back.buddySlimeId, 412, "Buddy bertahan");
    Test.assertEqualMessage(back.showcaseIds.size(), 1, "favorit ganda dan tidak dimiliki dibuang");
    StorageManager.reset();
    return true;
}
