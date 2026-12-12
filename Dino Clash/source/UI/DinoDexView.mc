import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class DinoDexView extends WatchUi.View {
    var lineIdx as Number = 0;
    var spans as Array<Number>? = null;
    var pal as Array<Number>? = null;
    var loadedDex as Number = -1;
    var msg as String = "";

    function initialize() { View.initialize(); }
    function onShow() as Void { loadSprite(); }
    function onHide() as Void { spans = null; pal = null; loadedDex = -1; }

    function loadSprite() as Void {
        var lineId = lineIdx + 1;
        var st = SaveStore.getOwnedStage(lineId);
        var dexId = DinoData.getDexId(lineId, (st > 0) ? st : 1);
        if (dexId != loadedDex) {
            spans = DinoSprites.decodeSpans(dexId);
            pal = DinoSprites.getPalette(dexId);
            loadedDex = dexId;
        }
    }

    function scroll(delta as Number) as Void {
        lineIdx = (lineIdx + delta + DinoData.TOTAL_LINES) % DinoData.TOTAL_LINES;
        msg = "";
        loadSprite();
        WatchUi.requestUpdate();
    }

    function actionSelect() as Void {
        var lineId = lineIdx + 1;
        var st = SaveStore.getOwnedStage(lineId);
        if (st == 0) { msg = "BUY IN SHOP!"; }
        else if (SaveStore.canEvolve(lineId)) {
            if (SaveStore.evolveLine(lineId)) { msg = "EVOLVED!"; loadSprite(); }
        } else {
            SaveStore.setActiveDex(DinoData.getDexId(lineId, st));
            msg = "SET ACTIVE!";
        }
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
        var lineId = lineIdx + 1;
        var st = SaveStore.getOwnedStage(lineId);
        var dexId = DinoData.getDexId(lineId, (st > 0) ? st : 1);
        var elem = DinoData.getStat(dexId, 4);

        dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 8) / 100, fSmall, "DINODEX " + SaveStore.getOwnedCount() + "/60", Graphics.TEXT_JUSTIFY_CENTER);

        var y0 = (h * 18) / 100;
        var y1 = (h * 52) / 100;
        var sr = UiLayout.safeRectX(w, h, y0, y1, 16);
        UiLayout.drawBox(dc, sr[0], y0, sr[1], y1 - y0, UiLayout.COL_AMBER);
        DinoRenderer.drawDino(dc, spans, pal, sr[0] + (sr[1] * 24) / 100, (y0 + y1) / 2, px, false, false);

        var tx = sr[0] + (sr[1] * 47) / 100;
        var cardH = y1 - y0;
        dc.setColor(UiLayout.COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(tx, y0 + (cardH * 14) / 100, fTiny, "#" + lineId.format("%02d") + " " + DinoData.getName(dexId), Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(DinoData.ELEM_COLORS[elem], Graphics.COLOR_TRANSPARENT);
        dc.drawText(tx, y0 + (cardH * 42) / 100, fTiny, "[" + DinoData.ELEM_SHORT[elem] + "] " + ((st > 0) ? ("S" + st) : "LOCKED"), Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(UiLayout.COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(tx, y0 + (cardH * 68) / 100, fTiny, "WINS:" + SaveStore.getLineWins(lineId), Graphics.TEXT_JUSTIFY_LEFT);

        var hint = msg;
        if (hint.length() == 0) {
            if (st == 0) { hint = "LOCKED (SHOP)"; }
            else if (SaveStore.canEvolve(lineId)) { hint = "TAP: EVOLVE S" + (st + 1); }
            else if (st < 3) {
                var req = SaveStore.getEvoCost(lineId, st + 1);
                hint = "EVO:" + req[:winsReq] + "W " + req[:coins] + "C";
            } else { hint = "MAX (TAP:USE)"; }
        }
        dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 56) / 100, fTiny, hint as String, Graphics.TEXT_JUSTIFY_CENTER);

        var ly0 = (h * 64) / 100;
        var ly1 = (h * 86) / 100;
        var lsr = UiLayout.safeRectX(w, h, ly0, ly1, 18);
        UiLayout.drawBox(dc, lsr[0], ly0, lsr[1], ly1 - ly0, UiLayout.COL_MUTED);
        var rowH = (ly1 - ly0 - 6) / 3;
        for (var k = -1; k <= 1; k++) {
            var idx2 = (lineIdx + k + DinoData.TOTAL_LINES) % DinoData.TOTAL_LINES;
            var ry = ly0 + 3 + ((k + 1) * rowH);
            dc.setColor((k == 0) ? UiLayout.COL_GOLD : UiLayout.COL_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(lsr[0] + 8, ry + (rowH / 2), fTiny,
                ((k == 0) ? "> " : "  ") + (idx2 + 1).format("%02d") + " " + DinoData.getSpecies(idx2 + 1),
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }
}

class DinoDexDelegate extends WatchUi.BehaviorDelegate {
    var view as DinoDexView;
    function initialize(v as DinoDexView) { BehaviorDelegate.initialize(); view = v; }
    function onNextPage() as Boolean { view.scroll(1); return true; }
    function onPreviousPage() as Boolean { view.scroll(-1); return true; }
    function onSelect() as Boolean { view.actionSelect(); return true; }
    function onTap(evt as WatchUi.ClickEvent) as Boolean { view.actionSelect(); return true; }
}
