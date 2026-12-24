import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// BR-001: starflakesEarned = floor((deltaSteps + carrySteps) / 100).
module StepEconomy {
    const STEPS_PER_STARFLAKE = 100;

    // Fungsi murni. Mengembalikan [earned, lastStepDate, lastRecordedSteps, carrySteps].
    function convert(steps as Number?, today as Number, lastDate as Number,
            lastSteps as Number, carry as Number) as Array<Number> {
        if (steps == null || steps < 0) {
            return [0, lastDate, lastSteps, carry] as Array<Number>;
        }
        // Hari baru: penghitung jam mulai lagi dari 0. Tanggal yang mundur
        // (pindah zona waktu) tidak dihitung sebagai hari baru.
        var base = today > lastDate ? 0 : lastSteps;
        var delta = steps - base;
        if (delta < 0) {
            delta = 0;
        }
        var pool = delta + carry;
        return [pool / STEPS_PER_STARFLAKE, today, steps, pool % STEPS_PER_STARFLAKE] as Array<Number>;
    }

    function currentSteps() as Number? {
        return ActivityMonitor.getInfo().steps;
    }

    // Tanggal lokal sebagai yyyymmdd.
    function today() as Number {
        var now = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return now.year * 10000 + (now.month as Number) * 100 + now.day;
    }
}
