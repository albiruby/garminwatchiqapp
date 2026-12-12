import Toybox.Lang;
import Toybox.WatchUi;

class SwimMainDelegate extends WatchUi.BehaviorDelegate {

    private var _ctrl as SwimSessionController;

    public function initialize(ctrl as SwimSessionController) {
        BehaviorDelegate.initialize();
        _ctrl = ctrl;
    }

    // Touch Lock guard during water activity so water droplets cannot trigger inputs
    private function isTouchBlocked() as Boolean {
        var st = _ctrl.getState();
        if (!StorageManager.isAutoTouchLockEnabled()) {
            return false;
        }
        return (st == SwimModels.STATE_SWIMMING || st == SwimModels.STATE_RESTING);
    }

    public function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        if (isTouchBlocked()) {
            return true;
        }
        return false;
    }

    public function onSwipe(swipeEvent as WatchUi.SwipeEvent) as Boolean {
        if (isTouchBlocked()) {
            return true;
        }
        return false;
    }

    public function onHold(clickEvent as WatchUi.ClickEvent) as Boolean {
        if (isTouchBlocked()) {
            return true;
        }
        return false;
    }

    // Physical button routing
    public function onKey(keyEvent as WatchUi.KeyEvent) as Boolean {
        var key = keyEvent.getKey();
        var state = _ctrl.getState();

        // START / STOP button
        if (key == WatchUi.KEY_ENTER) {
            if (state == SwimModels.STATE_PRE_START) {
                _ctrl.startWorkout();
                return true;
            } else if (state == SwimModels.STATE_SWIMMING || state == SwimModels.STATE_RESTING) {
                _ctrl.pauseWorkout();
                SwimMenus.pushPauseMenu(_ctrl);
                return true;
            } else if (state == SwimModels.STATE_PAUSED) {
                SwimMenus.pushPauseMenu(_ctrl);
                return true;
            } else if (state == SwimModels.STATE_SUMMARY) {
                _ctrl.returnToPreStart();
                return true;
            }
        }

        // BACK / LAP button
        if (key == WatchUi.KEY_ESC) {
            if (state == SwimModels.STATE_PRE_START) {
                WatchUi.popView(WatchUi.SLIDE_RIGHT);
                return true;
            } else if (state == SwimModels.STATE_SWIMMING || state == SwimModels.STATE_RESTING) {
                _ctrl.onLapPressed();
                return true;
            } else if (state == SwimModels.STATE_PAUSED) {
                _ctrl.resumeWorkout();
                return true;
            } else if (state == SwimModels.STATE_SUMMARY) {
                _ctrl.returnToPreStart();
                return true;
            }
        }

        // UP / MENU button
        if (key == WatchUi.KEY_UP || key == WatchUi.KEY_MENU) {
            if (state == SwimModels.STATE_PRE_START) {
                SwimMenus.pushPreStartMenu(_ctrl);
                return true;
            } else if (state == SwimModels.STATE_SWIMMING) {
                _ctrl.toggleActivePage();
                return true;
            }
            return true;
        }

        // DOWN button
        if (key == WatchUi.KEY_DOWN) {
            if (state == SwimModels.STATE_PRE_START) {
                // Quick-cycle workout presets from Pre-Start
                var nextIdx = (StorageManager.getActivePresetIdx() + 1) % 6;
                StorageManager.setActivePresetIdx(nextIdx);
                _ctrl.reloadPlan();
                return true;
            } else if (state == SwimModels.STATE_SWIMMING) {
                _ctrl.toggleActivePage();
                return true;
            }
            return true;
        }

        return false;
    }

    public function onMenu() as Boolean {
        if (_ctrl.getState() == SwimModels.STATE_PRE_START) {
            SwimMenus.pushPreStartMenu(_ctrl);
            return true;
        }
        return false;
    }

    public function onBack() as Boolean {
        var state = _ctrl.getState();
        if (state == SwimModels.STATE_SWIMMING || state == SwimModels.STATE_RESTING) {
            _ctrl.onLapPressed();
            return true;
        }
        if (state == SwimModels.STATE_PAUSED) {
            _ctrl.resumeWorkout();
            return true;
        }
        if (state == SwimModels.STATE_SUMMARY) {
            _ctrl.returnToPreStart();
            return true;
        }
        return false;
    }
}
