import Toybox.Lang;

//! The whole save (PRD DR-001..DR-005). Distances and fuel are whole metres.
(:glance)
class GameState {
    var starCoins as Number = 0;

    //! Local date (YYYYMMDD) fuel was last collected on; 0 = never.
    var lastStepDate as Number = 0;
    //! The part of `lastStepDate` that has already become fuel.
    var lastRecordedDistCm as Number = 0;
    var lastRecordedCalories as Number = 0;

    var pendingFuelMeters as Number = 0;
    var overflowFuelMeters as Number = 0;

    var activePlanetId as Number = 0;
    var missionProgressMeters as Number = 0;

    var activeRocketSkinId as Number = 0;
    var activeFlameId as Number = 0;
    var activeHelmetId as Number = 0;
    //! 0 = Astro Cat, 1 = Astro Shiba
    var activeCrewId as Number = 0;

    var visitedPlanetsBitmask as Number = 0;
    var souvenirsBitmask as Number = 0;
    var ownedSkinsBitmask as Number = 0;

    var hapticEnabled as Boolean = true;

    function initialize() {
    }
}
