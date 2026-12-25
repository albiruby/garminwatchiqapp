import Toybox.Lang;
import Toybox.Test;

(:test)
module HangarLogicTest {
    (:test)
    function twelveUpgradesFitTheCoinIncome(logger as Logger) as Boolean {
        var total = 0;
        for (var i = 0; i < HangarLogic.PRICES.size(); i++) {
            total += HangarLogic.PRICES[i];
        }
        Test.assertEqual(HangarLogic.PRICES.size(), 12);
        Test.assertEqual(HangarLogic.upgradeIndex(HangarLogic.GROUP_HELMET, 3), 11);
        Test.assert(total <= 1730);
        return true;
    }

    (:test)
    function buyingTakesCoinsOnce(logger as Logger) as Boolean {
        var s = new GameState();
        s.starCoins = 150;
        Test.assert(HangarLogic.select(s, HangarLogic.GROUP_FLAME, 2));
        Test.assertEqual(s.starCoins, 50);
        Test.assertEqual(s.activeFlameId, 2);
        Test.assertEqual(s.ownedSkinsBitmask, 1 << 6);
        Test.assert(HangarLogic.select(s, HangarLogic.GROUP_FLAME, 0));
        Test.assert(HangarLogic.select(s, HangarLogic.GROUP_FLAME, 2));
        Test.assertEqual(s.starCoins, 50);
        return true;
    }

    (:test)
    function tooFewCoinsChangesNothing(logger as Logger) as Boolean {
        var s = new GameState();
        s.starCoins = 99;
        Test.assert(!HangarLogic.select(s, HangarLogic.GROUP_ROCKET, 1));
        Test.assertEqual(s.starCoins, 99);
        Test.assertEqual(s.activeRocketSkinId, 0);
        Test.assertEqual(s.ownedSkinsBitmask, 0);
        return true;
    }
}
