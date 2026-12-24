import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

class HamsterKnightApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    // The full app is never started from the glance process.
    (:typecheck(disableGlanceCheck))
    function getInitialView() as [Views] or [Views, InputDelegates] {
        Math.srand(System.getTimer());
        var view = new AdventureView();
        return [view, new GameDelegate(view)];
    }

    (:glance)
    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new KnightGlanceView()];
    }
}

//! The one live save state shared by every screen.
module Game {
    var _state as SaveState?;

    function state() as SaveState {
        var s = _state;
        if (s == null) {
            s = StorageManager.load();
            _state = s;
        }
        return s;
    }

    function save() as Void {
        StorageManager.save(state());
    }

    //! Credits new steps; writes to flash only when something changed.
    function syncSteps() as Void {
        var s = state();
        var date = s.lastStepDate;
        if (StepEconomy.sync(s) > 0 || s.lastStepDate != date) {
            save();
        }
    }

    function reset() as Void {
        StorageManager.clear();
        _state = new SaveState();
        syncSteps();
        save();
    }
}
