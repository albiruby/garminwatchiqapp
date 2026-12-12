import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

module UiLayout {
    const COL_BG     = 0x000000;
    const COL_PANEL  = 0x101622;
    const COL_PAD    = 0x1A2438;
    const COL_PADRIM = 0x334666;
    const COL_DIV    = 0x2A3852;
    const COL_AMBER  = 0xF5A623;
    const COL_GOLD   = 0xFFCC44;
    const COL_WHITE  = 0xFFFFFF;
    const COL_MUTED  = 0x96A5B9;
    const COL_HILITE = 0x5F3A10;
    const COL_HP_OK  = 0x4ADE80;
    const COL_HP_MID = 0xFACC15;
    const COL_HP_LOW = 0xEF4444;

    var _fXS as FontResource? = null;
    var _fSM as FontResource? = null;
    var _fLG as FontResource? = null;

    function fontXS() as FontResource {
        if (_fXS == null) { _fXS = WatchUi.loadResource($.Rez.Fonts.PixelXS) as FontResource; }
        return _fXS as FontResource;
    }

    function fontSM() as FontResource {
        if (_fSM == null) { _fSM = WatchUi.loadResource($.Rez.Fonts.PixelSM) as FontResource; }
        return _fSM as FontResource;
    }

    function fontLG() as FontResource {
        if (_fLG == null) { _fLG = WatchUi.loadResource($.Rez.Fonts.PixelLG) as FontResource; }
        return _fLG as FontResource;
    }

    function fontSmall(w as Number) as FontResource {
        return (w <= 260) ? fontXS() : fontSM();
    }

    function fontTiny(w as Number) as FontResource {
        return fontXS();
    }

    function fontTitle(w as Number) as FontResource {
        return (w <= 260) ? fontSM() : fontLG();
    }

    function isRound() as Boolean {
        var ds = System.getDeviceSettings();
        return (ds.screenShape == System.SCREEN_SHAPE_ROUND ||
                ds.screenShape == System.SCREEN_SHAPE_SEMI_ROUND);
    }

    function safeRectX(w as Number, h as Number, yTop as Number, yBot as Number, pad as Number) as Array<Number> {
        if (!isRound()) { return [pad, w - (pad * 2)]; }
        var r = ((w < h) ? w : h) / 2;
        var cy = h / 2;
        var dy1 = (yTop - cy).abs();
        var dy2 = (yBot - cy).abs();
        var maxDy = (dy1 > dy2) ? dy1 : dy2;
        var maxR = r - pad;
        if (maxDy >= maxR) { return [w / 4, w / 2]; }
        var halfW = Math.sqrt((maxR * maxR) - (maxDy * maxDy)).toNumber();
        return [(w / 2) - halfW, halfW * 2];
    }

    function drawBox(dc as Dc, x as Number, y as Number, bw as Number, bh as Number, borderCol as Number) as Void {
        dc.setColor(COL_PANEL, COL_BG);
        dc.fillRectangle(x, y, bw, bh);
        dc.setColor(borderCol, Graphics.COLOR_TRANSPARENT);
        dc.drawRectangle(x, y, bw, bh);
    }

    function drawHpBar(dc as Dc, x as Number, y as Number, bw as Number, bh as Number, cur as Number, maxV as Number) as Void {
        if (maxV <= 0) { maxV = 1; }
        var pct = (cur * 100) / maxV;
        var fillW = ((bw - 4) * cur) / maxV;
        if (cur > 0 && fillW < 2) { fillW = 2; }
        dc.setColor(COL_PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, bw, bh);
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawRectangle(x, y, bw, bh);
        var col = (pct > 50) ? COL_HP_OK : ((pct > 20) ? COL_HP_MID : COL_HP_LOW);
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        if (fillW > 0) { dc.fillRectangle(x + 2, y + 2, fillW, bh - 4); }
    }

    // Draws crisp 64x64 sprite on a subtle dark oval arena pad so dino stands out clearly
    function drawSprite(dc as Dc, bmp as BitmapResource?, cx as Number, cy as Number, screenW as Number) as Void {
        if (bmp == null) { return; }
        var bw = bmp.getWidth();
        var bh = bmp.getHeight();
        var padRx = (bw * 44) / 100;
        var padRy = (bh * 14) / 100;
        var padY  = cy + (bh / 2) - 4;
        dc.setColor(COL_PAD, Graphics.COLOR_TRANSPARENT);
        dc.fillEllipse(cx, padY, padRx, padRy);
        dc.setColor(COL_PADRIM, Graphics.COLOR_TRANSPARENT);
        dc.drawEllipse(cx, padY, padRx, padRy);
        dc.drawBitmap(cx - (bw / 2), cy - (bh / 2), bmp);
    }

    // Cleanly splits 2-word move names onto 2 centered lines so they NEVER overflow or collide
    function drawMoveLabel(dc as Dc, name as String, cx as Number, cy as Number, font as FontResource, selected as Boolean) as Void {
        var sp = name.find(" ");
        var fh = dc.getFontHeight(font);
        if (sp != null) {
            var l1 = name.substring(0, sp);
            var l2 = name.substring(sp + 1, name.length());
            var s1 = (l1 != null) ? l1 : name;
            var s2 = (l2 != null) ? l2 : "";
            dc.drawText(cx, cy - (fh / 2), font, (selected ? ">" : "") + s1, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.drawText(cx, cy + (fh / 2) - 1, font, s2, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            dc.drawText(cx, cy, font, (selected ? ">" : "") + name, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    function hitRect(px as Number, py as Number, x as Number, y as Number, w as Number, h as Number) as Boolean {
        return (px >= x && px <= (x + w) && py >= y && py <= (y + h));
    }
}
