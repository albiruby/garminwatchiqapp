import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Menggambar bola salju secara prosedural untuk radius berapa pun.
class GlobeRenderer {
    // Ukuran blok piksel: pemandangan 4 px, figurin 2 px (40x40 -> 80x80).
    const BLOCK = 4;
    const FIGURINE_BLOCK = 2;
    const FIGURINE_SIZE = 40;
    const SKY_BANDS = 7;
    // Setengah sisi partikel terbesar, dalam piksel.
    const PARTICLE_HALF = 3;
    // Tepi kaca berhenti di atas alas: asin(0.84) = 57 derajat di bawah garis tengah.
    const RIM_END = 57;

    private var _cx as Number;
    private var _cy as Number;
    private var _radius as Number;
    private var _inner as Number;
    private var _horizon as Number;

    function initialize(cx as Number, cy as Number, radius as Number) {
        _cx = cx;
        _cy = cy;
        _radius = radius;
        _inner = radius - 5;
        _horizon = snap(_inner * 0.40);
    }

    // Radius terjauh pusat partikel agar sudut kotaknya tetap di dalam kaca.
    function particleLimit() as Float {
        return _inner - PARTICLE_HALF * 1.4143 - 1.0;
    }

    function floorTop() as Float {
        return (_horizon + BLOCK * 2).toFloat();
    }

    function floorBottom() as Float {
        return _inner * 0.80;
    }

    function drawScene(dc as Dc, scene as ThemeScene, night as Boolean, silhouette as Boolean) as Void {
        drawSky(dc, scene, night);
        if (scene.backdrop == 6 || night) {
            drawStars(dc, scene.backdrop == 6 ? scene.backdropColor(night) : 0xFFF2C4);
        }
        drawBackdrop(dc, scene, night);
        drawGround(dc, scene);
        drawFigurine(dc, scene, silhouette);
    }

    private function snap(value as Numeric) as Number {
        return (value.toNumber() / BLOCK) * BLOCK;
    }

    // Setengah tali busur (kelipatan blok) untuk baris/kolom blok yang mulai di offset.
    private function chord(offset as Number) as Number {
        var edge = offset < 0 ? -offset : offset + BLOCK;
        if (edge >= _inner) {
            return 0;
        }
        return snap(Math.sqrt(_inner * _inner - edge * edge));
    }

