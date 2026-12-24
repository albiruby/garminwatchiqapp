import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Piringan hitam prosedural: dipakai SCR-01, Reveal, Shelf, Shop, dan Glance.
(:glance)
module VinylArt {
    //! angle = putaran searah jarum jam dalam derajat.
    function disc(dc as Dc, cx as Number, cy as Number, r as Number, labelR as Number, step as Number, colors as Array<Number>, labelColor as Number, angle as Number) as Void {
        dc.setColor(colors[0], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r);
        dc.setPenWidth(1);
        dc.setColor(colors[1], Graphics.COLOR_TRANSPARENT);
        for (var g = labelR + step; g < r; g += step) {
            dc.drawCircle(cx, cy, g);
        }
        // Kilau: dua baji berseberangan yang ikut berputar.
        dc.setPenWidth(2);
        for (var side = 0; side < 2; side++) {
            var mid = (720 + 45 - angle + side * 180) % 360;
            shine(dc, cx, cy, r, labelR, step, mid, 14, colors[1]);
            shine(dc, cx, cy, r, labelR, step, mid, 5, colors[2]);
        }
        dc.setPenWidth(1);
        dc.setColor(labelColor, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, labelR);
    }

    function shine(dc as Dc, cx as Number, cy as Number, r as Number, labelR as Number, step as Number, mid as Number, half as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var from = (mid - half + 360) % 360;
        var to = (mid + half) % 360;
        for (var g = labelR + step; g < r; g += step) {
            dc.drawArc(cx, cy, g, Graphics.ARC_COUNTER_CLOCKWISE, from, to);
        }
    }
}

//! Tonearm bergaya pixel (FR-001) dengan 3 gaya: Perak, Emas, Neon.
module Tonearm {
    const PIVOT_X = 316;
    const PIVOT_Y = 80;
    const PX = 4;

    function colors(style as Number) as Array<Number> {
        switch (style) {
            case 1: return [0xFFD66B, 0xB8862B, 0x9E2A3C];
            case 2: return [0x5CF2FF, 0x1B7FA0, 0xFF3FA4];
            default: return [0xD5DBE8, 0x7C859A, 0xFF5FA2];
        }
    }

    //! playing: jarum di groove. Pause: lengan terangkat ke tepi kanan.
    function draw(dc as Dc, playing as Boolean, style as Number) as Void {
        var c = colors(style);
        var hx = playing ? 286 : 354;
        var hy = playing ? 226 : 222;
        if (!playing) {
            line(dc, PIVOT_X - 8, PIVOT_Y + 12, hx - 8, hy + 12, 8, 0x05050A); // bayangan = terangkat
        }
        line(dc, PIVOT_X, PIVOT_Y, hx, hy, 8, c[1]);
        line(dc, PIVOT_X, PIVOT_Y, hx, hy, 4, c[0]);
        block(dc, hx - 8, hy - 4, 20, 20, c[2]);
        block(dc, hx - 4, hy + 16, 12, 4, c[0]);
        dc.setColor(0x15161C, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(PIVOT_X, PIVOT_Y, 24);
        dc.setColor(c[1], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(PIVOT_X, PIVOT_Y, 17);
        dc.setColor(c[0], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(PIVOT_X, PIVOT_Y, 9);
    }

    function block(dc as Dc, x as Number, y as Number, w as Number, h as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x / PX * PX, y / PX * PX, w, h);
    }

    function line(dc as Dc, x1 as Number, y1 as Number, x2 as Number, y2 as Number, size as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var n = (y2 - y1).abs() / PX;
        for (var i = 0; i <= n; i++) {
            var x = x1 + (x2 - x1) * i / n;
            var y = y1 + (y2 - y1) * i / n;
            dc.fillRectangle(x / PX * PX - size / 2, y / PX * PX, size, PX);
        }
    }
}
