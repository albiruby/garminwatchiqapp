import Toybox.Lang;

//! Heart-rate biofeedback for the Breath Coach exercise ("hr_paced").
//! It starts at 4-5 breathing. The first ~20 s of heart rate are the
//! baseline. At the end of a breath, after at least two breaths on the same
//! pace, a heart rate that has settled (>= 2 bpm below baseline) moves to a
//! slower, longer-exhale pace; a heart rate that climbs (>= 3 bpm above)
//! moves back. Without heart rate the pace stays where it is, so the
//! exercise works as plain paced breathing.
class BreathPacer {

    static const LEVELS = [[4, 0, 5, 0], [4, 0, 6, 0], [4, 1, 7, 0], [5, 1, 8, 0]];
    static const BASELINE_MS = 20000;
    static const RECENT = 8;          // samples (about 8 s) for the current HR
    static const MIN_CYCLES = 2;
    static const DOWN_BPM = 2;
    static const UP_BPM = 3;

    var level as Number = 0;
    var cycles as Number = 0;         // completed breaths in this step
    var changes as Number = 0;        // pace changes in this step
    hidden var _step as Number = -1;
    hidden var _cycleStartMs as Number = 0;
    hidden var _atLevel as Number = 0;
    hidden var _baseSum as Number = 0;
    hidden var _baseN as Number = 0;
    hidden var _baseline = null;
    hidden var _recent as Array = [];

    function initialize() {
    }

    function pattern() as Array {
        return LEVELS[level];
    }

    function cycleMs() as Number {
        var p = LEVELS[level];
        return (p[0] + p[1] + p[2] + p[3]) * 1000;
    }

    function baseline() {
        return _baseline;
    }

    //! One heart-rate sample (about once a second) and the step time it came at.
    function feedHr(hr, stepElapsedMs as Number) as Void {
        if (hr == null || hr <= 0) {
            return;
        }
        if (_baseline == null) {
            _baseSum += hr;
            _baseN++;
            if (stepElapsedMs >= BASELINE_MS && _baseN >= 5) {
                _baseline = (_baseSum + _baseN / 2) / _baseN;
            }
            return;
        }
        _recent.add(hr);
        if (_recent.size() > RECENT) {
            _recent = _recent.slice(_recent.size() - RECENT, null);
        }
    }

    //! Bring the breath clock up to stepElapsedMs; pace changes only here, on
    //! a breath boundary, so a breath is never cut short.
    function sync(stepIndex as Number, stepElapsedMs as Number) as Void {
        if (stepIndex != _step || stepElapsedMs < _cycleStartMs) {
            _step = stepIndex;
            _cycleStartMs = 0;
            cycles = 0;
            _atLevel = 0;
        }
        var guard = 0;
        while (stepElapsedMs - _cycleStartMs >= cycleMs() && guard < 200) {
            _cycleStartMs += cycleMs();
            cycles++;
            _atLevel++;
            guard++;
            adjust();
        }
    }

    //! Milliseconds into the current breath (for BreathingCalculator).
    function localMs(stepIndex as Number, stepElapsedMs as Number) as Number {
        sync(stepIndex, stepElapsedMs);
        return stepElapsedMs - _cycleStartMs;
    }

    hidden function adjust() as Void {
        if (_baseline == null || _atLevel < MIN_CYCLES || _recent.size() < RECENT / 2) {
            return;
        }
        var sum = 0;
        for (var i = 0; i < _recent.size(); i++) {
            sum += _recent[i];
        }
        var cur = (sum + _recent.size() / 2) / _recent.size();
        var next = level;
        if (cur <= _baseline - DOWN_BPM && level < LEVELS.size() - 1) {
            next = level + 1;
        } else if (cur >= _baseline + UP_BPM && level > 0) {
            next = level - 1;
        }
        if (next != level) {
            level = next;
            _atLevel = 0;
            changes++;
            _recent = [];
        }
    }
}
