import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Planets drawn row by row in chunky pixels, so they need no bitmaps.
module PlanetArt {
    //! base, band, shade, detail
    const COLORS = [
        [0xD5DAE1, 0xBCC4CE, 0x8A94A3, 0x9AA4B2],
        [0xD9572B, 0xB03D0C, 0x8A2E0A, 0xF5E6DC],
        [0xA8A29E, 0x8C857F, 0x5F5852, 0x6B635C],
        [0xE8C39E, 0xB9794A, 0x8F5A34, 0xD1382C],
        [0xEBD197, 0xD2B06A, 0x9C7F45, 0xF7E9C6],
        [0xA5ECEE, 0x86D9DD, 0x55A5AC, 0xE4FFFF],
        [0x4B79F0, 0x3355CC, 0x21378C, 0xBFD3FF],
        [0xDCC5A8, 0xC2A583, 0x8C7355, 0xFFF3E0]
    ] as Array<Array<Number> >;

    function accent(planetId as Number) as Number {
        return COLORS[planetId][0];
    }

    //! @param radius in chunky pixels of `px` screen pixels
    function draw(dc as Dc, planetId as Number, cx as Number, cy as Number, radius as Number, px as Number) as Void {
        var r = radius * px;
        if (planetId == 2) {
            drawBall(dc, 2, cx - r * 2 / 5, cy + r / 5, radius * 11 / 20, px);
            drawBall(dc, 2, cx + r / 2, cy - r * 2 / 5, radius * 2 / 5, px);
            drawBall(dc, 2, cx + r * 3 / 5, cy + r * 3 / 5, radius * 3 / 10, px);
        } else if (planetId == 4) {
            drawBall(dc, 4, cx, cy, radius * 3 / 4, px);
            drawRing(dc, cx, cy, radius * 5 / 4, px);
        } else {
            drawBall(dc, planetId, cx, cy, radius, px);
        }
    }

    function drawBall(dc as Dc, planetId as Number, cx as Number, cy as Number, radius as Number, px as Number) as Void {
        var c = COLORS[planetId];
        for (var y = -radius; y < radius; y++) {
            var half = (Math.sqrt(radius * radius - (y + 0.5) * (y + 0.5)) + 0.5).toNumber();
            dc.setColor(isBand(planetId, y + radius, radius) ? c[1] : c[0], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - half * px, cy + y * px, 2 * half * px, px);
        }
        drawDetail(dc, planetId, cx, cy, radius, px);
        // the night side goes on last so it covers the details too
        dc.setColor(c[2], Graphics.COLOR_TRANSPARENT);
        for (var y = -radius; y < radius; y++) {
            var half = (Math.sqrt(radius * radius - (y + 0.5) * (y + 0.5)) + 0.5).toNumber();
            var shade = half * 2 / 5;
            if (shade > 0) {
                dc.fillRectangle(cx + (half - shade) * px, cy + y * px, shade * px, px);
            }
        }
    }

    function isBand(planetId as Number, row as Number, radius as Number) as Boolean {
        if (planetId == 3 || planetId == 4) {
            return row * 7 / (2 * radius) % 2 == 1;
        }
        if (planetId == 5 || planetId == 6) {
            return row * 3 / (2 * radius) == 1;
        }
        return false;
    }

    function drawDetail(dc as Dc, planetId as Number, cx as Number, cy as Number, radius as Number, px as Number) as Void {
        var c = COLORS[planetId];
        var r = radius * px;
        if (planetId == 0 || planetId == 2) {
            spot(dc, c[3], cx - r / 2, cy - r / 4, radius / 3, px);
            spot(dc, c[3], cx, cy + r / 3, radius / 4, px);
            spot(dc, c[3], cx + r / 6, cy - r / 2, radius / 5, px);
        } else if (planetId == 1) {
            spot(dc, c[1], cx - r / 2, cy + r / 8, radius / 2, px);
            spot(dc, c[1], cx, cy - r / 3, radius / 4, px);
            spot(dc, c[3], cx - r / 5, cy - r * 9 / 10, radius / 2, px);
        } else if (planetId == 3) {
            spot(dc, c[3], cx - r / 3, cy + r / 4, radius / 3, px);
        } else if (planetId == 6) {
            spot(dc, c[3], cx - r / 2, cy - r / 3, radius / 3, px);
        } else if (planetId == 7 && radius >= 4) {
            // Pluto's heart: two bumps, then rows that narrow to a point
            var s = radius / 4;
            spotRow(dc, c[3], cx - 2 * s * px, cy, s, s, px);
            spotRow(dc, c[3], cx, cy, s, s, px);
            spotRow(dc, c[3], cx - 2 * s * px, cy + s * px, 3 * s, s, px);
            spotRow(dc, c[3], cx - s * px, cy + 2 * s * px, s, s, px);
        }
    }

    function spot(dc as Dc, color as Number, x as Number, y as Number, size as Number, px as Number) as Void {
        spotRow(dc, color, x / px * px, y / px * px, size, (size + 1) / 2, px);
    }

    function spotRow(dc as Dc, color as Number, x as Number, y as Number, w as Number, h as Number, px as Number) as Void {
        if (w > 0 && h > 0) {
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x, y, w * px, h * px);
        }
    }

    //! Saturn's slightly tilted ring, in front of the ball.
    function drawRing(dc as Dc, cx as Number, cy as Number, reach as Number, px as Number) as Void {
        var c = COLORS[4];
        for (var x = -reach; x < reach; x++) {
            var y = cy - x / 4 * px;
            dc.setColor(c[3], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx + x * px, y, px, px);
            dc.setColor(c[2], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx + x * px, y + px, px, px);
        }
    }
}
