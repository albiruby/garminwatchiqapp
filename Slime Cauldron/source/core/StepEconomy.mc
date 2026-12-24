import Toybox.Lang;
import Toybox.Math;

//! BR-001, BR-011, BR-012: langkah harian menjadi Forage Drop, Jelly Coins, dan bonus streak.
module StepEconomy {
    const STEPS_PER_COIN = 100;
    const STREAK_DAYS = 3;

    // Elemen dengan bobot drop 2x: Matcha, Coffee, Sakura (pagi) dan Galaxy, Ice, Ghost (malam)
    const MORNING = [2, 7, 8];
    const NIGHT = [4, 6, 9];

    //! Kembalikan [drop, koin, charm bonus]. steps null dihitung 0 delta.
    function claim(s as GameState, steps as Number?, today as String, yesterday as String, hour as Number) as Array<Number> {
        var bonus = 0;
        if (!today.equals(s.lastStepDate)) {
            s.streakDays = yesterday.equals(s.lastStepDate) ? s.streakDays + 1 : 1;
            if (s.streakDays >= STREAK_DAYS) {
                s.streakDays = 0;
                s.luckyCharms += 1;
                bonus = 1;
            }
            s.lastStepDate = today;
            s.lastRecordedSteps = 0;
        }
        var delta = 0;
        if (steps != null && steps > s.lastRecordedSteps) {
            delta = steps - s.lastRecordedSteps;
            s.lastRecordedSteps = steps;
        }
        var forDrop = delta + s.carryDropSteps;
        var forCoin = delta + s.carryCoinSteps;
        s.carryDropSteps = forDrop % ForageDrop.STEPS;
        s.carryCoinSteps = forCoin % STEPS_PER_COIN;
        var drops = forDrop / ForageDrop.STEPS;
        var coins = forCoin / STEPS_PER_COIN;
        addDrops(s, drops, hour);
        s.jellyCoins += coins;
        return [drops, coins, bonus] as Array<Number>;
    }

    //! Satu drop = 1 elemen + 1 cetakan + 1 topping acak.
    function addDrops(s as GameState, drops as Number, hour as Number) as Void {
        for (var i = 0; i < drops; i++) {
            // indeks acak disimpan dulu agar pasti dihitung sekali saja
            var element = elementFor(Math.rand(), hour);
            var shape = Math.rand() % SlimeCodec.SHAPES;
            var topping = Math.rand() % SlimeCodec.TOPPINGS;
            s.stock[0][element] += 1;
            s.stock[1][shape] += 1;
            s.stock[2][topping] += 1;
        }
    }

    //! Pilih elemen dari angka acak; tiga elemen favorit jam itu punya dua "tiket".
    function elementFor(roll as Number, hour as Number) as Number {
        var favored = favoredAt(hour);
        var ticket = roll % (SlimeCodec.ELEMENTS + favored.size());
        return ticket < SlimeCodec.ELEMENTS ? ticket : favored[ticket - SlimeCodec.ELEMENTS];
    }

    function favoredAt(hour as Number) as Array<Number> {
        if (hour >= 5 && hour < 11) {
            return MORNING as Array<Number>;
        }
        if (hour >= 19 || hour < 5) {
            return NIGHT as Array<Number>;
        }
        return [] as Array<Number>;
    }

    function stepsToNextDrop(s as GameState) as Number {
        return ForageDrop.STEPS - s.carryDropSteps;
    }
}
