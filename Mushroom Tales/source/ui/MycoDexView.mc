import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class MycoDexView extends WatchUi.View {
    var state as GameState;
    var biomeIdx as Number = 0;
    var page as Number = 0; // 0 = first 6 species, 1 = next 6 species
    var selectedCell as Number = 0;
    var cellRects as Array<Array<Number>> = [];
    var dockRects as Array<Array<Number>> = [];

    function initialize(st as GameState) {
        View.initialize();
        state = st;
        biomeIdx = st.activeBiome;
    }

    function getSelectedSpeciesIdx() as Number {
        return (biomeIdx * GameConfig.SPECIES_PER_BIOME) + (page * 6) + selectedCell;
    }

    function onUpdate(dc as Dc) as Void {
        var lay = new Layout(dc);
        PixelWidgets.drawGreenhouseBackdrop(dc, lay, state.isNightModeOn() && state.isNightHour());

        var bName = GameConfig.BIOME_NAMES[biomeIdx];
        var bCount = state.getBiomeUniqueCount(biomeIdx);
        dc.setColor(Theme.COL_AQUA, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, lay.headerY + 6, Theme.fntSm, bName + " " + bCount.toString() + "/12", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 3x2 specimen tile grid
        var gridW = (lay.w * 72) / 100;
        var tileS = (gridW - 16) / 3;
        var startX = lay.cx - (tileS * 3 + 16) / 2;
        var startY = (lay.h * 24) / 100;
        cellRects = [];

        for (var i = 0; i < 6; i++) {
            var r = i / 3;
            var c = i % 3;
            var tx = startX + c * (tileS + 8);
            var ty = startY + r * (tileS + 8);
            var rect = [tx, ty, tileS, tileS];
            cellRects.add(rect);

            var spIdx = (biomeIdx * GameConfig.SPECIES_PER_BIOME) + (page * 6) + i;
            var found = (state.dex[spIdx] > 0);
            var fill = found ? Theme.COL_CREAM : Theme.COL_SHELF_DK;
            var border = (i == selectedCell) ? Theme.COL_CORAL : Theme.COL_BLACK;
            PixelWidgets.drawSteppedPanel(dc, tx, ty, tileS, tileS, fill, border);

            if (found) {
                var bmp = SpriteLoader.getSpeciesBitmap(spIdx);
                if (bmp != null) {
                    dc.drawBitmap(tx + tileS / 2 - 16, ty + tileS / 2 - 16, bmp);
                }
            } else {
                dc.setColor(Theme.COL_INK, Graphics.COLOR_TRANSPARENT);
                dc.drawText(tx + tileS / 2, ty + tileS / 2, Theme.fntMd, "?", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }

        // Selected specimen label strip
        var curSp = getSelectedSpeciesIdx();
        var label = (state.dex[curSp] > 0)
            ? (SpeciesData.NAMES[curSp] + " - " + GameConfig.RARITY_NAMES[SpeciesData.RARITIES[curSp]])
            : ((SpeciesData.IS_HIDDEN[curSp] == 1) ? "HIDDEN SPECIMEN" : "UNDISCOVERED");
        dc.setColor(Theme.COL_CREAM, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, (lay.h * 71) / 100, Theme.fntXs, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dockRects = PixelWidgets.getDockRects(lay);
        PixelWidgets.drawSecondaryButton(dc, dockRects[0], "<", false);
        PixelWidgets.drawPrimaryButton(dc, dockRects[1], "VIEW", true);
        PixelWidgets.drawSecondaryButton(dc, dockRects[2], ">", false);
    }
}

class MycoDexDelegate extends WatchUi.BehaviorDelegate {
    var view as MycoDexView;
    var state as GameState;

    function initialize(v as MycoDexView, st as GameState) {
        BehaviorDelegate.initialize();
        view = v;
        state = st;
    }

    function stepPage(dir as Number) as Void {
        var totalPages = GameConfig.BIOME_COUNT * 2;
        var cur = view.biomeIdx * 2 + view.page;
        cur = (cur + dir + totalPages) % totalPages;
        view.biomeIdx = cur / 2;
        view.page = cur % 2;
        view.selectedCell = 0;
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
    }

    function onPreviousPage() as Boolean {
        if (view.selectedCell > 0) { view.selectedCell -= 1; } else { stepPage(-1); }
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        if (view.selectedCell < 5) { view.selectedCell += 1; } else { stepPage(1); }
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onSelect() as Boolean {
        var sp = view.getSelectedSpeciesIdx();
        if (state.dex[sp] > 0) {
            Theme.tapFeedback(state);
            state.lastHarvestSpecies = sp;
            state.lastHarvestCoins = GameConfig.RARITY_COINS[SpeciesData.RARITIES[sp]];
            state.lastHarvestIsNew = false;
            state.lastHarvestVariant = (state.dex[sp] == 2);
            var fv = new FieldNoteView(state);
            WatchUi.pushView(fv, new FieldNoteDelegate(state), WatchUi.SLIDE_UP);
        }
        return true;
    }

    function onBack() as Boolean { WatchUi.popView(WatchUi.SLIDE_RIGHT); return true; }

    function onTap(evt as ClickEvent) as Boolean {
        var c = evt.getCoordinates();
        if (view.dockRects.size() == 3) {
            if (Layout.hitRect(c[0], c[1], view.dockRects[0])) { stepPage(-1); return true; }
            if (Layout.hitRect(c[0], c[1], view.dockRects[1])) { return onSelect(); }
            if (Layout.hitRect(c[0], c[1], view.dockRects[2])) { stepPage(1); return true; }
        }
        for (var i = 0; i < view.cellRects.size(); i++) {
            if (Layout.hitRect(c[0], c[1], view.cellRects[i])) {
                view.selectedCell = i;
                Theme.tapFeedback(state);
                WatchUi.requestUpdate();
                return true;
            }
        }
        return false;
    }
}
