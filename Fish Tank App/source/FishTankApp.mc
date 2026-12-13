import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

class FishTankApp extends Application.AppBase {
    var _eng = null;

    function initialize() {
        AppBase.initialize();
    }

    function onStop(state as Dictionary?) as Void {
        if (_eng != null) { _eng.save(); }
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        // All full-app setup lives here: the glance process runs in a tiny memory budget
        // and never calls getInitialView, so none of this runs there.
        Scale.init();
        PixelKit.warmHudIcons();
        Math.srand(Time.now().value() + System.getTimer());
        _eng = new AquariumEngine();
        _eng.load();
        Globals.engine = _eng;
        var v = new FishTankView(_eng);
        Globals.view = v;
        return [v, new FishTankDelegate(v)];
    }

    // Appears in the glance list when the user presses UP/DOWN from the watch face.
    (:glance)
    function getGlanceView() {
        return [new FishTankGlanceView()];
    }
}
