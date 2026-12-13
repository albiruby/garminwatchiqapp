import Toybox.Lang;
import Toybox.Test;

(:test)
function lateRunCountsForEndedEvent(logger as Logger) as Boolean {
    var e = testEngine();
    var day = CalendarUtil.daysFromCivil(2027, 8, 17);      // Indonesia Day: run 17 km
    var start = CalendarUtil.daysFromCivil(2027, 8, 14);
    e.events = [];                                          // not running "today"
    EventSystem.eventOn(e, QuestSystem.Q_RUN_KM, 17000, day);
    Test.assert(RewardSystem.done(e, "eq" + EventSystem.key(e, 6, start)));
    return true;
}

(:test)
function noEggSaleWhenBagIsFull(logger as Logger) as Boolean {
    var e = testEngine();
    for (var i = 0; i < 30; i++) { CollectionSystem.addEgg(e, 0, -1, 0); }
    e.coins = 500;
    var pearls = e.pearls;
    Test.assert(e.buyEgg(0) != null);
    Test.assertEqual(e.coins, 500);
    Test.assertEqual(e.pearls, pearls);
    return true;
}

(:test)
function previewedThemeIsNotSaved(logger as Logger) as Boolean {
    var e = testEngine();
    e.theme = 0;
    e.style = 0;
    e.heldTheme = 0;
    e.heldStyle = 0;
    e.setTheme(1);
    e.setStyle(2);
    var d = e.toDict();
    Test.assertEqual(d["th"], 0);
    Test.assertEqual(d["st"], 0);
    e.heldTheme = null;
    e.heldStyle = null;
    Test.assertEqual(e.toDict()["th"], 1);
    return true;
}
