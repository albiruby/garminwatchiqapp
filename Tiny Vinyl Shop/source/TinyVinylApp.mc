import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

(:glance)
class TinyVinylApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    (:typecheck(disableGlanceCheck))
    function getInitialView() as [Views] or [Views, InputDelegates] {
        Math.srand(Time.now().value() ^ System.getTimer());
        var store = new StorageManager();
        store.load();
        Game.store = store;
        var view = new TurntableView(StepEconomy.claimToday(store));
        return [view, new ScreenDelegate(view)];
    }

    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new VinylGlanceView()];
    }
}

//! State bersama untuk semua layar.
module Game {
    var store as StorageManager?;

    function s() as StorageManager {
        return store as StorageManager;
    }
}
