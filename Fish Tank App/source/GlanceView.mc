import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Glance: a slim pixel-art aquarium strip, drawn with no storage reads and no fonts.
// The launcher icon on the left is rendered by Garmin OS from the manifest.
(:glance)
class FishTankGlanceView extends WatchUi.GlanceView {
    const COL_BG = 0x000000;
    const COL_FRAME = 0x6FA8B5;
    const COL_FRAME_INNER = 0x264D59;
    const COL_GLINT = 0xD8F8FF;

    const COL_WATER_0 = 0x127A8A;
    const COL_WATER_1 = 0x0E556B;
    const COL_WATER_2 = 0x0B344D;
    const COL_WATER_3 = 0x081E33;
    const COL_RAY_TOP = 0x1D8F9E;
    const COL_RAY_MID = 0x166B7F;

    const COL_GRAVEL_BASE = 0x7D4E9E;
    const COL_GRAVEL_LIGHT = 0x9E6AC4;
    const COL_GRAVEL_DARK = 0x553270;
    const COL_PEBBLE = 0x3D2154;

    const COL_WEED_DARK = 0x157A45;
    const COL_WEED_LIGHT = 0x28B86B;

    const COL_CORAL_DARK = 0x8F359E;
    const COL_CORAL_LIGHT = 0xCC66DB;

    const COL_ROCK_DARK = 0x4F3B2E;
    const COL_ROCK_MID = 0x7D614D;
    const COL_ROCK_LIGHT = 0xA88870;

    const COL_BUBBLE = 0x9EE8FF;
    const COL_BUBBLE_CORE = 0xFFFFFF;

    const CORAL_OFFSETS = [
        [4, 1], [5, 1], [3, 2], [4, 2], [5, 2], [6, 2],
        [2, 3], [4, 3], [6, 3], [7, 3],
        [1, 4], [2, 4], [4, 4], [5, 4], [7, 4], [8, 4],
        [0, 5], [3, 5], [5, 5], [8, 5],
        [2, 6], [6, 6], [7, 6]
    ];

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();

        dc.setColor(COL_BG, COL_BG);
        dc.fillRectangle(0, 0, w, h);

        // Pixel scale: 2 px logical pixels on high-res AMOLED, 1 px on compact MIP.
        var px = (h >= 68) ? 2 : 1;

        // Slim tank strip, centered vertically; leave a safe right margin for round glass.
        var tankH = snapToGrid((h * 66) / 100, px);
        if (tankH < px * 16) {
            tankH = snapToGrid(h - (px * 4), px);
        }
        var tankY = snapToGrid((h - tankH) / 2, px);
        // Keep the strip inside the round-glass chord on small MIP glances too.
        var safeInset = snapToGrid((w * 6) / 100, px);
        if (safeInset < px * 4) {
            safeInset = px * 4;
        }
        var tankX = safeInset;
        var tankW = snapToGrid(w - (safeInset * 2), px);

        var innerX = tankX + px;
        var innerY = tankY + px;
        var innerW = tankW - (px * 2);
        var innerH = tankH - (px * 2);
        if (innerW <= px * 8 || innerH <= px * 8) {
            return;
        }

        var gravelH = snapToGrid((innerH * 22) / 100, px);
        if (gravelH < px * 3) {
            gravelH = px * 3;
        }
        var gravelY = innerY + innerH - gravelH;
        var waterH = gravelY - innerY;

