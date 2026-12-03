import Toybox.Application.Storage;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Pawtrail Cozy Mini-Diorama Glance View (100% Pure 16-Bit Pixel Art, Zero Text, Zero Stats)
// Self-contained (:glance) code — ultra-low RAM (< 8 KB), adapts cleanly to any AMOLED watch (360-454 px).
// Matches the panoramic mini-living-room mockup: potted plant, sleeping Orange Tabby,
// sunlit 4-pane window, oval terracotta rug, sitting Tuxedo cat, and miniature cat tree.
(:glance)
class SanctuaryGlanceView extends WatchUi.GlanceView {
    const OUT = 0x24160E; // Uniform 16-bit dark brown pixel outline

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();

        // 1. Pure AMOLED black background
        dc.setColor(0x000000, 0x000000);
        dc.clear();

        // Lightweight event tint saved by the main app (no heavy modules in :glance)
        var skyTop = 0xFFF3B8;
        var skyBot = 0xFFE07D;
        var hasSparkle = false;
        var raw = Storage.getValue("pawtrail_v2_glance");
        if (raw != null && (raw instanceof Dictionary)) {
            var d = raw as Dictionary;
            var evId = d.get("evId");
            if (evId != null && (evId instanceof Number) && (evId as Number) > 0 && (evId as Number) < 15) {
                var sc = d.get("evSky");
                if (sc != null && (sc instanceof Number)) {
                    skyTop = sc as Number;
                    skyBot = sc as Number;
                }
                hasSparkle = true;
            }
        }

        // Uniform pixel block size (2px on 360-416px watches, 3px on 454px watches)
        var b = (h >= 112) ? 3 : 2;

        // Panoramic diorama frame dimensions (leaves clean safe margin on right curve)
        var fw = w - (b * 4);
        var fh = h - (b * 6);
        if (fh > (b * 34)) { fh = b * 34; }
        if (fh < (b * 24)) { fh = b * 24; }
        // Snap frame to pixel grid b
        fw = (fw / b) * b;
        fh = (fh / b) * b;
        var fx = b;
        var fy = ((h - fh) / 2 / b) * b;

        // 2. Rounded-Pixel Wooden Diorama Outer Frame
        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(fx + b, fy, fw - (b * 2), fh);
        dc.fillRectangle(fx, fy + b, fw, fh - (b * 2));

        dc.setColor(0x8C5830, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(fx + b, fy + b, fw - (b * 2), fh - (b * 2));

        var ix = fx + (b * 2);
        var iy = fy + (b * 2);
        var iw = fw - (b * 4);
        var ih = fh - (b * 4);

        // 3. Cozy Room Interior: Warm Beige Wall + Wooden Floor Planks
        var floorH = (ih / 3 / b) * b;
        var floorY = iy + ih - floorH;

        dc.setColor(0xE6CCA0, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ix, iy, iw, ih - floorH);
        // Soft lower wall warmth
        dc.setColor(0xD9B98A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ix, floorY - (b * 4), iw, b * 4);
        // Baseboard line
        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ix, floorY - b, iw, b);

        // Wooden plank floor
        dc.setColor(0x9E683B, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ix, floorY, iw, floorH);
        dc.setColor(0x784A26, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ix, floorY + (b * 3), iw, b);
        if (floorH >= (b * 7)) {
            dc.fillRectangle(ix, floorY + (b * 6), iw, b);
        }

        // 4. Centered Sunlit 4-Pane Window
        var cx = ix + ((iw / 2 / b) * b);
        drawMiniWindow(dc, cx - (b * 7), iy + (b * 2), b * 14, b * 12, b, skyTop, skyBot, hasSparkle);

        // 5. Stepped Pixel Oval Terracotta Rug (centered on floor)
        var rugY = floorY + b;
        drawMiniRug(dc, cx, rugY, b);

        // 6. Potted Green Houseplant (left side)
        var plantX = ix + (b * 8);
        var plantBaseY = floorY + (b * 2);
        drawMiniPlant(dc, plantX, plantBaseY, b);

        // 7. Miniature Wooden Cat Tree (right side)
        var treeX = ix + iw - (b * 12);
        var treeBaseY = floorY + (b * 3);
        drawMiniCatTree(dc, treeX, treeBaseY, b);

        // 8. Curled Sleeping Orange Tabby (left of rug)
        var oyenX = cx - (b * 15);
        var oyenY = floorY + (b * 4);
        drawSleepingOyen(dc, oyenX, oyenY, b);

