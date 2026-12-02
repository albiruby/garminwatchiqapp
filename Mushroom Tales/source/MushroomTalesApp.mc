import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class MushroomTalesApp extends Application.AppBase {
    var state as GameState?;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(params as Dictionary?) as Void {
        state = new GameState();
        (state as GameState).loadFromStorage();
    }

    function onStop(params as Dictionary?) as Void {
        if (state != null) {
            (state as GameState).persist();
        }
        SpriteLoader.clearCache();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var st = (state != null) ? (state as GameState) : new GameState();
        var view = new GardenView(st);
        var del = new GardenDelegate(view, st);
        return [view, del];
    }

    (:glance)
    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new GardenGlanceView()];
    }
}
