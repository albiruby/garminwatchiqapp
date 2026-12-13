import Toybox.Lang;
import Toybox.Test;

// Tests for the personal features: today's pick, Breath Coach pacing,
// progress (streaks and badges), adaptive sessions, sore-spot map, routines.

//! Arrays compare by reference in Monkey C, so compare their items.
(:debug)
function sameItems(a, b) as Boolean {
    if (!(a instanceof Array) || !(b instanceof Array)) {
        return (a == null) ? (b == null) : (b != null && a.equals(b));
    }
    if (a.size() != b.size()) {
        return false;
    }
    for (var i = 0; i < a.size(); i++) {
        if (!sameItems(a[i], b[i])) {
            return false;
        }
    }
    return true;
}

//! The pick table must agree with the session library: same module, same
//! minutes, and every alternate is itself in the table.
(:test)
function testSmartPickTableMatchesLibrary(logger as Logger) as Boolean {
    var t = SmartPick.table();
    var keys = t.keys();
    for (var i = 0; i < keys.size(); i++) {
        var def = SessionLibrary.get(keys[i]);
        Test.assertMessage(def != null, "pick table: no session " + keys[i]);
        var row = t.get(keys[i]);
        Test.assertEqual(row[SmartPick.R_CAT], def[SessionLibrary.F_CAT]);
        Test.assertEqual(row[SmartPick.R_MIN], RecordUtil.toMinutes(SessionLibrary.totalSeconds(def)));
        Test.assertMessage(t.get(row[SmartPick.R_ALT]) != null, "pick table: alternate missing for " + keys[i]);
    }
    return true;
}

(:test)
function testSmartPickRules(logger as Logger) as Boolean {
    // a long run an hour ago beats everything else
    var c = {SmartPick.C_HOUR => 9, SmartPick.C_RUN_AGO => 60, SmartPick.C_RUN_MIN => 95, SmartPick.C_STRESS => 80};
    Test.assertEqual(SmartPick.rule(c)[0], "long_run_20");
    c.put(SmartPick.C_RUN_MIN, 50);
    Test.assertEqual(SmartPick.rule(c)[0], "post_run_15");
    c.put(SmartPick.C_RUN_MIN, 25);
    Test.assert(sameItems(SmartPick.rule(c), ["cooldown_5", SmartPick.WHY_SHORT_RUN]));
    // run long ago: stress decides, by time of day
    c.put(SmartPick.C_RUN_AGO, 600);
    Test.assertEqual(SmartPick.rule(c)[0], "resonance_10");
    c.put(SmartPick.C_HOUR, 22);
    Test.assertEqual(SmartPick.rule(c)[0], "bedtime_breath_6");
    // recovery time ahead of stress
    c.put(SmartPick.C_RECOVERY, 48);
    Test.assertEqual(SmartPick.rule(c)[0], "full_recovery_15");
    // nothing known but the clock
    Test.assertEqual(SmartPick.rule({SmartPick.C_HOUR => 7})[0], "morning_flow_6");
    Test.assertEqual(SmartPick.rule({SmartPick.C_HOUR => 7, SmartPick.C_BB => 85})[0], "warmup_mobile_6");
    Test.assertEqual(SmartPick.rule({SmartPick.C_HOUR => 14, SmartPick.C_BB => 20})[0], "easy_day_12");
    Test.assertEqual(SmartPick.rule({SmartPick.C_HOUR => 14, SmartPick.C_DAY => 1})[0], "hips_open_6");
    Test.assertEqual(SmartPick.rule({SmartPick.C_HOUR => 19})[0], "spine_6");
    Test.assertEqual(SmartPick.rule({SmartPick.C_HOUR => 23})[0], "wind_down_5");
    Test.assertEqual(SmartPick.rule({})[0], "desk_standup_5");
    return true;
}

