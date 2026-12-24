import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Colours, fonts, strings and small pixel-art shapes shared by all screens.
//! Positions are written for 390 px and scaled with px().
module Ui {
    const BG = 0x140C04;
    const TEXT = 0xFFE9B8;
    const DIM = 0xA5844F;
    const GOLD = 0xFFC629;
    const EMPTY = 0x3A230A;
    const DARK = 0x2B180C;
    const WARN = 0xFF8A6B;
    const WALL = [0xE8A317, 0xA8683A, 0xF0A0A8] as Array<Number>;

    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

    var width as Number = 390;
    var _small as Graphics.FontType = Graphics.FONT_XTINY;
    var _large as Graphics.FontType = Graphics.FONT_SMALL;
    var _fontsReady as Boolean = false;
    var _strings as Dictionary<ResourceId, String> = {} as Dictionary<ResourceId, String>;

    function setup(dc as Graphics.Dc) as Void {
        width = dc.getWidth();
        if (!_fontsReady) {
            _small = WatchUi.loadResource(Rez.Fonts.PixS) as Graphics.FontType;
            _large = WatchUi.loadResource(Rez.Fonts.PixL) as Graphics.FontType;
            _fontsReady = true;
        }
    }

    function px(v as Number) as Number {
        return v * width / 390;
    }

    function str(id as ResourceId) as String {
        var s = _strings[id];
        if (s == null) {
            s = WatchUi.loadResource(id) as String;
            _strings[id] = s;
        }
        return s;
    }

    function fmt(id as ResourceId, value as Number) as String {
        return Lang.format(str(id), [value]);
    }

    function clear(dc as Graphics.Dc) as Void {
        dc.setColor(BG, BG);
        dc.clear();
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
    }

    function ink(dc as Graphics.Dc, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
    }

    function small(dc as Graphics.Dc, x as Number, y as Number, s as String, color as Number) as Void {
        ink(dc, color);
        dc.drawText(x, y, _small, s, CENTER);
    }

    function large(dc as Graphics.Dc, x as Number, y as Number, s as String, color as Number) as Void {
        ink(dc, color);
        dc.drawText(x, y, _large, s, CENTER);
    }

    //! Small text that stays readable on the liquid.
    function smallShadow(dc as Graphics.Dc, x as Number, y as Number, s as String, color as Number) as Void {
        small(dc, x + 2, y + 2, s, DARK);
        small(dc, x, y, s, color);
    }

    //! Centred "[drop] amount".
    function drops(dc as Graphics.Dc, x as Number, y as Number, amount as String, color as Number) as Void {
        var half = dc.getTextWidthInPixels(amount, _small) / 2;
        drop(dc, x - half - px(6), y, px(8), color == TEXT ? GOLD : color);
        small(dc, x + px(8), y, amount, color);
    }

    //! Honey drop, s = radius of its round part.
    function drop(dc as Graphics.Dc, x as Number, y as Number, s as Number, color as Number) as Void {
        ink(dc, color);
        dc.fillCircle(x, y + s / 3, s);
        dc.fillPolygon([[x - s * 7 / 8, y], [x + s * 7 / 8, y], [x, y - s * 3 / 2]] as Array<Graphics.Point2D>);
        ink(dc, 0xFFF3CC);
        dc.fillCircle(x - s / 3, y + s / 3, s / 4);
    }

    function flower(dc as Graphics.Dc, x as Number, y as Number, s as Number, petal as Number, core as Number) as Void {
        ink(dc, petal);
        var d = s * 7 / 10;
        dc.fillCircle(x - s, y, d);
        dc.fillCircle(x + s, y, d);
        dc.fillCircle(x - s / 2, y - s * 7 / 8, d);
        dc.fillCircle(x + s / 2, y - s * 7 / 8, d);
        dc.fillCircle(x - s / 2, y + s * 7 / 8, d);
        dc.fillCircle(x + s / 2, y + s * 7 / 8, d);
        ink(dc, core);
        dc.fillCircle(x, y, d);
    }

