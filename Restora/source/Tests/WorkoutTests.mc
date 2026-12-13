import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

// Custom workouts: engine timing, store edits, and the generated catalog.

(:debug)
function wkSteps() as Array {
    // squat 2 x 10 reps, rest 30 s; then wall sit 1 x 20 s, rest 15 s
    return [[28, 2, 2, WorkoutStore.MODE_REPS, 10, 30, 30], [28, 0, 1, WorkoutStore.MODE_TIME, 10, 20, 15]];
}

(:test)
function testWorkoutEngineFlow(logger as Logger) as Boolean {
    var e = new WorkoutEngine(wkSteps(), 3);
    Test.assertEqual(e.totalSets, 3);
    e.start(0);
    Test.assertEqual(e.state, WorkoutEngine.COUNTDOWN);
    Test.assertEqual(e.tick(2999), 0);
    var evt = e.tick(3000);
    Test.assert((evt & WorkoutEngine.EVT_SET_START) != 0);
    Test.assertEqual(e.state, WorkoutEngine.WORK);
    // a reps set waits for START however long it takes
    Test.assertEqual(e.tick(600000), 0);
    Test.assertEqual(e.remainingMs(600000), null);
    evt = e.press(600000);
    Test.assert((evt & WorkoutEngine.EVT_REST_START) != 0);
    Test.assertEqual(e.state, WorkoutEngine.REST);
    Test.assertEqual(e.remainingMs(610000), 20000);
    // rest ends by itself: set 2 of the same step
    evt = e.tick(630000);
    Test.assert((evt & WorkoutEngine.EVT_SET_START) != 0);
    Test.assert((evt & WorkoutEngine.EVT_STEP_START) == 0);
    Test.assertEqual(e.setIndex, 1);
    e.press(640000);
    // START skips the rest; the next step starts
    evt = e.press(641000);
    Test.assert((evt & WorkoutEngine.EVT_STEP_START) != 0);
    Test.assertEqual(e.stepIndex, 1);
    Test.assert(e.isTimed());
    // a timed set ends by itself; the last set has no rest after it
    evt = e.tick(661000);
    Test.assert((evt & WorkoutEngine.EVT_COMPLETE) != 0);
    Test.assert(e.completed);
    Test.assertEqual(e.setsDone, 3);
    return true;
}

(:test)
function testWorkoutEnginePauseAndEnd(logger as Logger) as Boolean {
    var e = new WorkoutEngine(wkSteps(), 0);
    e.start(0);
    Test.assertEqual(e.state, WorkoutEngine.WORK);
    e.press(5000);                       // set 1 done, rest 30 s
    e.togglePause(10000);
    Test.assertEqual(e.state, WorkoutEngine.PAUSED);
    Test.assertEqual(e.tick(100000), 0);  // time stands still while paused
    e.togglePause(100000);
    Test.assertEqual(e.state, WorkoutEngine.REST);
    Test.assertEqual(e.remainingMs(100000), 25000);
    // a press at the very moment the rest ends only starts the set
    var evt = e.press(125000);
    Test.assertEqual(e.state, WorkoutEngine.WORK);
    Test.assertEqual(e.setsDone, 1);
    Test.assert((evt & WorkoutEngine.EVT_SET_START) != 0);
    e.end(130000);
    Test.assert(e.isFinished());
    Test.assert(!e.completed);
    return true;
}

(:test)
function testWorkoutEngineEmpty(logger as Logger) as Boolean {
    var e = new WorkoutEngine([], 3);
    Test.assert((e.start(0) & WorkoutEngine.EVT_COMPLETE) != 0);
    Test.assert(e.isFinished());
    return true;
}

(:test)
function testWorkoutStoreEdits(logger as Logger) as Boolean {
    var saved = Application.Storage.getValue(WorkoutStore.KEY);
    Application.Storage.deleteValue(WorkoutStore.KEY);
    var i = WorkoutStore.create();
    Test.assertEqual(i, 0);
    Test.assert(WorkoutStore.addStep(i, WorkoutStore.newStep(28, 2, false)));
    Test.assert(WorkoutStore.addStep(i, WorkoutStore.newStep(28, 0, true)));
    var s = WorkoutStore.steps(WorkoutStore.get(i));
    Test.assertEqual(s[1][WorkoutStore.S_MODE], WorkoutStore.MODE_TIME);
    Test.assertEqual(WorkoutStore.moveStep(i, 1, -1), 0);
    s = WorkoutStore.steps(WorkoutStore.get(i));
    Test.assertEqual(s[0][WorkoutStore.S_IDX], 0);
    Test.assert(WorkoutStore.setStepField(i, 0, WorkoutStore.S_SETS, 5));
    Test.assertEqual(WorkoutStore.totalSets(WorkoutStore.get(i)), 8);
    Test.assert(WorkoutStore.removeStep(i, 0));
    Test.assertEqual(WorkoutStore.steps(WorkoutStore.get(i)).size(), 1);
    Test.assert(WorkoutStore.rename(i, "Leg day"));
    Test.assertEqual(WorkoutStore.displayName(i), "Leg day");
    for (var k = 1; k < WorkoutStore.MAX_WORKOUTS; k++) {
        WorkoutStore.create();
    }
    Test.assertEqual(WorkoutStore.create(), -1);
    Test.assert(WorkoutStore.remove(0));
    Test.assertEqual(WorkoutStore.count(), WorkoutStore.MAX_WORKOUTS - 1);
    Test.assertEqual(WorkoutStore.choiceIndex(WorkoutStore.REST_CHOICES, 60), 6);
    if (saved != null) {
        Application.Storage.setValue(WorkoutStore.KEY, saved);
    } else {
        Application.Storage.deleteValue(WorkoutStore.KEY);
    }
    return true;
}

//! Every category list loads with the size and animation count the
//! generator wrote, and every exercise points at a variant that exists.
(:test)
function testWorkoutCatalog(logger as Logger) as Boolean {
    var total = 0;
    for (var c = 0; c < WorkoutData.CAT_COUNT; c++) {
        var list = WorkoutCatalog.category(c);
        Test.assertEqual(list.size(), WorkoutData.CAT_SIZE[c]);
        var animated = 0;
        for (var i = 0; i < list.size(); i++) {
            var v = list[i][WorkoutCatalog.E_VARIANT];
            Test.assert(v >= 0 && v < WorkoutData.VARIANT_COUNT);
            if (v != WorkoutData.PENDING) {
                animated++;
            }
        }
        Test.assertEqual(animated, WorkoutData.CAT_ANIMATED[c]);
        total += list.size();
    }
    Test.assertEqual(total, WorkoutData.EXERCISE_COUNT);
    return true;
}

//! Every animation variant converts to a def the sampler can play, and its
//! cue has a string.
(:test)
function testWorkoutVariants(logger as Logger) as Boolean {
    for (var v = 0; v < WorkoutData.VARIANT_COUNT; v++) {
        var def = WorkoutCatalog.animDef(v);
        Test.assert(def[:poses].size() > 0);
        Test.assertEqual(def[:poses][0].size(), Skeleton.POSE_LEN);
        Test.assert(def[:cam][2] > 0.0);
        Test.assert(WorkoutCatalog.cue(def).length() > 0);
        var s = new PoseSampler(def);
        s.sample(0, false);
        s.sample(s.cycleMs() / 2, false);
        Test.assert(s.label().length() > 0);
    }
    return true;
}