        drawWaterBands(dc, innerX, innerY, innerW, waterH, px);
        drawLightRays(dc, innerX, innerY, innerW, waterH, px);
        drawSeaweed(dc, innerX + (px * 4), gravelY, waterH, px);
        drawCoralAndRock(dc, innerX + innerW - (px * 18), gravelY, waterH, px);
        drawGravel(dc, innerX, gravelY, innerW, gravelH, px);
        drawBubbles(dc, innerX, innerY, innerW, waterH, px);
        drawTankFrame(dc, tankX, tankY, tankW, tankH, px);
    }

    function drawWaterBands(dc, x, y, w, h, px) {
        var bandH = snapToGrid(h / 4, px);
        if (bandH < px) {
            bandH = px;
        }
        dc.setColor(COL_WATER_0, COL_WATER_0);
        dc.fillRectangle(x, y, w, bandH);
        dc.setColor(COL_WATER_1, COL_WATER_1);
        dc.fillRectangle(x, y + bandH, w, bandH);
        dc.setColor(COL_WATER_2, COL_WATER_2);
        dc.fillRectangle(x, y + (bandH * 2), w, bandH);
        var y3 = y + (bandH * 3);
        dc.setColor(COL_WATER_3, COL_WATER_3);
        dc.fillRectangle(x, y3, w, (y + h) - y3);
    }

    function drawLightRays(dc, x, y, w, h, px) {
        var ray1Start = x + snapToGrid((w * 34) / 100, px);
        var ray2Start = x + snapToGrid((w * 52) / 100, px);
        var rows = h / px;
        var halfRows = rows / 2;
        for (var r = 0; r < rows; r += 1) {
            var ry = y + (r * px);
            var shift = r * px;
            dc.setColor((r < halfRows) ? COL_RAY_TOP : COL_RAY_MID, COL_BG);
            var rx1 = ray1Start - shift;
            if (rx1 >= x + px && rx1 + (px * 4) < x + w) {
                dc.fillRectangle(rx1, ry, px * 4, px);
            }
            var rx2 = ray2Start - shift;
            if (rx2 >= x + px && rx2 + (px * 2) < x + w) {
                dc.fillRectangle(rx2, ry, px * 2, px);
            }
        }
    }

    function drawSeaweed(dc, baseX, gravelY, waterH, px) {
        var maxRows = (waterH / px) - 1;
        if (maxRows < 5) {
            return;
        }
        drawKelpStalk(dc, baseX, gravelY, (maxRows * 65) / 100, 0, px);
        drawKelpStalk(dc, baseX + (px * 4), gravelY, (maxRows * 88) / 100, 1, px);
        drawKelpStalk(dc, baseX + (px * 8), gravelY, (maxRows * 58) / 100, -1, px);
    }

    function drawKelpStalk(dc, x, gravelY, heightPx, phase, px) {
        for (var i = 1; i <= heightPx; i += 1) {
            var sway = (((i + phase) / 2) % 2 == 0) ? 0 : px;
            var py = gravelY - (i * px);
            dc.setColor((i % 3 == 0) ? COL_WEED_LIGHT : COL_WEED_DARK, COL_BG);
            dc.fillRectangle(x + sway, py, px, px);
            if (i % 4 == 0) {
                dc.setColor(COL_WEED_LIGHT, COL_BG);
                dc.fillRectangle(x + sway + px, py, px, px);
            }
        }
    }

    function drawCoralAndRock(dc, baseX, gravelY, waterH, px) {
        if (waterH < px * 6) {
            return;
        }
        for (var i = 0; i < CORAL_OFFSETS.size(); i += 1) {
            var pt = CORAL_OFFSETS[i];
            var cx = baseX + (pt[0] * px);
            var cy = gravelY - (pt[1] * px);
            dc.setColor((pt[1] >= 4) ? COL_CORAL_LIGHT : COL_CORAL_DARK, COL_BG);
            dc.fillRectangle(cx, cy, px, px);
        }
        var rx = baseX + (px * 9);
        dc.setColor(COL_ROCK_DARK, COL_BG);
        dc.fillRectangle(rx, gravelY - (px * 2), px * 7, px * 2);
        dc.setColor(COL_ROCK_MID, COL_BG);
        dc.fillRectangle(rx + px, gravelY - (px * 3), px * 5, px * 2);
        dc.setColor(COL_ROCK_LIGHT, COL_BG);
        dc.fillRectangle(rx + (px * 2), gravelY - (px * 3), px * 3, px);
    }

    function drawGravel(dc, x, y, w, h, px) {
        dc.setColor(COL_GRAVEL_BASE, COL_GRAVEL_BASE);
        dc.fillRectangle(x, y, w, h);
        dc.setColor(COL_GRAVEL_LIGHT, COL_GRAVEL_LIGHT);
        dc.fillRectangle(x, y, w, px);
        dc.setColor(COL_GRAVEL_DARK, COL_GRAVEL_DARK);
        dc.fillRectangle(x, y + h - px, w, px);
        var cols = w / px;
        for (var c = 2; c < cols - 2; c += 5) {
            var gx = x + (c * px);
            dc.setColor(COL_GRAVEL_DARK, COL_BG);
            dc.fillRectangle(gx, y + px, px * 2, px);
            if ((c % 15) == 2 && h >= px * 3) {
                dc.setColor(COL_PEBBLE, COL_BG);
                dc.fillRectangle(gx + px, y, px * 3, px);
            } else if ((c % 10) == 2 && h >= px * 3) {
                dc.setColor(COL_GRAVEL_LIGHT, COL_BG);
                dc.fillRectangle(gx + (px * 2), y + (px * 2), px, px);
            }
        }
    }

    function drawBubbles(dc, x, y, w, waterH, px) {
        var b1x = x + snapToGrid((w * 60) / 100, px);
        var b1y = y + snapToGrid((waterH * 52) / 100, px);
        drawSingleBubble(dc, b1x, b1y, px);
        var b2x = x + snapToGrid((w * 80) / 100, px);
        var b2y = y + snapToGrid((waterH * 26) / 100, px);
        drawSingleBubble(dc, b2x, b2y, px);
        dc.setColor(COL_BUBBLE_CORE, COL_BG);
        dc.fillRectangle(b1x + (px * 3), b1y + (px * 2), px, px);
        dc.fillRectangle(b2x - (px * 2), b2y + (px * 2), px, px);
        dc.fillRectangle(x + snapToGrid((w * 18) / 100, px), y + snapToGrid((waterH * 45) / 100, px), px, px);
    }

    function drawSingleBubble(dc, x, y, px) {
        dc.setColor(COL_BUBBLE, COL_BG);
        dc.fillRectangle(x, y, px * 2, px * 2);
        dc.setColor(COL_BUBBLE_CORE, COL_BG);
        dc.fillRectangle(x, y, px, px);
    }

    function drawTankFrame(dc, x, y, w, h, px) {
        dc.setColor(COL_FRAME, COL_BG);
        dc.fillRectangle(x + px, y, w - (px * 2), px);
        dc.fillRectangle(x + px, y + h - px, w - (px * 2), px);
        dc.fillRectangle(x, y + px, px, h - (px * 2));
        dc.fillRectangle(x + w - px, y + px, px, h - (px * 2));
        dc.setColor(COL_FRAME_INNER, COL_BG);
        dc.fillRectangle(x + px, y + px, px, px);
        dc.fillRectangle(x + w - (px * 2), y + px, px, px);
        dc.fillRectangle(x + px, y + h - (px * 2), px, px);
        dc.fillRectangle(x + w - (px * 2), y + h - (px * 2), px, px);
        dc.setColor(COL_GLINT, COL_BG);
        dc.fillRectangle(x + (px * 2), y + px, px * 2, px);
    }

    function snapToGrid(value, grid) {
        return (value / grid) * grid;
    }
}
