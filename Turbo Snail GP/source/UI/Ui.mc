import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Shared drawing helpers. Coordinates are written for a 390 px screen.
module Ui {
    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    const LEFT = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
    const RIGHT = Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER;
    const WHITE = 0xFFFFFF;
    const DIM = 0x8A8F98;
    const GREEN = 0x4FBF45;
    const GOLD = 0xFFD23F;

    // Asphalt, two curb colours and accent of each track
    const THEMES = [
        [0x3A3D48, 0xE23B2E, 0xFFFFFF, 0xF58A1F],
        [0x8A6A3E, 0x2F7BEA, 0xFFFFFF, 0x7FD4FF],
        [0x5F7F98, 0x2F7BEA, 0xFFFFFF, 0xC8E8FF],
        [0x5A4350, 0xFF7EB6, 0xFFFFFF, 0xFF7EB6],
        [0x2A1A4A, 0xFF2BD6, 0x00E5FF, 0x00E5FF],
        [0x4A2218, 0xF58A1F, 0x8E1F1A, 0xFFD23F]
    ] as Array<Array<Number>>;

    var small as FontType?;
    var big as FontType?;

    function px(dc as Graphics.Dc, value as Number) as Number {
        return (value * dc.getWidth()) / 390;
    }

    function str(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function fmt(id as ResourceId, args as Array) as String {
        return Lang.format(str(id), args);
    }

    function smallFont() as FontType {
        var font = small;
        if (font == null) {
            font = WatchUi.loadResource(Rez.Fonts.Small) as FontType;
            small = font;
        }
        return font;
    }

    function bigFont() as FontType {
        var font = big;
        if (font == null) {
            font = WatchUi.loadResource(Rez.Fonts.Big) as FontType;
            big = font;
        }
        return font;
    }

    function clear(dc as Graphics.Dc) as Void {
        dc.setColor(WHITE, 0x000000);
        dc.clear();
    }

    function text(dc as Graphics.Dc, x as Number, y as Number, value as String, colour as Number, justify as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(dc, x), px(dc, y), smallFont(), value, justify as Graphics.TextJustification);
    }

    function button(dc as Graphics.Dc, y as Number, label as String, colour as Number) as Void {
        var w = px(dc, 168);
        var h = px(dc, 38);
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle((dc.getWidth() - w) / 2, px(dc, y) - h / 2, w, h);
        text(dc, 195, y, label, 0x000000, CENTER);
    }

    function coins(dc as Graphics.Dc, y as Number, amount as Number) as Void {
        var value = amount.toString();
        var w = dc.getTextWidthInPixels(value, smallFont());
        var x = (dc.getWidth() - w) / 2;
        dc.setColor(GOLD, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x - px(dc, 6), px(dc, y), px(dc, 8));
        dc.drawText(x + px(dc, 10), px(dc, y), smallFont(), value, LEFT as Graphics.TextJustification);
    }

    function trophy(dc as Graphics.Dc, x as Number, y as Number, colour as Number) as Void {
        var u = px(dc, 3);
        var cx = px(dc, x);
        var cy = px(dc, y);
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - 4 * u, cy - 4 * u, 8 * u, 2 * u);
        dc.fillRectangle(cx - 3 * u, cy - 4 * u, 6 * u, 5 * u);
        dc.fillRectangle(cx - u, cy + u, 2 * u, 2 * u);
        dc.fillRectangle(cx - 3 * u, cy + 3 * u, 6 * u, u);
    }

    // Asphalt ring with alternating curbs and a chequered line at 12 o'clock.
    // `radius` is the outer edge in screen pixels.
    function ring(dc as Graphics.Dc, cx as Number, cy as Number, radius as Number, width as Number, theme as Number) as Void {
        var colours = THEMES[theme];
        var curb = width / 7;
        dc.setColor(colours[0], Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(width);
        dc.drawCircle(cx, cy, radius - width / 2);
        dc.setPenWidth(curb);
        for (var deg = 0; deg < 360; deg += 10) {
            dc.setColor(colours[1 + (deg / 10) % 2], Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, cy, radius - curb / 2, Graphics.ARC_COUNTER_CLOCKWISE, deg, deg + 10);
            dc.drawArc(cx, cy, radius - width + curb / 2, Graphics.ARC_COUNTER_CLOCKWISE, deg, deg + 10);
        }
        dc.setPenWidth(1);
        var cell = (width - 2 * curb) / 6;
        for (var i = 0; i < 12; i++) {
            dc.setColor((i / 2 + i) % 2 == 0 ? WHITE : 0x000000, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx + (i % 2 - 1) * cell, cy - radius + curb + (i / 2) * cell, cell, cell);
        }
    }

    function buzz(strength as Number, duration as Number) as Void {
        if (Game.state.hapticEnabled && (Attention has :vibrate)) {
            Attention.vibrate([new Attention.VibeProfile(strength, duration)]);
        }
    }
}
