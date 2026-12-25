import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

class SweatRocketApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    // The glance process never calls this, so the full app's screens may stay out of its scope.
    (:typecheck(disableGlanceCheck))
    function getInitialView() as [Views] or [Views, InputDelegates] {
        Math.srand(Time.now().value() + System.getTimer());
        var view = new FlightView(StorageManager.load());
        return [view, new FlightDelegate(view)];
    }

    (:glance)
    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new RocketGlanceView()];
    }
}
