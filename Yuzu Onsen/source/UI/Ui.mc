import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// Screen metrics, fonts, text and small drawing helpers. Layouts are written for a
// 390 px round screen and scaled with s(); sprites use whole pixel blocks of size B.
module Ui {
    const BG = 0x000000;
    const PANEL = 0x15110F;
    const PANEL_ON = 0x3A2616;
    const EDGE = 0x4A3524;
    const ACCENT = 0xFFC928;
    const TEXT = 0xFFF1DC;
    const MUTED = 0xB8A48E;
    const GOOD = 0x8FE08A;
    const DIM = 0x6E6054;

    var W = 390;
    var H = 390;
    var B = 3;

    var _s = null;
    var _m = null;
    var _l = null;

    function init() {
        var ds = System.getDeviceSettings();
        W = ds.screenWidth;
        H = ds.screenHeight;
        B = (W >= 430) ? 4 : 3;
    }

    // Design pixels (390) to screen pixels
    function s(v) {
        return (v * W + 195) / 390;
    }

    function small() {
        if (_s == null) { _s = WatchUi.loadResource(Rez.Fonts.PixS); }
        return _s;
    }

    function medium() {
        if (_m == null) { _m = WatchUi.loadResource(Rez.Fonts.PixM); }
        return _m;
    }

    function large() {
        if (_l == null) { _l = WatchUi.loadResource(Rez.Fonts.PixL); }
        return _l;
    }

    function str(res) {
        return WatchUi.loadResource(res);
    }

    // Half the width that is safe between two rows of the round screen, minus a margin.
    function halfChord(yTop, yBottom, margin) {
        var a = (yTop - H / 2).abs();
        var b = (yBottom - H / 2).abs();
        var d = (a > b) ? a : b;
        var r = W / 2 - margin;
        if (d >= r) { return 0; }
        return Math.sqrt(r * r - d * d).toNumber();
    }

    // x is the anchor, y the vertical centre
    function text(dc, x, y, font, t, color, justify) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, t, justify | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function center(dc, y, font, t, color) {
        text(dc, W / 2, y, font, t, color, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Shortens a text with ".." until it fits.
    function fit(dc, t, font, maxW) {
        if (dc.getTextWidthInPixels(t, font) <= maxW) { return t; }
        var n = t.length() - 1;
        while (n > 1) {
            var c = t.substring(0, n) + "..";
            if (dc.getTextWidthInPixels(c, font) <= maxW) { return c; }
            n--;
        }
        return "..";
    }

    // Word wrap
    function wrap(dc, t, font, maxW) {
        var lines = [];
        var line = "";
        var rest = t;
        while (rest.length() > 0) {
            var sp = rest.find(" ");
            var word = (sp == null) ? rest : rest.substring(0, sp);
            rest = (sp == null) ? "" : rest.substring(sp + 1, rest.length());
            var next = (line.length() == 0) ? word : line + " " + word;
            if (line.length() > 0 && dc.getTextWidthInPixels(next, font) > maxW) {
                lines.add(line);
                line = word;
            } else {
                line = next;
            }
        }
        if (line.length() > 0) { lines.add(line); }
        return lines;
    }

    // Wrapped, centred lines; returns the y after the last one.
    function paragraph(dc, y, font, t, color, lineH, maxW) {
        var lines = wrap(dc, t, font, maxW);
        for (var i = 0; i < lines.size(); i++) {
            center(dc, y, font, lines[i], color);
            y += lineH;
        }
        return y;
    }

    function panel(dc, x, y, w, h, on) {
        dc.setColor(on ? PANEL_ON : PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x, y, w, h, s(12));
        dc.setColor(on ? ACCENT : EDGE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(x, y, w, h, s(12));
        dc.setPenWidth(1);
    }

    // A small bath for a character outside the pool: the puddle goes behind it, the
    // ripples in front, both at the character's foot line.
    function puddle(dc, foot) {
        dc.setColor(0x0E3044, Graphics.COLOR_TRANSPARENT);
        dc.fillEllipse(W / 2, foot, s(100), s(16));
    }

    function ripples(dc, foot) {
        dc.setColor(0x1B5570, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(W / 2 - s(72), foot, s(144), B);
        dc.fillRectangle(W / 2 - s(48), foot + 2 * B, s(96), B);
    }

    function clear(dc) {
        dc.setColor(TEXT, BG);
        dc.clear();
    }

    function inside(x, y, box) {
        return x >= box[0] && y >= box[1] && x < box[0] + box[2] && y < box[1] + box[3];
    }

    // Colour scaled to pct percent of its brightness
    function dim(c, pct) {
        var r = (((c >> 16) & 0xFF) * pct) / 100;
        var g = (((c >> 8) & 0xFF) * pct) / 100;
        var b = ((c & 0xFF) * pct) / 100;
        if (r > 255) { r = 255; }
        if (g > 255) { g = 255; }
        if (b > 255) { b = 255; }
        return (r << 16) | (g << 8) | b;
    }

    // Each step is [strength 0..100, milliseconds]; strength 0 is a pause.
    function buzz(steps) {
        if (Onsen.state == null || !Onsen.state.haptic) { return; }
        if (!(Attention has :vibrate)) { return; }
        try {
            var p = [];
            for (var i = 0; i < steps.size(); i++) {
                p.add(new Attention.VibeProfile(steps[i][0], steps[i][1]));
            }
            Attention.vibrate(p);
        } catch (e) {
        }
    }

    function open(screen) {
        WatchUi.pushView(screen, new ScreenDelegate(screen), WatchUi.SLIDE_LEFT);
    }
}
