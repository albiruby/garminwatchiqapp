import Toybox.ActivityMonitor;
import Toybox.Lang;

// BR-001: 100 steps = 1 Feather Coin. Every 20 coins walked also adds a sunflower seed,
// and the sunflower stock is refilled for free once a day.
module StepEconomy {
    const STEPS_PER_COIN = 100;
    const COINS_PER_SEED = 20;

    function currentSteps() {
        var info = ActivityMonitor.getInfo();
        return info == null ? null : info.steps;
    }

    // Returns the coins earned since the last sync.
    function sync() {
        var d = StorageManager.d;
        var day = StorageManager.today();
        var changed = false;

        if (d["freeSeedDate"] != day) {
            d.put("freeSeedDate", day);
            if (d["seedStock"][0] < StorageManager.FREE_SUNFLOWER) {
                d["seedStock"][0] = StorageManager.FREE_SUNFLOWER;
            }
            changed = true;
        }

        var coins = 0;
        var steps = currentSteps();
        if (steps != null) {
            var sameDay = d["lastStepDate"] == day;
            var delta = stepDelta(steps, d["lastRecordedSteps"], sameDay);
            if (!sameDay || steps != d["lastRecordedSteps"]) {
                d.put("lastStepDate", day);
                d.put("lastRecordedSteps", steps);
                changed = true;
            }
            if (delta > 0) {
                var total = delta + d["carrySteps"];
                coins = total / STEPS_PER_COIN;
                d.put("carrySteps", total % STEPS_PER_COIN);
                StorageManager.addCoins(coins);
                var sc = d["seedCarry"] + coins;
                d["seedStock"][0] += sc / COINS_PER_SEED;
                d.put("seedCarry", sc % COINS_PER_SEED);
            }
        }
        if (changed) { StorageManager.save(); }
        return coins;
    }

    // The step counter restarts at midnight, so a new day counts from zero. A lower value
    // on the same day (counter reset) never gives a negative delta.
    function stepDelta(steps, last, sameDay) {
        if (!sameDay) { return steps; }
        return steps > last ? steps - last : 0;
    }
}
