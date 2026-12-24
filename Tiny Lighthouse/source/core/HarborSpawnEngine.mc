import Toybox.Lang;
import Toybox.Math;

//! Visitor arrivals, the beam/claim rule and Harbor Log rewards.
module HarborSpawnEngine {
    const NEW_WEIGHT = 3;           // BR-003
    const REWARD_NEW = 30;
    const REWARD_DUPLICATE = 15;    // BR-003

    // One beam turn is 36 steps of 10 degrees (7.2 s at 5 FPS). Step 0 points right, clockwise.
    const BEAM_STEPS = 36;
    const CLAIM_TOLERANCE = 3;      // +-30 degrees, about 1.4 s per pass
    const SLOT_STEPS = [27, 3, 15] as Array<Number>; // top, lower right, lower left

    //! Pull in new steps. Returns true when the save changed.
    function sync(state as HarborState, steps as Number?, today as Number) as Boolean {
        if (steps == null || steps < 0) { return false; }
        var delta = StepEconomy.delta(steps, today, state.stepDate, state.lastSteps);
        if (delta == 0 && today == state.stepDate) { return false; }

        var arrivals = StepEconomy.visitors(delta, state.carrySteps);
        state.shells += StepEconomy.shells(delta, state.carryShellSteps);
        state.carrySteps = (delta + state.carrySteps) % StepEconomy.STEPS_PER_VISITOR;
        state.carryShellSteps = (delta + state.carryShellSteps) % StepEconomy.STEPS_PER_SHELL;
        state.stepDate = today;
        state.lastSteps = steps;
        spawn(state, arrivals);
        return true;
    }

    //! Fill free berths. Arrivals that find the sea full sail on (BR-001 cap).
    function spawn(state as HarborState, arrivals as Number) as Number {
        var added = 0;
        for (var i = 0; i < state.sea.size() && added < arrivals; i++) {
            if (state.sea[i] == Catalog.EMPTY) {
                state.sea[i] = pick(state, Math.rand());
                added++;
            }
        }
        return added;
    }

    //! Weighted pick from the active lamp's 12 entries: undiscovered entries weigh 3x and
    //! anyone already at sea is skipped. `roll` is any random number.
    function pick(state as HarborState, roll as Number) as Number {
        var total = 0;
        for (var id = 0; id < Catalog.ENTRY_COUNT; id++) { total += weight(state, id); }
        if (roll < 0) { roll = -(roll + 1); }
        var left = roll % total;
        for (var id = 0; id < Catalog.ENTRY_COUNT; id++) {
            left -= weight(state, id);
            if (left < 0) { return id; }
        }
        return Catalog.EMPTY;
    }

    function weight(state as HarborState, id as Number) as Number {
        if (Catalog.lampOf(id) != state.lamp || state.sea.indexOf(id) >= 0) { return 0; }
        return Catalog.isLogged(state.log, id) ? 1 : NEW_WEIGHT;
    }

    //! Berth whose visitor is in the light right now, or EMPTY.
    function litSlot(state as HarborState, beamStep as Number) as Number {
        for (var i = 0; i < SLOT_STEPS.size(); i++) {
            var d = (beamStep - SLOT_STEPS[i] + BEAM_STEPS) % BEAM_STEPS;
            if (d > BEAM_STEPS / 2) { d = BEAM_STEPS - d; }
            if (d <= CLAIM_TOLERANCE && state.sea[i] != Catalog.EMPTY) { return i; }
        }
        return Catalog.EMPTY;
    }

    //! Greet the visitor in a berth: log it, pay out, free the berth. Returns true if it is new.
    function claim(state as HarborState, slot as Number) as Boolean {
        var id = state.sea[slot];
        var isNew = !Catalog.isLogged(state.log, id);
        Catalog.setLogged(state.log, id);
        state.shells += rewardFor(isNew);
        state.sea[slot] = Catalog.EMPTY;
        return isNew;
    }

    function rewardFor(isNew as Boolean) as Number {
        return isNew ? REWARD_NEW : REWARD_DUPLICATE;
    }
}
