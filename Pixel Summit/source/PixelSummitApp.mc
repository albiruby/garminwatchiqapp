import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class PixelSummitApp extends Application.AppBase {
    private var _state as ClimbState?;

    function initialize() {
        AppBase.initialize();
    }

    // Never called for the glance, which has no access to the views.
    (:typecheck(disableGlanceCheck))
    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var view = new MountainView();
        return [view, new MountainDelegate(view)];
    }

    (:glance)
    function getGlanceView() as [WatchUi.GlanceView] or [WatchUi.GlanceView, WatchUi.GlanceViewDelegate] or Null {
        return [new SummitGlanceView()];
    }

    //! The one ClimbState of this run, loaded on first use.
    function state() as ClimbState {
        var state = _state;
        if (state == null) {
            state = StorageManager.load();
            _state = state;
        }
        return state;
    }

    function save() as Void {
        StorageManager.save(state());
    }

    //! Reads new motion, moves the climber and saves both in one write.
    function refresh() as ClimbState {
        var state = state();
        SummitLogic.addMeters(state,
            ClimbEconomy.syncMotion(state, MotionSource.today(), MotionSource.pastDays()));
        save();
        return state;
    }

    function reset() as Void {
        _state = StorageManager.resetProgress(state());
        save();
    }
}

function getApp() as PixelSummitApp {
    return Application.getApp() as PixelSummitApp;
}
