import Toybox.Application.Storage;
import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;

// The whole save is one versioned dictionary, written right after every change that matters.
// "glance" is a tiny separate record so the glance never has to load the full save.
module StorageManager {
    const KEY = "save";
    const GLANCE_KEY = "glance";
    const SCHEMA = 1;
    const FREE_SUNFLOWER = 3;    // sunflower stock is topped up to this once a day, for free
    const BITS = 30;

    var d = {};

    function defaults() {
        var visits = new [BirdCatalog.COUNT];
        for (var i = 0; i < visits.size(); i++) { visits[i] = 0; }
        return {
            "schemaVersion" => SCHEMA,
            "featherCoins" => 20,
            "lastStepDate" => 0, "lastRecordedSteps" => 0, "carrySteps" => 0, "seedCarry" => 0,
            "activeSeedId" => -1, "seedExpiryEpoch" => 0, "activeDecorId" => -1,
            "activeBirdIds" => [], "chirpedFlags" => [], "visitExpiryEpoch" => 0, "visitPeriod" => -1, "callBirds" => false,
            "birdBookBitmask" => [0, 0], "visitCounts" => visits,
            "ownedDecorBitmask" => 0, "seedStock" => [FREE_SUNFLOWER, 1, 1, 1],
            "freeSeedDate" => 0, "hapticEnabled" => true, "masterShown" => false
        };
    }

    function read() {
        return Storage.getValue(KEY);
    }

    function load() {
        d = defaults();
        var s = read();
        if (s instanceof Dictionary) {
            var keys = d.keys();
            for (var i = 0; i < keys.size(); i++) {
                var v = s.get(keys[i]);
                if (v != null) { d.put(keys[i], v); }
            }
            d.put("schemaVersion", SCHEMA);
        }
    }

    function save() {
        Storage.setValue(KEY, d);
        var birds = d["activeBirdIds"];
        Storage.setValue(GLANCE_KEY, [bookCount(), d["activeSeedId"], d["seedExpiryEpoch"], birds.size()]);
    }

    function reset() {
        var haptic = d["hapticEnabled"];
        d = defaults();
        d.put("hapticEnabled", haptic);
        // Steps already walked today were paid out before the reset.
        d.put("lastStepDate", today());
        var steps = StepEconomy.currentSteps();
        d.put("lastRecordedSteps", steps == null ? 0 : steps);
        save();
    }

    function now() {
        return Time.now().value();
    }

    // Local date as yyyymmdd.
    function today() {
        var t = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return (t.year as Number) * 10000 + (t.month as Number) * 100 + (t.day as Number);
    }

    function period() {
        return BirdCatalog.periodAt(System.getClockTime().hour);
    }

    function hasBird(id) {
        return (d["birdBookBitmask"][id / BITS] & (1 << (id % BITS))) != 0;
    }

    function addBird(id) {
        var m = d["birdBookBitmask"];
        m[id / BITS] = m[id / BITS] | (1 << (id % BITS));
    }

    function bookCount() {
        var n = 0;
        for (var i = 0; i < BirdCatalog.COUNT; i++) {
            if (hasBird(i)) { n += 1; }
        }
        return n;
    }

    function ownsDecor(i) {
        return (d["ownedDecorBitmask"] & (1 << i)) != 0;
    }

    function addCoins(n) {
        d.put("featherCoins", d["featherCoins"] + n);
    }

    function spend(n) {
        if (d["featherCoins"] < n) { return false; }
        addCoins(-n);
        return true;
    }

    // Seed in the tray right now, or -1 when it is empty.
    function traySeed() {
        return now() < d["seedExpiryEpoch"] ? d["activeSeedId"] : -1;
    }

    function buzz(strength, ms) {
        if (d["hapticEnabled"] && (Attention has :vibrate)) {
            Attention.vibrate([new Attention.VibeProfile(strength, ms)]);
        }
    }
}
