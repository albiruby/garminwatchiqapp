import Toybox.Lang;

// Pure helpers with no device state, so they can be unit tested (see AquathlonTests.mc).
module AquathlonMath {

    // A "33.3 m" pool is really 33 1/3 m: 3 lengths must give 100 m, 30 lengths 1000 m.
    const POOL_THIRD_M = 33.333332f;
    const POOL_EPSILON = 0.05f;

    // Pool lengths offered in Settings, in the order UP/SELECT cycles through them.
    const POOL_CHOICES = [25.0f, 50.0f, 20.0f, POOL_THIRD_M] as Array<Float>;

    function absF(v as Float) as Float {
        return (v < 0.0f) ? -v : v;
    }

    function samePool(a as Float, b as Float) as Boolean {
        return absF(a - b) < POOL_EPSILON;
    }

    // Accepts what older versions stored (25, 50, 20, 33.3) and returns a known pool length.
    function normalizePool(value as Float) as Float {
        if (absF(value - 33.3f) < 0.1f) {
            return POOL_THIRD_M;
        }
        for (var i = 0; i < POOL_CHOICES.size(); i++) {
            if (samePool(value, POOL_CHOICES[i])) {
                return POOL_CHOICES[i];
            }
        }
        return 25.0f;
    }

    function nextPool(current as Float) as Float {
        for (var i = 0; i < POOL_CHOICES.size(); i++) {
            if (samePool(current, POOL_CHOICES[i])) {
                return POOL_CHOICES[(i + 1) % POOL_CHOICES.size()];
            }
        }
        return POOL_CHOICES[0];
    }

    function poolLabel(poolM as Float) as String {
        if (samePool(poolM, POOL_THIRD_M)) {
            return "33.3m";
        }
        return poolM.toNumber().toString() + "m";
    }

    // Rounded swim distance in whole metres.
    function poolDistanceM(lengths as Number, poolM as Float) as Number {
        if (lengths <= 0) {
            return 0;
        }
        return ((lengths.toFloat() * poolM) + 0.5f).toNumber();
    }

    // Seconds per unitM (1000 for /km, 100 for /100 m), or null when there is too little data.
    function paceSec(ms as Number, distM as Float, minDistM as Float, unitM as Float) as Number? {
        if (distM < minDistM || ms <= 0) {
            return null;
        }
        return ((ms.toFloat() / 1000.0f) / (distM / unitM) + 0.5f).toNumber();
    }

    function formatDuration(ms as Number) as String {
        if (ms < 0) {
            ms = 0;
        }
        var totalSec = ms / 1000;
        var hrs = totalSec / 3600;
        var mins = (totalSec % 3600) / 60;
        var secs = totalSec % 60;
        if (hrs > 0) {
            return hrs.toString() + ":" + mins.format("%02d") + ":" + secs.format("%02d");
        }
        return mins.toString() + ":" + secs.format("%02d");
    }

    function formatPace(secTotal as Number?) as String {
        if (secTotal == null || secTotal <= 0 || secTotal > 3599) {
            return "--:--";
        }
        var mins = secTotal / 60;
        var secs = secTotal % 60;
        return mins.toString() + ":" + secs.format("%02d");
    }

    function formatKm(distM as Float) as String {
        return (distM / 1000.0f).format("%.2f");
    }

    // Share of the current loop for the HUD ring: 1..period fills up to 1.0, then starts again.
    function loopProgress(value as Number, period as Number) as Float {
        if (value <= 0 || period <= 0) {
            return 0.0f;
        }
        return (((value - 1) % period) + 1).toFloat() / period.toFloat();
    }

    // zones = [minZ1, maxZ1, maxZ2, maxZ3, maxZ4, maxZ5]; returns 0..4, or -1 without HR.
    function zoneIndex(hr as Number?, zones as Array<Number>) as Number {
        if (hr == null || zones.size() < 6) {
            return -1;
        }
        for (var i = 1; i <= 4; i++) {
            if (hr < zones[i]) {
                return i - 1;
            }
        }
        return 4;
    }
}
