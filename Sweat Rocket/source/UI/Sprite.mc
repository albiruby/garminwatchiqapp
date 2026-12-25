import Toybox.Graphics;
import Toybox.Lang;

//! One decoded pixel-art sprite. Decode when a screen opens, then draw() every frame.
class Sprite {
    //! Crew and souvenir palette; order matches KEYS in tools/make-sprites.py
    static const COLORS = [
        0xE5383B, 0xFF9F1C, 0xFFE66D, 0x4ADE80, 0x2E7D4F, 0x4CC9F0, 0x3A86FF, 0x24427A, 0xFF8FB8,
        0x9D4EDD, 0xFFFFFF, 0xC0C8D4, 0x6B7585, 0x9C6644, 0x5E3B24, 0xE6B980, 0x141A2A
    ] as Array<Number>;

    //! x, y, length, colour index for each run
    private var _runs as Array<Number>;

    function initialize(rle as String, width as Number) {
        _runs = [] as Array<Number>;
        var chars = rle.toCharArray();
        var x = 0;
        var y = 0;
        for (var i = 0; i < chars.size(); i += 2) {
            var length = chars[i + 1].toNumber() - 48;
            if (chars[i] != '.') {
                _runs.addAll([x, y, length, chars[i].toNumber() - 65] as Array<Number>);
            }
            x += length;
            if (x >= width) {
                x = 0;
                y++;
            }
        }
    }

    //! Top-left corner at x, y; every sprite pixel is `scale` screen pixels.
    function draw(dc as Dc, x as Number, y as Number, scale as Number, colors as Array<Number>) as Void {
        for (var i = 0; i < _runs.size(); i += 4) {
            dc.setColor(colors[_runs[i + 3]], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x + _runs[i] * scale, y + _runs[i + 1] * scale, _runs[i + 2] * scale, scale);
        }
    }

    //! The whole shape in one colour, for souvenirs that are still locked.
    function drawSilhouette(dc as Dc, x as Number, y as Number, scale as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < _runs.size(); i += 4) {
            dc.fillRectangle(x + _runs[i] * scale, y + _runs[i + 1] * scale, _runs[i + 2] * scale, scale);
        }
    }
}
