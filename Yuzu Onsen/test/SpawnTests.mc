import Toybox.Lang;
import Toybox.Test;

// FR-001 periods, FR-004 / BR-003 / BR-005 visitors.

// [period, decor 1, decor 2, snack, season, special]
function plainContext(period) {
    return [period, -1, -1, -1, DayClock.SUMMER, 0];
}

(:test)
function testPeriods(logger as Test.Logger) as Boolean {
    var want = [3, 3, 3, 3, 3, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 3];
    for (var h = 0; h < 24; h++) { Test.assertEqual(DayClock.period(h), want[h]); }
    return true;
}

(:test)
function testSpecialDays(logger as Test.Logger) as Boolean {
    Test.assertEqual(DayClock.special(4, 14, 3), 0);
    Test.assertEqual(DayClock.special(4, 18, 7), DayClock.WEEKEND);
    Test.assertEqual(DayClock.special(12, 31, 5), DayClock.NEW_YEAR);
    Test.assertEqual(DayClock.special(1, 3, 1), DayClock.WEEKEND | DayClock.NEW_YEAR);
    Test.assertEqual(DayClock.season(12), DayClock.WINTER);
    Test.assertEqual(DayClock.season(3), DayClock.SPRING);
    return true;
}

// Even an empty pool can have two different species at any hour.
(:test)
function testCommonsAtEveryHour(logger as Test.Logger) as Boolean {
    var none = new [GuestData.COUNT];
    for (var i = 0; i < none.size(); i++) { none[i] = 0; }
    for (var p = 0; p < 4; p++) {
        for (var roll = 0; roll < 400; roll++) {
            var a = SpawnEngine.pick(plainContext(p), none, -1, roll);
            Test.assert(a >= 0);
            var b = SpawnEngine.pick(plainContext(p), none, a, roll);
            Test.assert(b >= 0);
            Test.assert(GuestData.species(a) != GuestData.species(b));
        }
    }
    return true;
}

// Every guest has a moment when it can come; nobody is locked out of the guestbook.
(:test)
function testEveryGuestIsReachable(logger as Test.Logger) as Boolean {
    for (var id = 0; id < GuestData.COUNT; id++) {
        var found = false;
        for (var p = 0; p < 4 && !found; p++) {
            for (var s = 0; s < 4 && !found; s++) {
                var ctx = [p, GuestData.DECOR[id], -1, GuestData.SNACK[id], s, 3];
                found = SpawnEngine.eligible(id, ctx);
            }
        }
        Test.assertMessage(found, "guest " + id);
    }
    return true;
}

// White Fox: night, torii gate (in either place) and sakura petals, all at once.
(:test)
function testConditionsMustAllHold(logger as Test.Logger) as Boolean {
    var ctx = [DayClock.NIGHT, 6, -1, 3, DayClock.SUMMER, 0];
    Test.assert(SpawnEngine.eligible(34, ctx));
    ctx[3] = -1;
    Test.assert(!SpawnEngine.eligible(34, ctx));
    ctx = [DayClock.NIGHT, -1, 6, 3, DayClock.SUMMER, 0];
    Test.assert(SpawnEngine.eligible(34, ctx));
    ctx[0] = DayClock.DAY;
    Test.assert(!SpawnEngine.eligible(34, ctx));
    return true;
}

// The Bamboo Lantern at night brings its own guest within reach.
(:test)
function testLanternAtNight(logger as Test.Logger) as Boolean {
    var ctx = plainContext(DayClock.period(20));
    Test.assert(!SpawnEngine.eligible(20, ctx));
    ctx[1] = 0;
    Test.assert(SpawnEngine.eligible(20, ctx));
    return true;
}

(:test)
function testUnseenWeighsThreeTimes(logger as Test.Logger) as Boolean {
    var visits = new [GuestData.COUNT];
    for (var i = 0; i < visits.size(); i++) { visits[i] = 0; }
    var unseen = SpawnEngine.weight(0, visits);
    visits[0] = 1;
    Test.assertEqual(unseen, 3 * SpawnEngine.weight(0, visits));
    return true;
}

(:test)
function testRunBringsOneOrTwo(logger as Test.Logger) as Boolean {
    var st = freshState();
    var now = DayClock.now();
    var total = 0;
    for (var i = 0; i < 40; i++) {
        var news = SpawnEngine.run(st, plainContext(i % 4), now);
        var n = st.guests.size();
        Test.assert(n >= 1 && n <= 2);
        Test.assertEqual(news.size(), n);
        total += n;
    }
    Test.assertEqual(st.totalVisits(), total);
    Test.assert(!SpawnEngine.due(st, now + 1799));
    Test.assert(SpawnEngine.due(st, now + 1800));
    return true;
}

// Missing sensors are "unavailable", never zero (BR-006).
(:test)
function testMoodNeedsAReading(logger as Test.Logger) as Boolean {
    Test.assertEqual(Biometrics.moodOf(null, null), Biometrics.UNAVAILABLE);
    Test.assertEqual(Biometrics.moodOf(80, null), Biometrics.TENSE);
    Test.assertEqual(Biometrics.moodOf(null, 10), Biometrics.TENSE);
    Test.assertEqual(Biometrics.moodOf(20, 70), Biometrics.RELAXED);
    Test.assertEqual(Biometrics.moodOf(0, null), Biometrics.RELAXED);
    return true;
}
