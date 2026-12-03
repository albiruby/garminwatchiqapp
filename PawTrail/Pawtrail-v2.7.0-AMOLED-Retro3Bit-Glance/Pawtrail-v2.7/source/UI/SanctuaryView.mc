import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

// Main 15 FPS AMOLED Sanctuary View (loads cached Pixelify Sans fonts once in onLayout)
class SanctuaryView extends WatchUi.View {
    var _state as GameState;
    var _engine as SanctuaryEngine;
    var _timer as Timer.Timer or Null = null;

    function initialize(st as GameState, eng as SanctuaryEngine) {
        View.initialize();
        _state = st;
        _engine = eng;
    }

    function onLayout(dc as Graphics.Dc) as Void {
        ThemeFonts.load();
    }

    function onShow() as Void {
        ThemeFonts.load();
        if (_timer == null) {
            _timer = new Timer.Timer();
            _timer.start(method(:onTick), 66, true); // ~15 FPS smooth pixel animation
        }
    }

    function onHide() as Void {
        if (_timer != null) {
            _timer.stop();
            _timer = null;
        }
        _state.save();
    }

    function onTick() as Void {
        _engine.update(0.066);
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        SanctuaryRenderer.render(dc, _state, _engine);
    }
}
