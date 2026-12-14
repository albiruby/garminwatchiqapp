import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

//! Active session HUD. A FrameClock drives redraws: 1 s when nothing moves,
//! 125/250 ms while something animates (MotionConfig). Elapsed time always
//! comes from System.getTimer() deltas inside SessionEngine, so the frame
//! rate never changes session timing.
class SessionPlayerView extends WatchUi.View {

    const MIN_SAVE_SECONDS = 10; // don't log accidental starts

    hidden var _engine as SessionEngine;
    hidden var _clock as FrameClock;
    hidden var _motion as MotionController;
    hidden var _visible as Boolean = true;
    hidden var _weights as Array;        // step durations for the segmented bar (cached)
    hidden var _single as Array = [1];   // one-segment ring (cached)
    hidden var _startEpoch as Number = 0;
    hidden var _hrBefore = null;
    hidden var _finished as Boolean = false;
    hidden var _sensors as SessionSensors;
    hidden var _endPrompt as Boolean = false;   // EndSessionView is on top of the player
    hidden var _log as ActivityLog;             // Garmin Connect activity (optional)
    hidden var _hrPending as Boolean = true;    // "HR before" is read when the first exercise starts
    hidden var _edgeTimer = null;               // one-shot tick on the next breathing phase edge
    hidden var _edgeDueMs = null;
    hidden var _pacerHrMs = null;              // last heart-rate sample given to the Breath Coach pacer
    hidden var _pacerHr = null;

    function initialize(id, def) {
        View.initialize();
        _engine = new SessionEngine(id, def, SettingsRepository.countdownSec(), SettingsRepository.autoAdvance());
        _engine.restMs = SettingsRepository.restSec() * 1000;
        // Sensor first: the optical HR needs a few seconds to lock on, so the
        // "HR before" value is read when the countdown ends, not here.
        _sensors = new SessionSensors();
        _sensors.start(_engine.pacer != null);
        _log = new ActivityLog(def[SessionLibrary.F_CAT], def[SessionLibrary.F_NAME]);
        _startEpoch = Time.now().value();
        _weights = new [_engine.steps.size()];
        for (var i = 0; i < _weights.size(); i++) {
            _weights[i] = _engine.steps[i][1];
        }
        _motion = new MotionController();
        _clock = new FrameClock(method(:onTick));
        handle(_engine.start(System.getTimer()));
    }

    function onShow() as Void {
        _visible = true;
        _endPrompt = false;
        schedule(System.getTimer());
    }

    //! Hidden (e.g. a notification): keep the session running at 1 s, no animation.
    function onHide() as Void {
        _visible = false;
        if (!_finished) {
            _clock.setInterval(MotionConfig.FRAME_IDLE_MS);
        }
    }

    hidden function schedule(nowMs as Number) as Void {
        if (_finished) {
            return;
        }
        _clock.setInterval(MotionConfig.frameMs(_visible && _motion.isAnimating(_engine, nowMs)));
        scheduleEdge(nowMs);
    }

    //! Breathing cues must land on the phase change, not up to one frame
    //! (1 s when the screen is static) later: when the next phase edge comes
    //! before the next frame, add a one-shot tick exactly on it.
    hidden function scheduleEdge(nowMs as Number) as Void {
        if (_engine.state != SessionEngine.RUNNING) {
            return;
        }
        var ex = _engine.currentExercise();
        if (ex == null || ex[ExerciseLibrary.F_TYPE] != Models.TYPE_BREATHING) {
            return;
        }
        var remain = _engine.breathPhaseRemainingMs();
        if (remain == null || remain >= _clock.intervalMs()) {
            return;
        }
        var due = nowMs + remain;
        if (_edgeDueMs != null && (_edgeDueMs - due).abs() < 20) {
            return;   // this edge already has its tick
        }
        if (_edgeTimer == null) {
            _edgeTimer = new Timer.Timer();
        } else {
            _edgeTimer.stop();
        }
        _edgeDueMs = due;
        _edgeTimer.start(method(:onEdge), (remain < 20) ? 20 : remain + 5, false);
    }

