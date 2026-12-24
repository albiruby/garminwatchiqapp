import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

(:glance)
class TinyBeehiveApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    //! Only called for the full app, never in Glance mode.
    (:typecheck(disableGlanceCheck))
    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        Math.srand(System.getTimer());
        var view = new HiveView(new Game(StorageManager.load()));
        return [view, new PagerDelegate(view)];
    }

    function getGlanceView() as [WatchUi.GlanceView] or [WatchUi.GlanceView, WatchUi.GlanceViewDelegate] or Null {
        return [new HiveGlanceView()];
    }
}
