import Toybox.Lang;
import Toybox.Test;

(:test)
module ChaseMathTest {

    function minutes(hour as Number, minute as Number) as Number {
        return hour * 60 + minute;
    }

    function statusAt(steps as Number, hour as Number, minute as Number) as ChaseStatus {
        return ChaseMath.status(steps, 8000, minutes(hour, minute), 6, 22);
    }

    // BR-004
    (:test)
    function goalFallback(logger as Test.Logger) as Boolean {
        Test.assertEqual(ChaseMath.effectiveGoal(null), 8000);
        Test.assertEqual(ChaseMath.effectiveGoal(0), 8000);
        Test.assertEqual(ChaseMath.effectiveGoal(-5), 8000);
        Test.assertEqual(ChaseMath.effectiveGoal(6500), 6500);
        return true;
    }

    // BR-001: sebelum, selama, dan setelah jam kejar
    (:test)
    function monsterRatioAcrossDay(logger as Test.Logger) as Boolean {
        Test.assertEqual(ChaseMath.monsterRatio(0, 6, 22), 0.0f);
        Test.assertEqual(ChaseMath.monsterRatio(minutes(5, 59), 6, 22), 0.0f);
        Test.assertEqual(ChaseMath.monsterRatio(minutes(6, 0), 6, 22), 0.0f);
        Test.assertEqual(ChaseMath.monsterRatio(minutes(14, 0), 6, 22), 0.5f);
        Test.assertEqual(ChaseMath.monsterRatio(minutes(22, 0), 6, 22), 1.0f);
        Test.assertEqual(ChaseMath.monsterRatio(minutes(23, 59), 6, 22), 1.0f);
        return true;
    }

    (:test)
    function monsterMovesEveryMinute(logger as Test.Logger) as Boolean {
        Test.assertEqual(ChaseMath.monsterSteps(8000, minutes(14, 0), 6, 22), 4000);
        Test.assertEqual(ChaseMath.monsterSteps(8000, minutes(14, 30), 6, 22), 4250);
        // 3888,5 dibulatkan ke atas
        Test.assertEqual(ChaseMath.monsterSteps(7777, minutes(14, 0), 6, 22), 3889);
        return true;
    }

    (:test)
    function playerRatioIsCapped(logger as Test.Logger) as Boolean {
        Test.assertEqual(ChaseMath.playerRatio(0, 8000), 0.0f);
        Test.assertEqual(ChaseMath.playerRatio(4000, 8000), 0.5f);
        Test.assertEqual(ChaseMath.playerRatio(20000, 8000), 1.0f);
        return true;
    }

    // BR-002: jam 14:00, monster di 4.000 langkah, ambang SAFE di 4.400
    (:test)
    function statusThresholds(logger as Test.Logger) as Boolean {
        Test.assertEqual(statusAt(3999, 14, 0), STATUS_HUGGED);
        Test.assertEqual(statusAt(4000, 14, 0), STATUS_CLOSE);
        Test.assertEqual(statusAt(4399, 14, 0), STATUS_CLOSE);
        Test.assertEqual(statusAt(4400, 14, 0), STATUS_SAFE);
        return true;
    }

    // Target tercapai selalu SAFE, termasuk larut malam
    (:test)
    function goalReachedIsAlwaysSafe(logger as Test.Logger) as Boolean {
        Test.assertEqual(statusAt(8000, 21, 30), STATUS_SAFE);
        Test.assertEqual(statusAt(8000, 23, 59), STATUS_SAFE);
        Test.assertEqual(statusAt(7999, 22, 0), STATUS_HUGGED);
        return true;
    }

    // FR-002: berjalan sebanyak yang diminta memang melepas pelukan
    (:test)
    function walkingTheGapEndsHug(logger as Test.Logger) as Boolean {
        for (var minute = 0; minute < 1440; minute += 7) {
            var gap = ChaseMath.gapSteps(1000, 7777, minute, 6, 22);
            var state = ChaseMath.status(1000, 7777, minute, 6, 22);
            Test.assertEqual(state == STATUS_HUGGED, gap < 0);
            if (gap < 0) {
                Test.assert(ChaseMath.status(1000 - gap, 7777, minute, 6, 22) != STATUS_HUGGED);
                Test.assertEqual(ChaseMath.status(1000 - gap - 1, 7777, minute, 6, 22), STATUS_HUGGED);
            }
        }
        return true;
    }

    // Target besar tidak boleh overflow 32-bit
    (:test)
    function largeGoalDoesNotOverflow(logger as Test.Logger) as Boolean {
        Test.assertEqual(ChaseMath.monsterSteps(1000000, minutes(12, 0), 0, 24), 500000);
        Test.assertEqual(ChaseMath.status(550000, 1000000, minutes(12, 0), 0, 24), STATUS_SAFE);
        Test.assertEqual(ChaseMath.status(549999, 1000000, minutes(12, 0), 0, 24), STATUS_CLOSE);
        return true;
    }

    (:test)
    function chaseWindowValidation(logger as Test.Logger) as Boolean {
        Test.assert(ChaseMath.isValidWindow(6, 22));
        Test.assert(ChaseMath.isValidWindow(0, 24));
        Test.assert(!ChaseMath.isValidWindow(8, 8));
        Test.assert(!ChaseMath.isValidWindow(22, 6));
        Test.assert(!ChaseMath.isValidWindow(-1, 22));
        Test.assert(!ChaseMath.isValidWindow(6, 25));
        return true;
    }
}