    function egg(dc as Graphics.Dc, x as Number, y as Number, s as Number, shell as Number, spot as Number) as Void {
        ink(dc, shell);
        dc.fillEllipse(x, y, s * 4 / 5, s);
        ink(dc, spot);
        dc.fillCircle(x - s / 3, y - s / 4, s / 5);
        dc.fillCircle(x + s / 3, y + s / 8, s / 6);
        dc.fillCircle(x - s / 6, y + s / 2, s / 6);
    }

    function gear(dc as Graphics.Dc, x as Number, y as Number, s as Number, color as Number, hole as Number) as Void {
        ink(dc, color);
        var t = s / 3;
        dc.fillRectangle(x - t, y - s, 2 * t, 2 * s);
        dc.fillRectangle(x - s, y - t, 2 * s, 2 * t);
        dc.fillCircle(x, y, s * 3 / 4);
        ink(dc, hole);
        dc.fillCircle(x, y, s / 3);
    }

    function crown(dc as Graphics.Dc, x as Number, y as Number, s as Number, color as Number) as Void {
        ink(dc, color);
        dc.fillPolygon([
            [x - s, y + s * 2 / 3], [x - s, y - s / 2], [x - s / 2, y], [x, y - s * 3 / 4],
            [x + s / 2, y], [x + s, y - s / 2], [x + s, y + s * 2 / 3]
        ] as Array<Graphics.Point2D>);
        ink(dc, 0xE8364F);
        dc.fillCircle(x, y + s / 4, s / 5);
    }

    function sparkle(dc as Graphics.Dc, x as Number, y as Number, s as Number) as Void {
        ink(dc, 0xFFFFFF);
        dc.fillRectangle(x - 1, y - s, 3, 2 * s + 1);
        dc.fillRectangle(x - s, y - 1, 2 * s + 1, 3);
    }

    function hexagon(dc as Graphics.Dc, x as Number, y as Number, r as Number, color as Number) as Void {
        ink(dc, color);
        dc.fillPolygon(HexGrid.corners(x, y, r));
    }

    //! Procedural bee for lists; costs no bitmap memory (NFR-002).
    function miniBee(dc as Graphics.Dc, x as Number, y as Number, s as Number, body as Number, stripe as Number, wing as Number) as Void {
        ink(dc, wing);
        dc.fillEllipse(x - s, y - s * 2 / 3, s / 2, s * 2 / 3);
        dc.fillEllipse(x + s, y - s * 2 / 3, s / 2, s * 2 / 3);
        ink(dc, body);
        dc.fillEllipse(x, y, s * 9 / 10, s);
        ink(dc, stripe);
        dc.fillRectangle(x - s * 4 / 5, y + s / 6, s * 8 / 5, s / 5);
        dc.fillRectangle(x - s * 3 / 5, y + s * 3 / 5, s * 6 / 5, s / 5);
        dc.fillRectangle(x - s / 2, y - s / 3, 2, s / 3);
        dc.fillRectangle(x + s / 2 - 1, y - s / 3, 2, s / 3);
    }

    //! Centred "verb [drop] cost".
    function price(dc as Graphics.Dc, x as Number, y as Number, verb as String, cost as Number) as Void {
        var amount = cost.toString();
        var verbWidth = dc.getTextWidthInPixels(verb, _small);
        var amountWidth = dc.getTextWidthInPixels(amount, _small);
        var left = x - (verbWidth + px(30) + amountWidth) / 2;
        small(dc, left + verbWidth / 2, y, verb, TEXT);
        drop(dc, left + verbWidth + px(17), y, px(8), GOLD);
        small(dc, left + verbWidth + px(30) + amountWidth / 2, y, amount, TEXT);
    }

    function dots(dc as Graphics.Dc, y as Number, count as Number, index as Number) as Void {
        var x = width / 2 - (count - 1) * px(8);
        for (var i = 0; i < count; i++) {
            ink(dc, i == index ? GOLD : EMPTY);
            dc.fillCircle(x + i * px(16), y, i == index ? px(5) : px(4));
        }
    }
}
