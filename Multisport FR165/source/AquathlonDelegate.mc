import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class AquathlonDelegate extends WatchUi.BehaviorDelegate {
    private var _model as AquathlonModel;

    function initialize(model as AquathlonModel) {
        BehaviorDelegate.initialize();
        _model = model;
    }

    function onSelect() as Boolean {
        var st = _model.state;
        if (st == AquathlonModel.STATE_READY) {
            if (_model.isGpsReady() || _model.isStartConfirmActive()) {
                _model.startRace();
            } else {
                _model.armStartConfirm();
            }
            return true;
        } else if (st == AquathlonModel.STATE_SUMMARY) {
            System.exit();
        } else {
            _model.pauseActiveLeg();
            openPauseMenu();
            return true;
        }
    }

    function onBack() as Boolean {
        var st = _model.state;
        if (st == AquathlonModel.STATE_READY || st == AquathlonModel.STATE_SUMMARY) {
            return false;
        }
        _model.handleLapAdvance();
        return true;
    }

    function onMenu() as Boolean {
        if (_model.state == AquathlonModel.STATE_READY) {
            openSettingsMenu();
            return true;
        }
        return false;
    }

    function onPreviousPage() as Boolean {
        var st = _model.state;
        if (st == AquathlonModel.STATE_READY) {
            openSettingsMenu();
            return true;
        } else if (st == AquathlonModel.STATE_RUN1 || st == AquathlonModel.STATE_RUN2 || st == AquathlonModel.STATE_SWIM) {
            _model.prevPage();
            return true;
        }
        return false;
    }

    function onNextPage() as Boolean {
        var st = _model.state;
        if (st == AquathlonModel.STATE_RUN1 || st == AquathlonModel.STATE_RUN2 || st == AquathlonModel.STATE_SWIM) {
            _model.nextPage();
            return true;
        }
        return false;
    }

    // Swallow accidental water taps & swipes during Swim
    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        if (_model.state == AquathlonModel.STATE_SWIM) {
            return true;
        }
        return false;
    }

    function onSwipe(swipeEvent as WatchUi.SwipeEvent) as Boolean {
        if (_model.state == AquathlonModel.STATE_SWIM) {
            return true;
        }
        return false;
    }

    private function openSettingsMenu() as Void {
        var menu = new WatchUi.Menu2({:title => WatchUi.loadResource(Rez.Strings.SettingsTitle) as String});
        menu.addItem(new WatchUi.MenuItem(
            "Pool Length",
            _model.formatPoolLabel(),
            :pool_len,
            null
        ));
        menu.addItem(new WatchUi.ToggleMenuItem(
            "Save T1/T2 FIT",
            {:enabled => "5 FIT files", :disabled => "3 FIT (Clean)"},
            :save_trans,
            _model.saveTransitions,
            null
        ));
        WatchUi.pushView(menu, new AquathlonSettingsDelegate(_model), WatchUi.SLIDE_UP);
    }

    private function openPauseMenu() as Void {
        var menu = new WatchUi.Menu2({:title => WatchUi.loadResource(Rez.Strings.PauseTitle) as String});
        menu.addItem(new WatchUi.MenuItem("Resume", null, :resume, null));
        if (_model.state == AquathlonModel.STATE_SWIM) {
            menu.addItem(new WatchUi.MenuItem("Finish Swim > T2", "Save swim leg", :finish_swim, null));
        }
        menu.addItem(new WatchUi.MenuItem("Finish Race & Save", "Save current leg", :finish_save, null));
        menu.addItem(new WatchUi.MenuItem("Finish Race (Discard Leg)", "Keep prior legs", :finish_discard, null));
        WatchUi.pushView(menu, new AquathlonPauseDelegate(_model), WatchUi.SLIDE_UP);
    }
}

class AquathlonSettingsDelegate extends WatchUi.Menu2InputDelegate {
    private var _model as AquathlonModel;

    function initialize(model as AquathlonModel) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :pool_len) {
            var cur = _model.poolLengthM;
            var next = 25.0f;
            if (cur == 25.0f) {
                next = 50.0f;
            } else if (cur == 50.0f) {
                next = 20.0f;
            } else if (cur == 20.0f) {
                next = 33.3f;
            } else {
                next = 25.0f;
            }
            _model.setPoolLength(next);
            item.setSubLabel(_model.formatPoolLabel());
        } else if (id == :save_trans) {
            _model.toggleSaveTransitions();
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class AquathlonPauseDelegate extends WatchUi.Menu2InputDelegate {
    private var _model as AquathlonModel;

    function initialize(model as AquathlonModel) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :resume) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            _model.resumeActiveLeg();
        } else if (id == :finish_swim) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            _model.finishSwim();
        } else if (id == :finish_save) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            _model.finishRace(true);
        } else if (id == :finish_discard) {
            var menu = new WatchUi.Menu2({:title => WatchUi.loadResource(Rez.Strings.DiscardPrompt) as String});
            menu.addItem(new WatchUi.MenuItem("Cancel", null, :discard_no, null));
            menu.addItem(new WatchUi.MenuItem("Discard Leg", "Keep prior legs", :discard_yes, null));
            WatchUi.pushView(menu, new AquathlonDiscardMenuDelegate(_model), WatchUi.SLIDE_UP);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        _model.resumeActiveLeg();
    }
}

class AquathlonDiscardMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _model as AquathlonModel;

    function initialize(model as AquathlonModel) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item.getId() == :discard_yes) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // discard menu
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // pause menu
            _model.finishRace(false);
        } else {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}
