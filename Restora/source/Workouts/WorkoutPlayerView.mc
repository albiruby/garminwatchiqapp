import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Starts a custom workout from its menu.
module WorkoutPlayer {
    function start(wi as Number) as Void {
        var w = WorkoutStore.get(wi);
        if (w == null || WorkoutStore.steps(w).size() == 0) {
            return;
        }
        var view = new WorkoutPlayerView(WorkoutStore.displayName(wi), WorkoutStore.steps(w));
        WatchUi.pushView(view, new WorkoutPlayerDelegate(view), WatchUi.SLIDE_LEFT);
    }
}

//! Custom workout HUD. Same grid as the session HUD (SessionPlayerView):
//!    34 clock                       54 move name (green), rest: "Rest"
//!   ring r88 around y186: the sets of this move (work), the rest (rest)
//!   work: figure centred at y150, 194 time left (timed) or "10 reps",
//!         236 phase label · set n/N
//!   rest / countdown: 120 "SET 2/3", 150 seconds, 206-232 next move's full name
//!   286 state line (cue | START: set done | START: skip rest | PAUSED)
//!   308 info row: workout time, sets done/total
//!   336 segmented bar, one segment per move (weighted by its sets)
//! Records a strength-training activity with a lap per set.
class WorkoutPlayerView extends WatchUi.View {

    const MIN_SAVE_SECONDS = 10;
    const CUE_SWAP_MS = 4000;   // reps set: the form cue and "START: set done" take turns

    hidden var _engine as WorkoutEngine;
    hidden var _clock as FrameClock;
    hidden var _renderer as FigureRenderer;
    hidden var _sampler = null;
    hidden var _name as String;
    hidden var _weights as Array;
    hidden var _log as ActivityLog;
    hidden var _visible as Boolean = true;
    hidden var _finished as Boolean = false;
    hidden var _endPrompt as Boolean = false;
    hidden var _boundStep as Number = -1;
    hidden var _sets as Array = [1];       // ring segments: one per set of the current move
    hidden var _single as Array = [1];
    hidden var _nextLines = null;          // cached wrap of the next move's name
    hidden var _nextKey = null;

    function initialize(name as String, steps as Array) {
        View.initialize();
        _name = name;
        _engine = new WorkoutEngine(steps, SettingsRepository.countdownSec());
        _weights = new [steps.size()];
        for (var i = 0; i < steps.size(); i++) {
            _weights[i] = steps[i][WorkoutStore.S_SETS];
        }
        _renderer = new FigureRenderer();
        _renderer.setStyle((MotionConfig.detail() == MotionConfig.DETAIL_LOW) ? FigureRenderer.SKELETAL : FigureRenderer.SILHOUETTE);
        _renderer.setXray(SettingsRepository.figureXray());
        _log = new ActivityLog(ActivityLogKit.CAT_STRENGTH, name);
        _clock = new FrameClock(method(:onTick));
        handle(_engine.start(System.getTimer()));
    }

    function engine() as WorkoutEngine {
        return _engine;
    }

    function onShow() as Void {
        _visible = true;
        _endPrompt = false;
        schedule();
    }

    function onHide() as Void {
        _visible = false;
        if (!_finished) {
            _clock.setInterval(MotionConfig.FRAME_IDLE_MS);
        }
    }

    hidden function animating() as Boolean {
        return _visible && MotionConfig.smooth() && _sampler != null && _engine.state == WorkoutEngine.WORK
            && !_sampler.holding;
    }

    hidden function schedule() as Void {
        if (!_finished) {
            _clock.setInterval(MotionConfig.frameMs(animating() || _engine.state == WorkoutEngine.COUNTDOWN));
        }
    }

    function onTick() as Void {
        handle(_engine.tick(System.getTimer()));
    }

    function showEndPrompt() as Void {
        if (_finished || _endPrompt) {
            return;
        }
        _endPrompt = true;
        var v = new EndSessionView();
        v.title = Tr.s(Rez.Strings.EndWorkout);
        WatchUi.pushView(v, new WorkoutEndDelegate(self), WatchUi.SLIDE_UP);
    }

    //! Engine events -> figure, haptics, recording, redraw.
    function handle(evt as Number) as Void {
        if ((evt & WorkoutEngine.EVT_SET_START) != 0 || _boundStep != _engine.stepIndex) {
            bind();
        }
        if ((evt & WorkoutEngine.EVT_COMPLETE) != 0) {
            HapticEngine.triple();
        } else if ((evt & WorkoutEngine.EVT_SET_START) != 0) {
            HapticEngine.doublePulse();
        } else if ((evt & WorkoutEngine.EVT_REST_START) != 0) {
            HapticEngine.single();
        }
        track(evt);
        if (_engine.isFinished()) {
            if (_endPrompt) {
                _endPrompt = false;
                WatchUi.popView(WatchUi.SLIDE_DOWN);
                return;
            }
            finish();
        } else {
            schedule();
            WatchUi.requestUpdate();
        }
    }

