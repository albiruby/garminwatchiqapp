import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class TinyReefApp extends Application.AppBase {
    private var _view as TinyReefView or Null = null;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        TinyReefSettings.reload();
    }

    function onStop(state as Dictionary?) as Void {
        if (_view != null) {
            _view.stopAnimTimer();
        }
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        _view = new TinyReefView();
        return [_view];
    }

    function onSettingsChanged() as Void {
        TinyReefSettings.reload();
        if (_view != null) {
            _view.onSettingsUpdated();
        }
        WatchUi.requestUpdate();
    }
}
