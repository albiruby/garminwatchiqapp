import Toybox.Lang;
import Toybox.Math;

// Decides which birds sit on the branch: time of day x seed in the tray x decor.
module BirdSpawnEngine {
    const SEED_SECONDS = 10800;      // a tray lasts 3 hours
    const VISIT_SECONDS = 1200;      // birds change every 20 minutes
    const MAX_BIRDS = 2;
    const CHIRP_COINS = 5;
    const NEW_WEIGHT = 3;            // BR-003

    // Starts a new visit when the current one is over. Returns ids that are new to the
    // BirdBook, or null when nothing changed.
    function update() {
        var d = StorageManager.d;
        var t = StorageManager.now();
        var p = StorageManager.period();
        var left = d["visitExpiryEpoch"] - t;
        // left > VISIT_SECONDS: the clock was moved back
        var running = left > 0 && left <= VISIT_SECONDS && d["visitPeriod"] == p;
        if (running && !d["callBirds"]) { return null; }

        // Refilling the tray calls new birds early, but does not renew chirp rewards
        // already collected in this visit (otherwise cheap seeds would print coins).
        var used = 0;
        if (running) {
            for (var i = 0; i < d["chirpedFlags"].size(); i++) {
                if (d["chirpedFlags"][i]) { used += 1; }
            }
        }

        var seed = StorageManager.traySeed();
        if (seed < 0) { d.put("activeSeedId", -1); }
        var birds = pick(p, seed, d["activeDecorId"]);
        var fresh = [];
        var flags = [];
        for (var i = 0; i < birds.size(); i++) {
            var id = birds[i];
            if (!StorageManager.hasBird(id)) {
                StorageManager.addBird(id);
                fresh.add(id);
            }
            d["visitCounts"][id] += 1;
            flags.add(i < used);
        }
        d.put("activeBirdIds", birds);
        d.put("chirpedFlags", flags);
        d.put("visitExpiryEpoch", t + VISIT_SECONDS);
        d.put("visitPeriod", p);
        d.put("callBirds", false);
        StorageManager.save();
        return fresh;
    }

    function pick(p, seed, decor) {
        var out = [];
        // Zero punishment: an empty tray still gets a common visitor half of the time.
        if (seed < 0) {
            if (Math.rand() % 2 == 0) { addPick(out, p, -1, -1); }
            return out;
        }
        addPick(out, p, seed, decor);
        if (Math.rand() % 100 < 75) { addPick(out, p, seed, decor); }
        return out;
    }

    // 0 when the bird cannot come now. seed -1 means any common bird of this time of day.
    function weight(id, p, seed, decor) {
        if (BirdCatalog.periodOf(id) != p) { return 0; }
        if (seed >= 0 && BirdCatalog.SEED_OF[id] != seed) { return 0; }
        if (BirdCatalog.isRare(id) && BirdCatalog.DECOR_OF[id] != decor) { return 0; }
        var w = BirdCatalog.isRare(id) ? 1 : 2;
        return StorageManager.hasBird(id) ? w : w * NEW_WEIGHT;
    }

    function addPick(out, p, seed, decor) {
        var w = new [BirdCatalog.COUNT];
        var total = 0;
        for (var i = 0; i < w.size(); i++) {
            w[i] = out.indexOf(i) >= 0 ? 0 : weight(i, p, seed, decor);
            total += w[i];
        }
        if (total == 0 || out.size() >= MAX_BIRDS) { return; }
        var r = Math.rand() % total;
        for (var i = 0; i < w.size(); i++) {
            r -= w[i];
            if (r < 0) { out.add(i); return; }
        }
    }

    // Puts one portion in the tray and calls new birds. False when out of stock.
    function placeSeed(seed) {
        var d = StorageManager.d;
        if (d["seedStock"][seed] <= 0) { return false; }
        d["seedStock"][seed] -= 1;
        d.put("activeSeedId", seed);
        d.put("seedExpiryEpoch", StorageManager.now() + SEED_SECONDS);
        d.put("callBirds", true);
        StorageManager.save();
        return true;
    }

    // Returns the coins earned: once per bird per visit.
    function chirp(slot) {
        var d = StorageManager.d;
        if (slot >= d["chirpedFlags"].size() || d["chirpedFlags"][slot]) { return 0; }
        d["chirpedFlags"][slot] = true;
        StorageManager.addCoins(CHIRP_COINS);
        StorageManager.save();
        return CHIRP_COINS;
    }
}
