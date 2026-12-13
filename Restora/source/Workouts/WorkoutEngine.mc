import Toybox.Lang;

//! Runs a custom workout: sets of each step, with rest between them.
//! Time comes in from the caller (System.getTimer() on the watch, a fake
//! clock in tests), so nothing here reads the clock itself.
//!
//!   COUNTDOWN -> WORK (set 1) -> REST -> WORK (set 2) ... -> DONE
//!
//! A reps set stays open until START (the watch can't count the reps of
//! every Garmin exercise); a timed set ends on its own. Rest ends on its
//! own; START skips it. The last set of the workout has no rest after it.
class WorkoutEngine {

    // states
    static const COUNTDOWN = 0;
    static const WORK = 1;
    static const REST = 2;
    static const PAUSED = 3;
    static const DONE = 4;

    // event bits returned by start / tick / press / togglePause / end
    static const EVT_SET_START = 1;
    static const EVT_SET_DONE = 2;
    static const EVT_REST_START = 4;
    static const EVT_STEP_START = 8;
    static const EVT_COMPLETE = 16;
    static const EVT_STATE = 32;

    var steps as Array;
    var state as Number = COUNTDOWN;
    var stepIndex as Number = 0;
    var setIndex as Number = 0;          // 0-based set of the current step
    var setsDone as Number = 0;
    var totalSets as Number = 0;
    var activeMs as Number = 0;          // time in WORK and REST, not paused
    var completed as Boolean = false;    // every set was done (not ended early)
    var countdownMs as Number;

    hidden var _stateStart as Number = 0;  // when the current state began (pause-shifted)
    hidden var _pausedFrom = null;         // state that PAUSED interrupts
    hidden var _pausedAt as Number = 0;
    hidden var _lastTick as Number = 0;

    function initialize(stepList as Array, countdownSec as Number) {
        steps = stepList;
        countdownMs = countdownSec * 1000;
        for (var i = 0; i < steps.size(); i++) {
            totalSets += steps[i][WorkoutStore.S_SETS];
        }
    }

    function start(now as Number) as Number {
        _lastTick = now;
        if (steps.size() == 0) {
            state = DONE;
            return EVT_COMPLETE | EVT_STATE;
        }
        if (countdownMs > 0) {
            enter(COUNTDOWN, now);
            return EVT_STATE;
        }
        return beginSet(now) | EVT_STEP_START;
    }

    function currentStep() {
        return (stepIndex < steps.size()) ? steps[stepIndex] : null;
    }

    function isTimed() as Boolean {
        var s = currentStep();
        return s != null && s[WorkoutStore.S_MODE] == WorkoutStore.MODE_TIME;
    }

    //! The state underneath a pause.
    function phase() as Number {
        return (state == PAUSED) ? _pausedFrom : state;
    }

    //! Time spent in the current state (frozen while paused).
    function stateElapsedMs(now as Number) as Number {
        var end = (state == PAUSED) ? _pausedAt : now;
        var t = end - _stateStart;
        return (t < 0) ? 0 : t;
    }

    //! Planned length of the current state, or 0 when it is open-ended.
    function stateLengthMs() as Number {
        var p = phase();
        var s = currentStep();
        if (p == COUNTDOWN) {
            return countdownMs;
        }
        if (s == null) {
            return 0;
        }
        if (p == REST) {
            return restAfterMs();
        }
        if (p == WORK && s[WorkoutStore.S_MODE] == WorkoutStore.MODE_TIME) {
            return s[WorkoutStore.S_SECS] * 1000;
        }
        return 0;
    }

    //! Remaining ms of a timed state, or null for an open reps set.
    function remainingMs(now as Number) {
        var len = stateLengthMs();
        if (len <= 0) {
            return null;
        }
        var r = len - stateElapsedMs(now);
        return (r < 0) ? 0 : r;
    }

    function tick(now as Number) as Number {
        var dt = now - _lastTick;
        _lastTick = now;
        if (state == PAUSED || state == DONE) {
            return 0;
        }
        if (state != COUNTDOWN && dt > 0) {
            activeMs += dt;
        }
        var len = stateLengthMs();
        if (len <= 0 || stateElapsedMs(now) < len) {
            return 0;
        }
        if (state == COUNTDOWN) {
            return beginSet(now) | EVT_STEP_START;
        }
        if (state == WORK) {
            return finishSet(now);
        }
        return afterRest(now);
    }

    //! START: open a set early, close a set, or skip rest.
    function press(now as Number) as Number {
        var evt = tick(now);
        if (evt != 0) {
            return evt;          // the state just moved on by itself: this press is absorbed
        }
        if (state == COUNTDOWN) {
            return beginSet(now) | EVT_STEP_START;
        }
        if (state == WORK) {
            return finishSet(now);
        }
        if (state == REST) {
            return afterRest(now);
        }
        return 0;
    }

    function togglePause(now as Number) as Number {
        if (state == DONE) {
            return 0;
        }
        if (state == PAUSED) {
            _stateStart += now - _pausedAt;
            state = _pausedFrom;
            _pausedFrom = null;
            _lastTick = now;
            return EVT_STATE;
        }
        var evt = tick(now);
        if (state == DONE) {
            return evt;
        }
        _pausedFrom = state;
        _pausedAt = now;
        state = PAUSED;
        return evt | EVT_STATE;
    }

    //! End the workout now (BACK -> End).
    function end(now as Number) as Number {
        if (state == DONE) {
            return 0;
        }
        if (state != PAUSED) {
            tick(now);
        }
        state = DONE;
        completed = false;
        return EVT_COMPLETE | EVT_STATE;
    }

    function isFinished() as Boolean {
        return state == DONE;
    }

    //! Next set to come: [stepIndex, setIndex], or null after the last one.
    function nextSet() {
        var s = currentStep();
        if (s == null) {
            return null;
        }
        if (setIndex + 1 < s[WorkoutStore.S_SETS]) {
            return [stepIndex, setIndex + 1];
        }
        return (stepIndex + 1 < steps.size()) ? [stepIndex + 1, 0] : null;
    }

    hidden function restAfterMs() as Number {
        var s = currentStep();
        return (s == null) ? 0 : s[WorkoutStore.S_REST] * 1000;
    }

    hidden function enter(st as Number, now as Number) as Void {
        state = st;
        _stateStart = now;
    }

    hidden function beginSet(now as Number) as Number {
        enter(WORK, now);
        return EVT_SET_START | EVT_STATE;
    }

    hidden function finishSet(now as Number) as Number {
        setsDone++;
        if (nextSet() == null) {
            state = DONE;
            completed = true;
            return EVT_SET_DONE | EVT_COMPLETE | EVT_STATE;
        }
        if (restAfterMs() > 0) {
            enter(REST, now);
            return EVT_SET_DONE | EVT_REST_START | EVT_STATE;
        }
        return EVT_SET_DONE | advance(now);
    }

    hidden function afterRest(now as Number) as Number {
        return advance(now);
    }

    hidden function advance(now as Number) as Number {
        var n = nextSet();
        if (n == null) {
            state = DONE;
            completed = true;
            return EVT_COMPLETE | EVT_STATE;
        }
        var newStep = n[0] != stepIndex;
        stepIndex = n[0];
        setIndex = n[1];
        return beginSet(now) | (newStep ? EVT_STEP_START : 0);
    }
}
