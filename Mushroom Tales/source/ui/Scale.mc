import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

// Multi-device layout. Every screen is drawn on a 390 x 390 canvas and the finished
// drawing calls are mapped onto the real round screen. Touch points are mapped back
// into canvas coordinates. On a 390 screen the wrapper is not installed, so the
// Forerunner 165 pays nothing for this layer.
//
// Fonts are not scaled by the wrapper: each supported resolution gets its own
// Pixelify Sans bitmap font set under resources-round-WxH/fonts, baked by
// tools/make-fonts.py. Text widths and heights are reported in canvas units, so
// every fit / wrap / layout measurement keeps working unchanged.
module Scale {
    const BASE = 390;
    var s = 1.0;           // real pixels per canvas pixel
    var on = false;
    var mip = false;       // 64-color memory-in-pixel screen
    var lut as Array<Number>? = null;   // rounded canvas -> screen coordinate

    function init() {
        var w = System.getDeviceSettings().screenWidth;
        if (w == null || w <= 0) { w = BASE; }
        s = w / (BASE * 1.0);
        on = w != BASE;
        mip = w < 300;
        var l = [] as Array<Number>;
        for (var i = 0; i <= BASE; i++) {
            l.add((i * s + 0.5).toNumber());
        }
        lut = l;
    }

    // Canvas -> screen.
    function px(v as Number) as Number {
        var n = v.toNumber();
        var l = lut;
        if (l != null && v >= 0 && v <= BASE && n == v) { return l[n]; }
        var r = v * s;
        return r >= 0 ? (r + 0.5).toNumber() : (r - 0.5).toNumber();
    }

    // Screen -> canvas, for touch input.
    function inv(v as Number) as Number {
        return (v / s + 0.5).toNumber();
    }

    // A touch point [x, y] in canvas coordinates.
    function canvas(c as Array<Number>) as Array<Number> {
        if (!on) { return c; }
        return [inv(c[0]), inv(c[1])] as Array<Number>;
    }

    // The Dc to draw with: the real one on a 390 screen, otherwise a wrapper.
    function wrap(dc) {
        return on ? new ScaledDc(dc) : dc;
    }
}

// The subset of Graphics.Dc used by Mushroom Tales, in canvas coordinates.
// Rectangles are scaled by their edges, so neighbouring pixel-art blocks still
// meet without gaps or overlaps.
class ScaledDc {
    var dc;
    var k;

    function initialize(d) {
        dc = d;
        k = Scale.s;
    }

    function getWidth() {
        return Scale.BASE;
    }

    function getHeight() {
        return Scale.BASE;
    }

    function setColor(fg, bg) {
        dc.setColor(fg, bg);
    }

    function setPenWidth(w) {
        var p = Scale.px(w);
        dc.setPenWidth(p < 1 ? 1 : p);
    }

    function fillRectangle(x, y, w, h) {
        var x0 = Scale.px(x);
        var y0 = Scale.px(y);
        var ww = Scale.px(x + w) - x0;
        var hh = Scale.px(y + h) - y0;
        if (ww < 1) { ww = 1; }
        if (hh < 1) { hh = 1; }
        dc.fillRectangle(x0, y0, ww, hh);
    }

    function drawLine(x1, y1, x2, y2) {
        dc.drawLine(Scale.px(x1), Scale.px(y1), Scale.px(x2), Scale.px(y2));
    }

    function fillCircle(x, y, r) {
        dc.fillCircle(Scale.px(x), Scale.px(y), Scale.px(r));
    }

    function drawCircle(x, y, r) {
        dc.drawCircle(Scale.px(x), Scale.px(y), Scale.px(r));
    }

    function fillEllipse(x, y, a, b) {
        dc.fillEllipse(Scale.px(x), Scale.px(y), Scale.px(a), Scale.px(b));
    }

    function drawText(x, y, font, text, just) {
        dc.drawText(Scale.px(x), Scale.px(y), font, text, just);
    }

    function getTextWidthInPixels(text, font) {
        return (dc.getTextWidthInPixels(text, font) / Scale.s + 0.5).toNumber();
    }

    function getFontHeight(font) {
        return (dc.getFontHeight(font) / Scale.s + 0.5).toNumber();
    }

    function setClip(x, y, w, h) {
        var x0 = Scale.px(x);
        var y0 = Scale.px(y);
        dc.setClip(x0, y0, Scale.px(x + w) - x0, Scale.px(y + h) - y0);
    }

    function clearClip() {
        dc.clearClip();
    }
}
