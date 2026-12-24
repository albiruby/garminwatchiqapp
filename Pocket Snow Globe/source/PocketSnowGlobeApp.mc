import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// Proses Glance juga memuat kelas ini, jadi jangan sentuh kode non-glance
// di initialize(), onStart(), atau onStop().
class PocketSnowGlobeApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // Tidak pernah dipanggil oleh proses Glance.
    (:typecheck(disableGlanceCheck))
    function getInitialView() as [Views] or [Views, InputDelegates] {
        Math.srand(System.getTimer());
        var view = new GlobeView(new GameState());
        return [view, new GlobeDelegate(view)];
    }

    (:glance)
    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new GlobeGlanceView()];
    }
}
