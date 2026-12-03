import Toybox.Lang;
import Toybox.Math;

// Round AMOLED Responsive Layout Calculator (360px - 454px)
// Computes exact circular chord safe widths so top HUD, toasts, and bottom 4-button dock
// NEVER clip against the curved bezel on FR165 (390px), Venu 3s (360px), FR265 (416px), or FR965/Fenix 8 (454px).
module LayoutMetrics {
    // Returns safe horizontal inner width at vertical coordinate y on a round display of size (w, h)
    function safeChordWidth(y as Number, w as Number, h as Number, margin as Number) as Number {
        var r = ((w < h ? w : h) / 2).toFloat();
        var dy = (y.toFloat() - r).abs();
        if (dy >= r - 4.0) {
            return 80;
        }
        var halfChord = Math.sqrt((r * r) - (dy * dy));
        var usable = ((halfChord * 2.0) - (margin * 2).toFloat()).toNumber();
        if (usable < 120) { usable = 120; }
        return usable;
    }

    function getHudRect(w as Number, h as Number) as Array {
        var hy = PlatformGraph.sy(26, h);
        var hh = (h >= 440) ? 28 : 24;
        var maxW = safeChordWidth(hy + hh, w, h, 20);
        var hw = PlatformGraph.sx(196, w);
        if (hw > maxW) { hw = maxW; }
        var hx = (w - hw) / 2;
        return [hx, hy, hw, hh];
    }

    function getToastRect(w as Number, h as Number) as Array {
        var ty = PlatformGraph.sy(58, h);
        var th = (h >= 440) ? 30 : 26;
        var maxW = safeChordWidth(ty + th, w, h, 18);
        var tw = PlatformGraph.sx(244, w);
        if (tw > maxW) { tw = maxW; }
        var tx = (w - tw) / 2;
        return [tx, ty, tw, th];
    }

    // Bottom 4-button Dock positioned cleanly inside the lower circular chord
    function getDockRect(w as Number, h as Number) as Array {
        var dy = PlatformGraph.sy(288, h);
        var dh = PlatformGraph.sy(48, h);
        // Check chord at bottom edge of dock so left/right buttons (Feed & Menu) never clip the curve!
        var maxW = safeChordWidth(dy + dh, w, h, 14);
        var dw = PlatformGraph.sx(264, w);
        if (dw > maxW) { dw = maxW; }
        // Make dw divisible by 4 for crisp symmetric button widths
        dw = (dw / 4) * 4;
        var dx = (w - dw) / 2;
        return [dx, dy, dw, dh];
    }
}
