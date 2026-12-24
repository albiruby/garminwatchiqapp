import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

//! Konversi langkah harian ke Crate Tokens dan Vinyl Coins (FR-002, BR-001).
module StepEconomy {
    const STEPS_PER_TOKEN = 2500;
    const STEPS_PER_COIN = 100;

    //! Dipanggil saat app dibuka. Mengembalikan jumlah token baru.
    function claimToday(store as StorageManager) as Number {
        var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var key = (date.year as Number) * 10000 + (date.month as Number) * 100 + (date.day as Number);
        return claim(store, ActivityMonitor.getInfo().steps, key);
    }

    function claim(store as StorageManager, steps as Number?, dateKey as Number) as Number {
        if (steps == null) {
            return 0;
        }
        if (dateKey != store.lastStepDate) {
            store.lastStepDate = dateKey;
            store.lastRecordedSteps = 0;
        }
        var delta = steps - store.lastRecordedSteps;
        if (delta < 0) {
            delta = 0; // nilai turun di hari yang sama: jangan beri hadiah dua kali
        } else {
            store.lastRecordedSteps = steps;
        }

        var tokenSteps = delta + store.carryTokenSteps;
        var coinSteps = delta + store.carryCoinSteps;
        var tokens = tokenSteps / STEPS_PER_TOKEN;
        store.crateTokens += tokens;
        store.vinylCoins += coinSteps / STEPS_PER_COIN;
        store.carryTokenSteps = tokenSteps % STEPS_PER_TOKEN;
        store.carryCoinSteps = coinSteps % STEPS_PER_COIN;
        store.saveEconomy();
        return tokens;
    }
}
