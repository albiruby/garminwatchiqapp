import Toybox.Lang;
import Toybox.Test;

(:test)
module MissionLogicTest {
    function withFuel(planetId as Number, pending as Number) as GameState {
        var s = new GameState();
        s.activePlanetId = planetId;
        s.pendingFuelMeters = pending;
        return s;
    }

    (:test)
    function targetsMatchPrd(logger as Logger) as Boolean {
        var total = 0;
        for (var i = 0; i < MissionLogic.PLANET_COUNT; i++) {
            total += MissionLogic.targetMeters(i);
        }
        Test.assertEqual(MissionLogic.targetMeters(0), 5000);
        Test.assertEqual(MissionLogic.targetMeters(7), 30000);
        Test.assertEqual(total, 135000);
        return true;
    }

    (:test)
    function igniteBelowTargetAddsProgress(logger as Logger) as Boolean {
        var s = withFuel(0, 3000);
        Test.assert(MissionLogic.ignite(s, 0) == null);
        Test.assertEqual(s.missionProgressMeters, 3000);
        Test.assertEqual(MissionLogic.availableFuel(s), 0);
        Test.assertEqual(MissionLogic.remainingMeters(s), 2000);
        return true;
    }

    (:test)
    function igniteWithoutFuelDoesNothing(logger as Logger) as Boolean {
        var s = withFuel(0, 0);
        Test.assert(!MissionLogic.canIgnite(s));
        Test.assert(MissionLogic.ignite(s, 0) == null);
        Test.assertEqual(s.starCoins, 0);
        return true;
    }

    (:test)
    function exactTargetLands(logger as Logger) as Boolean {
        var s = withFuel(1, 10000);
        var landing = MissionLogic.ignite(s, 0) as LandingResult;
        Test.assertEqual(landing.planetId, 1);
        Test.assertEqual(landing.souvenirId, 3);
        Test.assert(!landing.isDuplicate);
        Test.assertEqual(s.starCoins, 50);
        Test.assertEqual(s.visitedPlanetsBitmask, 2);
        Test.assertEqual(s.souvenirsBitmask, 8);
        Test.assertEqual(s.overflowFuelMeters, 0);
        Test.assertEqual(s.activePlanetId, 2);
        return true;
    }

    // 17 km: Moon (5) + Mars (10), then 2 km towards the Asteroid Belt
    (:test)
    function overflowCarriesAcrossPlanets(logger as Logger) as Boolean {
        var s = withFuel(0, 17000);
        Test.assert(MissionLogic.ignite(s, 0) != null);
        Test.assertEqual(s.overflowFuelMeters, 12000);
        Test.assert(MissionLogic.canIgnite(s));
        Test.assert(MissionLogic.ignite(s, 0) != null);
        Test.assert(MissionLogic.ignite(s, 0) == null);
        Test.assertEqual(s.activePlanetId, 2);
        Test.assertEqual(s.missionProgressMeters, 2000);
        return true;
    }

    (:test)
    function remainingCountsUnburnedFuel(logger as Logger) as Boolean {
        var s = withFuel(1, 1500);
        s.missionProgressMeters = 4000;
        s.overflowFuelMeters = 500;
        Test.assertEqual(MissionLogic.remainingMeters(s), 4000);
        s.pendingFuelMeters = 50000;
        Test.assertEqual(MissionLogic.remainingMeters(s), 0);
        return true;
    }

    (:test)
    function duplicateGivesBonusCoins(logger as Logger) as Boolean {
        var s = withFuel(0, 5000);
        s.souvenirsBitmask = 1;
        var landing = MissionLogic.ignite(s, 0) as LandingResult;
        Test.assert(landing.isDuplicate);
        Test.assertEqual(landing.coinsEarned, 80);
        Test.assertEqual(s.starCoins, 80);
        Test.assertEqual(s.souvenirsBitmask, 1);
        return true;
    }

    // Souvenir 0 is owned: weights 1 + 3 + 3 = 7
    (:test)
    function unownedSouvenirsWeighTriple(logger as Logger) as Boolean {
        var hits = [0, 0, 0] as Array<Number>;
        for (var roll = 0; roll < 7; roll++) {
            var id = MissionLogic.pickSouvenir(1, 0, roll);
            hits[id] = hits[id] + 1;
        }
        Test.assertEqual(hits[0], 1);
        Test.assertEqual(hits[1], 3);
        Test.assertEqual(hits[2], 3);
        Test.assertEqual(MissionLogic.pickSouvenir(0, 7, 2147483647) / 3, 7);
        return true;
    }

    (:test)
    function changingPlanetKeepsAllFuel(logger as Logger) as Boolean {
        var s = withFuel(7, 1000);
        s.missionProgressMeters = 20000;
        MissionLogic.selectPlanet(s, 0);
        Test.assertEqual(s.activePlanetId, 0);
        Test.assertEqual(s.missionProgressMeters, 0);
        Test.assertEqual(MissionLogic.availableFuel(s), 21000);
        MissionLogic.selectPlanet(s, 8);
        Test.assertEqual(s.activePlanetId, 0);
        return true;
    }

    (:test)
    function nextPlanetSkipsCompletedOnes(logger as Logger) as Boolean {
        Test.assertEqual(MissionLogic.nextPlanet(7 << 3, 0), 2);
        Test.assertEqual(MissionLogic.nextPlanet(0, 7), 0);
        Test.assertEqual(MissionLogic.nextPlanet(MissionLogic.ALL_SOUVENIRS_MASK, 3), 4);
        return true;
    }

    // Plays to the end: using the lap number as the roll always hits a new souvenir
    (:test)
    function fullCollectionIsReachable(logger as Logger) as Boolean {
        var s = new GameState();
        var landings = 0;
        while (!MissionLogic.isCollectionComplete(s) && landings < 200) {
            s.pendingFuelMeters = MissionLogic.targetMeters(s.activePlanetId);
            Test.assert(MissionLogic.ignite(s, landings / MissionLogic.PLANET_COUNT) != null);
            landings++;
        }
        Test.assertEqual(landings, 24);
        Test.assertEqual(MissionLogic.countBits(s.souvenirsBitmask), 24);
        Test.assertEqual(MissionLogic.countBits(s.visitedPlanetsBitmask), 8);
        Test.assertEqual(MissionLogic.souvenirCount(s.souvenirsBitmask, 7), 3);
        return true;
    }
}
