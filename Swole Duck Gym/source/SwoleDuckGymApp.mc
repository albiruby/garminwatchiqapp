import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! Titik masuk app. Layar (SCR-00 s/d SCR-05) dibuat mulai Fase 2.
class SwoleDuckGymApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new WatchUi.View()];
    }
}
