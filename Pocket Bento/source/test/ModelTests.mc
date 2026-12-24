import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.Test;

//! Run with: monkeyc ... --unit-test, then monkeydo PocketBento.prg fr165 -t
(:test)
module ModelTests {
    const NO_HISTORY = [] as Array<Array<Number>>;

    function same(a as Array<Number>, b as Array<Number>) as Boolean {
        if (a.size() != b.size()) {
            return false;
        }
        for (var i = 0; i < a.size(); i++) {
            if (a[i] != b[i]) {
                return false;
            }
        }
        return true;
    }

    function expect(logger as Logger, name as String, got as Array<Number>, want as Array<Number>) as Boolean {
        if (same(got, want)) {
            return true;
        }
        logger.error(name + ": got " + got + ", want " + want);
        return false;
    }

    // ---------------------------------------------------------------- BR-001

    (:test)
    function stepsSameDay(logger as Logger) as Boolean {
        return expect(logger, "+500 steps",
            StepEconomy.convert(20261224, 1000, 0, 20261224, 1500, NO_HISTORY), [5, 20261224, 1500, 0] as Array<Number>);
    }

    (:test)
    function stepsKeepRemainder(logger as Logger) as Boolean {
        var a = StepEconomy.convert(20261224, 0, 0, 20261224, 150, NO_HISTORY);
        var b = StepEconomy.convert(a[1], a[2], a[3], 20261224, 200, NO_HISTORY);
        return expect(logger, "150", a, [1, 20261224, 150, 50] as Array<Number>)
            && expect(logger, "+50", b, [1, 20261224, 200, 0] as Array<Number>);
    }

    (:test)
    function stepsMidnightReset(logger as Logger) as Boolean {
        return expect(logger, "no history",
                StepEconomy.convert(20261224, 9000, 20, 20261225, 300, NO_HISTORY), [3, 20261225, 300, 20] as Array<Number>)
            && expect(logger, "recovers the evening and a skipped day",
                StepEconomy.convert(20261224, 9000, 0, 20261226, 300,
                    [[20261225, 4000], [20261224, 9500], [20261223, 8000]] as Array<Array<Number>>),
                [48, 20261226, 300, 0] as Array<Number>)
            && expect(logger, "across new year",
                StepEconomy.convert(20261231, 100, 0, 20270101, 100, NO_HISTORY), [1, 20270101, 100, 0] as Array<Number>);
    }

    (:test)
    function stepsNeverNegative(logger as Logger) as Boolean {
        return expect(logger, "counter dropped",
                StepEconomy.convert(20261224, 5000, 10, 20261224, 100, NO_HISTORY), [0, 20261224, 100, 10] as Array<Number>)
            && expect(logger, "clock moved back",
                StepEconomy.convert(20261225, 500, 0, 20261224, 9000, NO_HISTORY), [0, 20261224, 9000, 0] as Array<Number>)
            && expect(logger, "history below last claim",
                StepEconomy.convert(20261224, 5000, 0, 20261225, 0, [[20261224, 4000]] as Array<Array<Number>>),
                [0, 20261225, 0, 0] as Array<Number>);
    }

    (:test)
    function stepsNullAndFirstLaunch(logger as Logger) as Boolean {
        return expect(logger, "null steps",
                StepEconomy.convert(20261224, 700, 30, 20261225, null, NO_HISTORY), [0, 20261224, 700, 30] as Array<Number>)
            && expect(logger, "first launch",
                StepEconomy.convert(0, 0, 0, 20261224, 3456, [[20261223, 9999]] as Array<Array<Number>>),
                [34, 20261224, 3456, 56] as Array<Number>);
    }

    // ---------------------------------------------------------------- DR-004

    (:test)
    function bitmaskCovers48Dishes(logger as Logger) as Boolean {
        var mask = [0, 0] as Array<Number>;
        for (var i = 0; i < 48; i++) {
            if (Bits.test(mask, i)) {
                logger.error("bit " + i + " set too early");
                return false;
            }
            Bits.add(mask, i);
            Bits.add(mask, i);
            if (!Bits.test(mask, i) || Bits.count(mask, 0, 48) != i + 1) {
                logger.error("bit " + i + " not stored");
                return false;
            }
        }
        return expect(logger, "words", mask, [0x3FFFFFFF, 0x3FFFF] as Array<Number>);
    }

    // ---------------------------------------------------------------- BR-002

