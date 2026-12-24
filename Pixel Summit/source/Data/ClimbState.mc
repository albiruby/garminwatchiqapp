import Toybox.Lang;

//! Everything that is saved (DR-001 to DR-005).
(:glance)
class ClimbState {
    // Motion baseline: what has already been converted to meters.
    var lastStepDate as Number?;          // local day number, null before the first sync
    var lastRecordedSteps as Number = 0;  // can be -3..-1, see ClimbEconomy.syncMotion
    var lastRecordedFloors as Number = 0;

    // Climb
    var activePeakId as Number = 0;
    var peakProgressMeters as Number = 0;
    var claimedCampMask as Number = 0;
    var overflowMeters as Number = 0;
    var summitedPeaksBitmask as Number = 0;

    // Coins and gear
    var summitCoins as Number = 0;
    var ownedGearBitmask as Number = 0;
    var equippedGearIds as Array<Number> = [-1, -1, -1]; // one per slot, -1 = empty
    var activeAnimalId as Number = 0;

    // Settings
    var hapticEnabled as Boolean = true;

    function initialize() {
    }
}
