import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class PawtrailApp extends Application.AppBase {
    var _state as GameState or Null = null;
    var _engine as SanctuaryEngine or Null = null;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary or Null) as Void {
        // State is initialized lazily in getInitialView so (:glance) stays ultra-lightweight
    }

    function onStop(state as Dictionary or Null) as Void {
        if (_state != null) {
            _state.save();
        }
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        _state = new GameState();
        _state.load();
        ActivitySync.sync(_state);
        _engine = new SanctuaryEngine(_state);
        var view = new SanctuaryView(_state, _engine);
        var delegate = new SanctuaryDelegate(_state, _engine, view);
        return [view, delegate];
    }

    (:glance)
    function getGlanceView() as [WatchUi.GlanceView] or [WatchUi.GlanceView, WatchUi.GlanceViewDelegate] or Null {
        return [new SanctuaryGlanceView()];
    }
}
