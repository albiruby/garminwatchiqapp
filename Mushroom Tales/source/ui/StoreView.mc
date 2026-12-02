import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class StoreView extends WatchUi.View {
    var state as GameState;
    var selected as Number = 0;
    var rowRects as Array<Array<Number>> = [];
    var btnRects as Array<Array<Number>> = [];

    function initialize(st as GameState) {
        View.initialize();
        state = st;
    }

    function onUpdate(dc as Dc) as Void {
        var lay = new Layout(dc);
        PixelWidgets.drawGreenhouseBackdrop(dc, lay, state.isNightModeOn() && state.isNightHour());

        dc.setColor(Theme.COL_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, lay.headerY + 6, Theme.fntMd, "STORE " + state.coins.toString() + "C", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        rowRects = [];
        var startY = (lay.h * 25) / 100;
        var rowH = (lay.h * 14) / 100;
        var gap = 8;

        for (var slot = 0; slot < 3; slot++) {
            var idx = (selected + slot) % GameConfig.STORE_COUNT;
            var ry = startY + slot * (rowH + gap);
            var rw = (lay.safeWidthAt(ry + rowH / 2, 22) * 90) / 100;
            var rx = lay.cx - rw / 2;
            rowRects.add([rx, ry, rw, rowH]);

            var border = (slot == 0) ? Theme.COL_CORAL : Theme.COL_INK;
            PixelWidgets.drawSteppedPanel(dc, rx, ry, rw, rowH, Theme.COL_BG, border);

            dc.setColor(Theme.COL_CREAM, Graphics.COLOR_TRANSPARENT);
            dc.drawText(rx + 12, ry + rowH / 2, Theme.fntSm, GameConfig.STORE_NAMES[idx], Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

            var statusTxt = GameConfig.STORE_COSTS[idx].toString() + "C";
            var statusCol = Theme.COL_GOLD;
            if (state.ownsItem(idx)) {
                statusTxt = (idx < 2) ? "OWNED" : (state.isItemActive(idx) ? "ON" : "OFF");
                statusCol = state.isItemActive(idx) ? Theme.COL_GREEN : Theme.COL_MINT;
            }
            dc.setColor(statusCol, Graphics.COLOR_TRANSPARENT);
            dc.drawText(rx + rw - 12, ry + rowH / 2, Theme.fntSm, statusTxt, Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        btnRects = PixelWidgets.getTwoButtonRects(lay);
        var actLbl = state.ownsItem(selected) ? "USE" : "BUY";
        PixelWidgets.drawPrimaryButton(dc, btnRects[0], actLbl, true);
        PixelWidgets.drawSecondaryButton(dc, btnRects[1], "BACK", false);
    }
}

class StoreDelegate extends WatchUi.BehaviorDelegate {
    var view as StoreView;
    var state as GameState;

    function initialize(v as StoreView, st as GameState) {
        BehaviorDelegate.initialize();
        view = v;
        state = st;
    }

    function onPreviousPage() as Boolean {
        view.selected = (view.selected + GameConfig.STORE_COUNT - 1) % GameConfig.STORE_COUNT;
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        view.selected = (view.selected + 1) % GameConfig.STORE_COUNT;
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onSelect() as Boolean {
        if (state.buyOrToggleStore(view.selected)) {
            Theme.tapFeedback(state);
            WatchUi.requestUpdate();
        }
        return true;
    }

    function onBack() as Boolean { WatchUi.popView(WatchUi.SLIDE_RIGHT); return true; }

    function onTap(evt as ClickEvent) as Boolean {
        var c = evt.getCoordinates();
        if (view.btnRects.size() == 2) {
            if (Layout.hitRect(c[0], c[1], view.btnRects[0])) { return onSelect(); }
            if (Layout.hitRect(c[0], c[1], view.btnRects[1])) { WatchUi.popView(WatchUi.SLIDE_RIGHT); return true; }
        }
        for (var i = 0; i < view.rowRects.size(); i++) {
            if (Layout.hitRect(c[0], c[1], view.rowRects[i])) {
                view.selected = (view.selected + i) % GameConfig.STORE_COUNT;
                Theme.tapFeedback(state);
                WatchUi.requestUpdate();
                return true;
            }
        }
        return false;
    }
}
