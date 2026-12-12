import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

class BattleView extends WatchUi.View {
    var engine as BattleEngine;
    var sel as Number = 0;
    var pSpans as Array<Number>? = null;
    var pPal as Array<Number>? = null;
    var eSpans as Array<Number>? = null;
    var ePal as Array<Number>? = null;
    var boxRect as Array<Number> = [0, 0, 0, 0];

    var animTimer as Timer.Timer? = null;
    var animFrame as Number = 0;
    var animDmg as Number = 0;
    var animElem as Number = 0;
    var animHitEnemy as Boolean = true;

    function initialize(eng as BattleEngine) { View.initialize(); engine = eng; }

    function onShow() as Void {
        pSpans = DinoSprites.decodeSpans(engine.playerDex);
        pPal   = DinoSprites.getPalette(engine.playerDex);
        eSpans = DinoSprites.decodeSpans(engine.enemyDex);
        ePal   = DinoSprites.getPalette(engine.enemyDex);
    }

    function onHide() as Void {
        stopAnim();
        pSpans = null; pPal = null;
        eSpans = null; ePal = null;
    }

    function stopAnim() as Void {
        if (animTimer != null) {
            (animTimer as Timer.Timer).stop();
            animTimer = null;
        }
        animFrame = 0;
    }

    function moveSel(delta as Number) as Void {
        if (animFrame > 0) { return; }
        sel = (sel + delta + 4) % 4;
        WatchUi.requestUpdate();
    }

    function useMove(slot as Number) as Void {
        if (animFrame > 0) { return; }
        engine.executeTurn(slot);
        animDmg = engine.lastDmg;
        animElem = engine.lastMoveElem;
        animHitEnemy = engine.lastHitEnemy;
        animFrame = 1;
        animTimer = new Timer.Timer();
        (animTimer as Timer.Timer).start(method(:onAnimTick), 75, true);
        WatchUi.requestUpdate();
    }