    (:test)
    function cookWeights(logger as Logger) as Boolean {
        var mask = [0, 0] as Array<Number>;
        Bits.add(mask, 16);
        Bits.add(mask, 18);
        var total = Cooking.totalWeight(mask, 1);
        var hits = new Array<Number>[48];
        for (var i = 0; i < 48; i++) {
            hits[i] = 0;
        }
        for (var roll = 0; roll < total; roll++) {
            hits[Cooking.pick(mask, 1, roll)]++;
        }
        if (total != 44) {
            logger.error("total " + total);
            return false;
        }
        for (var id = 0; id < 48; id++) {
            var want = id < 16 || id > 31 ? 0 : (id == 16 || id == 18 ? 1 : 3);
            if (hits[id] != want) {
                logger.error("dish " + id + " weight " + hits[id] + ", want " + want);
                return false;
            }
        }
        return true;
    }

    (:test)
    function cookCostsAndRefund(logger as Logger) as Boolean {
        Store.reset();
        Store.addCoins(200);
        Cooking.serve(20);
        var afterNew = Store.coins;
        Cooking.serve(20);
        var afterDuplicate = Store.coins;
        var bought = Cooking.buy(21);
        var again = Cooking.buy(21);
        var ok = expect(logger, "coins", [afterNew, afterDuplicate, Store.coins] as Array<Number>, [170, 155, 75] as Array<Number>)
            && bought && !again && Store.hasDish(20) && Store.hasDish(21);
        ok = ok && !Cooking.buy(22) && !Store.hasDish(22);
        Store.reset();
        return ok && Cooking.cookRandom(0) == null;
    }

    (:test)
    function completeCategoryCannotCook(logger as Logger) as Boolean {
        Store.reset();
        Store.addCoins(500);
        for (var id = 0; id < 16; id++) {
            Store.addDish(id);
        }
        var ok = Cooking.cookRandom(0) == null && !Cooking.canPick(0) && Store.coins == 500 && Cooking.canCook(1);
        Store.reset();
        return ok;
    }

    // ---------------------------------------------------------------- BR-003

    (:test)
    function findsAll12Sets(logger as Logger) as Boolean {
        for (var i = 0; i < 12; i++) {
            var c = GameData.SETS[i * 3];
            var m = GameData.SETS[i * 3 + 1];
            var s = GameData.SETS[i * 3 + 2];
            if (ComboEngine.find(c, m, s) != i || c > 15 || m < 16 || m > 31 || s < 32 || s > 47) {
                logger.error("set " + i);
                return false;
            }
        }
        return ComboEngine.find(GameData.STARTERS[0], GameData.STARTERS[1], GameData.STARTERS[2]) == -1;
    }

    (:test)
    function setBonusPaysOnce(logger as Logger) as Boolean {
        Store.reset();
        Store.setSlots(GameData.SETS[0], GameData.SETS[1], GameData.SETS[2]);
        var first = ComboEngine.discover();
        var second = ComboEngine.discover();
        var ok = expect(logger, "bear picnic", [first, second, Store.coins] as Array<Number>, [0, -1, 30] as Array<Number>)
            && Store.number("setComboBitmask", 0, 0, 4095) == 1;
        Store.reset();
        return ok;
    }

    // ---------------------------------------------------------------- persistence

    (:test)
    function saveSurvivesReload(logger as Logger) as Boolean {
        Store.reset();
        Store.addCoins(123);
        Store.addDish(47);
        Store.setSlot(2, 47);
        Store.setTheme(2);
        Store.setHaptic(false);
        Store.savePreset(1);
        Store.saveSteps(20261224, 4321, 21);
        Store.load();
        var ok = expect(logger, "reload",
            [Store.coins, Store.slots[2], Store.boxThemeId, Store.lastStepDate, Store.lastRecordedSteps, Store.carrySteps, Store.countDishes()] as Array<Number>,
            [123, 47, 2, 20261224, 4321, 21, 4] as Array<Number>)
            && !Store.hapticEnabled && Store.hasPreset(1) && !Store.hasPreset(0);
        Store.reset();
        return ok && Store.coins == 0 && Store.countDishes() == 3 && Store.hapticEnabled && !Store.hasPreset(1);
    }

    (:test)
    function brokenSaveFallsBack(logger as Logger) as Boolean {
        Storage.setValue("bentoCoins", "oops");
        Storage.setValue("slotMainId", 5);
        Storage.setValue("dishBitmask", 7);
        Storage.setValue("carrySteps", -50);
        Store.load();
        var ok = expect(logger, "fallback", [Store.coins, Store.slots[1], Store.countDishes(), Store.carrySteps] as Array<Number>,
            [0, GameData.STARTERS[1], 3, 0] as Array<Number>);
        Store.reset();
        return ok;
    }
}
