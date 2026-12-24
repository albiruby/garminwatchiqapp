import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Procedural onsen. The still scenery (sky, hills, stone rim along the bezel, water) is
// painted once into a full-screen bitmap and repainted only when the period, season, theme
// or decor changes; ripples, steam and particles are drawn on top every frame.
class PoolRenderer {
    // Per period: sky top to horizon (4), hill, hill cap, sun or moon, water far to near (3),
    // glint, steam, brightness of plants and stones in percent
    const LOOK = [
        [0xF7C9A0, 0xFBD6B2, 0xFFE4C8, 0xFFF0DC, 0xC79A92, 0xFFF6EC, 0xFFF3C4,
         0x8FDCD4, 0x74CEC8, 0x58BDBB, 0xD8FBF2, 0xFFFFFF, 92],
        [0x8CCBEA, 0xA8D9EE, 0xC4E6F0, 0xDDF2EE, 0x7FA6B8, 0xFFFFFF, 0xFFF3B0,
         0x6CC4DE, 0x4DB0D2, 0x3A9CC4, 0xCFF3FB, 0xFFFFFF, 100],
        [0xB4485A, 0xDE6B4E, 0xF39452, 0xFFC26E, 0x7A3F58, 0xFFD9B0, 0xFFE08A,
         0xD98A5C, 0xB8705C, 0x8E5663, 0xFFD98A, 0xFFE6CE, 74],
        [0x03040C, 0x060918, 0x0A1026, 0x101A36, 0x0C1428, 0x5A6C94, 0xF4EBC4,
         0x123048, 0x0D263C, 0x091C30, 0x3E7088, 0x8FA9BC, 42]
    ];
    const HILL = 4;
    const CAP = 5;
    const ORB = 6;
    const WATER = 7;
    const GLINT = 10;
    const STEAM = 11;
    const LIGHT = 12;

    // Season foliage: main, light
    const LEAF = [[0xF08FB4, 0xFFC4D8], [0x3F9448, 0x78C464], [0xD8502C, 0xF5A03C], [0xC4D6E4, 0xF6FBFF]];

    var _bg = null;       // BufferedBitmapReference
    var _direct = false;  // no memory for the bitmap: paint every frame until something changes
    var _key = "";
    var period = 0;
    var season = 0;
    var _look;

    function initialize() {
        _look = LOOK[0];
    }

    function horizon() {
        return Ui.s(150);
    }

    function setLook(p, sea) {
        period = p;
        season = sea;
        _look = LOOK[p];
    }

    function release() {
        _bg = null;
        _key = "";
    }

    // ---- Still scenery

    function drawBackground(dc, theme, decor) {
        var key = period + "/" + season + "/" + theme + "/" + decor[0] + "/" + decor[1];
        if (!key.equals(_key)) {
            _key = key;
            _bg = null;
            _direct = false;
        }
        // The system may drop a cached bitmap at any time; get() is null then.
        var bmp = (_bg == null) ? null : _bg.get();
        if (bmp == null && !_direct) {
            try {
                _bg = Graphics.createBufferedBitmap({:width => Ui.W, :height => Ui.H});
                bmp = _bg.get();
                if (bmp != null) { paint(bmp.getDc(), theme, decor); }
            } catch (e) {
                bmp = null;
            }
            if (bmp == null) {
                _bg = null;
                _direct = true;
            }
        }
        if (bmp != null) {
            dc.drawBitmap(0, 0, bmp);
        } else {
            paint(dc, theme, decor);
        }
    }

    function rect(dc, c, x, y, w, h) {
        dc.setColor(c, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, w, h);
    }

    // Row-by-row blob on the pixel grid with stepped corners: a stone, a bush or a cloud
    function blob(dc, cx, cy, hw, hh, b, c, light) {
        for (var j = -hh; j <= hh; j++) {
            var cut = 0;
            if (j == -hh || j == hh) {
                cut = (hw > 3) ? 2 : 1;
            } else if (hh > 2 && (j == 1 - hh || j == hh - 1)) {
                cut = 1;
            }
            rect(dc, (j < -hh / 2 + 1 && light != null) ? light : c, cx - (hw - cut) * b, cy + j * b, (2 * (hw - cut) + 1) * b, b);
        }
    }

    function paint(dc, theme, decor) {
        var b = Ui.B;
        var hz = horizon();
        dc.setColor(0x000000, 0x000000);
        dc.clear();
        paintSky(dc, hz, b);
        paintPlants(dc, hz, b);
        paintWater(dc, hz, b);
        paintFarRim(dc, theme, hz, b);
        for (var i = 0; i < 2; i++) {
            if (decor[i] >= 0) {
                SpriteRenderer.drawArt(dc, SpriteData.DECOR[decor[i]], decorX(i), hz + 3 * b, b);
            }
        }
        paintNearRim(dc, theme, b);
    }