    private function drawSky(dc as Dc, scene as ThemeScene, night as Boolean) as Void {
        var top = scene.skyTop(night);
        var bottom = scene.skyBottom(night);
        var start = -snap(_inner);
        for (var y = start; y < _horizon; y += BLOCK) {
            var half = chord(y);
            var band = (y - start) * SKY_BANDS / (_horizon - start);
            dc.setColor(mix(top, bottom, band, SKY_BANDS - 1), Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(_cx - half, _cy + y, half * 2, BLOCK);
        }
    }

    private function mix(a as Number, b as Number, step as Number, steps as Number) as Number {
        var color = 0;
        for (var shift = 16; shift >= 0; shift -= 8) {
            var ca = (a >> shift) & 0xFF;
            var cb = (b >> shift) & 0xFF;
            color |= (ca + (cb - ca) * step / steps) << shift;
        }
        return color;
    }

    private function drawStars(dc as Dc, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var seed = 7;
        for (var i = 0; i < 22; i++) {
            seed = (seed * 137 + 59) % 1009;
            var y = -snap(_inner * (seed % 100) / 108);
            seed = (seed * 137 + 59) % 1009;
            var half = chord(y) - BLOCK * 2;
            if (half > 0) {
                var size = i % 5 == 0 ? 4 : 2;
                dc.fillRectangle(_cx - half + seed % (half * 2), _cy + y, size, size);
            }
        }
    }

    // Siluet latar per kolom, dipotong oleh lingkaran kaca.
    private function drawBackdrop(dc as Dc, scene as ThemeScene, night as Boolean) as Void {
        var kind = scene.backdrop;
        if (kind == 6) {
            return;
        }
        var color = scene.backdropColor(night);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        if (kind == 7) {
            drawClouds(dc);
            return;
        }
        var edge = snap(_inner);
        for (var x = -edge; x < edge; x += BLOCK) {
            var half = chord(x);
            var top = _horizon - snap(_inner * backdropHeight(kind, (x + edge) / BLOCK));
            var bottom = _horizon;
            if (top < -half) {
                top = -half;
            }
            if (bottom > half) {
                bottom = half;
            }
            if (bottom > top) {
                dc.fillRectangle(_cx + x, _cy + top, BLOCK, bottom - top);
            }
        }
        if (kind == 3) {
            drawWindows(dc, edge);
        } else if (kind == 5) {
            dc.setColor(mix(color, 0xFFFFFF, 1, 2), Graphics.COLOR_TRANSPARENT);
            for (var i = 0; i < 6; i++) {
                dc.fillRectangle(_cx - edge * 3 / 4 + i * edge / 4, _cy + _horizon - BLOCK * (2 + (i % 3) * 2), BLOCK * 3, 2);
            }
        }
    }

    // Tinggi latar relatif terhadap radius untuk kolom ke-i.
    private function backdropHeight(kind as Number, i as Number) as Float {
        if (kind == 1) { // pinus
            var pine = (i % 10) - 5;
            return 0.24 + (i / 10 % 2) * 0.12 + 0.05 * (5 - pine.abs());
        } else if (kind == 2) { // gunung
            var peak = (i + 6) % 30 - 15;
            return 0.12 + 0.036 * (15 - peak.abs()) + ((i + 6) / 30 % 2) * 0.12;
        } else if (kind == 3) { // gedung
            return 0.26 + ((i / 7) * 37 + 11) % 7 * 0.07;
        } else if (kind == 4) { // kanopi pohon
            var bump = ((i % 16) - 8) / 8.0;
            return 0.30 + (i / 16 % 2) * 0.10 + 0.20 * Math.sqrt(1.0 - bump * bump).toFloat();
        } else if (kind == 5) { // laut
            return 0.22;
        }
        return 0.24 + 0.12 * Math.sin(i * 0.17).toFloat() + 0.05 * Math.sin(i * 0.41).toFloat(); // bukit
    }

    private function drawWindows(dc as Dc, edge as Number) as Void {
        dc.setColor(0xFFD98A, Graphics.COLOR_TRANSPARENT);
        for (var i = 1; i < edge * 2 / BLOCK; i += 7) {
            var x = -edge + i * BLOCK;
            var height = snap(_inner * backdropHeight(3, i));
            for (var y = _horizon - height + BLOCK * 2; y < _horizon - BLOCK * 2; y += BLOCK * 4) {
                var half = chord(y) - BLOCK;
                if (x > -half && x + BLOCK * 4 < half) {
                    dc.fillRectangle(_cx + x, _cy + y, BLOCK, BLOCK);
                    if ((i + y / BLOCK) % 3 != 0) {
                        dc.fillRectangle(_cx + x + BLOCK * 3, _cy + y, BLOCK, BLOCK);
                    }
                }
            }
        }
    }

    private function drawClouds(dc as Dc) as Void {
        var unit = snap(_inner / 6);
        for (var i = 0; i < 3; i++) {
            var x = _cx - unit * 4 + i * unit * 3;
            var y = _cy - unit * (i % 2 == 0 ? 2 : 3);
            dc.fillRectangle(x, y, unit * 2, BLOCK * 2);
            dc.fillRectangle(x + BLOCK * 2, y - BLOCK * 2, unit, BLOCK * 2);
        }
    }

    private function drawGround(dc as Dc, scene as ThemeScene) as Void {
        for (var y = _horizon; y < _inner; y += BLOCK) {
            var half = chord(y);
            dc.setColor(scene.ground(), Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(_cx - half, _cy + y, half * 2, BLOCK);
            // Tekstur: goresan pendek yang bergeser tiap baris kedua.
            if ((y - _horizon) / BLOCK % 3 == 1) {
                dc.setColor(scene.groundShade(), Graphics.COLOR_TRANSPARENT);
                var gap = BLOCK * 14;
                for (var x = -half + BLOCK * (y / BLOCK % 5 + 1); x + BLOCK * 3 < half; x += gap) {
                    dc.fillRectangle(_cx + x, _cy + y, BLOCK * 3, 2);
                }
            }
        }
    }

    private function drawFigurine(dc as Dc, scene as ThemeScene, silhouette as Boolean) as Void {
        var left = _cx - FIGURINE_SIZE * FIGURINE_BLOCK / 2;
        var y = _cy + _horizon + BLOCK * 3 - FIGURINE_SIZE * FIGURINE_BLOCK;
        var column = 0;
        for (var i = 0; i < scene.runs.size(); i++) {
            var packed = scene.runs[i];
            for (var shift = 0; shift < 27; shift += 9) {
                var run = (packed >> shift) & 0x1FF;
                var color = run & 7;
                var length = run >> 3;
                if (color != 0) {
                    dc.setColor(silhouette ? 0x1B2036 : scene.palette[color - 1], Graphics.COLOR_TRANSPARENT);
                    dc.fillRectangle(left + column * FIGURINE_BLOCK, y, length * FIGURINE_BLOCK, FIGURINE_BLOCK);
                }
                column += length;
                if (column >= FIGURINE_SIZE) {
                    column = 0;
                    y += FIGURINE_BLOCK;
                }
            }
        }
    }

    function drawParticles(dc as Dc, physics as ParticlePhysics, kind as Number) as Void {
        for (var i = 0; i < PARTICLE_COUNT; i++) {
            drawParticle(dc, _cx + physics.x[i].toNumber(), _cy + physics.y[i].toNumber(), kind, i);
        }
    }

    // Semua bentuk berada di dalam kotak (x-3, y-3) sampai (x+3, y+3).
    private function drawParticle(dc as Dc, x as Number, y as Number, kind as Number, i as Number) as Void {
        var even = i % 2 == 0;
        if (kind == 0) {
            dc.setColor(even ? 0xFFFFFF : 0xDCEBFA, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x - 2, y - 2, even ? 4 : 3, even ? 4 : 3);
        } else if (kind == 1) {
            dc.setColor(even ? 0xFF9EBF : 0xFFC9DA, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x - 3, y - 1, 4, 3);
            dc.fillRectangle(x - 1, y - 3, 4, 3);
        } else if (kind == 2) {
            dc.setColor(even ? 0xFFE08A : 0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x - 3, y - 1, 6, 2);
            dc.fillRectangle(x - 1, y - 3, 2, 6);
        } else if (kind == 3) {
            dc.setColor(even ? 0xE0562F : 0xFFC94A, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x - 3, y, 4, 2);
            dc.fillRectangle(x - 1, y - 2, 4, 2);
        } else {
            dc.setColor(even ? 0xBFE8FF : 0xE6F7FF, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawRectangle(x - 3, y - 3, 6, 6);
            dc.fillRectangle(x - 1, y - 1, 1, 1);
        }
    }

    // Tepi kaca dan kilau (specular arc) transparan.
    function drawGlass(dc as Dc) as Void {
        dc.setPenWidth(3);
        dc.setStroke(Graphics.createColor(200, 150, 220, 240));
        dc.drawArc(_cx, _cy, _radius - 2, Graphics.ARC_COUNTER_CLOCKWISE, 360 - RIM_END, 180 + RIM_END);
        var width = _radius / 24;
        dc.setPenWidth(width);
        dc.setStroke(Graphics.createColor(170, 255, 255, 255));
        dc.drawArc(_cx, _cy, _radius - 7 - width, Graphics.ARC_COUNTER_CLOCKWISE, 118, 152);
        dc.drawArc(_cx, _cy, _radius - 7 - width, Graphics.ARC_COUNTER_CLOCKWISE, 158, 163);
        dc.setStroke(Graphics.createColor(90, 190, 240, 255));
        dc.drawArc(_cx, _cy, _radius - 7 - width, Graphics.ARC_COUNTER_CLOCKWISE, 318, 342);
        dc.setPenWidth(1);
    }

    // Alas kayu/emas; bagian bawah dan sampingnya dipotong tepi layar.
    function drawBase(dc as Dc, base as Number) as Void {
        var light = base == 1 ? 0xFFE08A : 0xC4824E;
        var body = base == 1 ? 0xD9A441 : 0x8A5230;
        var dark = base == 1 ? 0xA8742A : 0x5E351C;
        var top = _cy + baseTop();
        var half = _radius * 0.62;
        var left = (_cx - half).toNumber();
        var width = (half * 2).toNumber();
        var height = _radius / 4;
        dc.setColor(light, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(left + BLOCK, top, width - BLOCK * 2, BLOCK);
        dc.setColor(body, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(left, top + BLOCK, width, height);
        dc.setColor(dark, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(left, top + BLOCK + height, width, BLOCK);
        dc.fillRectangle(left - BLOCK, top + BLOCK * 2 + height, width + BLOCK * 2, _radius / 6);
    }

    function baseTop() as Number {
        return snap(_radius * 0.84);
    }
}
