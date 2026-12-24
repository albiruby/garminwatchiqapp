import Toybox.Lang;
import Toybox.Math;

//! Shape of the mountain and its zig-zag trail on the 390 x 390 screen.
module MountainShape {
    const CENTER = 195;
    const APEX_Y = 114;
    const BASE_Y = 282;
    const APEX_HALF = 8;
    const BASE_HALF = 164;

    //! Half the mountain's width at height y.
    function halfWidth(y as Number) as Number {
        return APEX_HALF + (y - APEX_Y) * (BASE_HALF - APEX_HALF) / (BASE_Y - APEX_Y);
    }
}

//! The trail as a polyline that can be walked by distance, so 50% progress is
//! exactly half of the way.
class MountainPath {
    const LEGS = 5;
    const SPREAD_PERCENT = 58;

    var points as Array<[Number, Number]> = [];
    private var _lengths as Array<Float> = [];
    private var _total as Float = 0.0;

    function initialize() {
        for (var i = 0; i <= LEGS; i++) {
            var y = MountainShape.BASE_Y - i * (MountainShape.BASE_Y - MountainShape.APEX_Y) / LEGS;
            var side = MountainShape.halfWidth(y) * SPREAD_PERCENT / 100;
            var x = MountainShape.CENTER;
            if (i < LEGS) {
                x += i % 2 == 0 ? -side : side;
            }
            points.add([x, y]);
        }
        for (var i = 0; i < LEGS; i++) {
            var dx = points[i + 1][0] - points[i][0];
            var dy = points[i + 1][1] - points[i][1];
            var length = Math.sqrt(dx * dx + dy * dy).toFloat();
            _lengths.add(length);
            _total += length;
        }
    }

    //! Point at done/target of the trail.
    function pointAt(done as Number, target as Number) as [Number, Number] {
        var left = _total * done / target;
        for (var i = 0; i < LEGS; i++) {
            if (left <= _lengths[i]) {
                var part = left / _lengths[i];
                var a = points[i];
                var b = points[i + 1];
                return [
                    Math.round(a[0] + (b[0] - a[0]) * part).toNumber(),
                    Math.round(a[1] + (b[1] - a[1]) * part).toNumber()
                ];
            }
            left -= _lengths[i];
        }
        return points[LEGS];
    }
}