(:test)
function testSmartPickSwapsWhenDoneToday(logger as Logger) as Boolean {
    var c = {SmartPick.C_HOUR => 7};
    Test.assertEqual(SmartPick.choose(c, [])[0], "morning_flow_6");
    var p = SmartPick.choose(c, ["morning_flow_6"]);
    Test.assertEqual(p[0], "morning_3");
    Test.assertEqual(p[1], Models.CAT_MORNING);
    Test.assertEqual(p[2], 3);
    // both done: keep the first pick
    Test.assertEqual(SmartPick.choose(c, ["morning_flow_6", "morning_3"])[0], "morning_flow_6");
    return true;
}

//! Heart rate settles below the baseline: one level slower, on a breath edge.
(:test)
function testBreathPacerSlowsWhenHeartSettles(logger as Logger) as Boolean {
    var p = new BreathPacer();
    for (var t = 0; t <= 20; t++) {
        p.feedHr(70, t * 1000);
        p.sync(0, t * 1000);
    }
    Test.assertEqual(p.baseline(), 70);
    Test.assertEqual(p.level, 0);
    for (var t = 21; t <= 40; t++) {
        p.feedHr(66, t * 1000);
        p.sync(0, t * 1000);
    }
    Test.assertEqual(p.level, 1);
    Test.assertEqual(p.changes, 1);
    // never changes inside a breath: the current breath started on an edge
    Test.assertEqual(p.localMs(0, 40000) < p.cycleMs(), true);
    // heart rate climbs: back to the easier pace
    for (var t = 41; t <= 80; t++) {
        p.feedHr(76, t * 1000);
        p.sync(0, t * 1000);
    }
    Test.assertEqual(p.level, 0);
    return true;
}

(:test)
function testBreathPacerWithoutHeartRateKeepsPace(logger as Logger) as Boolean {
    var p = new BreathPacer();
    p.sync(0, 300000);
    Test.assertEqual(p.level, 0);
    Test.assertEqual(p.cycles, 300 / 9);
    Test.assert(p.baseline() == null);
    return true;
}

//! Breath Coach runs through the engine like any breathing step.
(:test)
function testEngineBreathCoachCycles(logger as Logger) as Boolean {
    var e = newEngine("breath_coach_8", 0, true);
    Test.assert(e.pacer != null);
    e.start(0);
    Test.assertEqual(e.breathingPhase(), 0);
    Test.assertEqual(e.breathPhaseRemainingMs(), 4000);
    e.tick(5000);
    Test.assertEqual(e.breathingPhase(), 2);    // 4-0-5-0: exhale after 4 s
    e.tick(480000);
    Test.assertEqual(e.state, SessionEngine.COMPLETED);
    var r = e.buildRecord(1795000000, null, null);
    Test.assertEqual(r.get("cyc"), 480 / 9);
    Test.assertEqual(e.outcomes()[0], SessionEngine.OUT_DONE);
    // other sessions have no pacer
    Test.assert(newEngine("box_5", 0, true).pacer == null);
    return true;
}

(:debug)
function progRec(id as String, cat as Number, start as Number, completed as Boolean) as Dictionary {
    return {"id" => id, "cat" => cat, "start" => start, "dur" => 600,
        "st" => completed ? Models.STATUS_COMPLETED : Models.STATUS_CANCELLED};
}

(:test)
function testProgressStreakAndBadges(logger as Logger) as Boolean {
    var p = {};
    var fresh = Progress.add(p, progRec("box_5", 0, 0, true), 100);
    Test.assert(sameItems(fresh, [0]));                       // first session
    Test.assertEqual(Progress.add(p, progRec("core_5", 10, 0, true), 100).size(), 0);
    Test.assertEqual(p.get("sn"), 1);
    Progress.add(p, progRec("core_5", 10, 0, true), 101);
    fresh = Progress.add(p, progRec("spine_6", 3, 0, false), 102);   // cancelled still counts for the streak
    Test.assert(sameItems(fresh, [4]));                       // 3-day streak
    Test.assertEqual(ProgressStore.streakOn(p, 102), 3);
    Test.assertEqual(ProgressStore.streakOn(p, 103), 3); // not reset the next morning
    Test.assertEqual(ProgressStore.streakOn(p, 104), 0);
    Test.assertEqual(p.get("n"), 3);                    // badges count completed sessions only
    Test.assertEqual(Progress.catCount(p, 10), 2);
    Progress.add(p, progRec("box_5", 0, 0, true), 105);
    Test.assertEqual(p.get("sn"), 1);
    Test.assertEqual(p.get("best"), 3);
    Test.assert(sameItems(p.get("ti"), ["box_5"]));           // today's ids reset with the day
    Test.assertEqual(Progress.unlockedCount(p), 2);
    var next = Progress.nextBadge(p);
    Test.assert(next >= 0 && !Progress.unlocked(p, next));
    return true;
}

