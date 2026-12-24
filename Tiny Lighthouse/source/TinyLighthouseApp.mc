import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

(:glance)
class TinyLighthouseApp extends Application.AppBase {
    private var _state as HarborState?;

    function initialize() {
        AppBase.initialize();
    }

    function state() as HarborState {
        if (_state == null) { _state = StorageManager.load(); }
        return _state as HarborState;
    }

    //! Wipe the save and start over. Haptic choice included.
    function reset() as Void {
        StorageManager.clear();
        _state = null;
    }

    (:typecheck(disableGlanceCheck))
    function getInitialView() as [Views] or [Views, InputDelegates] {
        Math.srand(System.getTimer());
        var view = new LighthouseView();
        return [view, new LighthouseDelegate(view)];
    }

    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new HarborGlance()];
    }
}

(:glance)
function harbor() as HarborState {
    return (Application.getApp() as TinyLighthouseApp).state();
}
