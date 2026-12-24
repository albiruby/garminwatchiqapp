import Toybox.Lang;
import Toybox.Math;
import Toybox.Test;

(:test)
module CoreTests {

    function same(actual as Array<Number>, expected as Array<Number>) as Boolean {
        for (var i = 0; i < expected.size(); i++) {
            if (actual[i] != expected[i]) {
                return false;
            }
        }
        return true;
    }

    // ---- BR-001 / FR-002

    (:test)
    function stepsSameDayKeepRemainder(logger as Test.Logger) as Boolean {
        // 1000 -> 1550 dengan sisa 70: (550 + 70) / 100 = 6, sisa 20.
        return same(StepEconomy.convert(1550, 20261224, 20261224, 1000, 70), [6, 20261224, 1550, 20]);
    }

    (:test)
    function stepsFiveHundredGiveFive(logger as Test.Logger) as Boolean {
        return same(StepEconomy.convert(500, 20261224, 20261224, 0, 0), [5, 20261224, 500, 0]);
    }

    (:test)
    function stepsResetAtMidnight(logger as Test.Logger) as Boolean {
        // Kemarin 9000, hari ini baru 230 langkah: tidak boleh negatif.
        return same(StepEconomy.convert(230, 20261225, 20261224, 9000, 50), [2, 20261225, 230, 80]);
    }

    (:test)
    function stepsAcrossNewYear(logger as Test.Logger) as Boolean {
        return same(StepEconomy.convert(100, 20270101, 20261231, 8000, 0), [1, 20270101, 100, 0]);
    }

    (:test)
    function stepsNullChangesNothing(logger as Test.Logger) as Boolean {
        return same(StepEconomy.convert(null, 20261225, 20261224, 9000, 50), [0, 20261224, 9000, 50]);
    }

    (:test)
    function stepsCounterDropGivesNothing(logger as Test.Logger) as Boolean {
        return same(StepEconomy.convert(400, 20261224, 20261224, 900, 10), [0, 20261224, 400, 10]);
    }

    (:test)
    function stepsDateGoingBackDoesNotPayTwice(logger as Test.Logger) as Boolean {
        return same(StepEconomy.convert(5000, 20261223, 20261224, 5000, 0), [0, 20261223, 5000, 0]);
    }

    // ---- Bitmask 36 tema

    (:test)
    function maskHoldsEveryTheme(logger as Test.Logger) as Boolean {
        var mask = [0, 0] as Array<Number>;
        for (var id = 0; id < THEME_COUNT; id++) {
            if (ThemeMask.contains(mask, id)) {
                return false;
            }
            ThemeMask.set(mask, id, true);
            if (!ThemeMask.contains(mask, id) || ThemeMask.count(mask) != id + 1) {
                logger.error("id " + id);
                return false;
            }
        }
        ThemeMask.set(mask, 30, false);
        return ThemeMask.count(mask) == THEME_COUNT - 1 && !ThemeMask.contains(mask, 30) && ThemeMask.contains(mask, 0);
    }

    // ---- FR-001: seluruh kotak partikel tetap di dalam x^2 + y^2 <= R^2

    (:test)
    function particlesStayInsideGlass(logger as Test.Logger) as Boolean {
        var radii = [77, 156, 170, 181, 197] as Array<Number>;
        for (var n = 0; n < radii.size(); n++) {
            var globe = new GlobeRenderer(0, 0, radii[n]);
            var inner = radii[n] - 5;
            var physics = new ParticlePhysics(globe.particleLimit(), globe.floorTop(), globe.floorBottom());
            for (var round = 0; round < 5; round++) {
                physics.shake();
                do {
                    for (var i = 0; i < PARTICLE_COUNT; i++) {
                        var px = physics.x[i].toNumber().abs() + globe.PARTICLE_HALF;
                        var py = physics.y[i].toNumber().abs() + globe.PARTICLE_HALF;
                        if (px * px + py * py > inner * inner) {
                            logger.error("r=" + inner + " x=" + physics.x[i] + " y=" + physics.y[i]);
                            return false;
                        }
                    }
                } while (physics.step());
            }
        }
        return true;
    }

    (:test)
    function particlesSettleAndStop(logger as Test.Logger) as Boolean {
        var physics = new ParticlePhysics(170.0, 70.0, 135.0);
        physics.shake();
        var ticks = 0;
        while (physics.step()) {
            ticks++;
            if (ticks > 40) {
                return false;
            }
        }
        logger.debug("ticks " + ticks);
        return !physics.isMoving() && !physics.step();
    }

    // ---- BR-004 dan pembelian

    (:test)
    function pricesFollowTiers(logger as Test.Logger) as Boolean {
        return ThemeCatalog.price(0) == 0 && ThemeCatalog.price(1) == 50
            && ThemeCatalog.price(9) == 50 && ThemeCatalog.price(12) == 100
            && ThemeCatalog.price(23) == 150 && ThemeCatalog.price(35) == 220;
    }

    (:test)
    function purchasePersists(logger as Test.Logger) as Boolean {
        StorageManager.clear();
        var state = new GameState();
        var poor = state.buyTheme(18);
        state.claimSteps(6000, 20261224); // 60 Starflakes
        var bought = state.buyTheme(18);  // 50 Starflakes
        var again = state.buyTheme(18);
        var loaded = new GameState();
        StorageManager.clear();
        return !poor && bought && !again && loaded.starflakes == 10
            && loaded.activeThemeId == 18 && loaded.ownsTheme(18) && loaded.ownedCount() == 2;
    }

    (:test)
    function resetDoesNotRefundSteps(logger as Test.Logger) as Boolean {
        StorageManager.clear();
        var state = new GameState();
        state.claimSteps(6000, 20261224);
        state.buyTheme(18);
        state.reset();
        var earned = state.claimSteps(6000, 20261224);
        StorageManager.clear();
        return earned == 0 && state.starflakes == 0 && state.ownedCount() == 1 && state.activeThemeId == 0;
    }

    (:test)
    function upDownPrefersFavorites(logger as Test.Logger) as Boolean {
        StorageManager.clear();
        var state = new GameState();
        state.claimSteps(20000, 20261224);
        state.buyTheme(1);
        state.buyTheme(2);
        state.cycleTheme(1);           // tanpa favorit: 2 -> 0
        var wrapped = state.activeThemeId == 0;
        state.toggleFavorite(2);
        state.cycleTheme(1);           // favorit saja: 0 -> 2
        var favorite = state.activeThemeId == 2;
        StorageManager.clear();
        return wrapped && favorite;
    }
}
