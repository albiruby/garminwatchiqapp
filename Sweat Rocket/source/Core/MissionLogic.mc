import Toybox.Lang;

//! What one landing paid out, for the landing screen.
(:glance)
class LandingResult {
    var planetId as Number;
    //! 0..23 = planetId * 3 + souvenir number (0..2)
    var souvenirId as Number;
    var isDuplicate as Boolean;
    var coinsEarned as Number;

    function initialize(planetId_ as Number, souvenirId_ as Number, isDuplicate_ as Boolean, coinsEarned_ as Number) {
        planetId = planetId_;
        souvenirId = souvenirId_;
        isDuplicate = isDuplicate_;
        coinsEarned = coinsEarned_;
    }
}

//! BR-002 and BR-003: missions, landings and souvenirs.
(:glance)
module MissionLogic {
    const PLANET_COUNT = 8;
    const SOUVENIRS_PER_PLANET = 3;
    const ALL_SOUVENIRS_MASK = 0xFFFFFF;
    const LANDING_COINS = 50;
    const DUPLICATE_BONUS_COINS = 30;
    const NEW_SOUVENIR_WEIGHT = 3;

    //! Moon, Mars, Asteroid Belt, Jupiter, Saturn, Uranus, Neptune, Pluto.
    const PLANET_TARGETS_M = [5000, 10000, 12000, 15000, 18000, 20000, 25000, 30000] as Array<Number>;

    function targetMeters(planetId as Number) as Number {
        return PLANET_TARGETS_M[planetId];
    }

    function availableFuel(state as GameState) as Number {
        return state.pendingFuelMeters + state.overflowFuelMeters;
    }

    function canIgnite(state as GameState) as Boolean {
        return availableFuel(state) > 0;
    }

    //! Distance left, counting fuel that has not been burned yet.
    function remainingMeters(state as GameState) as Number {
        var left = targetMeters(state.activePlanetId) - state.missionProgressMeters - availableFuel(state);
        return left > 0 ? left : 0;
    }

    //! Burns all fuel. At most one landing per IGNITE; what is left goes to
    //! overflowFuel for the next mission.
    //! @param roll non-negative random number, e.g. Math.rand()
    //! @return null when the rocket has not landed yet
    function ignite(state as GameState, roll as Number) as LandingResult? {
        var total = state.missionProgressMeters + availableFuel(state);
        var target = targetMeters(state.activePlanetId);
        if (!canIgnite(state)) {
            return null;
        }
        state.pendingFuelMeters = 0;
        state.overflowFuelMeters = 0;
        if (total < target) {
            state.missionProgressMeters = total;
            return null;
        }
        state.missionProgressMeters = 0;
        state.overflowFuelMeters = total - target;
        return land(state, roll);
    }

    function land(state as GameState, roll as Number) as LandingResult {
        var planetId = state.activePlanetId;
        var souvenirId = pickSouvenir(state.souvenirsBitmask, planetId, roll);
        var duplicate = hasBit(state.souvenirsBitmask, souvenirId);
        var coins = LANDING_COINS + (duplicate ? DUPLICATE_BONUS_COINS : 0);

        state.visitedPlanetsBitmask |= 1 << planetId;
        state.souvenirsBitmask |= 1 << souvenirId;
        state.starCoins += coins;
        state.activePlanetId = nextPlanet(state.souvenirsBitmask, planetId);
        return new LandingResult(planetId, souvenirId, duplicate, coins);
    }

    //! A souvenir the player does not own weighs 3, an owned one weighs 1.
    function pickSouvenir(souvenirs as Number, planetId as Number, roll as Number) as Number {
        var first = planetId * SOUVENIRS_PER_PLANET;
        var totalWeight = 0;
        for (var i = 0; i < SOUVENIRS_PER_PLANET; i++) {
            totalWeight += souvenirWeight(souvenirs, first + i);
        }
        var r = roll % totalWeight;
        for (var i = 0; i < SOUVENIRS_PER_PLANET - 1; i++) {
            r -= souvenirWeight(souvenirs, first + i);
            if (r < 0) {
                return first + i;
            }
        }
        return first + SOUVENIRS_PER_PLANET - 1;
    }

    function souvenirWeight(souvenirs as Number, souvenirId as Number) as Number {
        return hasBit(souvenirs, souvenirId) ? 1 : NEW_SOUVENIR_WEIGHT;
    }

    //! Default target after a landing: the next planet with souvenirs left, or simply
    //! the next planet once the collection is complete.
    function nextPlanet(souvenirs as Number, planetId as Number) as Number {
        for (var i = 1; i <= PLANET_COUNT; i++) {
            var candidate = (planetId + i) % PLANET_COUNT;
            if (souvenirCount(souvenirs, candidate) < SOUVENIRS_PER_PLANET) {
                return candidate;
            }
        }
        return (planetId + 1) % PLANET_COUNT;
    }

    //! Changes target. Progress of the current mission turns back into fuel (BR-004).
    function selectPlanet(state as GameState, planetId as Number) as Void {
        if (planetId == state.activePlanetId || planetId < 0 || planetId >= PLANET_COUNT) {
            return;
        }
        state.overflowFuelMeters += state.missionProgressMeters;
        state.missionProgressMeters = 0;
        state.activePlanetId = planetId;
    }

    //! X/3 for one planet.
    function souvenirCount(souvenirs as Number, planetId as Number) as Number {
        return countBits((souvenirs >> (planetId * SOUVENIRS_PER_PLANET)) & 7);
    }

    function isCollectionComplete(state as GameState) as Boolean {
        return (state.souvenirsBitmask & ALL_SOUVENIRS_MASK) == ALL_SOUVENIRS_MASK;
    }

    function hasBit(mask as Number, bit as Number) as Boolean {
        return (mask & (1 << bit)) != 0;
    }

    //! For X/8 planets and X/24 souvenirs.
    function countBits(mask as Number) as Number {
        var count = 0;
        for (var bit = 0; bit < 24; bit++) {
            if (hasBit(mask, bit)) {
                count++;
            }
        }
        return count;
    }
}
