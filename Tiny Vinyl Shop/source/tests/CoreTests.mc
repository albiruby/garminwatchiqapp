import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Test;

(:test)
module CoreTests {
    function fresh() as StorageManager {
        Application.Storage.clearValues();
        var s = new StorageManager();
        s.load();
        return s;
    }

    function ownGenre(s as StorageManager, genre as Number, n as Number) as Void {
        for (var i = 0; i < n; i++) {
            BitMask.set(s.ownedVinyl, genre * Catalog.PER_GENRE + i);
        }
    }

    // --- BR-001 / FR-002
    (:test)
    function stepsGiveTwoTokens(logger as Logger) as Boolean {
        var s = fresh();
        s.lastStepDate = 20260101;
        s.lastRecordedSteps = 1000;
        var got = StepEconomy.claim(s, 6000, 20260101); // delta 5.000 di hari yang sama
        var r = new StorageManager();
        r.load();
        Test.assert(got == 2);
        Test.assert(s.crateTokens == 2);
        Test.assert(r.crateTokens == 2);
        Test.assert(r.vinylCoins == 50);
        Test.assert(r.lastRecordedSteps == 6000);
        return true;
    }

    (:test)
    function stepsCarryRemainder(logger as Logger) as Boolean {
        var s = fresh();
        StepEconomy.claim(s, 2499, 1);
        Test.assert(s.crateTokens == 0);
        Test.assert(s.carryTokenSteps == 2499);
        Test.assert(s.vinylCoins == 24);
        Test.assert(s.carryCoinSteps == 99);

        StepEconomy.claim(s, 2500, 1);
        Test.assert(s.crateTokens == 1);
        Test.assert(s.carryTokenSteps == 0);
        Test.assert(s.vinylCoins == 25);
        Test.assert(s.carryCoinSteps == 0);
        return true;
    }

    (:test)
    function stepsSafeAtMidnight(logger as Logger) as Boolean {
        var s = fresh();
        StepEconomy.claim(s, 9000, 1); // 3 token, sisa 1.500
        StepEconomy.claim(s, 1000, 2); // hari baru: 1.500 + 1.000
        Test.assert(s.crateTokens == 4);
        Test.assert(s.carryTokenSteps == 0);
        Test.assert(s.lastRecordedSteps == 1000);
        Test.assert(s.lastStepDate == 2);
        return true;
    }

    (:test)
    function stepsNullAndRepeatAreNoop(logger as Logger) as Boolean {
        var s = fresh();
        StepEconomy.claim(s, 5000, 1);
        StepEconomy.claim(s, null, 1);
        StepEconomy.claim(s, null, 2);
        StepEconomy.claim(s, 5000, 1);
        StepEconomy.claim(s, 3000, 1); // turun di hari yang sama
        StepEconomy.claim(s, 5000, 1);
        Test.assert(s.crateTokens == 2);
        Test.assert(s.vinylCoins == 50);
        Test.assert(s.lastRecordedSteps == 5000);
        return true;
    }

    // --- DR-004
    (:test)
    function bitmaskCovers48Slots(logger as Logger) as Boolean {
        var m = [0, 0] as Array<Number>;
        for (var id = 0; id < Catalog.VINYLS; id++) {
            if (BitMask.contains(m, id)) {
                return false;
            }
            BitMask.set(m, id);
            if (!BitMask.contains(m, id) || BitMask.count(m) != id + 1) {
                return false;
            }
        }
        Test.assert(m[0] == 0x3FFFFFFF);
        Test.assert(m[1] == 0x3FFFF);
        Test.assert(BitMask.countRange(m, 24, 8) == 8);
        return true;
    }

    (:test)
    function djBitmaskCovers6(logger as Logger) as Boolean {
        var s = fresh();
        s.vinylCoins = 5 * CrateEngine.PRICE_DJ;
        for (var dj = 1; dj < 6; dj++) {
            if (s.ownsDj(dj) || !CrateEngine.buyDj(s, dj) || !s.ownsDj(dj)) {
                return false;
            }
        }
        Test.assert(s.ownedDj == 63);
        Test.assert(s.vinylCoins == 0);
        Test.assert(!CrateEngine.buyDj(s, 3));
        return true;
    }

    // --- BR-003 / FR-003
    (:test)
    function unownedWeighsTriple(logger as Logger) as Boolean {
        var s = fresh();
        ownGenre(s, 1, 2); // id 8 dan 9 dimiliki
        var weight = CrateEngine.genreWeight(s, 1);
        var hits = [0, 0, 0, 0, 0, 0, 0, 0] as Array<Number>;
        for (var roll = 0; roll < weight; roll++) {
            hits[CrateEngine.pick(s, 1, roll) - 8] += 1;
        }
        logger.debug("hits=" + hits);
        Test.assert(weight == 20);
        Test.assert(hits[0] == 1);
        Test.assert(hits[1] == 1);
        Test.assert(hits[2] == 3);
        Test.assert(hits[7] == 3);
        return true;
    }

