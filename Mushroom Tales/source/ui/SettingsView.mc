import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class SettingsView extends WatchUi.View {
    var state as GameState;
    var selected as Number = 0;
    var confirmReset as Boolean = false;
    var rowRects as Array<Array<Number>> = [];
    var backRect as Array<Number> = [0, 0, 0, 0];

    function initialize(st as GameState) {
        View.initialize();
        state = st;
    }

    function onUpdate(dc as Dc) as Void {
        var lay = new Layout(dc);
        PixelWidgets.drawGreenhouseBackdrop(dc, lay, state.isNightModeOn() && state.isNightHour());

        dc.setColor(Theme.COL_CREAM, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, lay.headerY, Theme.fntMd, "SETTINGS", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var status = state.getTotalUniqueSpecies().toString() + "/60 - " + (state.saveOk ? "SAVE OK" : "SAVE ERR");
        dc.setColor(Theme.COL_AQUA, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, lay.subHeaderY, Theme.fntXs, status, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        rowRects = [];
        var labels = [
            "VIBRATE",
            "NIGHT MODE",
            confirmReset ? "CONFIRM RESET?" : "RESET TALE"
        ];
        var vals = [
            state.isVibrateOn() ? "ON" : "OFF",
            state.isNightModeOn() ? "ON" : "OFF",
            ""
        ];

        var startY = (lay.h * 27) / 100;
        var rowH = (lay.h * 13) / 100;
        var gap = 8;

        for (var i = 0; i < 3; i++) {
            var ry = startY + i * (rowH + gap);
            var rw = (lay.safeWidthAt(ry + rowH / 2, 22) * 88) / 100;
            var rx = lay.cx - rw / 2;
            rowRects.add([rx, ry, rw, rowH]);

            var border = (i == selected) ? Theme.COL_CORAL : Theme.COL_CREAM;
            PixelWidgets.drawSteppedPanel(dc, rx, ry, rw, rowH, Theme.COL_BG, border);

            dc.setColor((i == 2) ? Theme.COL_CORAL : Theme.COL_CREAM, Graphics.COLOR_TRANSPARENT);
            dc.drawText(rx + 12, ry + rowH / 2, Theme.fntSm, labels[i], Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

            if (vals[i].length() > 0) {
                dc.setColor(vals[i].equals("ON") ? Theme.COL_GREEN : Theme.COL_INK, Graphics.COLOR_TRANSPARENT);
                dc.drawText(rx + rw - 12, ry + rowH / 2, Theme.fntSm, vals[i], Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }

        backRect = PixelWidgets.getSingleButtonRect(lay);
        PixelWidgets.drawSecondaryButton(dc, backRect, "BACK", false);
    }
}

class SettingsDelegate extends WatchUi.BehaviorDelegate {
    var view as SettingsView;
    var state as GameState;

    function initialize(v as SettingsView, st as GameState) {
        BehaviorDelegate.initialize();
        view = v;
        state = st;
    }

    function onPreviousPage() as Boolean {
        view.selected = (view.selected + 2) % 3;
        view.confirmReset = false;
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        view.selected = (view.selected + 1) % 3;
        view.confirmReset = false;
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onSelect() as Boolean {
        Theme.tapFeedback(state);
        if (view.selected == 0) {
            state.toggleVibrate();
        } else if (view.selected == 1) {
            state.toggleNightMode();
        } else {
            if (!view.confirmReset) {
                view.confirmReset = true;
            } else {
                SaveManager.clearAll();
                state.resetNewTale();
                state.persist();
                view.confirmReset = false;
            }
        }
        WatchUi.requestUpdate();
        return true;
    }

    function onBack() as Boolean { WatchUi.popView(WatchUi.SLIDE_RIGHT); return true; }

    function onTap(evt as ClickEvent) as Boolean {
        var c = evt.getCoordinates();
        if (Layout.hitRect(c[0], c[1], view.backRect)) { WatchUi.popView(WatchUi.SLIDE_RIGHT); return true; }
        for (var i = 0; i < view.rowRects.size(); i++) {
            if (Layout.hitRect(c[0], c[1], view.rowRects[i])) {
                view.selected = i;
                return onSelect();
            }
        }
        return false;
    }
}
