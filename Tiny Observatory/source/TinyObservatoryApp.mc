import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

(:glance)
class TinyObservatoryApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    (:typecheck(disableGlanceCheck))
    function getInitialView() as [Views] or [Views, InputDelegates] {
        var game = new Game(StorageManager.load());
        var view = new TelescopeView(game);
        return [view, new TelescopeDelegate(game, view)];
    }

    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new SkyGlanceView()];
    }
}
