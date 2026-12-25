import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Colours, fonts and small drawing helpers. Layouts are written for a 390 px round screen.
module Ui {
    const BG = 0x04060D;
    const PANEL = 0x141B2D;
    const TRACK = 0x1C2540;
    const LOCKED = 0x2A3454;
    const WHITE = 0xFFFFFF;
    const MUTED = 0x9AA8C0;
    const ORANGE = 0xFF9F1C;
    const GOLD = 0xFFE66D;
    const GREEN = 0x4ADE80;

    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    const LEFT = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

    var _small as FontResource?;
    var _medium as FontResource?;
    var _large as FontResource?;

    function small() as FontResource {
        if (_small == null) {
            _small = WatchUi.loadResource(Rez.Fonts.PixS) as FontResource;
        }
        return _small as FontResource;
    }

    function medium() as FontResource {
        if (_medium == null) {
            _medium = WatchUi.loadResource(Rez.Fonts.PixM) as FontResource;
        }
        return _medium as FontResource;
    }

    function large() as FontResource {
        if (_large == null) {
            _large = WatchUi.loadResource(Rez.Fonts.PixL) as FontResource;
        }
        return _large as FontResource;
    }

    function clear(dc as Dc) as Void {
        dc.setColor(WHITE, BG);
        dc.clear();
    }

    function text(dc as Dc, x as Number, y as Number, font as FontResource, color as Number, value as String, justify as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, value, justify);
    }

    //! Stars that scroll down; three depths move at different speeds.
    function stars(dc as Dc, offset as Number) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        for (var i = 0; i < 27; i++) {
            var depth = i % 3 + 1;
            dc.setColor(depth == 3 ? WHITE : (depth == 2 ? 0x7C8AA8 : 0x3D4966), Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle((i * 149 + 37) % w, (i * 83 + offset * depth) % h, depth + 1, depth + 1);
        }
    }

    //! Part of the bezel ring, clockwise from 12 o'clock; from/to are 0..total.
    function ring(dc as Dc, from as Number, to as Number, total as Number, color as Number) as Void {
        var a = from * 360 / total;
        var b = to * 360 / total;
        if (b <= a) {
            return;
        }
        var c = dc.getWidth() / 2;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(8);
        if (b - a >= 360) {
            dc.drawCircle(c, c, c - 6);
        } else {
            dc.drawArc(c, c, c - 6, Graphics.ARC_CLOCKWISE, (450 - a) % 360, (450 - b) % 360);
        }
        dc.setPenWidth(1);
    }

    function coin(dc as Dc, x as Number, y as Number) as Void {
        dc.setColor(0xC98A00, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - 6, y - 8, 12, 16);
        dc.fillRectangle(x - 8, y - 6, 16, 12);
        dc.setColor(GOLD, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - 4, y - 6, 8, 12);
        dc.fillRectangle(x - 6, y - 4, 12, 8);
    }

    function vibrate(state as GameState, profiles as Array<Attention.VibeProfile>) as Void {
        if (state.hapticEnabled && Attention has :vibrate) {
            Attention.vibrate(profiles);
        }
    }

    function click(state as GameState) as Void {
        vibrate(state, [new Attention.VibeProfile(40, 60)] as Array<Attention.VibeProfile>);
    }
}
