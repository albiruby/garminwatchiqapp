import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class CustomSwimApp extends Application.AppBase {

    private var _controller as SwimSessionController or Null = null;

    public function initialize() {
        AppBase.initialize();
    }

    public function onStart(state as Dictionary?) as Void {
        _controller = new SwimSessionController();
    }

    public function onStop(state as Dictionary?) as Void {
        if (_controller != null) {
            _controller.shutdown();
        }
    }

    public function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        if (_controller == null) {
            _controller = new SwimSessionController();
        }
        var ctrl = _controller as SwimSessionController;
        return [new SwimMainView(ctrl), new SwimMainDelegate(ctrl)];
    }

    public function onSettingsChanged() as Void {
        if (_controller != null) {
            _controller.reloadPlan();
        }
    }
}