    function onEdge() as Void {
        _edgeDueMs = null;
        if (!_finished) {
            onTick();
        }
    }

    function engine() as SessionEngine {
        return _engine;
    }

    //! Open the End prompt (BACK or a swipe right).
    function showEndPrompt() as Void {
        if (_finished || _endPrompt) {
            return;
        }
        _endPrompt = true;
        WatchUi.pushView(new EndSessionView(), new EndSessionDelegate(self), WatchUi.SLIDE_UP);
    }

    function onTick() as Void {
        if (_engine.state == SessionEngine.RUNNING) {
            _sensors.sampleHr();
            feedPacer();
        }
        handle(_engine.tick(System.getTimer()));
    }

    //! Breath Coach: one heart-rate sample a second to the pacer.
    hidden function feedPacer() as Void {
        if (!_engine.paced()) {
            return;
        }
        var now = System.getTimer();
        if (_pacerHrMs != null && now - _pacerHrMs < 1000) {
            return;
        }
        _pacerHrMs = now;
        _pacerHr = HeartRateProvider.current();
        _engine.pacer.feedHr(_pacerHr, _engine.stepElapsedMs);
    }

    //! Apply engine events: motion + haptics, redraw, and finish when done.
    function handle(evt as Number) as Void {
        var now = System.getTimer();
        _motion.onEvents(_engine, evt, now);
        trackActivity(evt);
        if (_engine.isFinished()) {
            if (_endPrompt) {
                // The session ended under the End prompt: close the prompt first,
                // so the summary replaces the player and Done can't return to it.
                // The next tick (the clock keeps running) shows the summary.
                _endPrompt = false;
                WatchUi.popView(WatchUi.SLIDE_DOWN);
                return;
            }
            finish();
        } else {
            schedule(now);
            WatchUi.requestUpdate();
        }
    }

    //! Keep the Garmin Connect recording and "HR before" in step with the
    //! engine: the recording starts with the first exercise (not during the
    //! countdown), adds a lap per later exercise, and pauses with the session.
    hidden function trackActivity(evt as Number) as Void {
        var st = _engine.state;
        if ((evt & SessionEngine.EVT_STEP_START) != 0 && st == SessionEngine.RUNNING) {
            if (_hrPending) {
                _hrPending = false;
                _hrBefore = SensorManager.snapshotHr();
            }
            if (_log.isRecording()) {
                _log.lap();
            } else {
                _log.start();
            }
        }
        if (st == SessionEngine.PAUSED) {
            _log.pause();
        } else if (st == SessionEngine.RUNNING || st == SessionEngine.COUNTDOWN || st == SessionEngine.AWAITING_NEXT) {
            _log.resume();
        }
    }

    hidden function finish() as Void {
        if (_finished) {
            return;
        }
        _finished = true;
        _clock.stop();
        if (_edgeTimer != null) {
            _edgeTimer.stop();
        }
        if (_hrPending) {
            _hrBefore = SensorManager.snapshotHr();   // ended during the countdown
        }
        var record = _engine.buildRecord(_startEpoch, _hrBefore, SensorManager.snapshotHr());
        _sensors.stop();
        _sensors.addTo(record, _engine.activeMs);
        var saved = false;
        var badge = null;
        if (_engine.state == SessionEngine.COMPLETED || record.get(Models.K_DUR) >= MIN_SAVE_SECONDS) {
            // progress first: on its first run it counts the history so far
            badge = Progress.record(record);
            saved = HistoryRepository.append(record);
        }
        // skips and finishes per move feed the adaptive sessions
        Adapt.recordOutcomes(_engine.steps, _engine.outcomes());
        // Garmin Connect gets the same sessions as RESTORA history.
        var connect = _log.finish(saved);
        var summary = new SessionSummaryView(record, _engine.def, saved, connect, badge);
        WatchUi.switchToView(summary, new SessionSummaryDelegate(), WatchUi.SLIDE_LEFT);
    }

