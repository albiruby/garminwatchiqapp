import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! SCR-05. Haptic toggle and a two-step save reset (arm the row, then a system dialog).
class SettingsView extends WatchUi.View {
    private var _row as Number = 0;
    private var _armed as Boolean = false;
    private var _done as Boolean = false;

    function initialize() {
        View.initialize();
    }

    function move() as Void {
        _row = 1 - _row;
        _armed = false;
        _done = false;
        WatchUi.requestUpdate();
    }

    function activate() as Void {
        var s = harbor();
        _done = false;
        if (_row == 0) {
            s.haptic = !s.haptic;
            StorageManager.save(s);
            Ui.buzz(s, 40, 80);
        } else if (!_armed) {
            _armed = true;
        } else {
            _armed = false;
            WatchUi.pushView(new WatchUi.Confirmation(Ui.str(Rez.Strings.ResetConfirm)), new ResetDelegate(self), WatchUi.SLIDE_IMMEDIATE);
        }
        WatchUi.requestUpdate();
    }

    //! A tap picks its row and acts on it.
    function tap(y as Number, height as Number) as Void {
        var row = y < height / 2 ? 0 : 1;
        if (row != _row) { move(); }
        activate();
    }

    function onResetDone() as Void {
        _done = true;
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc);
        var w = dc.getWidth();
        Ui.text(dc, w * 18 / 100, Ui.medium(), Ui.str(Rez.Strings.MenuSettings), 0xFFD23F);
        row(dc, 0, w * 40 / 100, Ui.str(harbor().haptic ? Rez.Strings.HapticOn : Rez.Strings.HapticOff), Palette.TEXT);
        row(dc, 1, w * 60 / 100, Ui.str(_done ? Rez.Strings.ResetDone : (_armed ? Rez.Strings.ResetArm : Rez.Strings.Reset)), _armed ? 0xF2545B : Palette.TEXT);
    }

    private function row(dc as Dc, index as Number, y as Number, label as String, color as Number) as Void {
        var w = dc.getWidth();
        if (index == _row) {
            dc.setColor(Palette.blend(Palette.currentSea(), Palette.FOAM, 22), Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(w * 6 / 100, y - 28, w * 88 / 100, 56, 14);
        }
        Ui.text(dc, y, Ui.medium(), label, color);
    }
}

class SettingsDelegate extends WatchUi.BehaviorDelegate {
    private var _view as SettingsView;

    function initialize(view as SettingsView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.move();
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.move();
        return true;
    }

    function onKey(event as KeyEvent) as Boolean {
        if (event.getKey() != WatchUi.KEY_ENTER) { return false; }
        _view.activate();
        return true;
    }

    function onTap(event as ClickEvent) as Boolean {
        _view.tap(event.getCoordinates()[1], System.getDeviceSettings().screenHeight);
        return true;
    }
}

class ResetDelegate extends WatchUi.ConfirmationDelegate {
    private var _view as SettingsView;

    function initialize(view as SettingsView) {
        ConfirmationDelegate.initialize();
        _view = view;
    }

    function onResponse(response as Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            (Application.getApp() as TinyLighthouseApp).reset();
            _view.onResetDone();
        }
        return true;
    }
}
