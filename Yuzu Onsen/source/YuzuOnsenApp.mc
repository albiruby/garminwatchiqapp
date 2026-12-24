import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

class YuzuOnsenApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function onStop(state as Dictionary?) as Void {
        if (Onsen.state != null) { StorageManager.saveAll(Onsen.state); }
    }

    // All set-up for the full app lives here: the glance runs in a tiny memory budget and
    // never calls getInitialView.
    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        Ui.init();
        Math.srand(Time.now().value() + System.getTimer());
        Onsen.state = new OnsenState();
        var v = new OnsenView();
        return [v, new ScreenDelegate(v)];
    }

    (:glance)
    function getGlanceView() {
        return [new OnsenGlanceView()];
    }
}