    function onAnimTick() as Void {
        animFrame++;
        if (animFrame > 6) {
            stopAnim();
            if (engine.finished) {
                var rv = new ResultView(engine);
                WatchUi.switchToView(rv, new ResultDelegate(rv), WatchUi.SLIDE_LEFT);
                return;
            }
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(UiLayout.COL_BG, UiLayout.COL_BG);
        dc.clear();

        var fXS = UiLayout.fontXS();
        var px = DinoRenderer.pixelScale(w);
        var eElem = DinoData.getStat(engine.enemyDex, 4);
        var pElem = DinoData.getStat(engine.playerDex, 4);

        var pOffX = 0;
        var eOffX = 0;
        var pFlash = false;
        var eFlash = false;
        if (animFrame == 1 || animFrame == 2) {
            if (animHitEnemy) { pOffX = 10; } else { eOffX = -10; }
        } else if (animFrame == 3 || animFrame == 4) {
            var shake = (animFrame == 3) ? 6 : -6;
            if (animHitEnemy) { eOffX = shake; eFlash = (animFrame == 3); }
            else { pOffX = shake; pFlash = (animFrame == 3); }
        }

        // ZONE 1: ENEMY — HUD strictly left (max 8 chars), Dino strictly right -> ZERO overlap!
        var topSafe = UiLayout.safeRectX(w, h, (h * 10) / 100, (h * 33) / 100, 14);
        var eHudX = topSafe[0] + 2;
        var eBarW = (topSafe[1] * 44) / 100;
        var eName = DinoData.getName(engine.enemyDex);
        if (eName.length() > 8) {
            var subE = eName.substring(0, 8);
            if (subE != null) { eName = subE; }
        }
        dc.setColor(UiLayout.COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(eHudX, (h * 12) / 100, fXS, eName, Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(DinoData.ELEM_COLORS[eElem], Graphics.COLOR_TRANSPARENT);
        dc.drawText(eHudX, (h * 18) / 100, fXS, "[" + DinoData.ELEM_SHORT[eElem] + "]", Graphics.TEXT_JUSTIFY_LEFT);
        UiLayout.drawHpBar(dc, eHudX, (h * 24) / 100, eBarW, 10, engine.eHp, engine.eMaxHp);
        dc.setColor(UiLayout.COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(eHudX, (h * 29) / 100, fXS, engine.eHp + "/" + engine.eMaxHp, Graphics.TEXT_JUSTIFY_LEFT);

        var eCx = topSafe[0] + (topSafe[1] * 78) / 100 + eOffX;
        var eCy = (h * 22) / 100;
        DinoRenderer.drawDino(dc, eSpans, ePal, eCx, eCy, px, false, eFlash);

        // ZONE 2: PLAYER — Dino strictly left (mirrored facing right!), HUD strictly right -> ZERO overlap!
        var midSafe = UiLayout.safeRectX(w, h, (h * 32) / 100, (h * 54) / 100, 14);
        var pCx = midSafe[0] + (midSafe[1] * 22) / 100 + pOffX;
        var pCy = (h * 43) / 100;
        DinoRenderer.drawDino(dc, pSpans, pPal, pCx, pCy, px, true, pFlash);

        var pHudX = midSafe[0] + (midSafe[1] * 48) / 100;
        var pBarW = midSafe[1] - ((midSafe[1] * 48) / 100) - 2;
        var pName = DinoData.getName(engine.playerDex);
        if (pName.length() > 8) {
            var subP = pName.substring(0, 8);
            if (subP != null) { pName = subP; }
        }
        dc.setColor(UiLayout.COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(pHudX, (h * 35) / 100, fXS, pName, Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(DinoData.ELEM_COLORS[pElem], Graphics.COLOR_TRANSPARENT);
        dc.drawText(pHudX + pBarW, (h * 35) / 100, fXS, "[" + DinoData.ELEM_SHORT[pElem] + "]", Graphics.TEXT_JUSTIFY_RIGHT);
        UiLayout.drawHpBar(dc, pHudX, (h * 42) / 100, pBarW, 10, engine.pHp, engine.pMaxHp);
        dc.setColor(UiLayout.COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(pHudX + pBarW, (h * 47) / 100, fXS, engine.pHp + "/" + engine.pMaxHp, Graphics.TEXT_JUSTIFY_RIGHT);

        if (animFrame >= 1 && animFrame <= 4) {
            var vx = animHitEnemy ? eCx : pCx;
            var vy = animHitEnemy ? eCy : pCy;
            DinoRenderer.drawAttackVfx(dc, animElem, vx, vy, animFrame);
            if (animFrame >= 2 && animDmg > 0) {
                dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
                dc.drawText(vx, vy - 26 - (animFrame * 3), fXS, "-" + animDmg, Graphics.TEXT_JUSTIFY_CENTER);
            }
        }

        // ZONE 3: Combat Log
        dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 56) / 100, fXS, engine.lastLog, Graphics.TEXT_JUSTIFY_CENTER);

        // ZONE 4: 2x2 Move Grid
        var y0 = (h * 63) / 100;
        var y1 = (h * 87) / 100;
        var sr = UiLayout.safeRectX(w, h, y0, y1, 18);
        var bw = sr[1];
        var bh = y1 - y0;
        boxRect = [sr[0], y0, bw, bh];
        UiLayout.drawBox(dc, sr[0], y0, bw, bh, UiLayout.COL_AMBER);

        var midX = sr[0] + (bw / 2);
        var midY = y0 + (bh / 2);
        var cellW = (bw - 4) / 2;
        var cellH = (bh - 4) / 2;
        dc.setColor(UiLayout.COL_DIV, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(midX, y0 + 2, midX, y1 - 2);
        dc.drawLine(sr[0] + 2, midY, sr[0] + bw - 2, midY);

        for (var i = 0; i < 4; i++) {
            var r = i / 2;
            var c = i % 2;
            var cx = sr[0] + 2 + (c * cellW);
            var cy = y0 + 2 + (r * cellH);
            var mId = DinoData.getStat(engine.playerDex, 5 + i);
            var mName = DinoData.getMoveName(mId);
            if (i == sel) {
                dc.setColor(UiLayout.COL_HILITE, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(cx + 1, cy + 1, cellW - 2, cellH - 2);
                dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
            } else {
                dc.setColor(UiLayout.COL_WHITE, Graphics.COLOR_TRANSPARENT);
            }
            UiLayout.drawMoveLabel(dc, mName, cx + (cellW / 2), cy + (cellH / 2), fXS, (i == sel));
        }
    }
}

class BattleDelegate extends WatchUi.BehaviorDelegate {
    var view as BattleView;
    function initialize(v as BattleView) { BehaviorDelegate.initialize(); view = v; }
    function onNextPage() as Boolean { view.moveSel(1); return true; }
    function onPreviousPage() as Boolean { view.moveSel(-1); return true; }
    function onSelect() as Boolean { view.useMove(view.sel); return true; }
    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        var pt = evt.getCoordinates();
        var r = view.boxRect;
        if (UiLayout.hitRect(pt[0], pt[1], r[0], r[1], r[2], r[3])) {
            var col = (pt[0] < (r[0] + r[2] / 2)) ? 0 : 1;
            var row = (pt[1] < (r[1] + r[3] / 2)) ? 0 : 1;
            var slot = row * 2 + col;
            view.sel = slot;
            view.useMove(slot);
        }
        return true;
    }
}
