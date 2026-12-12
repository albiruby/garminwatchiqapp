import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class HomeView extends WatchUi.View {
    const ITEMS as Array<String> = ["BATTLE", "DINODEX", "SHOP", "SYNC"];
    var sel as Number = 0;
    var spans as Array<Number>? = null;
    var pal as Array<Number>? = null;
    var loadedDex as Number = -1;
    var boxRect as Array<Number> = [0, 0, 0, 0];

    function initialize() { View.initialize(); }

    function onShow() as Void {
        var dex = SaveStore.getActiveDex();
        if (dex != loadedDex || spans == null) {
            spans = DinoSprites.decodeSpans(dex);
            pal = DinoSprites.getPalette(dex);
            loadedDex = dex;
        }
    }

    function onHide() as Void { spans = null; pal = null; loadedDex = -1; }
    function moveSel(delta as Number) as Void { sel = (sel + delta + ITEMS.size()) % ITEMS.size(); WatchUi.requestUpdate(); }

    function activateSel() as Void {
        if (sel == 0) {
            var pDex = SaveStore.getActiveDex();
            var eDex = BattleEngine.pickRandomEnemy(pDex);
            var bv = new BattleView(new BattleEngine(pDex, eDex));
            WatchUi.pushView(bv, new BattleDelegate(bv), WatchUi.SLIDE_LEFT);
        } else if (sel == 1) {
            var dv = new DinoDexView();
            WatchUi.pushView(dv, new DinoDexDelegate(dv), WatchUi.SLIDE_LEFT);
        } else if (sel == 2) {
            var sv = new ShopView();
            WatchUi.pushView(sv, new ShopDelegate(sv), WatchUi.SLIDE_LEFT);
        } else if (sel == 3) {
            var fv = new FitnessSyncView();
            WatchUi.pushView(fv, new FitnessSyncDelegate(fv), WatchUi.SLIDE_LEFT);
        }
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(UiLayout.COL_BG, UiLayout.COL_BG);
        dc.clear();

        var fTitle = UiLayout.fontTitle(w);
        var fSmall = UiLayout.fontSmall(w);
        var fTiny  = UiLayout.fontTiny(w);
        var px = DinoRenderer.pixelScale(w);

        dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 9) / 100, fTitle, "DINO CLASH", Graphics.TEXT_JUSTIFY_CENTER);

        DinoRenderer.drawDino(dc, spans, pal, (w * 31) / 100, (h * 34) / 100, px, true, false);
        dc.setColor(UiLayout.COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText((w * 50) / 100, (h * 27) / 100, fTiny, "W:" + SaveStore.getWins() + " L:" + SaveStore.getLosses(), Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText((w * 50) / 100, (h * 36) / 100, fTiny, SaveStore.getCoins() + "C " + SaveStore.getOwnedCount() + "/60", Graphics.TEXT_JUSTIFY_LEFT);

        var y0 = (h * 52) / 100;
        var y1 = (h * 85) / 100;
        var sr = UiLayout.safeRectX(w, h, y0, y1, 18);
        boxRect = [sr[0], y0, sr[1], y1 - y0];
        UiLayout.drawBox(dc, sr[0], y0, sr[1], y1 - y0, UiLayout.COL_AMBER);

        var rowH = (y1 - y0 - 8) / ITEMS.size();
        for (var i = 0; i < ITEMS.size(); i++) {
            var ry = y0 + 4 + (i * rowH);
            if (i == sel) {
                dc.setColor(UiLayout.COL_HILITE, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(sr[0] + 3, ry, sr[1] - 6, rowH - 2);
                dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
            } else {
                dc.setColor(UiLayout.COL_WHITE, Graphics.COLOR_TRANSPARENT);
            }
            dc.drawText(sr[0] + 10, ry + (rowH / 2), fSmall, ((i == sel) ? "> " : "  ") + ITEMS[i],
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }
}

class HomeDelegate extends WatchUi.BehaviorDelegate {
    var view as HomeView;
    function initialize(v as HomeView) { BehaviorDelegate.initialize(); view = v; }
    function onNextPage() as Boolean { view.moveSel(1); return true; }
    function onPreviousPage() as Boolean { view.moveSel(-1); return true; }
    function onSelect() as Boolean { view.activateSel(); return true; }
    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        var c = evt.getCoordinates();
        var r = view.boxRect;
        if (UiLayout.hitRect(c[0], c[1], r[0], r[1], r[2], r[3])) {
            var idx = ((c[1] - r[1]) * 4) / r[3];
            if (idx >= 0 && idx < 4) { view.sel = idx; view.activateSel(); }
        }
        return true;
    }
}