    // ---- Session HUD -------------------------------------------------------
    // 390-px grid, safe circle r160 (Theme.SAFE_HUD):
    //    34  clock                       54  exercise name (green)
    //   ring r88 around y186: phases (breathing) or step progress
    //   inside: 120 marker / 128-132 phase or type / 150-162 timer / 218 side
    //   animated exercise: figure centred at y150, timer (40 px) 194, label 236
    //   breathing: pulse disc r46..r76 behind the phase word and number
    //   286 state line (cue | Next: X | PAUSED | START: next)
    //   308 info row: icon + pattern or session time left, step n/N
    //   336 segmented bar, one segment per exercise

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Theme.WHITE, Theme.BG);
        dc.clear();
        var st = _engine.state;
        var counting = (st == SessionEngine.COUNTDOWN) || (st == SessionEngine.PAUSED && _engine.countdownMs > 0);
        var paused = (st == SessionEngine.PAUSED);
        var safe = Theme.SAFE_HUD;
        var steps = _engine.steps;
        var ex = _engine.currentExercise();
        var ringCy = Theme.px(dc, Hud.RING_CY);
        var ringColor = paused ? Theme.AMBER : Theme.GREEN;
        var heroColor = paused ? Theme.GREY : Theme.WHITE;
        var breathing = !counting && ex != null && ex[ExerciseLibrary.F_TYPE] == Models.TYPE_BREATHING;
        var pattern = breathing ? _engine.breathPattern() : null;
        var stepDur = _engine.stepDurationMs();
        var stepPermille = (stepDur > 0 && !counting) ? _engine.stepElapsedMs * 1000 / stepDur : 0;
        var now = System.getTimer();
        _motion.update(_engine);

        Theme.centerText(dc, Theme.px(dc, 34), Theme.label(), Theme.SOFT, Theme.clock());
        var title = counting ? (_engine.resting ? Tr.s(Rez.Strings.Rest) : Tr.s(Rez.Strings.GetReady)) : ((ex != null) ? ex[ExerciseLibrary.F_NAME] : "");
        Theme.fitLine(dc, Theme.px(dc, 54), title, Theme.title(), Theme.body(), safe, Theme.GREEN);

        var remainingStep = (_engine.stepRemainingMs() + 999) / 1000;
        var sessionLeft = _engine.plannedSeconds() - _engine.activeMs / 1000;

        if (counting) {
            // the ring sweeps through each countdown second
            var sweep = MotionConfig.smooth() ? (1000 - _engine.countdownMs % 1000) % 1000 : 0;
            Hud.segmentRing(dc, ringCy, _single, 0, sweep, Hud.RING_R, Hud.RING_PEN, ringColor);
            Theme.centerText(dc, Theme.px(dc, 128), Theme.label(), Theme.GREY, Tr.s(_engine.resting ? Rez.Strings.NextIn : Rez.Strings.StartsIn));
            Theme.centerText(dc, Theme.px(dc, 150), Theme.hero(), heroColor,
                ((_engine.countdownMs + 999) / 1000).toString());
            var first = _engine.currentExercise();
            stateLine(dc, paused ? Tr.s(Rez.Strings.Paused) : ((first != null) ? first[ExerciseLibrary.F_NAME] : ""),
                paused ? Theme.AMBER : Theme.GREY);
            infoRow(dc, Icons.CLOCK, Hud.mmss(_engine.resting ? sessionLeft : _engine.plannedSeconds()));
            Hud.segmentBar(dc, Theme.px(dc, 336), Theme.px(dc, 56), _weights, _engine.stepIndex, 0);
            return;
        }
        if (ex == null) {
            return;
        }

        if (breathing) {
            var phase = _engine.breathingPhase();
            var remainMs = _engine.breathPhaseRemainingMs();
            var phaseMs = (phase == null) ? 0 : pattern[phase] * 1000;
            var phasePermille = (phaseMs > 0 && remainMs != null) ? (phaseMs - remainMs) * 1000 / phaseMs : 0;
            Hud.segmentRing(dc, ringCy, pattern, (phase == null) ? 0 : phase, phasePermille,
                Hud.RING_R, Hud.RING_PEN, ringColor);
            if (phase != null && MotionConfig.breathingAnim()) {
                var k = MotionConfig.smooth() ? phasePermille : 1000;
                BreathingPulse.draw(dc, Theme.cx(dc), ringCy,
                    BreathingPulse.radius(phase, k, Theme.px(dc, 46), Theme.px(dc, 76)));
            }
            if (phase == 0 || phase == 2) {
                Icons.draw(dc, (phase == 0) ? Icons.UP : Icons.DOWN, Theme.cx(dc), Theme.px(dc, 120), Theme.px(dc, 10),
                    paused ? Theme.GREY : Theme.GREEN);
            }
            var words = [Rez.Strings.Inhale, Rez.Strings.Hold, Rez.Strings.Exhale, Rez.Strings.Hold];
            Theme.centerText(dc, Theme.px(dc, 132), Theme.title(), Theme.WHITE, (phase == null) ? "" : Tr.s(words[phase]));
            var phaseSec = ((remainMs == null) ? 0 : remainMs + 999) / 1000;
            Theme.centerText(dc, Theme.px(dc, 162), Theme.hero(), heroColor, phaseSec.toString());
            stateRow(dc, st, remainingStep, ex[ExerciseLibrary.F_CUE]);
            var pat = pattern[0].toString() + "-" + pattern[1] + "-" + pattern[2] + "-" + pattern[3];
            if (_engine.paced()) {
                // Breath Coach: pace and the heart rate it follows
                infoRow(dc, Icons.HEART, pat + " · " + ((_pacerHr != null) ? _pacerHr.toString() : "--"));
            } else {
                infoRow(dc, Icons.LUNGS, pat);
            }
        } else if (_motion.sampler != null) {
            drawExercise(dc, st, ringCy, ringColor, heroColor, stepPermille, remainingStep, now);
            infoRow(dc, Icons.CLOCK, Hud.mmss(sessionLeft));
        } else {
            Hud.segmentRing(dc, ringCy, _single, 0, stepPermille, Hud.RING_R, Hud.RING_PEN, ringColor);
            Theme.centerText(dc, Theme.px(dc, 128), Theme.label(), Theme.GREEN, typeName(ex[ExerciseLibrary.F_TYPE]));
            Theme.centerText(dc, Theme.px(dc, 150), Theme.hero(), heroColor, Hud.mmss(remainingStep));
            var side = _engine.currentSide();
            if (side != null) {
                Theme.centerText(dc, Theme.px(dc, 218), Theme.label(), Theme.WHITE,
                    Tr.s(side.equals(Models.TAG_LEFT) ? Rez.Strings.Left : Rez.Strings.Right));
            }
            stateRow(dc, st, remainingStep, ex[ExerciseLibrary.F_CUE]);
            infoRow(dc, Icons.CLOCK, Hud.mmss(sessionLeft));
        }
        Hud.segmentBar(dc, Theme.px(dc, 336), Theme.px(dc, 56), _weights, _engine.stepIndex, stepPermille);
        if (st == SessionEngine.AWAITING_NEXT) {
            Theme.startHint(dc);
        }
    }

    //! Animated exercise inside the ring: figure, step timer, phase label.
    hidden function drawExercise(dc as Graphics.Dc, st as Number, ringCy as Number, ringColor as Number,
            heroColor as Number, stepPermille as Number, remainingStep as Number, now as Number) as Void {
        var sampler = _motion.sampler;
        Hud.segmentRing(dc, ringCy, _single, 0, stepPermille, Hud.RING_R, Hud.RING_PEN, ringColor);
        var mirror = _motion.isMirrored(_engine);
        var slide = _motion.slideOffset(now);
        var pxScale = dc.getHeight() / 390.0;
        _motion.renderer.draw(dc, sampler, Theme.cx(dc) + (mirror ? -slide : slide), Theme.px(dc, 150), pxScale,
            mirror, st != SessionEngine.PAUSED);
        Theme.centerText(dc, Theme.px(dc, 194), Theme.num(), heroColor, Hud.mmss(remainingStep));
        // phase · rep · side; on a small screen or with a long phase word the
        // label drops its spaces, then the rep, so it stays inside the ring
        var ph = Tr.phase(sampler.label());
        var type = sampler.type();
        var rep as String? = null;
        if (type == PoseSampler.TYPE_REPETITION || type == PoseSampler.TYPE_BREATH_SYNC) {
            rep = (sampler.reps + 1).toString();
        }
        var side = _engine.currentSide();
        var sd as String? = null;
        if (side != null) {
            sd = Tr.s(side.equals(Models.TAG_LEFT) ? Rez.Strings.LeftShort : Rez.Strings.RightShort);
        }
        var full = ph;
        var tight = ph;
        if (rep != null) {
            full = full + " · " + rep;
            tight = tight + "·" + rep;
        }
        var noRep = ph;
        if (sd != null) {
            full = full + " · " + sd;
            tight = tight + "·" + sd;
            noRep = noRep + "·" + sd;
        }
        Hud.ringLabel(dc, Theme.px(dc, 236), Theme.label(), Theme.GREEN, Theme.px(dc, Hud.RING_CY),
            [full, tight, noRep, ph]);
        stateRow(dc, st, remainingStep, animCue(sampler));
    }

    //! Cue under an animated exercise: the animation's own English cue, or
    //! the exercise cue in the watch language when that is not English.
    hidden function animCue(sampler) as String {
        if (Tr.indonesian()) {
            var ex = _engine.currentExercise();
            if (ex != null) {
                return ex[ExerciseLibrary.F_CUE];
            }
        }
        return sampler.def[:cue];
    }

    //! Info row: green icon + value on the left, step n/N on the right.
    hidden function infoRow(dc as Graphics.Dc, iconId as Number, value as String) as Void {
        var y = Theme.px(dc, 308);
        var leftX = Theme.cx(dc) - Theme.px(dc, 70);
        Icons.draw(dc, iconId, leftX, y + Theme.px(dc, 9), Theme.px(dc, 14), Theme.GREEN);
        Theme.text(dc, leftX + Theme.px(dc, Theme.SP_L), y, Theme.body(), Theme.WHITE, value, Graphics.TEXT_JUSTIFY_LEFT);
        var step = (_engine.stepIndex + 1).toString() + "/" + _engine.steps.size().toString();
        Theme.text(dc, Theme.cx(dc) + Theme.px(dc, 74), y, Theme.body(), Theme.WHITE, step, Graphics.TEXT_JUSTIFY_RIGHT);
    }

    //! State line: PAUSED / START: next / Next: X (last 10 s) / cue.
    hidden function stateRow(dc as Graphics.Dc, st as Number, remainingStep as Number, info as String) as Void {
        if (st == SessionEngine.PAUSED) {
            stateLine(dc, Tr.s(Rez.Strings.Paused), Theme.AMBER);
        } else if (st == SessionEngine.AWAITING_NEXT) {
            stateLine(dc, Tr.s(Rez.Strings.StartNext), Theme.GREEN);
        } else if (remainingStep <= 10 && nextName() != null) {
            stateLine(dc, Tr.f(Rez.Strings.NextName, [nextName()]), Theme.GREEN);
        } else {
            stateLine(dc, info, Theme.GREY);
        }
    }

    hidden function stateLine(dc as Graphics.Dc, s as String, color as Number) as Void {
        Theme.fitLine(dc, Theme.px(dc, 286), s, Theme.small(), null, Theme.SAFE_HUD, color);
    }

    hidden function nextName() {
        var i = _engine.stepIndex + 1;
        if (i >= _engine.steps.size()) {
            return null;
        }
        var ex = ExerciseLibrary.get(_engine.steps[i][0]);
        return (ex == null) ? null : ex[ExerciseLibrary.F_NAME];
    }

    hidden function typeName(type as Number) as String {
        var names = [Rez.Strings.Type0, Rez.Strings.Type1, Rez.Strings.Type2, Rez.Strings.Type3, Rez.Strings.Type4,
            Rez.Strings.Type5, Rez.Strings.Type6];
        return (type >= 0 && type < names.size()) ? Tr.s(names[type]) : "";
    }
}

