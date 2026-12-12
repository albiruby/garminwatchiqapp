import Toybox.Lang;
import Toybox.WatchUi;

// Menu titles are kept short: Menu2 on the round 390 px screen cuts long titles
// ("ish Race & S..."), so details go in the sub-label instead.
module AquathlonMenus {

    function openSettings(model as AquathlonModel, text as AquathlonText) as Void {
        var menu = new WatchUi.Menu2({:title => text.settingsTitle});
        menu.addItem(new WatchUi.MenuItem(text.menuPool, model.formatPoolLabel(), :pool_len, null));
        menu.addItem(new WatchUi.ToggleMenuItem(
            text.menuSaveTrans,
            {:enabled => text.menuFiles5, :disabled => text.menuFiles3},
            :save_trans,
            model.saveTransitions,
            null
        ));
        WatchUi.pushView(menu, new AquathlonSettingsDelegate(model), WatchUi.SLIDE_UP);
    }

    function openPause(model as AquathlonModel, text as AquathlonText) as Void {
        var menu = new WatchUi.Menu2({:title => text.pauseTitle});
        menu.addItem(new WatchUi.MenuItem(text.menuResume, null, :resume, null));
        if (model.state == AquathlonModel.STATE_SWIM) {
            menu.addItem(new WatchUi.MenuItem(text.menuToT2, text.menuToT2Sub, :finish_swim, null));
            if (model.canUndoLength()) {
                menu.addItem(new WatchUi.MenuItem(text.menuUndoLen, text.menuUndoLenSub, :undo_len, null));
            }
        }
        menu.addItem(new WatchUi.MenuItem(text.menuFinish, text.menuFinishSub, :finish_save, null));
        menu.addItem(new WatchUi.MenuItem(text.menuDiscard, text.menuDiscardSub, :finish_discard, null));
        WatchUi.pushView(menu, new AquathlonPauseDelegate(model, text), WatchUi.SLIDE_UP);
    }

    function openDiscardConfirm(model as AquathlonModel, text as AquathlonText) as Void {
        var menu = new WatchUi.Menu2({:title => text.discardPrompt});
        menu.addItem(new WatchUi.MenuItem(text.menuCancel, null, :discard_no, null));
        menu.addItem(new WatchUi.MenuItem(text.menuDiscardYes, text.menuDiscardYesSub, :discard_yes, null));
        WatchUi.pushView(menu, new AquathlonDiscardDelegate(model), WatchUi.SLIDE_UP);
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
            _model.cyclePoolLength();
            item.setSubLabel(_model.formatPoolLabel());
        } else if (id == :save_trans) {
            // Read the toggle's own state so the setting can never drift from what is shown.
            if (item instanceof WatchUi.ToggleMenuItem) {
                _model.setSaveTransitions(item.isEnabled());
            }
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class AquathlonPauseDelegate extends WatchUi.Menu2InputDelegate {
    private var _model as AquathlonModel;
    private var _text as AquathlonText;

    function initialize(model as AquathlonModel, text as AquathlonText) {
        Menu2InputDelegate.initialize();
        _model = model;
        _text = text;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :resume) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            _model.resumeActiveLeg();
        } else if (id == :finish_swim) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            _model.finishSwim();
        } else if (id == :undo_len) {
            _model.undoSwimLength();
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            _model.resumeActiveLeg();
        } else if (id == :finish_save) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            _model.finishRace(true);
        } else if (id == :finish_discard) {
            AquathlonMenus.openDiscardConfirm(_model, _text);
        }
    }

    // BACK on the pause menu = resume (never closes the app).
    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        _model.resumeActiveLeg();
    }
}

class AquathlonDiscardDelegate extends WatchUi.Menu2InputDelegate {
    private var _model as AquathlonModel;

    function initialize(model as AquathlonModel) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item.getId() == :discard_yes) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // discard confirm
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // pause menu
            _model.finishRace(false);
        } else {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
    }

    // BACK here returns to the pause menu, not out of the app.
    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}