(:test)
function testProgressWeeks(logger as Logger) as Boolean {
    var day = 86400;
    var now = 1795000000;
    var h = [progRec("a", 0, now - 1 * day, true), progRec("b", 0, now, true), progRec("c", 0, now - 9 * day, true)];
    var w = Progress.weeks(h, now, 0);
    Test.assert(sameItems(w[0], [2, 20]));
    Test.assert(sameItems(w[1], [1, 10]));
    Test.assert(sameItems(w[2], [false, false, false, false, false, true, true]));
    return true;
}

(:test)
function testAdaptDropsSkippedMoves(logger as Logger) as Boolean {
    var def = ["X", Models.CAT_MOBILITY, [["a", 45], ["b", 45], ["c", 60]], "d", "s"];
    var types = {"a" => Models.TYPE_HOLD, "b" => Models.TYPE_HOLD, "c" => Models.TYPE_ALTERNATING};
    var s = {};
    Adapt.count(s, def[SessionLibrary.F_STEPS], [SessionEngine.OUT_DONE, SessionEngine.OUT_SKIPPED, SessionEngine.OUT_DONE]);
    Adapt.count(s, def[SessionLibrary.F_STEPS], [SessionEngine.OUT_DONE, SessionEngine.OUT_SKIPPED, SessionEngine.OUT_NONE]);
    Test.assertEqual(Adapt.avoided(s, "b"), false);     // only 2 skips
    Adapt.count(s, def[SessionLibrary.F_STEPS], [SessionEngine.OUT_DONE, SessionEngine.OUT_SKIPPED, SessionEngine.OUT_DONE]);
    Test.assert(sameItems(s.get("b"), [0, 3]));
    Test.assertEqual(Adapt.avoided(s, "b"), true);
    var out = Adapt.applyWith(def, s, 0, 1, types);
    Test.assert(sameItems(out[SessionLibrary.F_STEPS], [["a", 45], ["c", 60]]));
    Test.assertEqual(def[SessionLibrary.F_STEPS].size(), 3);    // library copy untouched
    // every third day it comes back
    Test.assertEqual(Adapt.applyWith(def, s, 0, 3, types)[SessionLibrary.F_STEPS].size(), 3);
    // never below two moves
    s.put("a", [0, 5]);
    Test.assertEqual(Adapt.applyWith(def, s, 0, 1, types)[SessionLibrary.F_STEPS].size(), 3);
    return true;
}

(:test)
function testAdaptGrowth(logger as Logger) as Boolean {
    Test.assertEqual(Adapt.grow(45, Models.TYPE_HOLD, 10), 50);
    Test.assertEqual(Adapt.grow(60, Models.TYPE_ALTERNATING, 10), 70);
    Test.assertEqual(Adapt.grow(60, Models.TYPE_ALTERNATING, 20), 70);
    Test.assertEqual(Adapt.grow(90, Models.TYPE_REPETITION, 20), 110);
    Test.assertEqual(Adapt.grow(300, Models.TYPE_BREATHING, 20), 300);
    Test.assertEqual(Adapt.grow(45, Models.TYPE_HOLD, 0), 45);
    var now = 1795000000;
    var h = [];
    for (var i = 0; i < 6; i++) {
        h.add(progRec("a", 0, now - i * 86400, true));
    }
    Test.assertEqual(Adapt.growth(h, now), 10);
    h.add(progRec("a", 0, now - 20 * 86400, true));     // too old
    Test.assertEqual(Adapt.growth(h, now), 10);
    for (var i = 0; i < 4; i++) {
        h.add(progRec("a", 0, now - 3600, true));
    }
    Test.assertEqual(Adapt.growth(h, now), 20);
    return true;
}

