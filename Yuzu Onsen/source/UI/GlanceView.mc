import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// SCR-00: a strip of the pool with the capybara's head, steam and one bump per guest,
// above one line of text. Everything is drawn from rectangles; no sprite is loaded.
(:glance)
class OnsenGlanceView extends WatchUi.GlanceView {
    // Sky, far water, near water, glint, stone, steam, sun or moon per DayClock period
    const LOOK = [
        [0xFFE4C8, 0x74CEC8, 0x58BDBB, 0xD8FBF2, 0x8A8C90, 0xFFFFFF, 0xFFF3B8],
        [0xC4E6F0, 0x4DB0D2, 0x3A9CC4, 0xCFF3FB, 0x8A8C90, 0xFFFFFF, 0xFFF3B8],
        [0xF39452, 0xB8705C, 0x8E5663, 0xFFD98A, 0x6E6A72, 0xFFE6CE, 0xFFD070],
        [0x0A1026, 0x123048, 0x0D263C, 0x3E7088, 0x3C4048, 0x8FA9BC, 0xE6E2C8]
    ];

    // Head in 2 px cells: x, y, width, height, colour
    const HEAD = [
        [3, 0, 3, 2, 0x4A2E1E], [4, 1, 1, 1, 0xE08A6A],
        [2, 2, 16, 1, 0x4A2E1E], [1, 3, 19, 7, 0x4A2E1E],
        [2, 3, 15, 7, 0xB07A4A], [17, 4, 2, 5, 0xB07A4A],
        [14, 6, 5, 4, 0xD9AC7C], [18, 5, 1, 1, 0x4A2E1E],
        [10, 5, 3, 1, 0x4A2E1E], [8, 7, 3, 1, 0xE08A6A], [15, 8, 4, 1, 0x4A2E1E]
    ];

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(0x000000, 0x000000);
        dc.clear();

        var eco = SaveKeys.record(SaveKeys.ECONOMY);
        var pool = SaveKeys.record(SaveKeys.POOL);
        var yuzu = SaveKeys.num(eco, "yuzuCoins", 0, Config.MAX_YUZU, Config.START_YUZU);
        var guests = pool.get("activeGuestIds");
        var n = (guests instanceof Array) ? guests.size() : 0;
        var warm = DayClock.now() - SaveKeys.num(pool, "waterLastWarmedEpoch", 0, 2147483647, 0) < Config.WARM_SECS;

        var font = WatchUi.loadResource(Rez.Fonts.PixS);
        var fh = dc.getFontHeight(font);
        var strip = h - fh - 4;
        if (strip > 72) { strip = 72; }
        if (strip < 24) { strip = 0; }
        var top = (h - strip - fh - 2) / 2;
        if (strip > 0) { drawPool(dc, 0, top, w - w / 12, strip, n, warm); }

        // "2 guests" and the balance, plus coins waiting from today's steps
        var key = (n == 1) ? Rez.Strings.GlanceGuest : Rez.Strings.GlanceGuests;
        var text = Lang.format(WatchUi.loadResource(key), [n]) + "  " + yuzu + " Yuzu";
        var ty = top + strip + 2;
        dc.setColor(0xFFF1DC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, ty, font, text, Graphics.TEXT_JUSTIFY_LEFT);
        var due = waiting(eco);
        if (due > 0) {
            var x = dc.getTextWidthInPixels(text, font) + 8;
            var plus = "+" + due;
            if (x + dc.getTextWidthInPixels(plus, font) <= w) {
                dc.setColor(0xFFC928, Graphics.COLOR_TRANSPARENT);
                dc.drawText(x, ty, font, plus, Graphics.TEXT_JUSTIFY_LEFT);
            }
        }
    }

    // Yuzu the next opening will credit
    function waiting(eco) {
        var info = ActivityMonitor.getInfo();
        if (info == null || !(info has :steps) || info.steps == null) { return 0; }
        var steps = info.steps;
        var last = DayClock.dateKey().equals(eco.get("lastStepDate"))
            ? SaveKeys.num(eco, "lastRecordedSteps", 0, 2147483647, 0) : 0;
        if (steps <= last) { return 0; }
        return (steps - last + SaveKeys.num(eco, "carrySteps", 0, Config.STEPS_PER_YUZU - 1, 0)) / Config.STEPS_PER_YUZU;
    }

    function drawPool(dc, x, y, w, h, guests, warm) {
        var c = LOOK[DayClock.currentPeriod()];
        var line = y + (h * 56) / 100;
        dc.setColor(c[0], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, w, line - y);
        // Sun or moon
        dc.setColor(c[6], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x + (w * 3) / 4, y + (h * 24) / 100, h / 8);
        dc.setColor(c[1], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, line, w, y + h - line);
        dc.setColor(c[2], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, line + (h * 18) / 100, w, y + h - line - (h * 18) / 100);

        // Stones along the far edge
        dc.setColor(c[4], Graphics.COLOR_TRANSPARENT);
        for (var s = 0; s * 18 < w; s++) {
            var sw = (s * 18 + 16 > w) ? w - s * 18 : 16;
            dc.fillRectangle(x + s * 18, line - 4 - (s % 2) * 2, sw, 6);
        }

        // The capybara, soaking up to its chin
        var u = (h >= 60) ? 3 : 2;
        var foot = y + (h * 82) / 100;
        var hx = x + w / 2 - 10 * u;
        for (var i = 0; i < HEAD.size(); i++) {
            var p = HEAD[i];
            dc.setColor(p[4], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(hx + p[0] * u, foot + (p[1] - 10) * u, p[2] * u, p[3] * u);
        }
        // Guests as round heads on both sides
        for (var g = 0; g < guests && g < 2; g++) {
            var gx = (g == 0) ? x + w / 5 - 4 * u : x + (w * 4) / 5 - 4 * u;
            dc.setColor(g == 0 ? 0x6DBB4E : 0xF6F4FA, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + u, foot - 6 * u, 6 * u, u);
            dc.fillRectangle(gx, foot - 5 * u, 8 * u, 5 * u);
            dc.setColor(0x2A2220, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + 2 * u, foot - 3 * u, u, u);
            dc.fillRectangle(gx + 5 * u, foot - 3 * u, u, u);
        }
        dc.setColor(c[2], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, foot, w, 2 * u);
        dc.setColor(c[3], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(hx - 2 * u, foot, 8 * u, u);
        dc.fillRectangle(hx + 14 * u, foot, 9 * u, u);
        dc.fillRectangle(x + w / 8, foot + 2 * u, 6 * u, u);
        dc.fillRectangle(x + (w * 3) / 4, foot + 2 * u, 7 * u, u);

        if (warm) {
            // The second hand moves the steam whenever the glance is redrawn.
            var t = System.getClockTime().sec % 4;
            dc.setColor(c[5], Graphics.COLOR_TRANSPARENT);
            for (var q = 0; q < 4; q++) {
                var sx = x + (w * (2 * q + 1)) / 8 + ((q + t) % 2) * u;
                var sy = line - (2 + (q + t) % 4 * 2) * u;
                if (sy > y) { dc.fillRectangle(sx, sy, 2 * u, u); }
                if (sy - 2 * u > y) { dc.fillRectangle(sx + u, sy - 2 * u, 2 * u, u); }
            }
        }
    }
}