//! START: pause/resume (or next in manual mode). DOWN: skip exercise.
//! UP: previous / restart exercise.
//! BACK: confirm ending the session.
//! Buttons only during a session: a tap or a swipe up/down (sleeve, rain,
//! a stretch against the wrist) must not pause, skip or go back. A swipe
//! right only opens the End prompt, which still needs START to end.
class SessionPlayerDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view as SessionPlayerView;

    function initialize(view as SessionPlayerView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        var e = _view.engine();
        var now = System.getTimer();
        _view.handle((e.state == SessionEngine.AWAITING_NEXT) ? e.next(now) : e.togglePause(now));
        return true;
    }

    function onNextPage() as Boolean {
        _view.handle(_view.engine().skip(System.getTimer()));
        return true;
    }

    //! UP: restart the exercise, or go back one if it just started.
    function onPreviousPage() as Boolean {
        _view.handle(_view.engine().previous(System.getTimer()));
        return true;
    }

    function onBack() as Boolean {
        _view.showEndPrompt();
        return true;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        return true;   // consumed: no pause/resume from a touch
    }

    function onSwipe(evt as WatchUi.SwipeEvent) as Boolean {
        if (evt.getDirection() == WatchUi.SWIPE_RIGHT) {
            _view.showEndPrompt();
        }
        return true;   // up/down/left swipes are ignored
    }

    function onHold(evt as WatchUi.ClickEvent) as Boolean {
        return true;
    }
}

