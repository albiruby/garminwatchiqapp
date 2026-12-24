import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// SCR-03: 4 s in, 2 s hold, 4 s out. The capybara floats up and sinks with the breath.
// Starts by itself; BACK stops it at once with no bonus and no penalty.
class BreatheView extends Screen {
    var _timer = null;
    var _start = 0;
    var _total;
    var _phase = -1;
    var _elapsed = 0;
    var _labels;
    var _done = false;

    function initialize() {
        Screen.initialize();
        _total = Onsen.state.breatheSec * 1000;
        _labels = [Ui.str(Rez.Strings.BreatheIn), Ui.str(Rez.Strings.BreatheHold), Ui.str(Rez.Strings.BreatheOut)];
    }

    function onShow() as Void {
        _start = System.getTimer();
        _elapsed = 0;
        _phase = -1;
        if (_timer == null) { _timer = new Timer.Timer(); }
        _timer.start(method(:onTick), Config.FRAME_MS, true);
        cue();
    }

    function onHide() as Void {
        if (_timer != null) { _timer.stop(); }
    }

    // Haptic guide at the start of each phase
    function cue() {
        var p = BreathGuide.phaseAt(_elapsed);
        if (p == _phase) { return; }
        _phase = p;
        if (p == BreathGuide.IN) {
            Ui.buzz([[25, 200], [40, 250]]);
        } else if (p == BreathGuide.OUT) {
            Ui.buzz([[40, 250], [25, 200]]);
        } else {
            Ui.buzz([[25, 80]]);
        }
    }

    function onTick() as Void {
        if (_done) { return; }
        _elapsed = System.getTimer() - _start;
        if (_elapsed >= _total) {
            finish();
            return;
        }
        cue();
        WatchUi.requestUpdate();
    }

    function finish() {
        _done = true;
        if (_timer != null) { _timer.stop(); }
        Ui.buzz([[60, 300]]);
        var paid = Onsen.state.finishBreathe(DayClock.dateKey(), DayClock.now());
        Onsen.note = (paid > 0) ? Lang.format(Ui.str(Rez.Strings.BreatheDone), [paid]) : Ui.str(Rez.Strings.BreatheRest);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var b = Ui.B;
        var level = BreathGuide.levelAt(_elapsed);
        dc.setColor(Ui.BG, Ui.BG);
        dc.clear();

        // Still, dark water that rises a little with the breath
        var top = Ui.s(236) - (level * Ui.s(14)) / 100;
        var bands = [0x103A50, 0x0C2C40, 0x081F30, 0x051522];
        var h = Ui.s(26);
        for (var i = 0; i < 4; i++) {
            dc.setColor(bands[i], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(0, top + i * h, Ui.W, (i == 3) ? Ui.H - top - 3 * h : h);
        }
        // Rings open while breathing in and close while breathing out
        dc.setPenWidth(b);
        for (var k = 0; k < 3; k++) {
            var r = Ui.s(56) + (level * Ui.s(12 + k * 11)) / 100;
            dc.setColor(bands[k < 2 ? 0 : 1], Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(Ui.W / 2, Ui.s(182), r + k * Ui.s(4));
        }
        dc.setPenWidth(1);

        var y = Ui.s(256) - (level * Ui.s(38)) / 100;
        SpriteRenderer.drawBather(dc, SpriteRenderer.MAIN_KEY, Ui.W / 2, y, b, true);
        dc.setColor(bands[0], Graphics.COLOR_TRANSPARENT);
        var w = SpriteData.MAIN_W * b + 6 * b;
        dc.fillRectangle(Ui.W / 2 - w / 2, y - b, w, 3 * b);
        dc.setColor(0x3E8AA8, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(Ui.W / 2 - w / 2 + 3 * b, y - b, w / 3, b);
        dc.fillRectangle(Ui.W / 2 + w / 6, y, w / 4, b);

        Ui.center(dc, Ui.s(68), Ui.large(), _labels[_phase < 0 ? 0 : _phase], Ui.TEXT);
        Ui.center(dc, Ui.s(292), Ui.large(), BreathGuide.secondsLeft(_elapsed).toString(), Ui.ACCENT);
        Ui.center(dc, Ui.s(324), Ui.small(),
                  Lang.format(Ui.str(Rez.Strings.CycleOf), [_elapsed / BreathGuide.CYCLE_MS + 1, _total / BreathGuide.CYCLE_MS]), Ui.MUTED);

        // Session progress on the bezel
        var rim = Ui.W / 2 - Ui.s(5);
        dc.setPenWidth(Ui.s(6));
        dc.setColor(0x14303E, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(Ui.W / 2, Ui.H / 2, rim);
        var deg = (_elapsed / 100) * 360 / (_total / 100);
        if (deg > 0) {
            dc.setColor(Ui.ACCENT, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(Ui.W / 2, Ui.H / 2, rim, Graphics.ARC_CLOCKWISE, 90, (450 - deg) % 360);
        }
        dc.setPenWidth(1);
    }
}