    //! New move: its animation and its set ring.
    hidden function bind() as Void {
        _boundStep = _engine.stepIndex;
        var s = _engine.currentStep();
        if (s == null) {
            return;
        }
        _sets = new [s[WorkoutStore.S_SETS]];
        for (var i = 0; i < _sets.size(); i++) {
            _sets[i] = 1;
        }
        _sampler = null;
        if (MotionConfig.exerciseAnim()) {
            _sampler = new PoseSampler(WorkoutCatalog.animFor(s[WorkoutStore.S_CAT], s[WorkoutStore.S_IDX]));
        }
    }

    //! Recording starts with the first set, adds a lap per set, pauses with the workout.
    hidden function track(evt as Number) as Void {
        var st = _engine.state;
        if ((evt & WorkoutEngine.EVT_SET_START) != 0 && st == WorkoutEngine.WORK) {
            if (_log.isRecording()) {
                _log.lap();
            } else {
                _log.start();
            }
        }
        if (st == WorkoutEngine.PAUSED) {
            _log.pause();
        } else if (st == WorkoutEngine.WORK || st == WorkoutEngine.REST) {
            _log.resume();
        }
    }

    hidden function finish() as Void {
        if (_finished) {
            return;
        }
        _finished = true;
        _clock.stop();
        var save = _engine.completed || _engine.activeMs / 1000 >= MIN_SAVE_SECONDS;
        var connect = _log.finish(save);
        var summary = new WorkoutSummaryView(_name, _engine, connect);
        WatchUi.switchToView(summary, new WorkoutSummaryDelegate(), WatchUi.SLIDE_LEFT);
    }

