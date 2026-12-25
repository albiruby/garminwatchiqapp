import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Procedural birdhouse window on the 390x390 canvas: sky, branch, tray, decor and frame.
module Scene {
    const CX = 195;
    const BRANCH_Y = 216;
    const SILL_Y = 270;
    const PERCH_X = [145, 245];

    const SKY = [
        [0x7EC8EC, 0x9AD6EE, 0xBCE4EC, 0xFBE3C0, 0xFFD2A8],
        [0x5AA6DC, 0x8CBCD8, 0xF2C890, 0xF8A868, 0xF08858],
        [0x04060F, 0x070B1A, 0x0B1226, 0x101A34, 0x162240]
    ];
    const HILL = [0x7DBB7A, 0xA8693F, 0x0A1418];
    const HILL2 = [0x5E9F66, 0x7E4A32, 0x060D10];
    const WOOD = 0x6B4226;
    const WOOD_DARK = 0x3E2414;
    const WOOD_LIGHT = 0x8A5A36;

    function rect(dc, c, x, y, w, h) {
        dc.setColor(c, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, w, h);
    }

    function sky(dc, p, tick) {
        for (var i = 0; i < 5; i++) { rect(dc, SKY[p][i], 0, i * 50, 390, 60); }
        if (p == 2) {
            var stars = [120, 70, 160, 120, 230, 92, 290, 140, 70, 160, 320, 180, 200, 150, 95, 118];
            for (var i = 0; i < stars.size(); i += 2) {
                var bright = (tick / 5 + i) % 7 != 0;
                rect(dc, bright ? 0xE8ECFF : 0x5A6488, stars[i], stars[i + 1], 4, 4);
            }
            dc.setColor(0xFFF2C4, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(264, 104, 20);
            dc.setColor(SKY[2][2], Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(255, 98, 18);
        } else {
            dc.setColor(p == 0 ? 0xFFF0A0 : 0xFFD070, Graphics.COLOR_TRANSPARENT);
            if (p == 0) { dc.fillCircle(118, 112, 20); } else { dc.fillCircle(276, 170, 26); }
            var drift = (tick / 4) % 360;
            cloud(dc, p == 0 ? 0xFFFFFF : 0xFFE2C4, 20 + drift, 98);
            cloud(dc, p == 0 ? 0xF2FAFF : 0xFFD6B0, (250 + drift) % 380, 142);
        }
        dc.setColor(HILL[p], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(90, 330, 120);
        dc.fillCircle(300, 340, 126);
        dc.setColor(HILL2[p], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(200, 370, 130);
    }

    function cloud(dc, c, x, y) {
        rect(dc, c, x, y, 44, 8);
        rect(dc, c, x + 8, y - 8, 26, 8);
    }

    function branch(dc) {
        rect(dc, 0x2E1A0E, 20, BRANCH_Y - 2, 350, 14);
        rect(dc, 0x7A4E2C, 20, BRANCH_Y, 350, 10);
        rect(dc, 0x9C6A40, 20, BRANCH_Y, 350, 3);
        rect(dc, 0x5A9A48, 66, BRANCH_Y - 8, 12, 6);
        rect(dc, 0x74B85A, 312, BRANCH_Y - 8, 12, 6);
        rect(dc, 0x5A9A48, 298, BRANCH_Y + 12, 10, 6);
    }

    function decor(dc, id) {
        if (id == 0) {
            BirdArt.icon(dc, "decor0", 76, BRANCH_Y - 10, 2);
            BirdArt.icon(dc, "decor0", 314, BRANCH_Y - 10, 2);
        } else if (id == 1) {
            rect(dc, 0xD8C08A, 94, 60, 2, 50);
            BirdArt.icon(dc, "decor1", 95, 108, 3);
        } else if (id == 2) {
            rect(dc, 0x4A2A1A, 306, 60, 2, 56);
            BirdArt.icon(dc, "decor2", 307, 114, 3);
        } else if (id == 3) {
            BirdArt.icon(dc, "decor3", CX, BRANCH_Y - 14, 2);
        } else if (id == 4) {
            rect(dc, 0xE03A4E, 91, 60, 2, 52);
            BirdArt.icon(dc, "decor4", 92, 110, 3);
        } else if (id == 5) {
            BirdArt.icon(dc, "decor5", 282, SILL_Y - 20, 2);
        }
    }

    function tray(dc, seed) {
        if (seed >= 0) {
            var key = "seed" + seed;
            BirdArt.icon(dc, key, 175, 234, 2);
            BirdArt.icon(dc, key, 215, 234, 2);
            BirdArt.icon(dc, key, 195, 230, 2);
        }
        rect(dc, WOOD_DARK, 144, 246, 102, 24);
        rect(dc, 0xA06C40, 147, 249, 96, 18);
        rect(dc, 0xC08A58, 147, 249, 96, 4);
    }

    // Round wooden hole along the bezel, plus the sill that carries the menu.
    function frame(dc) {
        rect(dc, WOOD, 0, SILL_Y, 390, 120);
        rect(dc, WOOD_LIGHT, 0, SILL_Y, 390, 4);
        rect(dc, WOOD_DARK, 0, SILL_Y + 4, 390, 2);
        dc.setPenWidth(34);
        dc.setColor(WOOD, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(CX, CX, 180);
        dc.setPenWidth(2);
        dc.setColor(0x5A361E, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(CX, CX, 184);
        dc.drawCircle(CX, CX, 174);
        dc.setPenWidth(4);
        dc.setColor(WOOD_DARK, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(CX, CX, 163, Graphics.ARC_COUNTER_CLOCKWISE, 332, 208);
        dc.setPenWidth(1);
    }

    // Dark rounded label, centred; keeps text readable on any sky.
    function label(dc, text, y, color) {
        var w = dc.getTextWidthInPixels(text, UiFonts.small()) + 24;
        dc.setColor(0x1E120A, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(CX - w / 2, y, w, 28, 8);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(CX, y + 14, UiFonts.small(), text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

module UiFonts {
    var _s = null;
    var _m = null;
    var _l = null;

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
}
