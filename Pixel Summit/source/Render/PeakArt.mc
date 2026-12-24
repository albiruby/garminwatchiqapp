import Toybox.Graphics;
import Toybox.Lang;

//! Procedural pixel art: sky, mountains, flags and weather.
module PeakArt {
    const BLOCK = 6;
    const SKY_LEVELS = 8;
    const GROUND = 0x0B1020;
    const TRAIL = 0x4A3B33;
    const TRAIL_DONE = 0xFFE9B0;

    // light side, dark side, cap
    const MOUNTAINS as Array<Array<Number>> = [
        [0x5FB56A, 0x3E8A55, 0xF7B7CB], [0xC9A27A, 0x9A7653, 0xD93A3A],
        [0xD98E2B, 0xA8661A, 0xFFD23E], [0x3FA052, 0x2A7A3E, 0xF0566A],
        [0x8C8FA8, 0x666A86, 0xF5F0E6], [0xC98A4B, 0x9C642F, 0xFF8FC0],
        [0x8A7867, 0x66564A, 0x6FC7E0], [0xE3C48F, 0xBB9660, 0x9FE8C8],
        [0x46567D, 0x303C5E, 0xFFFFFF], [0x2F7FB5, 0x1F5C8A, 0xBFE8FF],
        [0x6A58B0, 0x4A3C86, 0xFFE27A], [0xA9B8DC, 0x7E8FBC, 0xFFFFFF]
    ];

    // cloth, emblem
    const FLAGS as Array<Array<Number>> = [
        [0xF7B7CB, 0xFFFFFF], [0xD93A3A, 0xFFF4E4], [0xF2B430, 0x7A4A12], [0x3FA052, 0xF0566A],
        [0x8C8FA8, 0xFFE27A], [0xFF8FC0, 0x7A4A28], [0x6FC7E0, 0x66564A], [0x9FE8C8, 0xE0413C],
        [0x46567D, 0xFFFFFF], [0x2F9BE0, 0xBFE8FF], [0x6A58B0, 0xFFE27A], [0xDDE6FF, 0x2F9BE0]
    ];

    //! 0 = early evening at the foot of a small peak, 7 = starry night on top.
    function skyLevel(peakId as Number, meters as Number) as Number {
        var level = peakId * 3 / (PeakCatalog.COUNT - 1)
            + meters * 4 / PeakCatalog.targetMeters(peakId);
        return level < SKY_LEVELS ? level : SKY_LEVELS - 1;
    }

    //! Everything that does not move: cached by MountainView.
    function drawScene(dc as Graphics.Dc, peakId as Number, level as Number, path as MountainPath) as Void {
        drawSky(dc, level);
        drawMountain(dc, peakId);
        dc.setColor(GROUND, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, MountainShape.BASE_Y + BLOCK, 390, 390);
        dc.setColor(TRAIL, Graphics.COLOR_TRANSPARENT);
        drawTrail(dc, path, 100, 100);
    }

