import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class MenuView extends WatchUi.View {
    var state as GameState;
    var selected as Number = 0;
    var rowRects as Array<Array<Number>> = [];
    var backRect as Array<Number> = [0, 0, 0, 0];
    const ITEMS = ["QUESTS", "STORE", "BIOMES", "SETTINGS"];

    function initialize(st as GameState) {
        View.initialize();
        state = st;
    }

    function onUpdate(dc as Dc) as Void {
        var lay = new Layout(dc);
        PixelWidgets.drawGreenhouseBackdrop(dc, lay, state.isNightModeOn() && state.isNightHour());

        dc.setColor(Theme.COL_CREAM, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, lay.headerY + 4, Theme.fntMd, "MENU", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        rowRects = [];
        var startY = (lay.h * 24) / 100;
        var rowH = (lay.h * 11) / 100;
        var gap = 8;

        for (var i = 0; i < ITEMS.size(); i++) {
            var ry = startY + i * (rowH + gap);
            var rw = (lay.safeWidthAt(ry + rowH / 2, 26) * 88) / 100;
            var rx = lay.cx - rw / 2;
            var rect = [rx, ry, rw, rowH];
            rowRects.add(rect);

            if (i == selected) {
                PixelWidgets.drawSteppedPanel(dc, rx, ry, rw, rowH, Theme.COL_CORAL, Theme.COL_GOLD);
                dc.setColor(Theme.COL_CREAM, Graphics.COLOR_TRANSPARENT);
                dc.drawText(lay.cx, ry + rowH / 2, Theme.fntSm, "> " + ITEMS[i], Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            } else {
                dc.setColor(Theme.COL_MINT, Graphics.COLOR_TRANSPARENT);
                dc.drawText(lay.cx, ry + rowH / 2, Theme.fntSm, ITEMS[i], Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }

        backRect = PixelWidgets.getSingleButtonRect(lay);
        PixelWidgets.drawSecondaryButton(dc, backRect, "BACK", false);
    }
}

class MenuDelegate extends WatchUi.BehaviorDelegate {
    var view as MenuView;
    var state as GameState;

    function initialize(v as MenuView, st as GameState) {
        BehaviorDelegate.initialize();
        view = v;
        state = st;
    }

    function onPreviousPage() as Boolean {
        view.selected = (view.selected + 3) % 4;
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        view.selected = (view.selected + 1) % 4;
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function openSelected() as Boolean {
        Theme.tapFeedback(state);
        switch (view.selected) {
            case 0:
                var qv = new QuestsView(state);
                WatchUi.pushView(qv, new QuestsDelegate(qv, state), WatchUi.SLIDE_LEFT);
                break;
            case 1:
                var sv = new StoreView(state);
                WatchUi.pushView(sv, new StoreDelegate(sv, state), WatchUi.SLIDE_LEFT);
                break;
            case 2:
                var bv = new BiomesView(state);
                WatchUi.pushView(bv, new BiomesDelegate(bv, state), WatchUi.SLIDE_LEFT);
                break;
            case 3:
                var stv = new SettingsView(state);
                WatchUi.pushView(stv, new SettingsDelegate(stv, state), WatchUi.SLIDE_LEFT);
                break;
        }
        return true;
    }

    function onSelect() as Boolean { return openSelected(); }
    function onBack() as Boolean { WatchUi.popView(WatchUi.SLIDE_DOWN); return true; }

    function onTap(evt as ClickEvent) as Boolean {
        var c = evt.getCoordinates();
        if (Layout.hitRect(c[0], c[1], view.backRect)) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            return true;
        }
        for (var i = 0; i < view.rowRects.size(); i++) {
            if (Layout.hitRect(c[0], c[1], view.rowRects[i])) {
                view.selected = i;
                return openSelected();
            }
        }
        return false;
    }
}
