import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

//! BR-001: langkah harian menjadi paket bahan dan Sushi Coins.
module StepEconomy {
    const STEPS_PER_PACK = 250;
    const STEPS_PER_COIN = 100;
    const STARTER_PACKS = 5;
    // Setiap paket = 1 beras + 1 bahan dari putaran ini.
    const PACK_CYCLE = [GameData.FISH, GameData.TOPPING, GameData.NORI, GameData.FISH, GameData.TOPPING] as Array<Number>;

    //! Terapkan langkah terbaru. Hasil: [paket, coins] yang baru diterima.
    function apply(s as GameState, steps as Number?, today as Number) as Array<Number> {
        if (steps == null) {
            return [0, 0] as Array<Number>;
        }
        if (s.lastStepDate != today) {
            s.lastStepDate = today;
            s.lastRecordedSteps = 0;
        }
        var delta = steps - s.lastRecordedSteps;
        // Hitungan jam bisa sesaat turun; angka tertinggi dipertahankan supaya tidak dibayar dua kali.
        if (delta <= 0) {
            return [0, 0] as Array<Number>;
        }
        s.lastRecordedSteps = steps;
        var forPacks = delta + s.carrySteps;
        var forCoins = delta + s.carryCoinSteps;
        var packs = forPacks / STEPS_PER_PACK;
        var coins = forCoins / STEPS_PER_COIN;
        s.carrySteps = forPacks % STEPS_PER_PACK;
        s.carryCoinSteps = forCoins % STEPS_PER_COIN;
        addPacks(s, packs);
        s.sushiCoins += coins;
        return [packs, coins] as Array<Number>;
    }

    function addPacks(s as GameState, packs as Number) as Void {
        for (var i = 0; i < packs; i++) {
            s.ingredientStock[GameData.RICE] += 1;
            s.ingredientStock[PACK_CYCLE[s.packCursor % PACK_CYCLE.size()]] += 1;
            s.packCursor = (s.packCursor + 1) % PACK_CYCLE.size();
        }
    }

    //! Sisa langkah sampai bahan untuk menu ini cukup (JNY-002).
    function stepsUntil(s as GameState, dish as Number) as Number {
        var need = GameData.recipe(dish);
        var have = [0, 0, 0, 0] as Array<Number>;
        for (var i = 0; i < 4; i++) {
            have[i] = s.ingredientStock[i];
        }
        var cursor = s.packCursor;
        var packs = 0;
        while (have[0] < need[0] || have[1] < need[1] || have[2] < need[2] || have[3] < need[3]) {
            have[GameData.RICE] += 1;
            have[PACK_CYCLE[cursor % PACK_CYCLE.size()]] += 1;
            cursor++;
            packs++;
        }
        return packs == 0 ? 0 : packs * STEPS_PER_PACK - s.carrySteps;
    }

    //! Ambil langkah dari jam lalu simpan bila ada perubahan.
    function sync(s as GameState) as Array<Number> {
        var before = s.lastRecordedSteps;
        var beforeDate = s.lastStepDate;
        var got = apply(s, ActivityMonitor.getInfo().steps, todayKey());
        if (before != s.lastRecordedSteps || beforeDate != s.lastStepDate) {
            StorageManager.save(s);
        }
        return got;
    }

    function todayKey() as Number {
        var t = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return (t.year as Number) * 10000 + (t.month as Number) * 100 + (t.day as Number);
    }
}
