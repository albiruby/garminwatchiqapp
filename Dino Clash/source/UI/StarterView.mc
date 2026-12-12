import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class StarterView extends WatchUi.View {
    var idx as Number = 0;
    var spans as Array<Number>? = null;
    var pal as Array<Number>? = null;
    var loadedDex as Number = -1;
    var btnRect as Array<Number> = [0, 0, 0, 0];

    function initialize() { View.initialize(); }
    function onShow() as Void { loadCurrent(); }
    function onHide() as Void { spans = null; pal = null; loadedDex = -1; }

    function loadCurrent() as Void {
        var dexId = DinoData.STARTER_DEX_IDS[idx];
        if (dexId != loadedDex) {
            spans = DinoSprites.decodeSpans(dexId);
            pal = DinoSprites.getPalette(dexId);
            loadedDex = dexId;
        }
    }

    function nextStarter(delta as Number) as Void {
        var n = DinoData.STARTER_DEX_IDS.size();
        idx = (idx + delta + n) % n;
        loadCurrent();
        WatchUi.requestUpdate();
    }

    function confirmStarter() as Void {
        SaveStore.selectStarter(DinoData.STARTER_DEX_IDS[idx]);
        var hv = new HomeView();
        WatchUi.switchToView(hv, new HomeDelegate(hv), WatchUi.SLIDE_LEFT);
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(UiLayout.COL_BG, UiLayout.COL_BG);
        dc.clear();

        var dexId = DinoData.STARTER_DEX_IDS[idx];
        var elem = DinoData.getStat(dexId, 4);
        var fSmall = UiLayout.fontSmall(w);
        var fTiny  = UiLayout.fontTiny(w);
        var px = DinoRenderer.pixelScale(w);

        dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 11) / 100, fSmall, "PICK STARTER", Graphics.TEXT_JUSTIFY_CENTER);
        DinoRenderer.drawDino(dc, spans, pal, w / 2, (h * 37) / 100, px, false, false);

        dc.setColor(UiLayout.COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText((w * 16) / 100, (h * 35) / 100, fSmall, "<", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText((w * 84) / 100, (h * 35) / 100, fSmall, ">", Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(UiLayout.COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 55) / 100, fSmall, DinoData.getName(dexId), Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(DinoData.ELEM_COLORS[elem], Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 64) / 100, fTiny, "[" + DinoData.ELEM_NAMES[elem] + "]", Graphics.TEXT_JUSTIFY_CENTER);

        var yBtn = (h * 74) / 100;
        var hBtn = (h * 11) / 100;
        var sr = UiLayout.safeRectX(w, h, yBtn, yBtn + hBtn, 22);
        var bw = (sr[1] * 70) / 100;
        var bx = (w - bw) / 2;
        btnRect = [bx, yBtn, bw, hBtn];
        dc.setColor(UiLayout.COL_AMBER, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx, yBtn, bw, hBtn);
        dc.setColor(UiLayout.COL_BG, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, yBtn + (hBtn / 2), fTiny, "SELECT", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

class StarterDelegate extends WatchUi.BehaviorDelegate {
    var view as StarterView;
    function initialize(v as StarterView) { BehaviorDelegate.initialize(); view = v; }
    function onNextPage() as Boolean { view.nextStarter(1); return true; }
    function onPreviousPage() as Boolean { view.nextStarter(-1); return true; }
    function onSelect() as Boolean { view.confirmStarter(); return true; }
    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        var c = evt.getCoordinates();
        var r = view.btnRect;
        if (UiLayout.hitRect(c[0], c[1], r[0], r[1], r[2], r[3])) { view.confirmStarter(); }
        else if (c[0] < (System.getDeviceSettings().screenWidth / 2)) { view.nextStarter(-1); }
        else { view.nextStarter(1); }
        return true;
    }
}
