import Toybox.Lang;

// Seluruh data yang disimpan (DR-001 s.d. DR-005).
class SaveData {
    var carrotCoins as Number = 0;
    var escapeStreak as Number = 0;
    var lastDateKey as String? = null;
    var lastStreakDateKey as String? = null;
    var chest50ClaimedToday as Boolean = false;
    var chest100ClaimedToday as Boolean = false;
    var activeRunnerId as Number = Catalog.STARTER_ID;
    var activeMonsterId as Number = Catalog.STARTER_ID;
    var chaseStartHour as Number = ChaseMath.DEFAULT_START_HOUR;
    var chaseEndHour as Number = ChaseMath.DEFAULT_END_HOUR;
    var ownedRunnersBitmask as Number = 1;
    var ownedMonstersBitmask as Number = 1;
    var hapticEnabled as Boolean = true;

    function initialize() {
    }
}
