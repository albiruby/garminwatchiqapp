import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class ResultView extends WatchUi.View {
    var engine as BattleEngine;
    var sel as Number = 0;
    var pSpans as Array<Number>? = null;
    var pPal as Array<Number>? = null;
    var eSpans as Array<Number>? = null;
    var ePal as Array<Number>? = null;
    var boxRect as Array<Number> = [0, 0, 0, 0];

    function initialize(eng as BattleEngine) { View.initialize(); engine = eng; }

    function onShow() as Void {
        pSpans = DinoSprites.decodeSpans(engine.playerDex);
        pPal   = DinoSprites.getPalette(engine.playerDex);
        eSpans = DinoSprites.decodeSpans(engine.enemyDex);
        ePal   = DinoSprites.getPalette(engine.enemyDex);
    }

    function onHide() as Void { pSpans = null; pPal = null; eSpans = null; ePal = null; }
    function toggleSel() as Void { sel = 1 - sel; WatchUi.requestUpdate(); }

    function activateSel() as Void {
        if (sel == 0) {
            var bv = new BattleView(new BattleEngine(engine.playerDex, engine.enemyDex));
            WatchUi.switchToView(bv, new BattleDelegate(bv), WatchUi.SLIDE_RIGHT);
        } else {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(UiLayout.COL_BG, UiLayout.COL_BG);
        dc.clear();

        var fTitle = UiLayout.fontTitle(w);
        var fTiny  = UiLayout.fontTiny(w);
        var fSmall = UiLayout.fontSmall(w);
        var px = DinoRenderer.pixelScale(w);

        dc.setColor(engine.playerWon ? UiLayout.COL_GOLD : UiLayout.COL_HP_LOW, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 11) / 100, fTitle, engine.playerWon ? "VICTORY!" : "DEFEAT", Graphics.TEXT_JUSTIFY_CENTER);
        DinoRenderer.drawDino(dc, pSpans, pPal, (w * 32) / 100, (h * 37) / 100, px, true, false);
        DinoRenderer.drawDino(dc, eSpans, ePal, (w * 68) / 100, (h * 37) / 100, px, false, false);

        dc.setColor(UiLayout.COL_AMBER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 53) / 100, fTiny, "+" + engine.rewardCoins + "C  " + engine.turns + " TURNS", Graphics.TEXT_JUSTIFY_CENTER);

        var y0 = (h * 62) / 100;
        var y1 = (h * 84) / 100;
        var sr = UiLayout.safeRectX(w, h, y0, y1, 22);
        boxRect = [sr[0], y0, sr[1], y1 - y0];
        UiLayout.drawBox(dc, sr[0], y0, sr[1], y1 - y0, UiLayout.COL_AMBER);

        var rowH = (y1 - y0 - 6) / 2;
        var opts = ["REMATCH", "MENU"];
        for (var i = 0; i < 2; i++) {
            var ry = y0 + 3 + (i * rowH);
            if (i == sel) {
                dc.setColor(UiLayout.COL_HILITE, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(sr[0] + 3, ry, sr[1] - 6, rowH - 2);
                dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
            } else {
                dc.setColor(UiLayout.COL_WHITE, Graphics.COLOR_TRANSPARENT);
            }
            dc.drawText(sr[0] + 12, ry + (rowH / 2), fSmall, ((i == sel) ? "> " : "  ") + opts[i],
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }
}

class ResultDelegate extends WatchUi.BehaviorDelegate {
    var view as ResultView;
    function initialize(v as ResultView) { BehaviorDelegate.initialize(); view = v; }
    function onNextPage() as Boolean { view.toggleSel(); return true; }
    function onPreviousPage() as Boolean { view.toggleSel(); return true; }
    function onSelect() as Boolean { view.activateSel(); return true; }
    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        var pt = evt.getCoordinates();
        var r = view.boxRect;
        if (UiLayout.hitRect(pt[0], pt[1], r[0], r[1], r[2], r[3])) {
            view.sel = (pt[1] < (r[1] + r[3] / 2)) ? 0 : 1;
            view.activateSel();
        }
        return true;
    }
}
