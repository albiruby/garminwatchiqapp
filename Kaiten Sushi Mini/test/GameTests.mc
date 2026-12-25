import Toybox.Lang;
import Toybox.Test;

(:debug)
function richGame() as Game {
    var s = new GameState();
    s.ingredientStock = [999, 999, 999, 999] as Array<Number>;
    return new Game(s);
}

(:test)
function bitmaskAll48(logger as Logger) as Boolean {
    var m = [0, 0] as Array<Number>;
    for (var i = 0; i < 48; i++) {
        Test.assert(!DexBits.isSet(m, i));
        DexBits.mark(m, i);
        DexBits.mark(m, i);
        Test.assert(DexBits.isSet(m, i));
        Test.assertEqual(i + 1, DexBits.count(m));
    }
    Test.assert(!DexBits.isSet(m, 48));
    return true;
}

(:test)
function dataTables(logger as Logger) as Boolean {
    Test.assertEqual(48, GameData.FAVORITE_OF.size());
    Test.assertEqual(48, GameData.SUSHI_ART.size());
    Test.assertEqual(48, GameData.SUSHI_NAME.size());
    var tiers = [0, 0, 0] as Array<Number>;
    for (var i = 0; i < 48; i++) {
        tiers[GameData.rarity(i)] += 1;
    }
    Test.assertEqual(20, tiers[0]);
    Test.assertEqual(19, tiers[1]);
    Test.assertEqual(9, tiers[2]);
    for (var g = 0; g < GameData.GUEST_COUNT; g++) {
        Test.assertEqual(3, GameData.favorites(g).size());
    }
    return true;
}

// FR-003: Salmon Nigiri di depan Beruang.
(:test)
function salmonForBear(logger as Logger) as Boolean {
    var game = richGame();
    Test.assertEqual(Game.COOK_OK, game.cook(0));
    var ticks = 0;
    while (!game.tick()) {
        ticks++;
        Test.assert(ticks < 180);
    }
    // Harga dasar 4 + favorit 2, tanpa bonus timing.
    Test.assertEqual(6, game.lastGain);
    Test.assertEqual(6, game.state.sushiCoins);
    Test.assert(DexBits.isSet(game.state.discoveredSushi, 0));
    Test.assertEqual(1, game.state.servedCount[0]);
    Test.assertEqual(0, game.state.platesOnBelt());
    Test.assertEqual(1, game.reveals.size());
    return true;
}

(:test)
function timingBonus(logger as Logger) as Boolean {
    var game = richGame();
    Test.assert(!game.tryServe());
    Test.assertEqual(0, game.state.sushiCoins);
    // Tuna bukan favorit Beruang: 4 + 50% = 6.
    game.cook(1);
    for (var i = 0; i < ConveyorMath.STEPS && !game.tryServe(); i++) {
        Test.assert(!game.tick());
    }
    Test.assertEqual(6, game.lastGain);
    Test.assertEqual(10 + 5 + 5, game.reward(16 + 4, 6, true));
    Test.assertEqual(24, game.reward(7, 0, false));
    Test.assertEqual(48, game.reward(7, 1, true));
    return true;
}

// Rel tidak boleh macet: enam menu yang bukan favorit tetap habis tanpa input.
(:test)
function beltNeverJams(logger as Logger) as Boolean {
    var game = richGame();
    for (var d = 1; d <= 6; d++) {
        Test.assertEqual(Game.COOK_OK, game.cook(d));
    }
    Test.assertEqual(Game.COOK_FULL, game.cook(8));
    for (var i = 0; i < ConveyorMath.STEPS * 3; i++) {
        game.tick();
    }
    Test.assertEqual(0, game.state.platesOnBelt());
    return true;
}

(:test)
function cookNeedsStock(logger as Logger) as Boolean {
    var game = new Game(new GameState());
    Test.assertEqual(Game.COOK_SHORT, game.cook(0));
    game.state.ingredientStock = [2, 2, 0, 0] as Array<Number>;
    Test.assertEqual(Game.COOK_OK, game.cook(0));
    Test.assertEqual(0, game.state.ingredientStock[0]);
    Test.assertEqual(0, game.state.ingredientStock[1]);
    return true;
}

(:test)
function shopAndGuests(logger as Logger) as Boolean {
    var game = richGame();
    Test.assert(!game.useDecor(0));
    Test.assert(!game.buyIngredient(0));
    game.state.sushiCoins = 1880;
    for (var d = 0; d < 6; d++) {
        Test.assert(game.useDecor(d));
    }
    Test.assertEqual(0, game.state.sushiCoins);
    // Sudah dimiliki: SELECT hanya memasang/menyimpan, tanpa biaya.
    Test.assert(game.useDecor(3));
    Test.assert(!DexBits.isSet(game.state.shownDecor, 3));
    Test.assert(DexBits.isSet(game.state.ownedDecor, 3));
    game.fillSeats();
    Test.assert(game.state.activeGuestIds[1] >= 0);
    // Semua 16 tamu akhirnya datang, dan dua kursi tidak pernah berisi tamu yang sama.
    for (var i = 0; i < 20; i++) {
        game.seatNextGuest(i % 2);
        Test.assert(game.state.activeGuestIds[0] != game.state.activeGuestIds[1]);
    }
    Test.assertEqual(16, DexBits.count(game.state.discoveredGuests));
    return true;
}

(:test)
function allDishesReachMaster(logger as Logger) as Boolean {
    var game = richGame();
    for (var d = 0; d < 48; d++) {
        Test.assertEqual(Game.COOK_OK, game.cook(d));
        var ticks = 0;
        while (!game.tick()) {
            ticks++;
            Test.assert(ticks < ConveyorMath.STEPS * 2);
        }
        for (var i = 0; i < 12; i++) {
            game.tick();
        }
    }
    Test.assertEqual(48, game.state.sushiFound());
    Test.assert(game.state.masterSeen);
    var masters = 0;
    for (var i = 0; i < game.reveals.size(); i++) {
        if (game.reveals[i][0] == Game.REVEAL_MASTER) {
            masters++;
        }
    }
    Test.assertEqual(1, masters);
    return true;
}

// FR-004: data tetap ada setelah aplikasi dimulai ulang.
(:test)
function saveRoundTrip(logger as Logger) as Boolean {
    var s = new GameState();
    s.sushiCoins = 321;
    s.carrySteps = 77;
    s.activeBeltPlates[2] = 40;
    s.hapticEnabled = false;
    s.servedCount[47] = 3;
    DexBits.mark(s.discoveredSushi, 47);
    StorageManager.save(s);
    var r = StorageManager.load();
    Test.assertEqual(321, r.sushiCoins);
    Test.assertEqual(77, r.carrySteps);
    Test.assertEqual(40, r.activeBeltPlates[2]);
    Test.assertEqual(3, r.servedCount[47]);
    Test.assert(!r.hapticEnabled);
    Test.assert(DexBits.isSet(r.discoveredSushi, 47));
    Test.assertEqual(1, DexBits.savedCount());
    StorageManager.erase();
    Test.assertEqual(0, DexBits.savedCount());
    return true;
}

(:test)
function damagedSaveIsSafe(logger as Logger) as Boolean {
    var r = StorageManager.fromSave({
        "sushiCoins" => "rusak",
        "ingredientStock" => [1, 2] as Array<Number>,
        "hapticEnabled" => null
    } as Dictionary);
    Test.assertEqual(0, r.sushiCoins);
    Test.assertEqual(4, r.ingredientStock.size());
    Test.assert(r.hapticEnabled);
    return true;
}
