import Toybox.Lang;

// Outcome of a finished week, for the reward popup
(:glance)
class WeekResult {
    var rank as Number;
    var minutes as Number;
    var coins as Number;

    function initialize(rank as Number, minutes as Number, coins as Number) {
        self.rank = rank;
        self.minutes = minutes;
        self.coins = coins;
    }
}

// BR-002 (rivals), BR-003 (weekly rewards) and the weekly reset
(:glance)
module RaceStandingsEngine {
    // Share of the weekly target each rival completes by Sunday night, in
    // percent, fastest first
    const RIVAL_PERCENT = [95, 75, 45] as Array<Number>;
    const REWARD_COINS = [150, 100, 60, 30] as Array<Number>;

    function rivalMinutes(rival as Number, target as Number, elapsed as Number) as Number {
        return (target * RIVAL_PERCENT[rival] * elapsed) / (100 * WeekClock.MINUTES_PER_WEEK);
    }

    // The player wins ties, except on the grid with no minutes yet.
    function isAhead(player as Number, rival as Number) as Boolean {
        return player > 0 && player >= rival;
    }

    // 1..4
    function playerRank(player as Number, target as Number, elapsed as Number) as Number {
        var rank = 1;
        for (var i = 0; i < RIVAL_PERCENT.size(); i++) {
            if (!isAhead(player, rivalMinutes(i, target, elapsed))) {
                rank += 1;
            }
        }
        return rank;
    }

    // Minutes needed to gain one place; 0 when already P1
    function minutesToNextRank(player as Number, target as Number, elapsed as Number) as Number {
        var rank = playerRank(player, target, elapsed);
        if (rank == 1) {
            return 0;
        }
        var gap = rivalMinutes(rank - 2, target, elapsed) - player;
        return gap > 0 ? gap : 1;
    }

    // A rival never drives the same car as the player.
    const RIVAL_CARS = [17, 2, 3] as Array<Number>;
    const SPARE_CAR = 1;

    function rivalCar(rival as Number, playerCar as Number) as Number {
        var car = RIVAL_CARS[rival];
        return car == playerCar ? SPARE_CAR : car;
    }

    // Track degrees of the four cars in race order, leader first. Cars that
    // would overlap queue up behind the one in front.
    const CAR_GAP_DEG = 12;

    function carDegrees(minutes as Array<Number>, target as Number) as Array<Number> {
        var degrees = [] as Array<Number>;
        for (var i = 0; i < minutes.size(); i++) {
            var deg = TrackLut.degreeFor(minutes[i], target);
            if (i > 0 && deg > degrees[i - 1] - CAR_GAP_DEG) {
                deg = degrees[i - 1] - CAR_GAP_DEG;
            }
            degrees.add(deg);
        }
        return degrees;
    }

    // Minutes of all four racers in race order; the player is at rank - 1.
    function raceOrder(player as Number, target as Number, elapsed as Number) as Array<Number> {
        var rank = playerRank(player, target, elapsed);
        var order = [] as Array<Number>;
        var rival = 0;
        for (var place = 1; place <= 4; place++) {
            if (place == rank) {
                order.add(player);
            } else {
                order.add(rivalMinutes(rival, target, elapsed));
                rival += 1;
            }
        }
        return order;
    }

    // Call whenever the app opens. Starts a new race when the week has changed
    // and returns the finished week's result, or null if there is none. The
    // caller saves the state straight away.
    function update(state as SaveState, r as FuelReading) as WeekResult? {
        var monday = WeekClock.mondayOf(r.today);
        var racing = WeekClock.mondayOfKey(state.currentWeekKey);
        var result = null as WeekResult?;

        if (racing == null || racing > monday + 7) {
            // First launch, or the clock was once set far ahead.
            startWeek(state, monday);
        } else if (racing < monday) {
            result = finishWeek(state, racing, r);
            startWeek(state, monday);
        } else if (racing > monday) {
            // Travelled back across the date line: this race has begun already.
            return null;
        }
        FuelEconomy.noteSeen(state, r);
        return result;
    }

    function startWeek(state as SaveState, monday as Number) as Void {
        state.currentWeekKey = WeekClock.weekKey(monday);
        state.weeklyTargetMinutes = state.nextTargetMinutes;
        state.lastClaimedMinutes = 0;
        state.lastSeenMinutes = 0;
        state.lastSeenDay = 0;
        state.lastSeenDayMinutes = 0;
    }

    function finishWeek(state as SaveState, monday as Number, r as FuelReading) as WeekResult {
        var minutes = finalMinutes(state, monday, r);
        var rank = playerRank(minutes, state.weeklyTargetMinutes, WeekClock.MINUTES_PER_WEEK);
        var coins = REWARD_COINS[rank - 1];
        state.turboCoins += coins;
        if (rank == 1) {
            state.trophyGoldCount += 1;
        } else if (rank == 2) {
            state.trophySilverCount += 1;
        } else if (rank == 3) {
            state.trophyBronzeCount += 1;
        }
        return new WeekResult(rank, minutes, coins);
    }

    // The last reading of the week plus whatever the history shows after it
    function finalMinutes(state as SaveState, monday as Number, r as FuelReading) as Number {
        var minutes = state.lastSeenMinutes;
        for (var i = 0; i < r.history.size(); i++) {
            var log = r.history[i];
            if (log.day < state.lastSeenDay || log.day >= monday + 7) {
                continue;
            }
            var fuel = FuelEconomy.dayFuel(r, log.minutes, log.steps);
            if (log.day == state.lastSeenDay) {
                fuel -= state.lastSeenDayMinutes;
            }
            if (fuel > 0) {
                minutes += fuel;
            }
        }
        return minutes;
    }

    // A new target applies from next week, so it cannot be lowered to win.
    function setNextTarget(state as SaveState, minutes as Number) as Boolean {
        if (!StorageManager.isValidTarget(minutes)) {
            return false;
        }
        state.nextTargetMinutes = minutes;
        return true;
    }
}