    function decorX(slot) {
        return slot == 0 ? Ui.s(82) : Ui.s(308);
    }

    function paintSky(dc, hz, b) {
        var bandH = hz / 4;
        for (var i = 0; i < 4; i++) {
            rect(dc, _look[i], 0, i * bandH, Ui.W, (i == 3) ? hz - 3 * bandH : bandH);
            if (i > 0) {
                // Checkered seam between two bands
                dc.setColor(_look[i], Graphics.COLOR_TRANSPARENT);
                for (var x = 0; x < Ui.W; x += 4 * b) { dc.fillRectangle(x, i * bandH - b, 2 * b, b); }
            }
        }
        // Sun or moon
        var ox = Ui.s(period == DayClock.MORNING ? 104 : (period == DayClock.EVENING ? 262 : 280));
        var oy = Ui.s(period == DayClock.EVENING ? 122 : 66);
        blob(dc, ox, oy, 5, 5, b, _look[ORB], null);
        if (period == DayClock.NIGHT) {
            // Stars, skipping the HUD in the middle
            var star = [66, 84, 98, 58, 118, 78, 312, 92, 330, 74, 296, 44, 92, 104, 346, 118, 48, 112];
            for (var k = 0; k < star.size(); k += 2) {
                rect(dc, (k % 4 == 0) ? 0xC8D4F0 : 0x6A7AA8, Ui.s(star[k]), Ui.s(star[k + 1]), b - 1, b - 1);
            }
        } else if (period == DayClock.DAY) {
            blob(dc, Ui.s(96), Ui.s(72), 7, 2, b, 0xF4FBFD, 0xFFFFFF);
            blob(dc, Ui.s(110), Ui.s(64), 4, 2, b, 0xFFFFFF, null);
        }
        // Stepped mountain with a snow cap
        var rows = (hz - Ui.s(84)) / b;
        var mx = Ui.s(172);
        for (var r = 0; r < rows; r++) {
            var half = 3 + (r * 7) / 4;
            var capped = r < 5 || (r < 7 && r % 2 == 1);
            rect(dc, capped ? _look[CAP] : _look[HILL], mx - half * b, Ui.s(84) + r * b, (2 * half + 1) * b, b + 1);
        }
    }

    function paintPlants(dc, hz, b) {
        var light = _look[LIGHT];
        // Bamboo on the left
        var stem = Ui.dim(0x7CB356, light);
        var knot = Ui.dim(0x4E7F38, light);
        var leaf = Ui.dim(0x5FA048, light);
        var bx = [18, 32, 48];
        for (var i = 0; i < 3; i++) {
            var x = Ui.s(bx[i]);
            var top = Ui.s(66 + (i % 2) * 16);
            rect(dc, stem, x, top, 2 * b, hz - top);
            for (var y = top + 3 * b; y < hz; y += 7 * b) { rect(dc, knot, x, y, 2 * b, b - 1); }
            for (var n = 0; n < 3; n++) {
                var ly = top + (n * 6 + 1) * b;
                rect(dc, leaf, x + 2 * b, ly, 4 * b, b);
                rect(dc, leaf, x + 4 * b, ly + b, 3 * b, b);
                rect(dc, leaf, x - 4 * b, ly + 3 * b, 4 * b, b);
            }
        }
        // Seasonal tree on the right
        var c = Ui.dim(LEAF[season][0], light);
        var hi = Ui.dim(LEAF[season][1], light);
        rect(dc, Ui.dim(0x6E4A32, light), Ui.s(352), Ui.s(112), 3 * b, hz - Ui.s(112));
        blob(dc, Ui.s(332), Ui.s(108), 6, 4, b, c, hi);
        blob(dc, Ui.s(364), Ui.s(112), 7, 5, b, c, hi);
        blob(dc, Ui.s(350), Ui.s(90), 7, 4, b, c, hi);
    }