    // ---- drawing ---------------------------------------------------------------
    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Theme.WHITE, Theme.BG);
        dc.clear();
        var now = System.getTimer();
        var st = _engine.state;
        var phase = _engine.phase();
        var paused = (st == WorkoutEngine.PAUSED);
        var ringCy = Theme.px(dc, Hud.RING_CY);
        var ringColor = paused ? Theme.AMBER : Theme.GREEN;
        var heroColor = paused ? Theme.GREY : Theme.WHITE;
        var s = _engine.currentStep();
        if (s == null) {
            return;
        }
        Theme.centerText(dc, Theme.px(dc, 34), Theme.label(), Theme.SOFT, Theme.clock());

        var len = _engine.stateLengthMs();
        var el = _engine.stateElapsedMs(now);
        var permille = (len > 0) ? ((el >= len) ? 1000 : el * 1000 / len) : 0;
        var remain = _engine.remainingMs(now);
        var remainSec = (remain == null) ? 0 : (remain + 999) / 1000;

        if (phase == WorkoutEngine.WORK) {
            titleLine(dc, WorkoutCatalog.name(s[WorkoutStore.S_CAT], s[WorkoutStore.S_IDX]));
            Hud.segmentRing(dc, ringCy, _sets, _engine.setIndex, permille, Hud.RING_R, Hud.RING_PEN, ringColor);
            var timed = _engine.isTimed();
            var setTxt = (_engine.setIndex + 1).toString() + "/" + s[WorkoutStore.S_SETS].toString();
            if (_sampler != null) {
                _sampler.sample(el, !MotionConfig.smooth());
                _renderer.draw(dc, _sampler, Theme.cx(dc), Theme.px(dc, 150), dc.getHeight() / 390.0, false, !paused);
                if (timed) {
                    Theme.centerText(dc, Theme.px(dc, 194), Theme.num(), heroColor, Hud.mmss(remainSec));
                } else {
                    Theme.centerText(dc, Theme.px(dc, 198), Theme.body(), heroColor,
                        Tr.f(Rez.Strings.RepsN, [s[WorkoutStore.S_REPS]]));
                }
                Theme.centerText(dc, Theme.px(dc, 236), Theme.label(), Theme.GREEN,
                    Tr.phase(_sampler.label()) + " · " + setTxt);
            } else {
                // animations off: the plain count in the ring
                Theme.centerText(dc, Theme.px(dc, 128), Theme.label(), Theme.GREEN, Tr.f(Rez.Strings.SetOf,
                    [_engine.setIndex + 1, s[WorkoutStore.S_SETS]]));
                Theme.centerText(dc, Theme.px(dc, 150), timed ? Theme.hero() : Theme.title(), heroColor,
                    timed ? Hud.mmss(remainSec) : Tr.f(Rez.Strings.RepsN, [s[WorkoutStore.S_REPS]]));
            }
            if (paused) {
                stateLine(dc, Tr.s(Rez.Strings.Paused), Theme.AMBER);
            } else if (timed) {
                var cueTxt = (_sampler != null) ? WorkoutCatalog.cue(_sampler.def) : "";
                stateLine(dc, cueTxt, Theme.GREY);
            } else if (_sampler != null && (el / CUE_SWAP_MS) % 2 == 1) {
                stateLine(dc, WorkoutCatalog.cue(_sampler.def), Theme.GREY);
            } else {
                stateLine(dc, Tr.s(Rez.Strings.StartSetDone), Theme.GREEN);
            }
            if (!timed && !paused) {
                Theme.startHint(dc);
            }
        } else {
            // countdown or rest: what comes next
            var resting = (phase == WorkoutEngine.REST);
            Theme.fitLine(dc, Theme.px(dc, 54), Tr.s(resting ? Rez.Strings.Rest : Rez.Strings.GetReady),
                Theme.title(), Theme.body(), Theme.SAFE_HUD, Theme.GREEN);
            Hud.segmentRing(dc, ringCy, _single, 0, permille, Hud.RING_R, Hud.RING_PEN, ringColor);
            var nx = resting ? _engine.nextSet() : [_engine.stepIndex, 0];
            if (nx != null) {
                var ns = _engine.steps[nx[0]];
                Theme.centerText(dc, Theme.px(dc, 112), Theme.label(), Theme.GREY,
                    Tr.f(Rez.Strings.SetOf, [nx[1] + 1, ns[WorkoutStore.S_SETS]]));
                Theme.centerText(dc, Theme.px(dc, 132), Theme.hero(), heroColor, remainSec.toString());
                nextName(dc, nx[0], ns);
            }
            if (paused) {
                stateLine(dc, Tr.s(Rez.Strings.Paused), Theme.AMBER);
            } else {
                stateLine(dc, Tr.s(resting ? Rez.Strings.StartSkipRest : Rez.Strings.StartsIn), Theme.GREEN);
                Theme.startHint(dc);
            }
        }
        infoRow(dc);
        var done = (s[WorkoutStore.S_SETS] > 0) ? _engine.setIndex * 1000 / s[WorkoutStore.S_SETS] : 0;
        Hud.segmentBar(dc, Theme.px(dc, 336), Theme.px(dc, 56), _weights, _engine.stepIndex, done);
    }

    //! Move name on one line: title font, then body, then small, then cut.
    hidden function titleLine(dc as Graphics.Dc, name as String) as Void {
        var y = Theme.px(dc, 54);
        var w = Theme.lineWidth(dc, y, dc.getFontHeight(Theme.title()), Theme.SAFE_HUD) - Theme.px(dc, Theme.SP_M);
        var fonts = [Theme.title(), Theme.body(), Theme.small()];
        for (var i = 0; i < fonts.size(); i++) {
            if (dc.getTextWidthInPixels(name, fonts[i]) <= w) {
                Theme.centerText(dc, y, fonts[i], Theme.GREEN, name);
                return;
            }
        }
        Theme.centerText(dc, y, Theme.small(), Theme.GREEN, Theme.fit(dc, name, Theme.small(), w));
    }

    //! Next move's full name, up to two lines inside the ring.
    hidden function nextName(dc as Graphics.Dc, si as Number, s as Array) as Void {
        var key = si;
        if (_nextLines == null || _nextKey != key) {
            var w = Theme.lineWidth(dc, Theme.px(dc, 232), dc.getFontHeight(Theme.body()), 80) - Theme.px(dc, Theme.SP_M);
            _nextLines = Theme.wrap(dc, WorkoutCatalog.name(s[WorkoutStore.S_CAT], s[WorkoutStore.S_IDX]), Theme.body(), w, 2);
            _nextKey = key;
        }
        var y = Theme.px(dc, (_nextLines.size() == 1) ? 214 : 202);
        var lh = dc.getFontHeight(Theme.body()) - Theme.px(dc, 4);
        for (var i = 0; i < _nextLines.size(); i++) {
            Theme.centerText(dc, y + i * lh, Theme.body(), Theme.WHITE, _nextLines[i]);
        }
    }

    hidden function stateLine(dc as Graphics.Dc, s as String, color as Number) as Void {
        Theme.fitLine(dc, Theme.px(dc, 286), s, Theme.small(), null, Theme.SAFE_HUD, color);
    }

    //! Workout time on the left, sets done/total on the right.
    hidden function infoRow(dc as Graphics.Dc) as Void {
        var y = Theme.px(dc, 308);
        var leftX = Theme.cx(dc) - Theme.px(dc, 70);
        Icons.draw(dc, Icons.CLOCK, leftX, y + Theme.px(dc, 9), Theme.px(dc, 14), Theme.GREEN);
        Theme.text(dc, leftX + Theme.px(dc, Theme.SP_L), y, Theme.body(), Theme.WHITE, Hud.mmss(_engine.activeMs / 1000),
            Graphics.TEXT_JUSTIFY_LEFT);
        Theme.text(dc, Theme.cx(dc) + Theme.px(dc, 74), y, Theme.body(), Theme.WHITE,
            _engine.setsDone.toString() + "/" + _engine.totalSets.toString(), Graphics.TEXT_JUSTIFY_RIGHT);
    }
}

