import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Shared fonts, colours, text and haptics.
module Ui {
    const BG = 0x000000;
    const PANEL = 0x2B1C14;
    const TEXT = 0xFFF8EA;
    const MUTED = 0xC9AE8E;
    const GOLD = 0xFFD23F;
    const WARN = 0xFF9484;
    const GOOD = 0x93DE68;
    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    const LEFT = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

    var _small as FontType?;
    var _medium as FontType?;

    //! 14 px capitals
    function small() as FontType {
        if (_small == null) {
            _small = WatchUi.loadResource(Rez.Fonts.PixelS) as FontType;
        }
        return _small as FontType;
    }

    //! 21 px capitals
    function medium() as FontType {
        if (_medium == null) {
            _medium = WatchUi.loadResource(Rez.Fonts.PixelM) as FontType;
        }
        return _medium as FontType;
    }

    //! The medium font when the text fits, otherwise the small one.
    function fit(dc as Dc, text as String, maxWidth as Number) as FontType {
        return dc.getTextWidthInPixels(text, medium()) <= maxWidth ? medium() : small();
    }

    function text(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function format(id as ResourceId, value as Object) as String {
        return Lang.format(text(id), [value]);
    }

    function dishName(id as Number) as String {
        return text(GameData.DISH_NAMES[id]);
    }

    function clear(dc as Dc) as Void {
        dc.setColor(BG, BG);
        dc.clear();
        dc.setAntiAlias(true);
    }

    function write(dc as Dc, x as Number, y as Number, font as FontType, color as Number, value as String, align as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, value, align);
    }

    //! Centred coin icon + amount.
    function coins(dc as Dc, cx as Number, cy as Number, amount as Number, color as Number) as Void {
        var label = amount.toString();
        var w = dc.getTextWidthInPixels(label, medium());
        var left = cx - (w + 30) / 2;
        Sprites.centered(dc, GameData.ICON_COIN, left + 12, cy, 1);
        write(dc, left + 30, cy, medium(), color, label, LEFT);
    }

    //! Centred text on at most two lines.
    function wrapped(dc as Dc, cx as Number, cy as Number, font as FontType, color as Number, value as String, maxWidth as Number) as Void {
        if (dc.getTextWidthInPixels(value, font) <= maxWidth) {
            write(dc, cx, cy, font, color, value, CENTER);
            return;
        }
        // Break at the space nearest to the middle.
        var best = -1;
        var half = value.length() / 2;
        var chars = value.toCharArray();
        for (var i = 0; i < chars.size(); i++) {
            if (chars[i] == ' ' && (best < 0 || (i - half).abs() < (best - half).abs())) {
                best = i;
            }
        }
        if (best < 0) {
            write(dc, cx, cy, font, color, value, CENTER);
            return;
        }
        var gap = dc.getFontHeight(font) / 2;
        write(dc, cx, cy - gap, font, color, value.substring(0, best) as String, CENTER);
        write(dc, cx, cy + gap, font, color, value.substring(best + 1, value.length()) as String, CENTER);
    }

    function buzz(strength as Number, ms as Number) as Void {
        if (Store.hapticEnabled && Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(strength, ms)]);
        }
    }
}
