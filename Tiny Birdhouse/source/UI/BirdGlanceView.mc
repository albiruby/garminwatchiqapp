import Toybox.Application.Storage;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

// SCR-00: a tiny birdhouse window with the birds that are really on the branch.
// Everything but the birds is procedural. The app stores the art of the visiting birds in
// "glanceArt", so the glance loads no bird resources and touches none of the app modules.
(:glance)
class BirdGlanceView extends WatchUi.GlanceView {
    const PW = 108;          // window panel
    const PH = 84;

    function initialize() {
        GlanceView.initialize();
    }

    function read(key) {
        return Storage.getValue(key);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var top = (dc.getHeight() - PH) / 2;
        var rec = read("glance");
        var art = read("glanceArt");
        var book = 0;
        var left = 0;
        if (rec instanceof Array && rec.size() == 4) {
            book = rec[0];
            if (rec[1] >= 0) { left = rec[2] - Time.now().value(); }
        }

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        scene(dc, top, left > 0);
        if (art instanceof Array) {
            for (var i = 0; i < art.size(); i++) {
                var x = art.size() == 1 ? PW / 2 - 24 : 5 + i * 50;
                bird(dc, art[i], x, top + 19, i == 1);
            }
        }
        // wooden frame over everything
        rect(dc, 0x6B4226, 0, top, PW, 5);
        rect(dc, 0x6B4226, 0, top + PH - 5, PW, 5);
        rect(dc, 0x6B4226, 0, top, 5, PH);
        rect(dc, 0x6B4226, PW - 5, top, 5, PH);
        rect(dc, 0x9C6A40, 2, top, PW - 4, 2);
        rect(dc, 0x3E2414, 5, top + 5, PW - 10, 2);
        for (var c = 0; c < 4; c++) {       // clipped corners
            rect(dc, 0x000000, c % 2 == 0 ? 0 : PW - 2, c < 2 ? top : top + PH - 2, 2, 2);
        }

        var tx = PW + 12;
        var mid = Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(0xFFD84A, Graphics.COLOR_TRANSPARENT);
        dc.drawText(tx, top + 16, WatchUi.loadResource(Rez.Fonts.PixM) as FontResource, book + "/40", Graphics.TEXT_JUSTIFY_LEFT | mid);

        // collection progress
        var bw = w - tx - 24;
        if (bw > 110) { bw = 110; }
        rect(dc, 0x3E2414, tx, top + 35, bw, 8);
        rect(dc, 0x74B85A, tx, top + 35, bw * book / 40, 8);

        var status = WatchUi.loadResource(Rez.Strings.GlanceEmpty) as String;
        if (left > 0) {
            status = (WatchUi.loadResource(Rez.Strings.GlanceSeeds) as String) + " "
                + (left / 3600) + ":" + ((left % 3600) / 60).format("%02d");
        }
        dc.setColor(left > 0 ? 0xFFF4DC : 0xB8A48C, Graphics.COLOR_TRANSPARENT);
        dc.drawText(tx, top + 64, WatchUi.loadResource(Rez.Fonts.PixS) as FontResource, status, Graphics.TEXT_JUSTIFY_LEFT | mid);
    }

    function rect(dc, c, x, y, w, h) {
        dc.setColor(c, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, w, h);
    }

    // Sky for the time of day, hills, branch and the seed tray.
    function scene(dc, top, seeds) {
        var hr = System.getClockTime().hour;
        var sky = [0x070B1A, 0x101A34, 0x162240, 0x0A1418];
        if (hr >= 5 && hr < 12) { sky = [0x7EC8EC, 0xBCE4EC, 0xFFD2A8, 0x7DBB7A]; }
        else if (hr >= 12 && hr < 19) { sky = [0x5AA6DC, 0xF2C890, 0xF8A868, 0xA8693F]; }
        rect(dc, sky[0], 0, top, PW, 24);
        rect(dc, sky[1], 0, top + 24, PW, 18);
        rect(dc, sky[2], 0, top + 42, PW, 18);
        rect(dc, sky[3], 0, top + 56, PW, PH - 56);
        if (hr >= 5 && hr < 19) {
            dc.setColor(0xFFF0A0, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(PW - 20, top + 18, 7);
        } else {
            dc.setColor(0xFFF2C4, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(PW - 20, top + 18, 7);
            dc.setColor(sky[0], Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(PW - 24, top + 16, 6);
            rect(dc, 0xE8ECFF, 14, top + 13, 2, 2);
            rect(dc, 0xE8ECFF, 40, top + 11, 2, 2);
            rect(dc, 0xE8ECFF, 62, top + 15, 2, 2);
        }
        rect(dc, 0x2E1A0E, 0, top + 65, PW, 7);
        rect(dc, 0x9C6A40, 0, top + 66, PW, 4);
        rect(dc, 0x74B85A, 50, top + 61, 6, 4);
        if (seeds) { rect(dc, 0xFFD98A, PW / 2 - 9, top + 73, 18, 3); }
        rect(dc, 0xC08A58, PW / 2 - 14, top + 75, 28, 5);
    }

    // art = [palette, runs], see tools/make-art.py. 2 px per block, feet on the branch.
    function bird(dc, a, x, y, flip) {
        var p = a[0];
        var r = a[1];
        for (var i = 0; i < r.size(); i++) {
            var v = r[i];
            var n = (v >> 10) & 31;
            var rx = v & 31;
            if (flip) { rx = 24 - rx - n; }
            dc.setColor(p[v >> 15], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x + rx * 2, y + ((v >> 5) & 31) * 2, n * 2, 2);
        }
    }
}
