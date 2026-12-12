import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class ShopView extends WatchUi.View {
    var lockedLines as Array<Number> = [] as Array<Number>;
    var idx as Number = 0;
    var spans as Array<Number>? = null;
    var pal as Array<Number>? = null;
    var loadedDex as Number = -1;
    var msg as String = "";

    function initialize() { View.initialize(); }
    function onShow() as Void { refreshLocked(); }
    function onHide() as Void { spans = null; pal = null; loadedDex = -1; }

    function refreshLocked() as Void {
        lockedLines = [] as Array<Number>;
        for (var i = 1; i <= DinoData.TOTAL_LINES; i++) {
            if (SaveStore.getOwnedStage(i) == 0) { lockedLines.add(i); }
        }
        if (idx >= lockedLines.size()) { idx = 0; }
        loadSprite();
    }

    function loadSprite() as Void {
        if (lockedLines.size() == 0) { spans = null; pal = null; loadedDex = -1; return; }
        var dexId = DinoData.getDexId(lockedLines[idx], 1);
        if (dexId != loadedDex) {
            spans = DinoSprites.decodeSpans(dexId);
            pal = DinoSprites.getPalette(dexId);
            loadedDex = dexId;
        }
    }

    function scroll(delta as Number) as Void {
        if (lockedLines.size() == 0) { return; }
        idx = (idx + delta + lockedLines.size()) % lockedLines.size();
        msg = "";
        loadSprite();
        WatchUi.requestUpdate();
    }

    function buySelected() as Void {
        if (lockedLines.size() == 0) { return; }
        if (SaveStore.unlockStage1(lockedLines[idx])) { msg = "UNLOCKED!"; refreshLocked(); }
        else { msg = "NEED MORE COINS"; }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(UiLayout.COL_BG, UiLayout.COL_BG);
        dc.clear();

        var fSmall = UiLayout.fontSmall(w);
        var fTiny  = UiLayout.fontTiny(w);
        var px = DinoRenderer.pixelScale(w);
        dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 10) / 100, fSmall, "SHOP " + SaveStore.getCoins() + "C", Graphics.TEXT_JUSTIFY_CENTER);

        if (lockedLines.size() == 0) {
            dc.setColor(UiLayout.COL_HP_OK, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h / 2, fSmall, "ALL 20 OWNED!", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }

        var lineId = lockedLines[idx];
        var dexId = DinoData.getDexId(lineId, 1);
        var cost = DinoData.LINE_UNLOCK_COINS[lineId - 1];

        DinoRenderer.drawDino(dc, spans, pal, w / 2, (h * 37) / 100, px, false, false);
        dc.setColor(UiLayout.COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 55) / 100, fSmall, DinoData.getName(dexId), Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(UiLayout.COL_AMBER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 64) / 100, fTiny, (msg.length() > 0) ? msg : ("COST: " + cost + " COINS"), Graphics.TEXT_JUSTIFY_CENTER);

        var yBtn = (h * 74) / 100;
        var hBtn = (h * 11) / 100;
        var sr = UiLayout.safeRectX(w, h, yBtn, yBtn + hBtn, 22);
        var bw = (sr[1] * 72) / 100;
        var bx = (w - bw) / 2;
        dc.setColor(UiLayout.COL_AMBER, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx, yBtn, bw, hBtn);
        dc.setColor(UiLayout.COL_BG, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, yBtn + (hBtn / 2), fTiny, "UNLOCK", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

class ShopDelegate extends WatchUi.BehaviorDelegate {
    var view as ShopView;
    function initialize(v as ShopView) { BehaviorDelegate.initialize(); view = v; }
    function onNextPage() as Boolean { view.scroll(1); return true; }
    function onPreviousPage() as Boolean { view.scroll(-1); return true; }
    function onSelect() as Boolean { view.buySelected(); return true; }
    function onTap(evt as WatchUi.ClickEvent) as Boolean { view.buySelected(); return true; }
}
