import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Buttons only. This is a plain InputDelegate on purpose: a BehaviorDelegate turns a screen tap
// into onSelect (pause + menu) and, on some devices, a swipe right into onBack (LAP), before
// onTap/onSwipe can swallow them. During a race a wet or brushed screen must do nothing.
class AquathlonDelegate extends WatchUi.InputDelegate {
    private var _model as AquathlonModel;
    private var _text as AquathlonText;

    function initialize(model as AquathlonModel, text as AquathlonText) {
        InputDelegate.initialize();
        _model = model;
        _text = text;
    }

    function onKey(keyEvent as WatchUi.KeyEvent) as Boolean {
        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) {
            return onStartKey();
        } else if (key == WatchUi.KEY_ESC || key == WatchUi.KEY_LAP) {
            return onLapKey();
        } else if (key == WatchUi.KEY_UP) {
            return onUpKey();
        } else if (key == WatchUi.KEY_DOWN) {
            return onDownKey();
        } else if (key == WatchUi.KEY_MENU) {
            // Long-press UP
            if (_model.state == AquathlonModel.STATE_READY) {
                AquathlonMenus.openSettings(_model, _text);
                return true;
            }
            return true;
        }
        return false;
    }

    private function onStartKey() as Boolean {
        var st = _model.state;
        if (st == AquathlonModel.STATE_READY) {
            if (_model.isGpsReady() || _model.isStartConfirmActive()) {
                _model.startRace();
            } else {
                _model.armStartConfirm();
            }
        } else if (st == AquathlonModel.STATE_SUMMARY) {
            System.exit();
        } else {
            _model.pauseActiveLeg();
            AquathlonMenus.openPause(_model, _text);
        }
        return true;
    }

    private function onLapKey() as Boolean {
        var st = _model.state;
        if (st == AquathlonModel.STATE_READY || st == AquathlonModel.STATE_SUMMARY) {
            // Not handled: the system pops the view and the app closes.
            return false;
        }
        _model.handleLapAdvance();
        return true;
    }

    private function onUpKey() as Boolean {
        var st = _model.state;
        if (st == AquathlonModel.STATE_READY) {
            AquathlonMenus.openSettings(_model, _text);
        } else if (isPagedState(st)) {
            _model.prevPage();
        }
        return true;
    }

    private function onDownKey() as Boolean {
        if (isPagedState(_model.state)) {
            _model.nextPage();
        }
        return true;
    }

    private function isPagedState(st as Number) as Boolean {
        return st == AquathlonModel.STATE_RUN1 || st == AquathlonModel.STATE_RUN2 || st == AquathlonModel.STATE_SWIM;
    }

    // Touch is ignored on every screen of the app (menus have their own delegates).
    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        return true;
    }

    function onHold(clickEvent as WatchUi.ClickEvent) as Boolean {
        return true;
    }

    function onSwipe(swipeEvent as WatchUi.SwipeEvent) as Boolean {
        return true;
    }

    function onFlick(flickEvent as WatchUi.FlickEvent) as Boolean {
        return true;
    }

    function onDrag(dragEvent as WatchUi.DragEvent) as Boolean {
        return true;
    }
}