    function paintWater(dc, hz, b) {
        var y1 = hz + 9 * b;
        var y2 = hz + 20 * b;
        rect(dc, _look[WATER], 0, hz, Ui.W, y1 - hz);
        rect(dc, _look[WATER + 1], 0, y1, Ui.W, y2 - y1);
        rect(dc, _look[WATER + 2], 0, y2, Ui.W, Ui.H - y2);
        dc.setColor(_look[WATER], Graphics.COLOR_TRANSPARENT);
        for (var x = 0; x < Ui.W; x += 6 * b) { dc.fillRectangle(x, y1, 3 * b, b); }
        dc.setColor(_look[WATER + 1], Graphics.COLOR_TRANSPARENT);
        for (var x2 = 2 * b; x2 < Ui.W; x2 += 8 * b) { dc.fillRectangle(x2, y2, 4 * b, b); }
        // Broken reflection of the sun, moon or lanterns
        var glow = [[262, 14, 7], [256, 17, 9], [266, 20, 6], [258, 24, 10], [264, 28, 5],
                    [120, 26, 5], [58, 32, 5], [330, 34, 4], [150, 36, 6], [226, 38, 7]];
        dc.setColor(_look[GLINT], Graphics.COLOR_TRANSPARENT);
        for (var g = 0; g < glow.size(); g++) {
            dc.fillRectangle(Ui.s(glow[g][0]), hz + glow[g][1] * b, glow[g][2] * b, b);
        }
    }

    // [base, light, dark] of the rim for a theme, at the current brightness
    function rimColors(theme) {
        var base = 0x7C7F86;
        var light = 0xA6AAB0;
        var dark = 0x4C4F57;
        if (theme == ThemeData.HINOKI) {
            base = 0xC48A50;
            light = 0xE2B276;
            dark = 0x8A5A30;
        } else if (theme == ThemeData.SNOW) {
            base = 0x6E7F96;
            light = 0xFFFFFF;
            dark = 0x45546A;
        }
        var l = _look[LIGHT] + 8;
        return [Ui.dim(base, l), Ui.dim(light, l), Ui.dim(dark, l)];
    }

    function paintFarRim(dc, theme, hz, b) {
        var c = rimColors(theme);
        if (theme == ThemeData.HINOKI) {
            rect(dc, c[2], 0, hz + 2 * b, Ui.W, 2 * b);
            rect(dc, c[0], 0, hz - 2 * b, Ui.W, 4 * b);
            rect(dc, c[1], 0, hz - 2 * b, Ui.W, b);
            for (var x = Ui.s(30); x < Ui.W; x += Ui.s(66)) { rect(dc, c[2], x, hz - b, b, 3 * b); }
            return;
        }
        rect(dc, c[2], 0, hz, Ui.W, 4 * b);
        var i = 0;
        for (var sx = Ui.s(8); sx < Ui.W; sx += Ui.s(30)) {
            stone(dc, theme, c, sx, hz + ((i % 2 == 0) ? 0 : b), 5 + (i % 3 == 0 ? 1 : 0), 2, b);
            i++;
        }
    }

    function stone(dc, theme, c, cx, cy, hw, hh, b) {
        blob(dc, cx, cy + b, hw, hh, b, c[2], null);
        blob(dc, cx, cy, hw, hh, b, c[0], c[1]);
    }

    // The bezel itself is the edge of the bath: rocks or planks follow it below the horizon.
    function paintNearRim(dc, theme, b) {
        var c = rimColors(theme);
        var cx = Ui.W / 2;
        var cy = Ui.H / 2;
        if (theme == ThemeData.HINOKI) {
            dc.setPenWidth(Ui.s(24));
            dc.setColor(c[0], Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, cy, Ui.W / 2 - Ui.s(9), Graphics.ARC_CLOCKWISE, 12, 168);
            dc.setPenWidth(b);
            dc.setColor(c[1], Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, cy, Ui.W / 2 - Ui.s(20), Graphics.ARC_CLOCKWISE, 12, 168);
            dc.setColor(c[2], Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, cy, Ui.W / 2 - Ui.s(23), Graphics.ARC_CLOCKWISE, 12, 168);
            for (var a = 0; a < 14; a++) {
                var t = Math.PI * (a * 14 - 1) / 180;
                var co = Math.cos(t);
                var si = Math.sin(t);
                var r1 = Ui.W / 2 - Ui.s(19);
                var r2 = Ui.W / 2;
                dc.drawLine((cx + r1 * co).toNumber(), (cy + r1 * si).toNumber(),
                            (cx + r2 * co).toNumber(), (cy + r2 * si).toNumber());
            }
            dc.setPenWidth(1);
            return;
        }
        var n = 24;
        var rad = Ui.W / 2 - Ui.s(9);
        for (var i = 0; i <= n; i++) {
            // From just above the horizon line on the right, under the pool, to the left
            var ang = Math.PI * (-10 + (200 * i) / n) / 180;
            var x = (cx + rad * Math.cos(ang)).toNumber();
            var y = (cy + rad * Math.sin(ang)).toNumber();
            stone(dc, theme, c, x, y, 4 + (i * 5) % 3, 3 + i % 2, b);
        }
    }

    // ---- Every frame

