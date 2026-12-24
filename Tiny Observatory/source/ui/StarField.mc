import Toybox.Graphics;
import Toybox.Lang;

//! Procedural stars and dust. Each depth repeats every 360 px, and the parallax factors
//! divide the 12-sector ring evenly, so the sky has no seam at 330 -> 0 degrees.
class StarField {
    private const TILE = 360;
    private const RING = TILE * 8; // 12 sectors x 240 px
    private const STARS = 44;
    private const DUST = 60;

    private var _colors as Array<Number>;
    private var _stars as Array<Array<Number> >;
    private var _dust as Array<Array<Number> >;

    function initialize(level as Number) {
        _colors = Theme.layer(level);
        _stars = [] as Array<Array<Number> >;
        _dust = [] as Array<Array<Number> >;
        var r = SkySectorEngine.nextRandom(level * 7561);
        for (var i = 0; i < STARS; i++) {
            r = SkySectorEngine.nextRandom(r);
            var x = (r / 11) % TILE;
            r = SkySectorEngine.nextRandom(r);
            _stars.add([x, 28 + (r / 11) % 334, (r / 7) % 24] as Array<Number>);
        }
        for (var i = 0; i < DUST; i++) {
            r = SkySectorEngine.nextRandom(r);
            var blob = i % 3;
            var x = blob * 120 + 20 + (r / 11) % 60 + (r / 1300) % 40;
            r = SkySectorEngine.nextRandom(r);
            var y = 90 + blob * 70 + (r / 11) % 50 + (r / 1300) % 30;
            _dust.add([x % TILE, y, 4 + (r / 7) % 3 * 3] as Array<Number>);
        }
    }

    //! viewX is the camera position on the ring in pixels.
    function draw(dc as Dc, viewX as Number, frame as Number) as Void {
        var left = dc.getWidth() / 2 - TILE / 2;
        var camera = ((viewX % RING) + RING) % RING; // never negative, so both sides of the seam round alike
        var far = camera / 4;
        var near = camera / 2;
        dc.setColor(_colors[0], Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < _dust.size(); i++) {
            var d = _dust[i];
            dc.fillRectangle(left + place(d[0] - far), d[1], d[2], d[2]);
        }
        for (var i = 0; i < _stars.size(); i++) {
            var s = _stars[i];
            var close = i % 3 == 0;
            var x = left + place(s[0] - (close ? near : far));
            var beat = (frame + s[2]) % 24;
            dc.setColor(close && beat > 2 ? _colors[2] : _colors[1], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x, s[1], 2, 2);
            if (close && beat > 20) { // sparkle
                dc.fillRectangle(x - 3, s[1], 8, 2);
                dc.fillRectangle(x, s[1] - 3, 2, 8);
            }
        }
    }

    private function place(x as Number) as Number {
        return ((x % TILE) + TILE) % TILE;
    }
}
