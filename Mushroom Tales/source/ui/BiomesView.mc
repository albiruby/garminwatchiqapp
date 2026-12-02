import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class BiomesView extends WatchUi.View {
    var state as GameState;
    var selected as Number = 0;
    var rowRects as Array<Array<Number>> = [];
    var backRect as Array<Number> = [0, 0, 0, 0];

    function initialize(st as GameState) {
        View.initialize();
        state = st;
        selected = st.activeBiome;
    }

    function onUpdate(dc as Dc) as Void {
        var lay = new Layout(dc);
        PixelWidgets.drawGreenhouseBackdrop(dc, lay, state.isNightModeOn() && state.isNightHour());

        dc.setColor(Theme.COL_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, lay.headerY + 6, Theme.fntMd, "BIOMES " + state.getUnlockedBiomeCount().toString() + "/5", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        rowRects = [];
        var startY = (lay.h * 25) / 100;
        var rowH = (lay.h * 14) / 100;
        var gap = 8;

        for (var slot = 0; slot < 3; slot++) {
            var b = (selected + slot) % GameConfig.BIOME_COUNT;
            var ry = startY + slot * (rowH + gap);
            var rw = (lay.safeWidthAt(ry + rowH / 2, 22) * 90) / 100;
            var rx = lay.cx - rw / 2;
            rowRects.add([rx, ry, rw, rowH]);

            var unlocked = state.isBiomeUnlocked(b);
            var isSel = (slot == 0);
            var fill = isSel ? Theme.COL_CORAL : Theme.COL_BG;
            var border = isSel ? Theme.COL_GOLD : Theme.COL_INK;
            PixelWidgets.drawSteppedPanel(dc, rx, ry, rw, rowH, fill, border);

            var txt = GameConfig.BIOME_NAMES[b] + " " + (unlocked ? (state.getBiomeUniqueCount(b).toString() + "/12") : "LOCK");
            var col = isSel ? Theme.COL_BLACK : (unlocked ? Theme.COL_CREAM : Theme.COL_INK);
            dc.setColor(col, Graphics.COLOR_TRANSPARENT);
            dc.drawText(lay.cx, ry + rowH / 2, Theme.fntSm, (isSel ? "> " : "") + txt, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        backRect = PixelWidgets.getSingleButtonRect(lay);
        PixelWidgets.drawSecondaryButton(dc, backRect, "BACK", false);
    }
}

class BiomesDelegate extends WatchUi.BehaviorDelegate {
    var view as BiomesView;
    var state as GameState;

    function initialize(v as BiomesView, st as GameState) {
        BehaviorDelegate.initialize();
        view = v;
        state = st;
    }

    function onPreviousPage() as Boolean {
        view.selected = (view.selected + GameConfig.BIOME_COUNT - 1) % GameConfig.BIOME_COUNT;
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        view.selected = (view.selected + 1) % GameConfig.BIOME_COUNT;
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onSelect() as Boolean {
        if (state.isBiomeUnlocked(view.selected)) {
            state.activeBiome = view.selected;
            SpriteLoader.clearCache();
            state.persist();
            Theme.tapFeedback(state);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }

    function onBack() as Boolean { WatchUi.popView(WatchUi.SLIDE_RIGHT); return true; }

    function onTap(evt as ClickEvent) as Boolean {
        var c = evt.getCoordinates();
        if (Layout.hitRect(c[0], c[1], view.backRect)) { WatchUi.popView(WatchUi.SLIDE_RIGHT); return true; }
        for (var i = 0; i < view.rowRects.size(); i++) {
            if (Layout.hitRect(c[0], c[1], view.rowRects[i])) {
                view.selected = (view.selected + i) % GameConfig.BIOME_COUNT;
                return onSelect();
            }
        }
        return false;
    }
}