//! START: set done / skip rest / start now. BACK or swipe right: End prompt.
//! UP / DOWN: pause and resume (a tap or swipe does nothing, as in sessions).
class WorkoutPlayerDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view as WorkoutPlayerView;

    function initialize(view as WorkoutPlayerView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        var e = _view.engine();
        var now = System.getTimer();
        _view.handle((e.state == WorkoutEngine.PAUSED) ? e.togglePause(now) : e.press(now));
        return true;
    }

    function onNextPage() as Boolean {
        _view.handle(_view.engine().togglePause(System.getTimer()));
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.handle(_view.engine().togglePause(System.getTimer()));
        return true;
    }

    function onBack() as Boolean {
        _view.showEndPrompt();
        return true;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        return true;
    }

    function onSwipe(evt as WatchUi.SwipeEvent) as Boolean {
        if (evt.getDirection() == WatchUi.SWIPE_RIGHT) {
            _view.showEndPrompt();
        }
        return true;
    }

    function onHold(evt as WatchUi.ClickEvent) as Boolean {
        return true;
    }
}

class WorkoutEndDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view as WorkoutPlayerView;

    function initialize(view as WorkoutPlayerView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.engine().end(System.getTimer());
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
}

//! Workout done / ended: check badge, name, time, sets, Garmin Connect state.
class WorkoutSummaryView extends WatchUi.View {

    hidden var _name as String;
    hidden var _completed as Boolean;
    hidden var _secs as Number;
    hidden var _sets as String;
    hidden var _connect as Boolean;

    function initialize(name as String, e as WorkoutEngine, connect as Boolean) {
        View.initialize();
        _name = name;
        _completed = e.completed;
        _secs = e.activeMs / 1000;
        _sets = e.setsDone.toString() + "/" + e.totalSets.toString();
        _connect = connect;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Theme.WHITE, Theme.BG);
        dc.clear();
        var cx = Theme.cx(dc);
        var safe = Theme.SAFE_PAGE;
        CompletionAnimation.draw(dc, cx, Theme.px(dc, 70), Theme.px(dc, 24), _completed ? Theme.GREEN : Theme.AMBER, 1.0);
        Theme.fitLine(dc, Theme.px(dc, 102), Tr.s(_completed ? Rez.Strings.WorkoutDone : Rez.Strings.WorkoutEnded),
            Theme.title(), Theme.body(), safe, Theme.WHITE);
        Theme.fitLine(dc, Theme.px(dc, 134), _name + " · " + Tr.s(_connect ? Rez.Strings.SavedConnect : Rez.Strings.NotSaved),
            Theme.small(), null, safe, Theme.GREY);
        Theme.divider(dc, Theme.px(dc, 164), safe, Theme.px(dc, Theme.SP_XXL));
        var rows = [[Tr.s(Rez.Strings.Duration), Hud.mmss(_secs)], [Tr.s(Rez.Strings.SetsDone), _sets]];
        for (var i = 0; i < rows.size(); i++) {
            var y = Theme.px(dc, 182 + 44 * i);
            var half = Theme.lineWidth(dc, y, dc.getFontHeight(Theme.body()), safe) / 2 - Theme.px(dc, Theme.SP_XL);
            Theme.text(dc, cx - half, y + Theme.px(dc, 2), Theme.small(), Theme.GREY, rows[i][0], Graphics.TEXT_JUSTIFY_LEFT);
            Theme.text(dc, cx + half, y, Theme.body(), Theme.WHITE, rows[i][1], Graphics.TEXT_JUSTIFY_RIGHT);
        }
        Theme.pill(dc, 296, Tr.s(Rez.Strings.Done));
        Theme.startHint(dc);
    }
}

class WorkoutSummaryDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
