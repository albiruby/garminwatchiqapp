import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class EndingView extends WatchUi.View {
    var state as GameState;
    var btnRects as Array<Array<Number>> = [];

    function initialize(st as GameState) {
        View.initialize();
        state = st;
    }

    function onUpdate(dc as Dc) as Void {
        var lay = new Layout(dc);
        PixelWidgets.drawGreenhouseBackdrop(dc, lay, true);

        dc.setColor(Theme.COL_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, lay.headerY + 6, Theme.fntMd, "TALE COMPLETE!", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var cardW = (lay.w * 66) / 100;
        var cardH = (lay.h * 46) / 100;
        var cardX = lay.cx - cardW / 2;
        var cardY = lay.cy - cardH / 2 - 4;
        PixelWidgets.drawSteppedPanel(dc, cardX, cardY, cardW, cardH, Theme.COL_CREAM, Theme.COL_GOLD);

        // Worldroot legendary sprite (#59)
        var bmp = SpriteLoader.getSpeciesBitmap(59);
        if (bmp != null) {
            dc.drawBitmap(lay.cx - 16, cardY + 18, bmp);
        }

        dc.setColor(Theme.COL_AQUA, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, cardY + cardH - 48, Theme.fntSm, "60/60 SPECIES", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var stats = state.daysPlayed.toString() + "D - " + (state.totalSteps / 1000).toString() + "K STEPS";
        dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, cardY + cardH - 22, Theme.fntXs, stats, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        btnRects = PixelWidgets.getTwoButtonRects(lay);
        PixelWidgets.drawPrimaryButton(dc, btnRects[0], "GARDEN", true);
        PixelWidgets.drawSecondaryButton(dc, btnRects[1], "NEW", false);
    }
}

class EndingDelegate extends WatchUi.BehaviorDelegate {
    var view as EndingView;
    var state as GameState;

    function initialize(v as EndingView, st as GameState) {
        BehaviorDelegate.initialize();
        view = v;
        state = st;
    }

    function onSelect() as Boolean { WatchUi.popView(WatchUi.SLIDE_DOWN); return true; }
    function onBack() as Boolean { WatchUi.popView(WatchUi.SLIDE_DOWN); return true; }

    function onTap(evt as ClickEvent) as Boolean {
        var c = evt.getCoordinates();
        if (view.btnRects.size() == 2) {
            if (Layout.hitRect(c[0], c[1], view.btnRects[0])) {
                WatchUi.popView(WatchUi.SLIDE_DOWN);
                return true;
            }
            if (Layout.hitRect(c[0], c[1], view.btnRects[1])) {
                SaveManager.clearAll();
                state.resetNewTale();
                state.persist();
                WatchUi.popView(WatchUi.SLIDE_DOWN);
                return true;
            }
        }
        return false;
    }
}
