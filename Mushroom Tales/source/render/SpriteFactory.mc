import Toybox.Graphics;
import Toybox.Lang;

// Sprites are generated pixel runs, not sliced PNGs. Each sprite is a compact
// printable string; decoding it once into bytes keeps drawing cheap and lets the
// same art scale to 2x/3x/4x without bitmap-resource memory.
module SpriteFactory {
    const W = 32;
    const H = 32;
    var _bytes as Dictionary = {} as Dictionary;

    function bytes(sp as Number) as Array<Number> {
        var b = _bytes.get(sp);
        if (b == null) {
            var s = SpriteRuns.DATA[sp] as String;
            b = s.toUtf8Array() as Array<Number>;
            _bytes.put(sp, b);
        }
        return b as Array<Number>;
    }

    function draw(dc, sp as Number, cx as Number, cy as Number,
                  s as Number, variant as Number, sil as Boolean) as Void {
        if (sp < 0 || sp >= SpriteRuns.COUNT || s < 1) { return; }
        var data = bytes(sp);
        var ox = cx - W * s / 2;
        var oy = cy - H * s / 2;
        // Sprites are the bulk of the forest frame. Draw them straight to the real
        // Dc on a scaled screen and only set the color when a run changes it.
        var scaled = dc instanceof ScaledDc;
        var real = scaled ? dc.dc : dc;
        var last = -1;
        for (var i = 0; i + 3 < data.size(); i += 4) {
            var x = data[i] - 48;
            var y = data[i + 1] - 48;
            var w = data[i + 2] - 47;
            var ci = data[i + 3] - 48;
            if (x < 0 || x >= W || y < 0 || y >= H ||
                ci < 0 || ci >= SpriteRuns.PAL.size()) { continue; }
            var col = sil ? MushroomPalette.OUTLINE : SpriteRuns.PAL[ci] as Number;
            if (ci != last) {
                real.setColor(col, Graphics.COLOR_TRANSPARENT);
                last = ci;
            }
            var bx = ox + x * s;
            var by = oy + y * s;
            if (scaled) {
                var x0 = Scale.px(bx);
                var y0 = Scale.px(by);
                real.fillRectangle(x0, y0, Scale.px(bx + w * s) - x0,
                                   Scale.px(by + s) - y0);
            } else {
                real.fillRectangle(bx, by, w * s, s);
            }
        }
        if (variant > 0 && !sil) {
            var col2 = variant == 1 ? MushroomPalette.VIOLET : MushroomPalette.GOLD;
            var sx = cx + 12 * s;
            var sy = cy - 15 * s;
            UIKit.rect(dc, col2, sx, sy, s, 3 * s);
            UIKit.rect(dc, col2, sx - s, sy + 2 * s, 3 * s, s);
        }
    }

    // The 32x32 canvas keeps the content bottom on row 30.
    function drawBase(dc, sp as Number, cx as Number, baseY as Number,
                      s as Number, variant as Number, sil as Boolean) as Void {
        draw(dc, sp, cx, baseY - 15 * s, s, variant, sil);
    }
}