//! RESTORA-styled end-session prompt (replaces the system Confirmation).
//! START ends the session, BACK keeps going. The session keeps its real
//! time while this is shown, exactly as before.
class EndSessionView extends WatchUi.View {

    var title = null;   // e.g. "End workout?"; null = "End session?"

    function initialize() {
        View.initialize();
    }

    // 390-px grid, safe circle r170:
    //   96 PAUSE label / 120 title / 158 note / 196 hairline / 214 End pill /
    //   262 BACK hint
    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Theme.WHITE, Theme.BG);
        dc.clear();
        var cx = Theme.cx(dc);
        Theme.centerText(dc, Theme.px(dc, 96), Theme.label(), Theme.AMBER, Tr.s(Rez.Strings.SessionRunning));
        Theme.centerText(dc, Theme.px(dc, 120), Theme.title(), Theme.WHITE, (title != null) ? title : Tr.s(Rez.Strings.EndSession));
        Theme.centerText(dc, Theme.px(dc, 158), Theme.small(), Theme.GREY, Tr.s(Rez.Strings.SavedIfOver));
        Theme.divider(dc, Theme.px(dc, 196), Theme.SAFE_PAGE, Theme.px(dc, Theme.SP_XXXL));
        var w = Theme.px(dc, 120);
        var h = Theme.px(dc, 30);
        var y = Theme.px(dc, 214);
        dc.setColor(Theme.SURFACE, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(cx - w / 2, y, w, h, h / 2);
        Theme.centerText(dc, y + Theme.px(dc, 1), Theme.title(), Theme.AMBER, Tr.s(Rez.Strings.End));
        Theme.centerText(dc, Theme.px(dc, 262), Theme.label(), Theme.GREY, Tr.s(Rez.Strings.BackKeepGoing));
        // START hint on the bezel, amber for a stopping action
        var r = dc.getWidth() / 2 - 4;
        dc.setPenWidth(6);
        dc.setColor(Theme.AMBER, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(cx, Theme.cy(dc), r, Graphics.ARC_COUNTER_CLOCKWISE, 22, 38);
        dc.setPenWidth(1);
    }
}

//! START = end the session; BACK (or a swipe right) = return to it. A tap on
//! the End pill does nothing, so the session only ends from the START button.
//! The engine is cancelled here; the player's next timer tick (after this
//! view has closed) saves the record and shows the summary.
class EndSessionDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view as SessionPlayerView;

    function initialize(view as SessionPlayerView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.engine().cancel(System.getTimer());
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        return true;
    }

    function onSwipe(evt as WatchUi.SwipeEvent) as Boolean {
        if (evt.getDirection() == WatchUi.SWIPE_RIGHT) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
        return true;
    }

    function onHold(evt as WatchUi.ClickEvent) as Boolean {
        return true;
    }
}
