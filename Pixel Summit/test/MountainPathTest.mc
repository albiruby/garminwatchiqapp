import Toybox.Lang;
import Toybox.Math;
import Toybox.Test;

(:test)
module PathHelp {
    function way(a as [Number, Number], b as [Number, Number]) as Float {
        var dx = a[0] - b[0];
        var dy = a[1] - b[1];
        return Math.sqrt(dx * dx + dy * dy).toFloat();
    }
}

//! FR-001: 0%, 50% and 100% are at the foot, halfway and on top.
(:test)
function testTrailPositions(logger as Test.Logger) as Boolean {
    var path = new MountainPath();
    var foot = path.pointAt(0, 500);
    var top = path.pointAt(500, 500);
    var half = path.pointAt(250, 500);
    // add up the legs below the halfway point, then compare with the rest
    var before = 0.0;
    var after = 0.0;
    for (var i = 0; i < path.points.size() - 1; i++) {
        var a = path.points[i];
        var b = path.points[i + 1];
        if (b[1] >= half[1]) {
            before += PathHelp.way(a, b);
        } else if (a[1] <= half[1]) {
            after += PathHelp.way(a, b);
        } else {
            before += PathHelp.way(a, half);
            after += PathHelp.way(half, b);
        }
    }
    logger.debug("half at " + half[0] + "," + half[1] + ", way " + before + " / " + after);
    var apart = before - after;
    return TestHelp.check(logger, "foot", foot[1], MountainShape.BASE_Y)
        && TestHelp.check(logger, "top x", top[0], MountainShape.CENTER)
        && TestHelp.check(logger, "top y", top[1], MountainShape.APEX_Y)
        && TestHelp.check(logger, "half is half", apart < 3 && apart > -3, true);
}

//! FR-001: the 48 px climber never touches the bezel ring (radius 187).
(:test)
function testClimberStaysInsideBezel(logger as Test.Logger) as Boolean {
    var path = new MountainPath();
    for (var i = 0; i <= 100; i++) {
        var p = path.pointAt(i, 100);
        for (var corner = 0; corner < 4; corner++) {
            var dx = p[0] + (corner % 2 == 0 ? -24 : 24) - 195;
            var dy = p[1] + 4 - (corner < 2 ? 0 : 48) - 195;
            if (dx * dx + dy * dy > 187 * 187) {
                logger.error("outside at " + i + "%");
                return false;
            }
        }
    }
    return true;
}
