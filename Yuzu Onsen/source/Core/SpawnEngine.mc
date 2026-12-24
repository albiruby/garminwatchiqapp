import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// Picks who comes to bathe: time of day x decor x snack, plus season and special days.
module SpawnEngine {
    // Context: [period, decor slot 1, decor slot 2, active snack, season, special bits]
    function context(st, now) {
        var t = DayClock.today();
        return [DayClock.period(System.getClockTime().hour), st.decor[0], st.decor[1], st.activeSnack(now),
                DayClock.season(t[1]), DayClock.special(t[1], t[2], t[3])];
    }

    function eligible(id, ctx) {
        if ((GuestData.TIME[id] & (1 << ctx[0])) == 0) { return false; }
        var d = GuestData.DECOR[id];
        if (d >= 0 && ctx[1] != d && ctx[2] != d) { return false; }
        var s = GuestData.SNACK[id];
        if (s >= 0 && ctx[3] != s) { return false; }
        var season = GuestData.SEASON[id];
        if (season >= 0 && ctx[4] != season) { return false; }
        var sp = GuestData.SPECIAL[id];
        return sp == 0 || (ctx[5] & sp) != 0;
    }

    // Guests not in the guestbook yet weigh three times as much (BR-005).
    function weight(id, visits) {
        return GuestData.WEIGHT[id] * (visits[id] == 0 ? Config.UNSEEN_BOOST : 1);
    }

    // Weighted pick; skips the species of `beside` so two guests never look alike.
    // roll is any non-negative Number. Returns -1 when nobody qualifies.
    function pick(ctx, visits, beside, roll) {
        var total = 0;
        for (var i = 0; i < GuestData.COUNT; i++) {
            if (candidate(i, ctx, beside)) { total += weight(i, visits); }
        }
        if (total == 0) { return -1; }
        var r = roll % total;
        for (var j = 0; j < GuestData.COUNT; j++) {
            if (candidate(j, ctx, beside)) {
                r -= weight(j, visits);
                if (r < 0) { return j; }
            }
        }
        return -1;
    }

    function candidate(id, ctx, beside) {
        if (beside >= 0 && GuestData.species(beside) == GuestData.species(id)) { return false; }
        return eligible(id, ctx);
    }

    function due(st, now) {
        return now - st.lastSpawn >= Config.SPAWN_SECS;
    }

    function random() {
        return Math.rand() & 0x7FFFFFFF;
    }

    // Brings up to two guests, writes them in the guestbook and saves.
    // Returns one Milestones.visit() result per guest.
    function run(st, ctx, now) {
        var out = [];
        var ids = [];
        var first = pick(ctx, st.visits, -1, random());
        if (first >= 0) {
            ids.add(first);
            if (ctx[3] >= 0 || random() % 100 < Config.SECOND_GUEST_PCT) {
                var second = pick(ctx, st.visits, first, random());
                if (second >= 0) { ids.add(second); }
            }
        }
        for (var i = 0; i < ids.size(); i++) { out.add(Milestones.visit(st, ids[i])); }
        st.guests = ids;
        st.lastSpawn = now;
        Milestones.settle(st);
        StorageManager.saveCollection(st);
        StorageManager.saveEconomy(st);
        StorageManager.savePool(st);
        return out;
    }
}
