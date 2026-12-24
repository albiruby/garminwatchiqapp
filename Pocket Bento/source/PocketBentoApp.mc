import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

(:glance)
class PocketBentoApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    //! Never runs in glance mode, so it may use the full app.
    (:typecheck(disableGlanceCheck))
    function getInitialView() as [Views] or [Views, InputDelegates] {
        Math.srand(Time.now().value() ^ System.getTimer());
        Store.load();
        var view = new BentoView();
        return [view, new BentoDelegate(view)];
    }

    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new BentoGlance()];
    }
}
