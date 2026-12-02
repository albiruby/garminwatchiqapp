import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class GardenView extends WatchUi.View {
    var state as GameState;
    var selectedPot as Number = 0;
    var potRects as Array<Array<Number>> = [];
    var dockRects as Array<Array<Number>> = [];

    function initialize(st as GameState) {
        View.initialize();
        state = st;
    }

    function onShow() as Void {
        Theme.loadFonts();
        ActivityEngine.syncFromWatch(state);
    }

    function getPrimaryActionLabel() as String {
        var st = state.getPotState(selectedPot);
        if (st == GameConfig.POT_LOCKED) { return "UNLOCK"; }
        if (st == GameConfig.POT_EMPTY)  { return "PLANT"; }
        if (st == GameConfig.POT_BLOOM)  { return "HARVEST"; }
        return "WATER";
    }

    function onUpdate(dc as Dc) as Void {
        var lay = new Layout(dc);
        var dim = state.isNightModeOn() && state.isNightHour();
        PixelWidgets.drawGreenhouseBackdrop(dc, lay, dim);

        // Top HUD: Title + Coins + Collection count
        dc.setColor(Theme.COL_CREAM, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, lay.headerY, Theme.fntSm, "MUSHROOM TALES", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var hudStr = state.coins.toString() + "C   " + state.getTotalUniqueSpecies().toString() + "/60";
        dc.setColor(Theme.COL_AQUA, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, lay.subHeaderY, Theme.fntSm, hudStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 2x2 Zen Garden Pot Grid safely inside central circle
        var gridW = (lay.w * 72) / 100;
        var gridH = lay.contentBottom - lay.contentTop;
        var gapX = 12;
        var gapY = 8;
        var cellW = (gridW - gapX) / 2;
        var cellH = (gridH - gapY) / 2;
        var startX = lay.cx - gridW / 2;
        var startY = lay.contentTop;

        potRects = [
            [startX, startY, cellW, cellH],
            [startX + cellW + gapX, startY, cellW, cellH],
            [startX, startY + cellH + gapY, cellW, cellH],
            [startX + cellW + gapX, startY + cellH + gapY, cellW, cellH]
        ];

        for (var p = 0; p < GameConfig.POT_COUNT; p++) {
            PixelWidgets.drawPotSlot(dc, potRects[p], p, state, (p == selectedPot));
        }

        // Bottom 3-button dock: DEX | PLANT/WATER/HARVEST | MENU
        dockRects = PixelWidgets.getDockRects(lay);
        PixelWidgets.drawSecondaryButton(dc, dockRects[0], "DEX", false);
        PixelWidgets.drawPrimaryButton(dc, dockRects[1], getPrimaryActionLabel(), true);
        PixelWidgets.drawSecondaryButton(dc, dockRects[2], "MENU", false);
    }
}

class GardenDelegate extends WatchUi.BehaviorDelegate {
    var view as GardenView;
    var state as GameState;

    function initialize(v as GardenView, st as GameState) {
        BehaviorDelegate.initialize();
        view = v;
        state = st;
    }

    function onPreviousPage() as Boolean {
        view.selectedPot = (view.selectedPot + GameConfig.POT_COUNT - 1) % GameConfig.POT_COUNT;
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        view.selectedPot = (view.selectedPot + 1) % GameConfig.POT_COUNT;
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onMenu() as Boolean {
        openMenu();
        return true;
    }

    function onSelect() as Boolean {
        return triggerPotAction(view.selectedPot);
    }

    function onTap(evt as ClickEvent) as Boolean {
        var coords = evt.getCoordinates();
        var tx = coords[0];
        var ty = coords[1];

        // Check bottom dock buttons first
        if (view.dockRects.size() == 3) {
            if (Layout.hitRect(tx, ty, view.dockRects[0])) {
                openDex();
                return true;
            }
            if (Layout.hitRect(tx, ty, view.dockRects[1])) {
                return triggerPotAction(view.selectedPot);
            }
            if (Layout.hitRect(tx, ty, view.dockRects[2])) {
                openMenu();
                return true;
            }
        }

        // Check 2x2 pot taps: tap unselected pot to select; tap selected pot to act!
        for (var p = 0; p < view.potRects.size(); p++) {
            if (Layout.hitRect(tx, ty, view.potRects[p])) {
                if (view.selectedPot == p) {
                    return triggerPotAction(p);
                } else {
                    view.selectedPot = p;
                    Theme.tapFeedback(state);
                    WatchUi.requestUpdate();
                    return true;
                }
            }
        }
        return false;
    }

    function triggerPotAction(p as Number) as Boolean {
        var st = state.getPotState(p);
        if (st == GameConfig.POT_LOCKED) {
            Theme.tapFeedback(state);
            var sv = new StoreView(state);
            WatchUi.pushView(sv, new StoreDelegate(sv, state), WatchUi.SLIDE_UP);
            return true;
        }
        if (st == GameConfig.POT_EMPTY) {
            if (state.plantPot(p)) {
                Theme.tapFeedback(state);
                WatchUi.requestUpdate();
            }
            return true;
        }
        if (st == GameConfig.POT_BLOOM) {
            if (state.harvestPot(p)) {
                Theme.tapFeedback(state);
                var fv = new FieldNoteView(state);
                WatchUi.pushView(fv, new FieldNoteDelegate(state), WatchUi.SLIDE_UP);
            }
            return true;
        }
        // SPORE or SPROUT -> Water
        if (state.waterPot(p)) {
            Theme.tapFeedback(state);
            WatchUi.requestUpdate();
        }
        return true;
    }

    function openDex() as Void {
        Theme.tapFeedback(state);
        var dv = new MycoDexView(state);
        WatchUi.pushView(dv, new MycoDexDelegate(dv, state), WatchUi.SLIDE_LEFT);
    }

    function openMenu() as Void {
        Theme.tapFeedback(state);
        var mv = new MenuView(state);
        WatchUi.pushView(mv, new MenuDelegate(mv, state), WatchUi.SLIDE_UP);
    }
}
