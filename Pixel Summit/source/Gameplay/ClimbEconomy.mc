import Toybox.Lang;

//! Turns motion into meters (BR-001) and handles coins and gear.
(:glance)
module ClimbEconomy {
    const STEPS_PER_METER = 4;
    const METERS_PER_FLOOR = 50;

    //! Meters earned since the last sync. Also moves the baseline forward, so
    //! the same steps are never paid twice. The result is never negative.
    function syncMotion(state as ClimbState, today as DayMotion, pastDays as Array<DayMotion>) as Number {
        var todaySteps = orZero(today.steps);
        var todayFloors = orZero(today.floors);
        var last = state.lastStepDate;

        // The watch's date went backwards: start again from here, pay nothing.
        if (last != null && today.day < last) {
            state.lastStepDate = today.day;
            state.lastRecordedSteps = todaySteps;
            state.lastRecordedFloors = todayFloors;
            return 0;
        }

        var newSteps = 0;
        var newFloors = 0;

        // Midnight passed: finish the last synced day, then add the days in between.
        if (last != null && today.day > last) {
            for (var i = 0; i < pastDays.size(); i++) {
                var past = pastDays[i];
                if (past.day == last) {
                    newSteps += gain(past.steps, state.lastRecordedSteps);
                    newFloors += gain(past.floors, state.lastRecordedFloors);
                } else if (past.day > last && past.day < today.day) {
                    newSteps += orZero(past.steps);
                    newFloors += orZero(past.floors);
                }
            }
        }
        if (last == null || today.day > last) {
            state.lastStepDate = today.day;
            state.lastRecordedSteps = 0;
            state.lastRecordedFloors = 0;
        }

        newSteps += gain(today.steps, state.lastRecordedSteps);
        newFloors += gain(today.floors, state.lastRecordedFloors);

        // Steps that do not fill a whole meter stay unpaid: the baseline is set
        // that much lower (below 0 right after midnight) and the next sync
        // picks them up. If the count dropped, the higher baseline stays.
        var leftover = newSteps % STEPS_PER_METER;
        if (todaySteps > state.lastRecordedSteps) {
            state.lastRecordedSteps = todaySteps;
        }
        state.lastRecordedSteps -= leftover;
        if (todayFloors > state.lastRecordedFloors) {
            state.lastRecordedFloors = todayFloors;
        }

        return newSteps / STEPS_PER_METER + newFloors * METERS_PER_FLOOR;
    }

    function ownsGear(state as ClimbState, gearId as Number) as Boolean {
        return (state.ownedGearBitmask & (1 << gearId)) != 0;
    }

    //! Returns false, and changes nothing, if owned already or too expensive.
    function buyGear(state as ClimbState, gearId as Number) as Boolean {
        if (!GearCatalog.isValid(gearId) || ownsGear(state, gearId)) {
            return false;
        }
        var price = GearCatalog.price(gearId);
        if (state.summitCoins < price) {
            return false;
        }
        state.summitCoins -= price;
        state.ownedGearBitmask |= (1 << gearId);
        return true;
    }

    function equipGear(state as ClimbState, gearId as Number) as Boolean {
        if (!GearCatalog.isValid(gearId) || !ownsGear(state, gearId)) {
            return false;
        }
        state.equippedGearIds[GearCatalog.slotOf(gearId)] = gearId;
        return true;
    }

    function unequipSlot(state as ClimbState, slot as Number) as Void {
        state.equippedGearIds[slot] = -1;
    }

    function orZero(value as Number?) as Number {
        return value == null ? 0 : value;
    }

    function gain(current as Number?, baseline as Number) as Number {
        if (current == null || current <= baseline) {
            return 0;
        }
        return current - baseline;
    }
}
