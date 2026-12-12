import Toybox.Graphics;
import Toybox.Lang;

module DinoRenderer {
    function pixelScale(screenW as Number) as Number {
        if (screenW >= 360) { return 3; } // 24x3 = 72x72 crisp procedural pixel dino
        return 2; // 24x2 = 48x48 on 240/260/280 MIP
    }

    function drawDino(
        dc as Dc,
        spans as Array<Number>?,
        pal as Array<Number>?,
        cx as Number,
        cy as Number,
        px as Number,
        flipX as Boolean,
        flashWhite as Boolean
    ) as Void {
        if (spans == null || pal == null) { return; }
        var size = DinoSprites.GRID_SIZE * px;
        var x0 = cx - (size / 2);
        var y0 = cy - (size / 2);

        var padRx = (size * 44) / 100;
        var padRy = (size * 13) / 100;
        var padY  = cy + (size / 2) - 2;
        dc.setColor(UiLayout.COL_PAD, Graphics.COLOR_TRANSPARENT);
        dc.fillEllipse(cx, padY, padRx, padRy);
        dc.setColor(UiLayout.COL_PADRIM, Graphics.COLOR_TRANSPARENT);
        dc.drawEllipse(cx, padY, padRx, padRy);

        var n = spans.size();
        var lastCol = -1;
        for (var i = 0; i < n; i += 4) {
            var sx  = spans[i];
            var sy  = spans[i + 1];
            var sl  = spans[i + 2];
            var cid = spans[i + 3];
            var col = flashWhite ? 0xFFFFFF : pal[cid];
            if (col != lastCol) {
                dc.setColor(col, Graphics.COLOR_TRANSPARENT);
                lastCol = col;
            }
            var drawX = flipX ? (x0 + (DinoSprites.GRID_SIZE - sx - sl) * px) : (x0 + sx * px);
            dc.fillRectangle(drawX, y0 + (sy * px), sl * px, px);
        }
    }

    function drawAttackVfx(dc as Dc, elem as Number, cx as Number, cy as Number, frame as Number) as Void {
        if (frame <= 0 || frame > 4) { return; }
        var r = 10 + (frame * 7);
        var col = DinoData.ELEM_COLORS[elem];
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);

        if (elem == 0) {
            dc.fillRectangle(cx - r, cy - r/2, 8, 8);
            dc.fillRectangle(cx + r - 8, cy - r, 8, 8);
            dc.fillRectangle(cx - 4, cy + r/2, 8, 8);
            dc.setColor(0xFFEE55, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - r/2, cy - r/2, 6, 6);
            dc.fillRectangle(cx + r/2, cy, 6, 6);
        } else if (elem == 1) {
            dc.drawCircle(cx, cy, r);
            dc.fillCircle(cx - r, cy - 6, 4);
            dc.fillCircle(cx + r, cy + 4, 4);
            dc.setColor(0xAADDFF, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(cx, cy, r / 2);
        } else if (elem == 2) {
            dc.setPenWidth(3);
            dc.drawLine(cx - r, cy - r, cx + r, cy + r);
            dc.drawLine(cx - r + 10, cy - r, cx + r, cy + r - 10);
            dc.setPenWidth(1);
        } else if (elem == 3) {
            dc.setPenWidth(3);
            dc.drawLine(cx + 8, cy - r, cx - 8, cy);
            dc.drawLine(cx - 8, cy, cx + 10, cy + 2);
            dc.drawLine(cx + 10, cy + 2, cx - 6, cy + r);
            dc.setPenWidth(1);
        } else if (elem == 4) {
            dc.fillRectangle(cx - r, cy - 6, 9, 9);
            dc.fillRectangle(cx + r - 9, cy - 10, 9, 9);
            dc.fillRectangle(cx - 4, cy + r - 8, 9, 9);
        } else if (elem == 5) {
            dc.drawCircle(cx, cy, r);
            dc.setPenWidth(3);
            dc.drawLine(cx - r/2, cy - r/2, cx + r/2, cy + r/2);
            dc.drawLine(cx + r/2, cy - r/2, cx - r/2, cy + r/2);
            dc.setPenWidth(1);
        } else {
            dc.setPenWidth(3);
            dc.drawLine(cx - r, cy, cx + r, cy);
            dc.drawLine(cx, cy - r, cx, cy + r);
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, cy, 5);
            dc.setPenWidth(1);
        }
    }
}