    function drawSky(dc as Graphics.Dc, level as Number) as Void {
        var bands = 14;
        var height = 22;
        for (var i = 0; i < bands; i++) {
            var top = mix(0x1B2F78, 0x05060F, level, SKY_LEVELS - 1);
            var bottom = mix(0x5F78C8, 0x27215C, level, SKY_LEVELS - 1);
            dc.setColor(mix(top, bottom, i, bands - 1), Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(0, i * height, 390, height);
        }
        var stars = 6 + level * 7;
        for (var i = 0; i < stars; i++) {
            var size = i % 4 == 0 ? 4 : 2;
            dc.setColor(i % 5 == 0 ? 0xFFE9B0 : 0xC9D4FF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(noise(i, 1) * 4, noise(i, 2) * 2 + 10, size, size);
        }
    }

    function drawMountain(dc as Graphics.Dc, peakId as Number) as Void {
        var colors = MOUNTAINS[peakId];
        // small hills behind, a darker shade of the same mountain
        dc.setColor(mix(colors[1], GROUND, 2, 3), Graphics.COLOR_TRANSPARENT);
        for (var x = 0; x < 390; x += BLOCK) {
            var away = x < 195 ? x - 60 : 330 - x;
            if (away < 0) {
                away = -away;
            }
            var hill = snap(218 + away * 5 / 10 + noise(x / BLOCK, peakId) % 3 * BLOCK);
            dc.fillRectangle(x, hill, BLOCK, 390 - hill);
        }
        for (var y = MountainShape.APEX_Y; y < MountainShape.BASE_Y + BLOCK; y += BLOCK) {
            var row = y / BLOCK;
            var left = snap(195 - MountainShape.halfWidth(y)) - noise(row, peakId) % 2 * BLOCK;
            var right = snap(195 + MountainShape.halfWidth(y)) + noise(row, peakId + 20) % 2 * BLOCK;
            var ridge = 192 + (noise(row, peakId + 40) % 3) * BLOCK;
            dc.setColor(colors[0], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(left, y, ridge - left, BLOCK);
            dc.setColor(colors[1], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(ridge, y, right - ridge, BLOCK);
            // a few rocks
            if (row % 3 == 0 && right - left > 60) {
                var rock = left + BLOCK * 2 + noise(row, peakId + 60) * (right - left - 30) / 101;
                dc.setColor(rock < ridge ? colors[1] : colors[0], Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(snap(rock), y, BLOCK * 2, BLOCK);
            }
        }
        // cap with an uneven, dripping edge
        for (var x = 195 - 9 * BLOCK; x < 195 + 9 * BLOCK; x += BLOCK) {
            var column = x + BLOCK / 2 - 195;
            if (column < 0) {
                column = -column;
            }
            var top = MountainShape.APEX_Y;
            while (MountainShape.halfWidth(top) < column) {
                top += BLOCK;
            }
            var bottom = MountainShape.APEX_Y + (6 + noise(x / BLOCK, peakId + 80) % 4) * BLOCK;
            if (bottom > top) {
                dc.setColor(x < 195 ? colors[2] : mix(colors[2], colors[1], 1, 4), Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x, top, BLOCK, bottom - top);
            }
        }
    }

    //! Blocks along the trail, from the foot up to done/target.
    function drawTrail(dc as Graphics.Dc, path as MountainPath, done as Number, target as Number) as Void {
        var steps = 75;
        var last = steps * done / target;
        for (var i = 0; i <= last; i++) {
            var p = path.pointAt(i, steps);
            dc.fillRectangle(p[0] - 3, p[1] - 3, 6, 6);
        }
    }

    //! A flag 11 x 13 grid pixels; (x, y) is the foot of the pole.
    function drawFlag(dc as Graphics.Dc, peakId as Number, x as Number, y as Number, px as Number, tick as Number) as Void {
        var colors = FLAGS[peakId];
        var top = y - 13 * px;
        dc.setColor(0xE8ECF5, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, top, px, 13 * px);
        for (var col = 0; col < 9; col++) {
            var wave = (col + tick) % 6 < 3 ? 0 : px;
            var cx = x + (col + 1) * px;
            dc.setColor(colors[0], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx, top + wave, px, 6 * px);
            dc.setColor(colors[1], Graphics.COLOR_TRANSPARENT);
            if (peakId % 3 == 0 && col >= 3 && col <= 5) {
                dc.fillRectangle(cx, top + wave + 2 * px, px, 2 * px);       // dot
            } else if (peakId % 3 == 1) {
                dc.fillRectangle(cx, top + wave + 2 * px, px, px);           // stripe
            } else if (peakId % 3 == 2 && col % 3 == 1) {
                dc.fillRectangle(cx, top + wave + px, px, 4 * px);           // bars
            }
        }
    }

    //! Snow above 4000 m; light drizzle lower down, every third day.
    function drawWeather(dc as Graphics.Dc, meters as Number, day as Number, tick as Number) as Void {
        var snow = meters >= 4000;
        if (!snow && day % 3 != 0) {
            return;
        }
        dc.setColor(snow ? 0xFFFFFF : 0x8FB4E8, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 16; i++) {
            var speed = snow ? 4 + i % 3 : 14;
            var y = (noise(i, 5) * 3 + tick * speed) % 280;
            var x = noise(i, 6) * 4 + (snow ? (tick / 3 + i) % 4 * 2 : 0);
            dc.fillRectangle(x, y, snow ? 4 : 2, snow ? 4 : 8);
        }
    }

    //! Repeatable "random" number from 0 to 100.
    function noise(n as Number, seed as Number) as Number {
        var v = (n + 3) * (n + 17) * 31 + seed * 577 + n * seed * 13;
        return v % 101;
    }

    function snap(v as Number) as Number {
        return v / BLOCK * BLOCK;
    }

    //! Color step/steps of the way from a to b.
    function mix(a as Number, b as Number, step as Number, steps as Number) as Number {
        var color = 0;
        for (var shift = 16; shift >= 0; shift -= 8) {
            var from = (a >> shift) & 0xFF;
            var to = (b >> shift) & 0xFF;
            color |= (from + (to - from) * step / steps) << shift;
        }
        return color;
    }
}
