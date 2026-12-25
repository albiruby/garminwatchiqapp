import Toybox.Lang;

//! Steps -> Stardust, prices and photo bonuses (BR-001, BR-002, BR-004).
module StepEconomy {
    const STEPS_PER_STARDUST = 100;
    const NEW_OBJECT_BONUS = 15;
    const DUPLICATE_BONUS = 5;
    const DUPLICATE_BONUS_PER_DAY = 5;
    const RADAR_PRICE = 25;
    const MAX_LENS = 4;

    //! Credits steps walked since the last call and returns the Stardust gained.
    function claimSteps(data as SaveData, steps as Number or Null, dateKey as Number) as Number {
        if (steps == null || steps < 0) {
            return 0;
        }
        if (data.lastStepDate != dateKey) {
            data.lastStepDate = dateKey;
            data.lastRecordedSteps = 0;
        }
        var delta = steps - data.lastRecordedSteps;
        data.lastRecordedSteps = steps;
        if (delta <= 0) {
            return 0; // counter went backwards (watch restart): resync, no penalty
        }
        var total = delta + data.carrySteps;
        var gained = total / STEPS_PER_STARDUST;
        data.carrySteps = total % STEPS_PER_STARDUST;
        data.stardust += gained;
        return gained;
    }

    //! +5 for a repeat photo, for the first 5 repeats of the day.
    function duplicateBonus(data as SaveData, dateKey as Number) as Number {
        if (data.bonusDate != dateKey) {
            data.bonusDate = dateKey;
            data.bonusCount = 0;
        }
        if (data.bonusCount >= DUPLICATE_BONUS_PER_DAY) {
            return 0;
        }
        data.bonusCount++;
        return DUPLICATE_BONUS;
    }

    function lensPrice(level as Number) as Number {
        return ([0, 80, 180, 320] as Array<Number>)[level - 1];
    }

    //! Lenses are bought in order. Returns true when the purchase went through.
    function buyLens(data as SaveData, level as Number) as Boolean {
        if (level > MAX_LENS || level != data.maxLensLevel + 1 || data.stardust < lensPrice(level)) {
            return false;
        }
        data.stardust -= lensPrice(level);
        data.maxLensLevel = level;
        return true;
    }

    function buyRadar(data as SaveData) as Boolean {
        if (data.stardust < RADAR_PRICE) {
            return false;
        }
        data.stardust -= RADAR_PRICE;
        data.radarCharges++;
        return true;
    }
}
