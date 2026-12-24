import Toybox.Lang;
import Toybox.Test;

(:test)
function tournamentTableIsConsistent(logger as Logger) as Boolean {
    Test.assertEqual(OlympicsLogic.REQUIREMENTS.size(), 12);
    Test.assertEqual(OlympicsLogic.REWARD_COINS.size(), 12);
    for (var i = 1; i < OlympicsLogic.TOURNAMENT_COUNT; i++) {
        for (var stat = 0; stat < 3; stat++) {
            Test.assert(OlympicsLogic.REQUIREMENTS[i][stat] > OlympicsLogic.REQUIREMENTS[i - 1][stat]);
        }
        Test.assert(OlympicsLogic.REWARD_COINS[i] > OlympicsLogic.REWARD_COINS[i - 1]);
    }
    return true;
}

//! Tiap turnamen: ditolak bila satu stat saja kurang 1 XP, diterima bila tepat memenuhi.
(:test)
function everyTournamentChecksEveryStat(logger as Logger) as Boolean {
    for (var i = 0; i < OlympicsLogic.TOURNAMENT_COUNT; i++) {
        var required = OlympicsLogic.REQUIREMENTS[i];
        for (var shortStat = -1; shortStat < 3; shortStat++) {
            var store = new StorageManager();
            for (var won = 0; won < i; won++) {
                store.addMedal(won);
            }
            store.cardioXp = required[0] - (shortStat == 0 ? 1 : 0);
            store.powerXp = required[1] - (shortStat == 1 ? 1 : 0);
            store.agilityXp = required[2] - (shortStat == 2 ? 1 : 0);
            Test.assertEqual(OlympicsLogic.nextTournament(store), i);
            Test.assertEqual(OlympicsLogic.canCompete(store), shortStat == -1);
            if (shortStat >= 0) {
                Test.assertEqual(OlympicsLogic.missingXp(store, i)[shortStat], 1);
            }
        }
    }
    return true;
}

(:test)
function winningIsPermanentAndPaidOnce(logger as Logger) as Boolean {
    var store = new StorageManager();
    store.reset();
    Test.assertEqual(OlympicsLogic.compete(store), OlympicsLogic.NONE);
    Test.assertEqual(store.quackCoins, 0);

    store.cardioXp = 10;
    store.powerXp = 10;
    store.agilityXp = 10;
    Test.assertEqual(OlympicsLogic.compete(store), 0);
    Test.assertEqual(store.quackCoins, 50);
    Test.assertEqual(store.cardioXp, 10);

    var reopened = new StorageManager();
    reopened.load();
    Test.assert(reopened.hasMedal(0));
    Test.assertEqual(reopened.quackCoins, 50);
    Test.assertEqual(OlympicsLogic.compete(reopened), OlympicsLogic.NONE);
    Test.assertEqual(reopened.quackCoins, 50);
    reopened.reset();
    return true;
}

(:test)
function allTwelveMedalsCanBeWon(logger as Logger) as Boolean {
    var store = new StorageManager();
    store.cardioXp = 1000;
    store.powerXp = 800;
    store.agilityXp = 800;
    for (var i = 0; i < 12; i++) {
        Test.assertEqual(OlympicsLogic.compete(store), i);
    }
    Test.assertEqual(OlympicsLogic.medalCount(store), 12);
    Test.assertEqual(store.quackCoins, 1810);
    Test.assertEqual(OlympicsLogic.nextTournament(store), OlympicsLogic.NONE);
    Test.assertEqual(OlympicsLogic.compete(store), OlympicsLogic.NONE);
    store.reset();
    return true;
}
