import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

class TinyBirdhouseApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    // All full-app setup lives here: the glance process never calls getInitialView.
    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        Math.srand(Time.now().value() + System.getTimer());
        StorageManager.load();
        var v = new WindowView();
        return [v, new WindowDelegate(v)];
    }

    (:glance)
    function getGlanceView() {
        return [new BirdGlanceView()];
    }
}
