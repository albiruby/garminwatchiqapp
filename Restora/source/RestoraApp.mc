import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class RestoraApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
        if (ActivityLogKit.active != null) {
            (ActivityLogKit.active as ActivityLog).finish(false);
        }
    }

    //! Glance: today's pick and the streak (GlanceView).
    (:glance)
    function getGlanceView() {
        return [new RestoraGlanceView()];
    }

    function getInitialView() {
        if (Onboarding.needed()) {
            var view = new OnboardingView(0, true);
            return [view, new OnboardingDelegate(view)];
        }
        return [HomeMenu.build(), new HomeMenuDelegate()];
    }
}

function getApp() as RestoraApp {
    return Application.getApp() as RestoraApp;
}
