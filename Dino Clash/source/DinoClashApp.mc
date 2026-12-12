import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class DinoClashApp extends Application.AppBase {
    function initialize() { AppBase.initialize(); }

    function onStart(state as Dictionary?) as Void {
        SaveStore.ensureInit();
        FitnessSync.syncAll();
    }

    function onStop(state as Dictionary?) as Void {}

    function getInitialView() as [Views] or [Views, InputDelegates] {
        if (!SaveStore.hasStarter()) {
            var sv = new StarterView();
            return [sv, new StarterDelegate(sv)];
        }
        var hv = new HomeView();
        return [hv, new HomeDelegate(hv)];
    }
}
