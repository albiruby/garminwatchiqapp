import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class FieldNoteView extends WatchUi.View {
    var state as GameState;
    var okRect as Array<Number> = [0, 0, 0, 0];

    function initialize(st as GameState) {
        View.initialize();
        state = st;
    }

    function onUpdate(dc as Dc) as Void {
        var lay = new Layout(dc);
        PixelWidgets.drawGreenhouseBackdrop(dc, lay, true);

        var sp = state.lastHarvestSpecies;
        if (sp < 0 || sp >= GameConfig.TOTAL_SPECIES) { sp = 0; }

        dc.setColor(Theme.COL_AQUA, Graphics.COLOR_TRANSPARENT);
        var hdr = state.lastHarvestIsNew ? "NEW SPECIES!" : "HARVESTED!";
        dc.drawText(lay.cx, lay.headerY + 6, Theme.fntMd, hdr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Center Butter Cream specimen card
        var cardW = (lay.w * 64) / 100;
        var cardH = (lay.h * 52) / 100;
        var cardX = lay.cx - cardW / 2;
        var cardY = lay.cy - cardH / 2;
        PixelWidgets.drawSteppedPanel(dc, cardX, cardY, cardW, cardH, Theme.COL_CREAM, Theme.COL_BLACK);

        // Rarity badge
        var rar = SpeciesData.RARITIES[sp];
        var rarCol = Theme.getRarityColor(rar);
        dc.setColor(rarCol, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(lay.cx - 44, cardY + 10, 88, 20);
        dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, cardY + 20, Theme.fntXs, GameConfig.RARITY_NAMES[rar], Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Species sprite
        var bmp = SpriteLoader.getSpeciesBitmap(sp);
        if (bmp != null) {
            dc.drawBitmap(lay.cx - 16, cardY + 42, bmp);
        }

        // Species name & coin reward
        dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, cardY + cardH - 54, Theme.fntSm, SpeciesData.NAMES[sp], Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var rewardTxt = "+" + state.lastHarvestCoins.toString() + "C";
        if (state.lastHarvestVariant) { rewardTxt = rewardTxt + " *VAR*"; }
        dc.setColor(Theme.COL_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(lay.cx - 48, cardY + cardH - 34, 96, 22);
        dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, cardY + cardH - 23, Theme.fntSm, rewardTxt, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        okRect = PixelWidgets.getSingleButtonRect(lay);
        PixelWidgets.drawPrimaryButton(dc, okRect, "OK", true);
    }
}

class FieldNoteDelegate extends WatchUi.BehaviorDelegate {
    var state as GameState;

    function initialize(st as GameState) {
        BehaviorDelegate.initialize();
        state = st;
    }

    function dismiss() as Boolean {
        Theme.tapFeedback(state);
        if (state.isTaleComplete() && !state.hasSeenEnding()) {
            state.markEndingSeen();
            var ev = new EndingView(state);
            WatchUi.switchToView(ev, new EndingDelegate(ev, state), WatchUi.SLIDE_UP);
            return true;
        }
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    function onSelect() as Boolean { return dismiss(); }
    function onBack() as Boolean { return dismiss(); }
    function onTap(evt as ClickEvent) as Boolean { return dismiss(); }
}
