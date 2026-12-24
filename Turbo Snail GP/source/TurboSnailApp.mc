import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

(:glance)
class TurboSnailApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    (:typecheck(disableGlanceCheck))
    function getInitialView() as [Views] or [Views, InputDelegates] {
        Game.state = StorageManager.load();
        var view = new CircuitView();
        return [view, new CircuitDelegate(view)];
    }

    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new GpGlance()];
    }
}

// The save all screens share while the app is open
module Game {
    var state as SaveState = new SaveState();

    function save() as Void {
        StorageManager.save(state);
    }
}
