import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Colors, fonts and text helpers.
module Theme {
    const BG = 0x05070E;
    const TUBE = 0x12182B;
    const RIM = 0x2A3557;
    const TEXT = 0xE6EBFF;
    const MUTED = 0x8E9BC6;
    const GOLD = 0xFFD34D;
    const RADAR = 0x5CF2E3;

    //! [dust, dim star, bright star, accent] per lens layer.
    function layer(level as Number) as Array<Number> {
        var all = [
            [0x12182F, 0x5A6B9A, 0xF4F7FF, 0x9BB4FF],
            [0x2B1A12, 0x9A7550, 0xFFF0D6, 0xFFB866],
            [0x2A1238, 0x8A5F9E, 0xFFE4F6, 0xFF9DC9],
            [0x0C2A2C, 0x4A8F8A, 0xE4FFF9, 0x6FFFE0]
        ] as Array<Array<Number> >;
        return all[level - 1];
    }

    var _small as FontType or Null = null;
    var _medium as FontType or Null = null;
    var _large as FontType or Null = null;

    function small() as FontType {
        if (_small == null) {
            _small = WatchUi.loadResource(Rez.Fonts.PixelSmall) as FontType;
        }
        return _small as FontType;
    }

    function medium() as FontType {
        if (_medium == null) {
            _medium = WatchUi.loadResource(Rez.Fonts.PixelMedium) as FontType;
        }
        return _medium as FontType;
    }

    function large() as FontType {
        if (_large == null) {
            _large = WatchUi.loadResource(Rez.Fonts.PixelLarge) as FontType;
        }
        return _large as FontType;
    }

    function str(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function clear(dc as Dc) as Void {
        dc.setColor(TEXT, BG);
        dc.clear();
    }

    //! Horizontally centered text; y is the vertical middle.
    function text(dc as Dc, x as Number, y as Number, font as FontType, value as String, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Medium font, or small when the text would not fit.
    function fitText(dc as Dc, x as Number, y as Number, width as Number, value as String, color as Number) as Void {
        var font = dc.getTextWidthInPixels(value, medium()) <= width ? medium() : small();
        text(dc, x, y, font, value, color);
    }

    //! Word-wrapped, centered lines starting at y (middle of the first line).
    function paragraph(dc as Dc, x as Number, y as Number, width as Number, value as String, color as Number) as Void {
        var font = small();
        var step = dc.getFontHeight(font);
        var line = "";
        var rest = value;
        while (rest.length() > 0) {
            var cut = rest.find(" ");
            var word = cut == null ? rest : rest.substring(0, cut) as String;
            rest = cut == null ? "" : rest.substring(cut + 1, rest.length()) as String;
            var longer = line.length() == 0 ? word : line + " " + word;
            if (line.length() > 0 && dc.getTextWidthInPixels(longer, font) > width) {
                text(dc, x, y, font, line, color);
                y += step;
                line = word;
            } else {
                line = longer;
            }
        }
        text(dc, x, y, font, line, color);
    }

    //! Small four-point star, the Stardust symbol.
    function stardust(dc as Dc, x as Number, y as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - 1, y - 9, 3, 19);
        dc.fillRectangle(x - 9, y - 1, 19, 3);
        dc.fillRectangle(x - 4, y - 4, 9, 9);
    }

    //! Stardust symbol and amount, centered as a pair.
    function balance(dc as Dc, x as Number, y as Number, amount as Number) as Void {
        var value = amount.toString();
        var w = dc.getTextWidthInPixels(value, medium());
        stardust(dc, x - w / 2 - 6, y, GOLD);
        text(dc, x + 12, y, medium(), value, TEXT);
    }
}