    // Water line over the feet of a bather plus two ripples that breathe with the frame
    function drawWaterline(dc, cx, y, half, frame) {
        var b = Ui.B;
        var w = half + 2 * b;
        rect(dc, _look[WATER + 2], cx - w, y - b, 2 * w, 3 * b);
        dc.setColor(_look[GLINT], Graphics.COLOR_TRANSPARENT);
        var k = (frame / 3) % 3;
        dc.fillRectangle(cx - half + 2 * b, y - b, half / 2, b);
        dc.fillRectangle(cx + half / 2 - 3 * b, y - b, half / 2, b);
        dc.setColor(_look[WATER], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - half - (k + 1) * b, y + b, (3 + k) * b, b);
        dc.fillRectangle(cx + half - (2 + k) * b + b, y + b, (3 + k) * b, b);
        dc.fillRectangle(cx - half / 2 - k * b, y + 2 * b, half + 2 * k * b, b);
    }

    // Steam rises while the water is warm; warmth 0 draws nothing.
    function drawSteam(dc, warmth, frame) {
        if (warmth <= 0) { return; }
        var b = Ui.B;
        var puffs = (warmth > 60) ? 8 : ((warmth > 25) ? 5 : 3);
        var xs = [142, 246, 60, 334, 196, 116, 270, 90];
        for (var i = 0; i < puffs; i++) {
            var life = (frame + i * 7) % 20;
            var x = Ui.s(xs[i]) + (((life / 3) % 2 == 0) ? 0 : b);
            var y = Ui.s(206) - life * 2 * b;
            dc.setColor(_look[STEAM], Graphics.COLOR_TRANSPARENT);
            if (life < 7) {
                dc.fillRectangle(x - b, y, 5 * b, 2 * b);
                dc.fillRectangle(x, y - b, 3 * b, b);
            } else if (life < 14) {
                dc.fillRectangle(x, y, 3 * b, b);
                dc.fillRectangle(x + 2 * b, y - 2 * b, 2 * b, b);
            } else {
                dc.fillRectangle(x + b, y, 2 * b, b);
            }
        }
    }

    // Petals, summer glints, maple leaves or snow by season; fireflies on nights without snow.
    function drawParticles(dc, frame) {
        var b = Ui.B;
        var i;
        if (period == DayClock.NIGHT && season != DayClock.WINTER) {
            for (i = 0; i < 8; i++) {
                var glow = (frame + i * 4) % 14;
                if (glow > 7) { continue; }
                var fx = Ui.s(48 + (i * 83) % 296) + ((frame + i * 3) % 12 < 6 ? 0 : b);
                var fy = Ui.s(96 + (i * 47) % 116) - (glow / 2) * b;
                if (glow > 1 && glow < 6) { rect(dc, 0x5E6A1E, fx - b, fy - b, 3 * b, 3 * b); }
                rect(dc, 0xF2FF8A, fx, fy, b, b);
            }
            return;
        }
        if (season == DayClock.SUMMER) {
            for (i = 0; i < 6; i++) {
                if ((frame + i * 3) % 12 < 4) {
                    rect(dc, _look[GLINT], Ui.s(60 + (i * 61) % 270), horizon() + (12 + (i * 7) % 26) * b, 3 * b, b);
                }
            }
            return;
        }
        var c = (season == DayClock.WINTER) ? 0xFFFFFF : LEAF[season][(season == DayClock.SPRING) ? 1 : 0];
        for (i = 0; i < 10; i++) {
            var fall = (frame * 2 + i * 23) % 84;
            var px = Ui.s(36 + (i * 71) % 318) + ((fall / 6) % 4 - 2) * b;
            var py = Ui.s(40) + fall * b * 7 / 9;
            rect(dc, c, px, py, (season == DayClock.WINTER) ? b : 2 * b, b);
        }
    }

    // Splash of a thrown item, step 0..4
    function drawSplash(dc, cx, cy, step) {
        var b = Ui.B;
        var up = [3, 6, 7, 5, 1];
        var out = [2, 4, 6, 8, 10];
        dc.setColor(_look[GLINT], Graphics.COLOR_TRANSPARENT);
        for (var i = -2; i <= 2; i++) {
            var h = up[step] - i.abs() * 2;
            if (h > 0) { dc.fillRectangle(cx + (i * out[step] / 2) * b, cy - h * b, b, 2 * b); }
        }
        var r = out[step];
        dc.fillRectangle(cx - r * b, cy, 3 * b, b);
        dc.fillRectangle(cx + (r - 2) * b, cy, 3 * b, b);
        dc.fillRectangle(cx - (r / 2) * b, cy + b, r * b, b);
    }
}