//! Every area gives a session of gentle moves that really work that area.
(:test)
function testSoreMapRegions(logger as Logger) as Boolean {
    var masks = SoreMap.masks();
    var bits = {};
    var all = MuscleIndex.all();
    for (var i = 0; i < all.size(); i++) {
        bits.put(all[i][0], all[i][1]);
    }
    Test.assertEqual(masks.size(), SoreMap.REGION_COUNT);
    for (var r = 0; r < SoreMap.REGION_COUNT; r++) {
        var def = SessionLibrary.get(SoreMap.PREFIX + r.toString());
        Test.assertMessage(def != null, "no sore session for area " + r.toString());
        var steps = def[SessionLibrary.F_STEPS];
        Test.assertEqual(steps[0][0], "slowbreath");
        Test.assertMessage(steps.size() >= 3, "too few moves for area " + r.toString());
        for (var j = 1; j < steps.size(); j++) {
            Test.assert((bits.get(steps[j][0]) & masks[r]) != 0);
            Test.assert(SoreMap.excluded().indexOf(steps[j][0]) < 0);
            Test.assert(ExercisePoseData.forExercise(steps[j][0]) != null);
        }
    }
    Test.assert(SessionLibrary.get("sore_9") == null);
    Test.assert(SessionLibrary.get("sore_x") == null);
    return true;
}

(:test)
function testSoreMapPutsAvoidedLast(logger as Logger) as Boolean {
    var info = {"calf_stretch" => [Models.TYPE_ALTERNATING, Models.TAG_STRETCH],
        "ankle_mob" => [Models.TYPE_ALTERNATING, Models.TAG_ANKLE],
        "heel_raises" => [Models.TYPE_REPETITION, Models.TAG_MOVE]};
    var calves = 7;
    // stretches first, then the rest in library order
    Test.assert(sameItems(SoreMap.pick(calves, info, {}), ["calf_stretch", "heel_raises", "ankle_mob"]));
    Test.assert(sameItems(SoreMap.pick(calves, info, {"heel_raises" => [0, 4]}), ["calf_stretch", "ankle_mob", "heel_raises"]));
    return true;
}

(:test)
function testRoutineSteps(logger as Logger) as Boolean {
    var ids = RoutineCatalog.ids();
    Test.assert(ids[0] == null);
    var ham = ids.indexOf("hamstring");
    var plank = ids.indexOf("plank");
    Test.assert(ham > 0 && plank > 0);
    var steps = Routines.stepsFrom([ham, 0, 9999, plank, -1], 45);
    Test.assert(sameItems(steps, [["hamstring", 46], ["plank", 45]]));   // left/right moves get even seconds
    Test.assertEqual(Routines.numberOf("routine_2"), 2);
    Test.assertEqual(Routines.numberOf("routine_3"), null);
    Test.assertEqual(Routines.numberOf("box_5"), null);
    // every catalog id is a real exercise (removed ones would be skipped, not crash)
    for (var i = 1; i < ids.size(); i++) {
        Test.assertMessage(ExerciseLibrary.get(ids[i]) != null, "routine catalog: unknown " + ids[i]);
    }
    return true;
}

(:test)
function testPersonalIconsDoNotOverlapModules(logger as Logger) as Boolean {
    var icons = [Icons.SPARK, Icons.TARGET, Icons.LIST, Icons.TROPHY];
    for (var i = 0; i < icons.size(); i++) {
        Test.assert(icons[i] >= Models.CAT_COUNT);
    }
    return true;
}
