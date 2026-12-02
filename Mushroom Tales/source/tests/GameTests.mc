import Toybox.Lang;
import Toybox.Test;

(:test)
function testActivityDeltaSameDay(logger as Logger) as Boolean {
    var res = ActivityEngine.computeDelta(20261202, 1000, 10, 20261202, 1800, 20);
    Test.assertEqual(res["deltaSteps"], 800);
    Test.assertEqual(res["deltaMin"], 10);
    Test.assertEqual(res["growthGain"], 60); // 800/20 + 10*2
    return true;
}

(:test)
function testActivityDeltaMidnightReset(logger as Logger) as Boolean {
    var res = ActivityEngine.computeDelta(20261201, 9500, 45, 20261202, 400, 5);
    Test.assertEqual(res["deltaSteps"], 400);
    Test.assertEqual(res["newDay"], true);
    return true;
}

(:test)
function testActivityBackwardClockSafe(logger as Logger) as Boolean {
    var res = ActivityEngine.computeDelta(20261202, 5000, 20, 20261201, 9000, 30);
    Test.assertEqual(res["deltaSteps"], 0);
    Test.assertEqual(res["growthGain"], 0);
    return true;
}

(:test)
function testPlantWaterHarvestLoop(logger as Logger) as Boolean {
    var st = new GameState();
    Test.assertEqual(st.getPotState(1), GameConfig.POT_EMPTY);
    Test.assert(st.plantPot(1));
    Test.assertEqual(st.getPotState(1), GameConfig.POT_SPORE);
    st.addGrowthToPot(1, 100);
    Test.assertEqual(st.getPotState(1), GameConfig.POT_BLOOM);
    var coinsBefore = st.coins;
    Test.assert(st.harvestPot(1));
    Test.assert(st.coins > coinsBefore);
    Test.assertEqual(st.getPotState(1), GameConfig.POT_EMPTY);
    return true;
}

(:test)
function testStorePotUnlock(logger as Logger) as Boolean {
    var st = new GameState();
    st.coins = 200;
    Test.assertEqual(st.getPotState(2), GameConfig.POT_LOCKED);
    Test.assert(st.buyOrToggleStore(0));
    Test.assertEqual(st.getPotState(2), GameConfig.POT_EMPTY);
    Test.assertEqual(st.coins, 120);
    return true;
}

(:test)
function testSaveChecksumValidation(logger as Logger) as Boolean {
    var st = new GameState();
    st.coins = 333;
    var payload = {
        "ver" => 1, "coins" => 333, "biome" => 0, "steps" => 100,
        "harv" => 1, "wat" => 1, "days" => 1, "dayKey" => 20261202,
        "lSteps" => 100, "lMin" => 5, "store" => 0, "flags" => 3,
        "dex" => st.dex, "pots" => st.pots
    };
    payload["crc"] = SaveManager.computeChecksum(payload);
    Test.assert(SaveManager.isValidPayload(payload));
    payload["coins"] = 999999; // Tamper
    Test.assert(!SaveManager.isValidPayload(payload));
    return true;
}
