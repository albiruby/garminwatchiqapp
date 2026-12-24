import Toybox.Lang;
import Toybox.Math;

const PARTICLE_COUNT = 28;

// Partikel di dalam kubah kaca. Koordinat relatif terhadap pusat bola dan
// setiap pusat partikel selalu memenuhi x^2 + y^2 <= limit^2 (FR-001).
class ParticlePhysics {
    // Tick 180 ms: biasanya mengendap dalam ~6 detik (BR-002); 40 tick = 7,2 detik
    // adalah batas kerasnya.
    const MAX_TICKS = 40;

    public var x as Array<Float>;
    public var y as Array<Float>;
    private var _vx as Array<Float>;
    private var _vy as Array<Float>;
    private var _fall as Array<Float>;
    private var _rest as Array<Float>;
    private var _resting as Array<Boolean>;
    private var _limit as Float;
    private var _ticks as Number = 0;
    private var _moving as Boolean = false;

    // limit: radius terjauh pusat partikel; floorTop/floorBottom: rentang y endapan.
    function initialize(limit as Float, floorTop as Float, floorBottom as Float) {
        _limit = limit;
        x = new [PARTICLE_COUNT] as Array<Float>;
        y = new [PARTICLE_COUNT] as Array<Float>;
        _vx = new [PARTICLE_COUNT] as Array<Float>;
        _vy = new [PARTICLE_COUNT] as Array<Float>;
        _fall = new [PARTICLE_COUNT] as Array<Float>;
        _rest = new [PARTICLE_COUNT] as Array<Float>;
        _resting = new [PARTICLE_COUNT] as Array<Boolean>;
        for (var i = 0; i < PARTICLE_COUNT; i++) {
            x[i] = (random() * 2.0 - 1.0) * limit;
            _vx[i] = 0.0;
            _vy[i] = 0.0;
            _fall[i] = limit * (0.076 + 0.03 * random());
            _rest[i] = floorTop + (floorBottom - floorTop) * random();
            y[i] = _rest[i];
            _resting[i] = true;
            contain(i);
        }
    }

    function shake() as Void {
        for (var i = 0; i < PARTICLE_COUNT; i++) {
            _vy[i] = -_limit * (0.16 + 0.16 * random());
            _vx[i] = _limit * 0.22 * (random() * 2.0 - 1.0);
            _resting[i] = false;
        }
        _ticks = 0;
        _moving = true;
    }

    function isMoving() as Boolean {
        return _moving;
    }

    // Maju satu tick. Mengembalikan false setelah semua partikel mengendap.
    function step() as Boolean {
        if (!_moving) {
            return false;
        }
        _ticks++;
        _moving = false;
        for (var i = 0; i < PARTICLE_COUNT; i++) {
            if (_resting[i]) {
                continue;
            }
            // Makin dekat ke dasar, makin lambat jatuhnya.
            var gap = (_rest[i] - y[i]) / (2.0 * _limit);
            var fastest = _fall[i] * (0.5 + gap);
            var vy = _vy[i] + _limit * 0.03;
            _vy[i] = vy > fastest ? fastest : vy;
            _vx[i] = _vx[i] * 0.88;
            y[i] = y[i] + _vy[i];
            x[i] = x[i] + _vx[i] + _limit * 0.012 * Math.sin(_ticks * 0.45 + i).toFloat();
            if (y[i] >= _rest[i] || _ticks >= MAX_TICKS) {
                y[i] = _rest[i];
                _resting[i] = true;
            } else {
                _moving = true;
            }
            contain(i);
        }
        return _moving;
    }

    // Menahan partikel di dalam lingkaran: y dulu, lalu x pada tali busur di y itu.
    private function contain(i as Number) as Void {
        if (y[i] < -_limit) {
            y[i] = -_limit;
            _vy[i] = 0.0;
        } else if (y[i] > _limit) {
            y[i] = _limit;
        }
        var chord = Math.sqrt(_limit * _limit - y[i] * y[i]).toFloat();
        if (x[i] > chord) {
            x[i] = chord;
            _vx[i] = -_vx[i] * 0.5;
        } else if (x[i] < -chord) {
            x[i] = -chord;
            _vx[i] = -_vx[i] * 0.5;
        }
    }

    private function random() as Float {
        return (Math.rand() % 1000) / 1000.0;
    }
}