        // 9. Sitting Black-and-White Tuxedo Cat (right of rug)
        var tuxX = cx + (b * 12);
        var tuxY = floorY + (b * 4);
        drawSittingTuxedo(dc, tuxX, tuxY, b);
    }

    function drawMiniWindow(dc as Graphics.Dc, wx as Number, wy as Number, ww as Number, wh as Number, b as Number, skyTop as Number, skyBot as Number, sparkle as Boolean) as Void {
        // Outer outline & wood frame
        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx - b, wy - b, ww + (b * 2), wh + (b * 2));
        dc.setColor(0x8C5830, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx, wy, ww, wh);

        // Event-tinted glass panes
        var gx = wx + b;
        var gy = wy + b;
        var gw = ww - (b * 2);
        var gh = wh - (b * 2);
        dc.setColor(skyTop, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(gx, gy, gw, gh);
        dc.setColor(skyBot, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(gx, gy + (gh / 2), gw, gh - (gh / 2));

        if (sparkle) {
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (b * 2), gy + b, b, b);
            dc.fillRectangle(gx + gw - (b * 3), gy + (b * 2), b, b);
        }

        // 4-pane mullions
        dc.setColor(0x8C5830, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(gx + (gw / 2) - (b / 2), gy, b, gh);
        dc.fillRectangle(gx, gy + (gh / 2) - (b / 2), gw, b);

        // Solid window sill
        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx - (b * 2), wy + wh, ww + (b * 4), b * 2);
        dc.setColor(0xA86E3E, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx - b, wy + wh, ww + (b * 2), b);
    }

    function drawMiniRug(dc as Graphics.Dc, cx as Number, ry as Number, b as Number) as Void {
        var widths = [12, 18, 20, 18, 12];
        for (var i = 0; i < widths.size(); i++) {
            var hw = (widths[i] as Number) * b / 2;
            var py = ry + (i * b);
            dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - hw - b, py, (hw + b) * 2, b);
            dc.setColor((i == 0 || i == 4) ? 0xE8925A : 0xC95A3A, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - hw, py, hw * 2, b);
        }

        // Small warm diamond and two tassels, matching the full sanctuary rug.
        for (var m = 0; m < 3; m++) {
            var dw = ((m == 1) ? 4 : 2) * b;
            dc.setColor(0xE8925A, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - (dw / 2), ry + ((m + 1) * b), dw, b);
        }
        var hwMid = (widths[2] as Number) * b / 2;
        dc.setColor(0xE8925A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - hwMid - (b * 2), ry + (b * 2), b, b);
        dc.fillRectangle(cx + hwMid + b, ry + (b * 2), b, b);
    }

    function drawMiniPlant(dc as Graphics.Dc, cx as Number, baseY as Number, b as Number) as Void {
        // Leafy green crown
        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 4), baseY - (b * 10), b * 8, b * 6);
        dc.fillRectangle(cx - (b * 2), baseY - (b * 12), b * 4, b * 2);
        dc.setColor(0x3D8A4E, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 3), baseY - (b * 9), b * 6, b * 5);
        dc.setColor(0x62B86A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - b, baseY - (b * 11), b * 2, b * 4);
        dc.fillRectangle(cx - (b * 3), baseY - (b * 8), b * 2, b * 2);

        // Terracotta pot
        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 3), baseY - (b * 4), b * 6, b * 5);
        dc.setColor(0xC95B38, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 2), baseY - (b * 3), b * 4, b * 3);
        dc.setColor(0xE67E53, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 2), baseY - (b * 3), b * 4, b);
    }

    function drawMiniCatTree(dc as Graphics.Dc, cx as Number, baseY as Number, b as Number) as Void {
        // Base board
        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 6), baseY - b, b * 12, b * 2);
        dc.setColor(0xB58E5B, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 5), baseY - b, b * 10, b);

        // Cubby house on left
        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 5), baseY - (b * 7), b * 6, b * 6);
        dc.setColor(0xC79F6B, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 4), baseY - (b * 6), b * 4, b * 4);
        dc.setColor(0x3B2618, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 3), baseY - (b * 5), b * 2, b * 3);

        // Tall scratching post & top perch
        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 3), baseY - (b * 14), b * 3, b * 7);
        dc.setColor(0xDEC095, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 2), baseY - (b * 13), b, b * 6);

        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 5), baseY - (b * 16), b * 7, b * 3);
        dc.setColor(0xD1AA77, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (b * 4), baseY - (b * 15), b * 5, b);

        // Side lower perch on right
        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx + (b * 2), baseY - (b * 10), b * 3, b * 9);
        dc.setColor(0xDEC095, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx + (b * 3), baseY - (b * 9), b, b * 8);
        dc.setColor(OUT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx + b, baseY - (b * 11), b * 5, b * 2);
        dc.setColor(0xD1AA77, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx + (b * 2), baseY - (b * 10), b * 3, b);
    }

    // Curled-up sleeping Orange Tabby (12x7 pixel grid)
    function drawSleepingOyen(dc as Graphics.Dc, footX as Number, footY as Number, b as Number) as Void {
        var rows = [
            "......00.00.",
            "..000001010.",
            ".01211111110",
            "011211011140",
            "013111100440",
            ".0121114440.",
            "..00000000.."
        ];
        var pal = [OUT, 0xEB8A34, 0xB85D19, 0xFFC067, 0xFFF2DC];
        drawMiniSprite(dc, rows, pal, footX, footY, b);
    }

    // Sitting Black-and-White Tuxedo Cat (9x12 pixel grid)
    function drawSittingTuxedo(dc as Graphics.Dc, footX as Number, footY as Number, b as Number) as Void {
        var rows = [
            ".00..00..",
            ".010010..",
            "01111110.",
            "01511510.",
            "01144110.",
            ".014410..",
            ".0144100.",
            "011441100",
            "011441110",
            "01144110.",
            "04400440.",
            ".000000.."
        ];
        var pal = [OUT, 0x262933, 0x181A22, 0x454B5E, 0xFAFBFD, 0xFFE885];
        drawMiniSprite(dc, rows, pal, footX, footY, b);
    }

    function drawMiniSprite(dc as Graphics.Dc, rows as Array, pal as Array, footX as Number, footY as Number, b as Number) as Void {
        var rh = rows.size();
        var rw = (rows[0] as String).length();
        var leftX = footX - ((rw * b) / 2);
        var topY = footY - (rh * b);

        for (var r = 0; r < rh; r++) {
            var chars = (rows[r] as String).toCharArray();
            for (var c = 0; c < rw; c++) {
                var ch = chars[c];
                if (ch == '.') { continue; }
                var idx = ch.toNumber() - 48;
                if (idx >= 0 && idx < pal.size()) {
                    dc.setColor(pal[idx] as Number, Graphics.COLOR_TRANSPARENT);
                    dc.fillRectangle(leftX + (c * b), topY + (r * b), b, b);
                }
            }
        }
    }
}
