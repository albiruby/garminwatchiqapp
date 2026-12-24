import Toybox.Application;
import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

//! Shared drawing, text and haptic helpers.
module Ui {
    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

    var _small as FontType?;
    var _medium as FontType?;

    function small() as FontType {
        if (_small == null) { _small = WatchUi.loadResource(Rez.Fonts.Small) as FontType; }
        return _small as FontType;
    }

    function medium() as FontType {
        if (_medium == null) { _medium = WatchUi.loadResource(Rez.Fonts.Medium) as FontType; }
        return _medium as FontType;
    }

    function str(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function format(id as ResourceId, value as Number) as String {
        return Lang.format(str(id), [value]);
    }

    function entryName(id as Number) as String {
        var ids = [
            Rez.Strings.n00, Rez.Strings.n01, Rez.Strings.n02, Rez.Strings.n03, Rez.Strings.n04, Rez.Strings.n05,
            Rez.Strings.n06, Rez.Strings.n07, Rez.Strings.n08, Rez.Strings.n09, Rez.Strings.n10, Rez.Strings.n11,
            Rez.Strings.n12, Rez.Strings.n13, Rez.Strings.n14, Rez.Strings.n15, Rez.Strings.n16, Rez.Strings.n17,
            Rez.Strings.n18, Rez.Strings.n19, Rez.Strings.n20, Rez.Strings.n21, Rez.Strings.n22, Rez.Strings.n23,
            Rez.Strings.n24, Rez.Strings.n25, Rez.Strings.n26, Rez.Strings.n27, Rez.Strings.n28, Rez.Strings.n29,
            Rez.Strings.n30, Rez.Strings.n31, Rez.Strings.n32, Rez.Strings.n33, Rez.Strings.n34, Rez.Strings.n35,
            Rez.Strings.n36, Rez.Strings.n37, Rez.Strings.n38, Rez.Strings.n39, Rez.Strings.n40, Rez.Strings.n41,
            Rez.Strings.n42, Rez.Strings.n43, Rez.Strings.n44, Rez.Strings.n45, Rez.Strings.n46, Rez.Strings.n47
        ] as Array<ResourceId>;
        return str(ids[id]);
    }

    function bottleMessage(id as Number) as String {
        var ids = [
            Rez.Strings.m00, Rez.Strings.m01, Rez.Strings.m02, Rez.Strings.m03, Rez.Strings.m04, Rez.Strings.m05,
            Rez.Strings.m06, Rez.Strings.m07, Rez.Strings.m08, Rez.Strings.m09, Rez.Strings.m10, Rez.Strings.m11
        ] as Array<ResourceId>;
        return str(ids[id - Catalog.FIRST_BOTTLE]);
    }

    function lampName(lamp as Number) as String {
        var ids = [Rez.Strings.Lamp0, Rez.Strings.Lamp1, Rez.Strings.Lamp2, Rez.Strings.Lamp3] as Array<ResourceId>;
        return str(ids[lamp]);
    }

    //! "#04"
    function entryNumber(id as Number) as String {
        return "#" + (id + 1).format("%02d");
    }

    function clear(dc as Dc) as Void {
        var sea = Palette.currentSea();
        dc.setColor(sea, sea);
        dc.clear();
    }

    function text(dc as Dc, y as Number, font as FontType, value as String, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, y, font, value, CENTER);
    }

    //! Centred text on as few lines as possible, using the width the round screen really
    //! has at that height.
    function paragraph(dc as Dc, y as Number, font as FontType, value as String, color as Number, maxLines as Number) as Void {
        var r = dc.getWidth() / 2;
        var fitted = null as String?;
        for (var n = 1; n <= maxLines && fitted == null; n++) {
            var h = dc.getFontHeight(font) * n;
            var far = (y - r).abs() + h / 2;
            var w = far >= r ? r : 2 * Math.sqrt(r * r - far * far).toNumber() - 12;
            fitted = Graphics.fitTextToArea(value, font, w, h + 2, n == maxLines);
            if (n < maxLines && fitted != null && dc.getTextDimensions(fitted, font)[1] > h + 2) { fitted = null; }
        }
        text(dc, y, font, fitted != null ? fitted : value, color);
    }

    //! Text on a sea-coloured pill, so the beam can sweep underneath without hurting legibility.
    function pill(dc as Dc, y as Number, font as FontType, value as String, color as Number, sea as Number) as Void {
        var w = dc.getTextWidthInPixels(value, font) + 20;
        var h = dc.getFontHeight(font) + 2;
        dc.setColor(sea, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle((dc.getWidth() - w) / 2, y - h / 2, w, h, h / 2);
        text(dc, y, font, value, color);
    }

    //! Shell icon followed by an amount, centred on y, on its own pill.
    function shells(dc as Dc, y as Number, amount as String, icon as SpriteBank.Sprite, sea as Number) as Void {
        var font = medium();
        var iconW = SpriteBank.width(icon) * 3;
        var textW = dc.getTextWidthInPixels(amount, font);
        var w = iconW + 8 + textW;
        var x = (dc.getWidth() - w) / 2;
        dc.setColor(sea, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x - 12, y - 18, w + 24, 36, 18);
        SpriteBank.draw(dc, icon, x, y - 9, 3, null, 0);
        dc.setColor(Palette.TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + iconW + 8, y, font, amount, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Small chevrons that say "Up/Down scrolls here".
    function scrollMarks(dc as Dc) as Void {
        var cx = dc.getWidth() / 2;
        var h = dc.getHeight();
        dc.setColor(Palette.MUTED, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 3; i++) {
            dc.fillRectangle(cx - 3 - i * 3, 9 + i * 3, 6 + i * 6, 3);
            dc.fillRectangle(cx - 3 - i * 3, h - 12 - i * 3, 6 + i * 6, 3);
        }
    }

    function buzz(state as HarborState, strength as Number, ms as Number) as Void {
        if (state.haptic && Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(strength, ms)] as Array<Attention.VibeProfile>);
        }
    }
}
