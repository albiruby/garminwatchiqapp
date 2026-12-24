import Toybox.Lang;

enum ChaseStatus {
    STATUS_SAFE,
    STATUS_CLOSE,
    STATUS_HUGGED
}

// Posisi pemain vs monster (BR-001, BR-002, BR-004).
// Status dihitung dengan bilangan bulat supaya ambangnya tidak meleset karena
// pembulatan Float. Rasio Float hanya untuk menggambar posisi di jalur.
module ChaseMath {

    const DEFAULT_STEP_GOAL = 8000;
    const DEFAULT_START_HOUR = 6;
    const DEFAULT_END_HOUR = 22;

    // gap >= 1/20 (0.05) berarti SAFE.
    const SAFE_GAP_DIVISOR = 20;

    function effectiveGoal(stepGoal as Number?) as Number {
        return (stepGoal == null || stepGoal <= 0) ? DEFAULT_STEP_GOAL : stepGoal;
    }

    // Jam kejar harus berada dalam hari yang sama. Jam selesai 24 = tengah malam.
    function isValidWindow(startHour as Number, endHour as Number) as Boolean {
        return startHour >= 0 && endHour <= 24 && startHour < endHour;
    }

    function playerRatio(steps as Number, goal as Number) as Float {
        return steps >= goal ? 1.0f : steps.toFloat() / goal;
    }

    function monsterRatio(minuteOfDay as Number, startHour as Number, endHour as Number) as Float {
        return elapsedMinutes(minuteOfDay, startHour, endHour).toFloat() / ((endHour - startHour) * 60);
    }

    // Jumlah langkah minimum agar playerRatio >= monsterRatio.
    function monsterSteps(goal as Number, minuteOfDay as Number, startHour as Number, endHour as Number) as Number {
        var duration = (endHour - startHour) * 60;
        return ceilDiv(goal.toLong() * elapsedMinutes(minuteOfDay, startHour, endHour), duration);
    }

    function status(steps as Number, goal as Number, minuteOfDay as Number, startHour as Number, endHour as Number) as ChaseStatus {
        if (steps >= goal) {
            return STATUS_SAFE;
        }
        if (steps < monsterSteps(goal, minuteOfDay, startHour, endHour)) {
            return STATUS_HUGGED;
        }
        var duration = (endHour - startHour) * 60;
        var elapsed = elapsedMinutes(minuteOfDay, startHour, endHour);
        var safeSteps = ceilDiv(goal.toLong() * (elapsed * SAFE_GAP_DIVISOR + duration), duration * SAFE_GAP_DIVISOR);
        return steps >= safeSteps ? STATUS_SAFE : STATUS_CLOSE;
    }

    // Jarak dalam langkah. Positif = pemain di depan; negatif = kurang sekian
    // langkah untuk lepas dari pelukan.
    function gapSteps(steps as Number, goal as Number, minuteOfDay as Number, startHour as Number, endHour as Number) as Number {
        return steps - monsterSteps(goal, minuteOfDay, startHour, endHour);
    }

    function elapsedMinutes(minuteOfDay as Number, startHour as Number, endHour as Number) as Number {
        var elapsed = minuteOfDay - startHour * 60;
        var duration = (endHour - startHour) * 60;
        if (elapsed < 0) {
            return 0;
        }
        return elapsed > duration ? duration : elapsed;
    }

    function ceilDiv(a as Long, b as Number) as Number {
        return ((a + b - 1) / b).toNumber();
    }
}
