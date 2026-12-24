import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Bibir kuali di bezel, cairan, dan gelembung. Semuanya prosedural dan berbentuk balok piksel.
class CauldronPainter {
    // per tema: [bibir, sorot, tepi dalam, paku]
    private const THEMES = [
        [0x343846, 0x5A6076, 0x181A23, 0x8088A2],
        [0x8A5C12, 0xE2AC33, 0x4A3008, 0xFFE28C],
        [0x2C3072, 0x6F7CFF, 0x14163A, 0xBDF1FF]
    ];
    // arah 8 paku di bibir kuali (persen dari jari-jari)
    private const RIVETS = [92, 38, 38, 92, -38, 92, -92, 38, -92, -38, -38, -92, 38, -92, 92, -38];

    private var _c as Number;     // pusat layar
    private var _b as Number;     // ukuran balok
    private var _discs as Array< Array<Number> >;
    private var _bubbles as Array< Array<Number> >;

    function initialize(width as Number) {
        _c = width / 2;
        _b = width / 65;
        _discs = [
            disc(_c - _b), disc(_c - 2 * _b), disc(_c - 4 * _b), disc(_c - 5 * _b)
        ] as Array< Array<Number> >;
        _bubbles = [] as Array< Array<Number> >;
    }

    //! Jari-jari area dalam yang bebas dipakai isi layar.
    function innerRadius() as Number {
        return _c - 5 * _b;
    }

    //! Lingkaran piksel sebagai [y, setengah lebar, tinggi, ...]; baris yang sama lebar digabung.
    private function disc(radius as Number) as Array<Number> {
        var out = [] as Array<Number>;
        var n = radius / _b;
        for (var row = 0; row < n * 2; row++) {
            var dy = (row - n) * _b + _b / 2;
            var half = Math.sqrt((radius * radius - dy * dy).toFloat()).toNumber() / _b * _b;
            var last = out.size() - 2;
            if (last > 0 && out[last] == half) {
                out[last + 1] += _b;
            } else {
                out.add((row - n) * _b);
                out.add(half);
                out.add(_b);
            }
        }
        return out;
    }

    private function fillDisc(dc as Dc, index as Number, color as Number) as Void {
        var d = _discs[index];
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < d.size(); i += 3) {
            dc.fillRectangle(_c - d[i + 1], _c + d[i], d[i + 1] * 2, d[i + 2]);
        }
    }

    //! Bibir kuali; bagian dalam diisi warna inside.
    function drawRim(dc as Dc, theme as Number, inside as Number) as Void {
        var t = THEMES[theme] as Array<Number>;
        dc.setColor(t[0], t[0]);
        dc.clear();
        fillDisc(dc, 0, t[1]);
        fillDisc(dc, 1, t[0]);
        fillDisc(dc, 2, t[2]);
        fillDisc(dc, 3, inside);
        dc.setColor(t[3], Graphics.COLOR_TRANSPARENT);
        var r = _c - 3 * _b;
        for (var i = 0; i < 16; i += 2) {
            dc.fillRectangle(_c + RIVETS[i] * r / 100 - _b / 2, _c + RIVETS[i + 1] * r / 100 - _b / 2, _b, _b);
        }
    }

    //! Riak cairan yang bergeser pelan mengikuti frame.
    function drawRipples(dc as Dc, color as Number, frame as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 9; i++) {
            var drift = (frame / 3 + i * 5) % 8;
            if (drift > 4) {
                drift = 8 - drift;
            }
            var x = ((i * 47) % 37 - 18 + drift - 2) * _b;
            var y = (i * 5 - 19) * _b;
            dc.fillRectangle(_c + x - 2 * _b, _c + y, (3 + i % 3) * _b, _b / 2 + 1);
        }
    }

    //! Majukan gelembung satu langkah; rate = peluang (0..10) muncul gelembung baru.
    function stepBubbles(rate as Number) as Void {
        for (var i = _bubbles.size() - 1; i >= 0; i--) {
            var b = _bubbles[i];
            b[2] += 1;
            if (b[2] > 6) {
                _bubbles.remove(b);
            }
        }
        if (_bubbles.size() < 9 && Math.rand() % 10 < rate) {
            var span = innerRadius() * 7 / 10;
            _bubbles.add([Math.rand() % (2 * span) - span, Math.rand() % (2 * span) - span, 0] as Array<Number>);
        }
    }

    function drawBubbles(dc as Dc, color as Number, shine as Number) as Void {
        for (var i = 0; i < _bubbles.size(); i++) {
            var b = _bubbles[i];
            var x = _c + b[0] / _b * _b;
            var y = _c + b[1] / _b * _b;
            var age = b[2];
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            if (age > 5) { // pecah
                dc.fillRectangle(x - 2 * _b, y - 2 * _b, _b, _b);
                dc.fillRectangle(x + _b, y - 2 * _b, _b, _b);
                dc.fillRectangle(x - 2 * _b, y + _b, _b, _b);
                dc.fillRectangle(x + _b, y + _b, _b, _b);
                continue;
            }
            var s = age < 2 ? 1 : age < 4 ? 2 : 3;
            dc.fillRectangle(x - s * _b / 2, y - s * _b / 2, s * _b, s * _b);
            if (s > 1) {
                dc.setColor(shine, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x - s * _b / 2, y - s * _b / 2, _b, _b);
            }
        }
    }

    //! Redupkan warna ke pct persen.
    static function dim(color as Number, pct as Number) as Number {
        var r = ((color >> 16) & 255) * pct / 100;
        var g = ((color >> 8) & 255) * pct / 100;
        var b = (color & 255) * pct / 100;
        return (r << 16) | (g << 8) | b;
    }
}
