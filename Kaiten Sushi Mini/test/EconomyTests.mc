import Toybox.Lang;
import Toybox.Test;

// BR-001: konversi langkah.

(:test)
function stepsSameDay(logger as Logger) as Boolean {
    var s = new GameState();
    s.lastStepDate = 20261224;
    s.lastRecordedSteps = 1000;
    var got = StepEconomy.apply(s, 1300, 20261224);
    Test.assertEqual(1, got[0]);
    Test.assertEqual(3, got[1]);
    Test.assertEqual(50, s.carrySteps);
    Test.assertEqual(0, s.carryCoinSteps);
    Test.assertEqual(3, s.sushiCoins);
    Test.assertEqual(1300, s.lastRecordedSteps);
    return true;
}

(:test)
function stepsCarryAdds(logger as Logger) as Boolean {
    var s = new GameState();
    var packs = 0;
    var coins = 0;
    for (var i = 1; i <= 10; i++) {
        var got = StepEconomy.apply(s, i * 130, 20261224);
        packs += got[0];
        coins += got[1];
    }
    // 1300 langkah sedikit demi sedikit = 1300 langkah sekaligus.
    Test.assertEqual(5, packs);
    Test.assertEqual(13, coins);
    Test.assertEqual(50, s.carrySteps);
    return true;
}

(:test)
function stepsMidnightReset(logger as Logger) as Boolean {
    var s = new GameState();
    StepEconomy.apply(s, 9100, 20261224);
    Test.assertEqual(100, s.carrySteps);
    var got = StepEconomy.apply(s, 400, 20261225);
    Test.assertEqual(2, got[0]);
    Test.assertEqual(4, got[1]);
    Test.assertEqual(0, s.carrySteps);
    Test.assertEqual(400, s.lastRecordedSteps);
    return true;
}

(:test)
function stepsNullAndDrop(logger as Logger) as Boolean {
    var s = new GameState();
    StepEconomy.apply(s, 5000, 20261224);
    var coins = s.sushiCoins;
    Test.assertEqual(0, StepEconomy.apply(s, null, 20261224)[0]);
    Test.assertEqual(0, StepEconomy.apply(s, 0, 20261224)[0]);
    // Setelah hitungan pulih, langkah lama tidak dibayar lagi.
    Test.assertEqual(0, StepEconomy.apply(s, 5000, 20261224)[0]);
    Test.assertEqual(coins, s.sushiCoins);
    return true;
}

(:test)
function packContents(logger as Logger) as Boolean {
    var s = new GameState();
    StepEconomy.addPacks(s, 5);
    Test.assertEqual(5, s.ingredientStock[GameData.RICE]);
    Test.assertEqual(2, s.ingredientStock[GameData.FISH]);
    Test.assertEqual(1, s.ingredientStock[GameData.NORI]);
    Test.assertEqual(2, s.ingredientStock[GameData.TOPPING]);
    return true;
}

(:test)
function stepsUntilIsExact(logger as Logger) as Boolean {
    for (var dish = 0; dish < GameData.SUSHI_COUNT; dish++) {
        var s = new GameState();
        s.carrySteps = 90;
        var need = StepEconomy.stepsUntil(s, dish);
        StepEconomy.apply(s, need - 1, 20261224);
        Test.assert(!s.hasStockFor(dish));
        StepEconomy.apply(s, need, 20261224);
        Test.assert(s.hasStockFor(dish));
    }
    return true;
}
