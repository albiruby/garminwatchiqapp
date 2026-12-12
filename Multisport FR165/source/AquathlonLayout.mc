import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// Round-screen geometry and text fitting. Every text is measured with the real font before it is
// drawn, and the widest allowed width is the visible chord of the circle at that row, so labels
// never run off the bezel (the old "GPS" dot at the top-left, the swim hint, long headers).
class AquathlonLayout {
    public var w as Number = 390;
    public var h as Number = 390;
    public var cx as Number = 195;
    public var cy as Number = 195;
    private var _round as Boolean = true;

    function initialize() {
    }

    function update(dc as Dc) as Void {
        w = dc.getWidth();
        h = dc.getHeight();
        cx = w / 2;
        cy = h / 2;
        _round = System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_ROUND;
    }

    function y(ratio as Float) as Number {
        return (h * ratio).toNumber();
    }

    function x(ratio as Float) as Number {
        return (w * ratio).toNumber();
    }

    // Half of the visible width at row yy.
    function halfAt(yy as Number) as Number {
        if (!_round) {
            return cx;
        }
        var r = w / 2.0f;
        var dy = yy.toFloat() - (h / 2.0f);
        var sq = (r * r) - (dy * dy);
        if (sq <= 0.0f) {
            return 0;
        }
        return Math.sqrt(sq).toNumber();
    }

    // Visible width for a line of text centred on cx at row yy (glyph box ~3/4 of font height).
    function lineWidthAt(yy as Number, fontH as Number, margin as Number) as Number {
        var half = (fontH * 3) / 8;
        var a = halfAt(yy - half);
        var b = halfAt(yy + half);
        var m = (a < b) ? a : b;
        var avail = (2 * m) - (2 * margin);
        return (avail > 0) ? avail : 0;
    }

    // Largest font in the list whose width fits maxW (falls back to the last one).
    function pickFont(dc as Dc, text as String, maxW as Number, fonts as Array<Graphics.FontDefinition>) as Graphics.FontDefinition {
        for (var i = 0; i < fonts.size(); i++) {
            if (dc.getTextWidthInPixels(text, fonts[i]) <= maxW) {
                return fonts[i];
            }
        }
        return fonts[fonts.size() - 1];
    }

    // Centered on cx, fitted to the round edge at its row.
    function centerText(dc as Dc, yy as Number, text as String, fonts as Array<Graphics.FontDefinition>, color as Number) as Void {
        var chosen = fonts[fonts.size() - 1];
        for (var i = 0; i < fonts.size(); i++) {
            var f = fonts[i];
            if (dc.getTextWidthInPixels(text, f) <= lineWidthAt(yy, dc.getFontHeight(f), 16)) {
                chosen = f;
                break;
            }
        }
        drawAt(dc, cx, yy, chosen, text, color, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Centered on cx: the first text in the list that fits (long form first, short form last).
    function centerFirstFit(dc as Dc, yy as Number, texts as Array<String>, font as Graphics.FontDefinition, color as Number) as Void {
        var maxW = lineWidthAt(yy, dc.getFontHeight(font), 16);
        var chosen = texts[texts.size() - 1];
        for (var i = 0; i < texts.size(); i++) {
            if (dc.getTextWidthInPixels(texts[i], font) <= maxW) {
                chosen = texts[i];
                break;
            }
        }
        drawAt(dc, cx, yy, font, chosen, color, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Centered on xx inside a box of width maxW (grid cells).
    function cellText(dc as Dc, xx as Number, yy as Number, text as String, maxW as Number, fonts as Array<Graphics.FontDefinition>, color as Number) as Void {
        drawAt(dc, xx, yy, pickFont(dc, text, maxW, fonts), text, color, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Centered on xx: the first text that fits maxW in the given font.
    function cellFirstFit(dc as Dc, xx as Number, yy as Number, texts as Array<String>, maxW as Number, font as Graphics.FontDefinition, color as Number) as Void {
        var chosen = texts[texts.size() - 1];
        for (var i = 0; i < texts.size(); i++) {
            if (dc.getTextWidthInPixels(texts[i], font) <= maxW) {
                chosen = texts[i];
                break;
            }
        }
        drawAt(dc, xx, yy, font, chosen, color, Graphics.TEXT_JUSTIFY_CENTER);
    }

    function drawAt(dc as Dc, xx as Number, yy as Number, font as Graphics.FontDefinition, text as String, color as Number, justify as Graphics.TextJustification or Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(xx, yy, font, text, justify | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Horizontal rule clipped to the visible width at its row, with an inset.
    function hRule(dc as Dc, yy as Number, inset as Number, color as Number, pen as Number) as Void {
        var half = halfAt(yy) - inset;
        if (half <= 0) {
            return;
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen);
        dc.drawLine(cx - half, yy, cx + half, yy);
        dc.setPenWidth(1);
    }
}
