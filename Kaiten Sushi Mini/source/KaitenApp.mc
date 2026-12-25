import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class KaitenApp extends Application.AppBase {
    var game as Game?;

    function initialize() {
        AppBase.initialize();
    }

    // Hanya berjalan di mode penuh, tidak pernah di Glance.
    (:typecheck(disableGlanceCheck))
    function getInitialView() as [Views] or [Views, InputDelegates] {
        game = new Game(StorageManager.load());
        Ui.loadFonts();
        var view = new MainView();
        return [view, new MainDelegate(view)];
    }

    (:glance)
    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new SushiGlance()];
    }

    // Di mode Glance `game` selalu null.
    (:typecheck(disableGlanceCheck))
    function onStop(state as Dictionary?) as Void {
        if (game != null) {
            StorageManager.save((game as Game).state);
        }
    }
}

//! Permainan yang sedang berjalan.
function game() as Game {
    return (Application.getApp() as KaitenApp).game as Game;
}
