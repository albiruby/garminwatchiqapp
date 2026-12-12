import Toybox.Lang;
import Toybox.Test;

// Unit tests for the pure race maths. Run with: monkeyc ... -t  then  monkeydo <prg> fr165 -t
// (:test) code is left out of normal builds.

(:test)
function testFormatDuration(logger as Test.Logger) as Boolean {
    Test.assertEqual(AquathlonMath.formatDuration(0), "0:00");
    Test.assertEqual(AquathlonMath.formatDuration(9999), "0:09");
    Test.assertEqual(AquathlonMath.formatDuration(61000), "1:01");
    Test.assertEqual(AquathlonMath.formatDuration(3723000), "1:02:03");
    Test.assertEqual(AquathlonMath.formatDuration(-500), "0:00");
    return true;
}

(:test)
function testFormatPace(logger as Test.Logger) as Boolean {
    Test.assertEqual(AquathlonMath.formatPace(null), "--:--");
    Test.assertEqual(AquathlonMath.formatPace(0), "--:--");
    Test.assertEqual(AquathlonMath.formatPace(330), "5:30");
    Test.assertEqual(AquathlonMath.formatPace(3600), "--:--");
    return true;
}

(:test)
function testThirdPoolDistance(logger as Test.Logger) as Boolean {
    var pool = AquathlonMath.POOL_THIRD_M;
    Test.assertEqual(AquathlonMath.poolDistanceM(3, pool), 100);
    Test.assertEqual(AquathlonMath.poolDistanceM(30, pool), 1000);
    Test.assertEqual(AquathlonMath.poolDistanceM(1, pool), 33);
    Test.assertEqual(AquathlonMath.poolDistanceM(0, pool), 0);
    Test.assertEqual(AquathlonMath.poolDistanceM(8, 25.0f), 200);
    return true;
}

(:test)
function testPoolCycleAndMigration(logger as Test.Logger) as Boolean {
    Test.assertEqual(AquathlonMath.poolLabel(AquathlonMath.nextPool(25.0f)), "50m");
    Test.assertEqual(AquathlonMath.poolLabel(AquathlonMath.nextPool(50.0f)), "20m");
    Test.assertEqual(AquathlonMath.poolLabel(AquathlonMath.nextPool(20.0f)), "33.3m");
    Test.assertEqual(AquathlonMath.poolLabel(AquathlonMath.nextPool(AquathlonMath.POOL_THIRD_M)), "25m");
    // v1.1 stored 33.3f; it must load as 33 1/3 m.
    Test.assert(AquathlonMath.samePool(AquathlonMath.normalizePool(33.3f), AquathlonMath.POOL_THIRD_M));
    Test.assertEqual(AquathlonMath.poolLabel(AquathlonMath.normalizePool(99.0f)), "25m");
    return true;
}

(:test)
function testPaceSec(logger as Test.Logger) as Boolean {
    Test.assertEqual(AquathlonMath.paceSec(300000, 1000.0f, 50.0f, 1000.0f), 300);
    Test.assertEqual(AquathlonMath.paceSec(120000, 100.0f, 20.0f, 100.0f), 120);
    Test.assert(AquathlonMath.paceSec(120000, 10.0f, 20.0f, 100.0f) == null);
    Test.assert(AquathlonMath.paceSec(0, 100.0f, 20.0f, 100.0f) == null);
    return true;
}

(:test)
function testLoopProgress(logger as Test.Logger) as Boolean {
    Test.assert(AquathlonMath.loopProgress(0, 100) == 0.0f);
    Test.assert(AquathlonMath.loopProgress(50, 100) == 0.5f);
    Test.assert(AquathlonMath.loopProgress(100, 100) == 1.0f);
    Test.assert(AquathlonMath.loopProgress(150, 100) == 0.5f);
    return true;
}

(:test)
function testZoneIndex(logger as Test.Logger) as Boolean {
    var zones = [100, 120, 140, 158, 174, 195] as Array<Number>;
    Test.assertEqual(AquathlonMath.zoneIndex(null, zones), -1);
    Test.assertEqual(AquathlonMath.zoneIndex(90, zones), 0);
    Test.assertEqual(AquathlonMath.zoneIndex(130, zones), 1);
    Test.assertEqual(AquathlonMath.zoneIndex(150, zones), 2);
    Test.assertEqual(AquathlonMath.zoneIndex(160, zones), 3);
    Test.assertEqual(AquathlonMath.zoneIndex(190, zones), 4);
    return true;
}