    (:test)
    function digStaysInGenre(logger as Logger) as Boolean {
        var s = fresh();
        s.crateTokens = 200;
        for (var i = 0; i < 200; i++) {
            var genre = i % 6;
            var res = CrateEngine.dig(s, genre);
            if (res == null || res.vinylId / 8 != genre || !s.ownsVinyl(res.vinylId)) {
                return false;
            }
        }
        return s.crateTokens == 0 && CrateEngine.dig(s, 0) == null;
    }

    (:test)
    function digPersistsImmediately(logger as Logger) as Boolean {
        var s = fresh();
        s.crateTokens = 1;
        var res = CrateEngine.applyDig(s, 47, true);
        var r = new StorageManager();
        r.load();
        Test.assert(res.isNew);
        Test.assert(res.isColored);
        Test.assert(r.crateTokens == 0);
        Test.assert(r.ownsVinyl(47));
        Test.assert(r.isColored(47));
        Test.assert(r.total() == 2);
        return true;
    }

    (:test)
    function duplicatesPayCoins(logger as Logger) as Boolean {
        var s = fresh();
        s.crateTokens = 4;
        var a = CrateEngine.applyDig(s, 0, false); // duplikat biasa: +20
        var b = CrateEngine.applyDig(s, 0, true);  // edisi berwarna pertama: bukan duplikat
        var c = CrateEngine.applyDig(s, 0, true);  // duplikat berwarna: +40
        Test.assert(a.coins == 20);
        Test.assert(!a.isNew);
        Test.assert(b.coins == 0);
        Test.assert(!b.isNew);
        Test.assert(b.isColored);
        Test.assert(c.coins == 40);
        Test.assert(s.vinylCoins == 60);
        Test.assert(s.total() == 1);
        return true;
    }

    // --- BR-004
    (:test)
    function djJoinsAtFourAlbums(logger as Logger) as Boolean {
        var s = fresh();
        ownGenre(s, 2, 3);
        s.crateTokens = 2;
        var a = CrateEngine.applyDig(s, 19, false);
        var b = CrateEngine.applyDig(s, 20, false);
        Test.assert(a.unlockedDj == 2);
        Test.assert(b.unlockedDj == -1);
        Test.assert(s.ownsDj(2));
        Test.assert(!s.ownsDj(3));
        return true;
    }

    (:test)
    function shopSellsOnlyMissing(logger as Logger) as Boolean {
        var s = fresh();
        s.vinylCoins = 399;
        var owned = CrateEngine.buyVinyl(s, 0);
        var ok = CrateEngine.buyVinyl(s, 30);
        var poor = CrateEngine.buyVinyl(s, 31);
        Test.assert(owned == null);
        Test.assert(ok != null);
        Test.assert((ok as DigResult).isNew);
        Test.assert(poor == null);
        Test.assert(s.vinylCoins == 199);
        Test.assert(s.ownsVinyl(30));
        return true;
    }

    (:test)
    function completionFiresOnceAt48(logger as Logger) as Boolean {
        var s = fresh();
        for (var id = 0; id < 47; id++) {
            BitMask.set(s.ownedVinyl, id);
        }
        s.crateTokens = 2;
        var a = CrateEngine.applyDig(s, 47, false);
        var b = CrateEngine.applyDig(s, 47, false);
        Test.assert(a.completed);
        Test.assert(!b.completed);
        Test.assert(s.total() == 48);
        return true;
    }

    // --- FR-004 / NFR-004
    (:test)
    function selectionSurvivesRestart(logger as Logger) as Boolean {
        var s = fresh();
        BitMask.set(s.ownedVinyl, 14);
        s.ownedDj = 3;
        s.activeVinylId = 14;
        s.activeDjId = 1;
        s.isSpinning = false;
        s.rpmMode = 45;
        s.hapticEnabled = false;
        s.tonearmStyle = 2;
        s.saveAll();
        var r = new StorageManager();
        r.load();
        Test.assert(r.activeVinylId == 14);
        Test.assert(r.activeDjId == 1);
        Test.assert(!r.isSpinning);
        Test.assert(r.rpmMode == 45);
        Test.assert(!r.hapticEnabled);
        Test.assert(r.tonearmStyle == 2);
        return true;
    }

    (:test)
    function corruptSaveFallsBack(logger as Logger) as Boolean {
        fresh();
        Application.Storage.setValue("crateTokens", "x");
        Application.Storage.setValue("vinylCoins", -5);
        Application.Storage.setValue("activeVinylId", 99);
        Application.Storage.setValue("ownedVinylBitmask", 7);
        Application.Storage.setValue("rpmMode", 40);
        var r = new StorageManager();
        r.load();
        Test.assert(r.crateTokens == 0);
        Test.assert(r.vinylCoins == 0);
        Test.assert(r.activeVinylId == 0);
        Test.assert(r.total() == 1);
        Test.assert(r.rpmMode == 33);
        return true;
    }

    (:test)
    function resetKeepsTodayClaimed(logger as Logger) as Boolean {
        var s = fresh();
        StepEconomy.claim(s, 5000, 7);
        s.reset();
        StepEconomy.claim(s, 5000, 7);
        Test.assert(s.crateTokens == 0);
        Test.assert(s.vinylCoins == 0);
        Test.assert(s.total() == 1);
        return true;
    }
}
