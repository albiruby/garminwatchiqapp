import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

//! Streaks, badges and the week-over-week comparison.
//! Badges only count sessions that were completed; the streak counts every
//! saved session (same rule as the History dashboard).
module Progress {

    const BADGE_COUNT = 12;
    // [kind, threshold]; kinds: 0 sessions, 1 best streak, 2 module sessions
    // (with module id), 3 active hours, 4 modules tried
    function badgeDefs() as Array {
        return [
            [0, 1, -1], [0, 10, -1], [0, 50, -1], [0, 100, -1],
            [1, 3, -1], [1, 7, -1], [1, 30, -1],
            [2, 30, Models.CAT_MOBILITY], [2, 20, Models.CAT_BREATHE], [2, 10, Models.CAT_CORE],
            [3, 10, -1], [4, 10, -1]
        ];
    }

    function badgeName(i as Number) as String {
        var ids = [Rez.Strings.Badge0, Rez.Strings.Badge1, Rez.Strings.Badge2, Rez.Strings.Badge3,
            Rez.Strings.Badge4, Rez.Strings.Badge5, Rez.Strings.Badge6, Rez.Strings.Badge7,
            Rez.Strings.Badge8, Rez.Strings.Badge9, Rez.Strings.Badge10, Rez.Strings.Badge11];
        return Tr.s(ids[i]);
    }

    //! Short mark drawn inside a badge disc.
    function badgeMark(i as Number) as String {
        return ["1", "10", "50", "100", "3d", "7d", "30d", "MO", "BR", "CO", "10h", "10"][i];
    }

    //! [have, need] for one badge.
    function badgeProgress(p as Dictionary, i as Number) as Array {
        var d = badgeDefs()[i];
        var have = 0;
        if (d[0] == 0) {
            have = p.get("n");
        } else if (d[0] == 1) {
            have = p.get("best");
        } else if (d[0] == 2) {
            have = catCount(p, d[2]);
        } else if (d[0] == 3) {
            have = p.get("sec") / 3600;
        } else {
            have = modulesTried(p);
        }
        if (have == null) {
            have = 0;
        }
        return [(have > d[1]) ? d[1] : have, d[1]];
    }

    function catCount(p as Dictionary, cat as Number) as Number {
        var c = p.get("c");
        return (c instanceof Array && cat < c.size() && c[cat] != null) ? c[cat] : 0;
    }

    function modulesTried(p as Dictionary) as Number {
        var n = 0;
        for (var i = 0; i < Models.CAT_COUNT; i++) {
            if (catCount(p, i) > 0) {
                n++;
            }
        }
        return n;
    }

    function unlocked(p as Dictionary, i as Number) as Boolean {
        var b = p.get("b");
        return b != null && (b & (1 << i)) != 0;
    }

    function unlockedCount(p as Dictionary) as Number {
        var n = 0;
        for (var i = 0; i < BADGE_COUNT; i++) {
            if (unlocked(p, i)) {
                n++;
            }
        }
        return n;
    }

    //! The locked badge closest to done (by share), or -1 when all are earned.
    function nextBadge(p as Dictionary) as Number {
        var best = -1;
        var bestShare = -1;
        for (var i = 0; i < BADGE_COUNT; i++) {
            if (unlocked(p, i)) {
                continue;
            }
            var pr = badgeProgress(p, i);
            var share = pr[0] * 1000 / pr[1];
            if (share > bestShare) {
                best = i;
                bestShare = share;
            }
        }
        return best;
    }

    //! Add one saved session. Returns the badges it unlocked (indexes).
    //! Pure on p (no storage), so it can be unit-tested.
    function add(p as Dictionary, record as Dictionary, day as Number) as Array {
        var dur = RecordUtil.getNum(record, Models.K_DUR, 0);
        p.put("sec", RecordUtil.getNum(p, "sec", 0) + dur);
        // streak
        var sd = RecordUtil.getNum(p, "sd", -1);
        var sn = RecordUtil.getNum(p, "sn", 0);
        if (day == sd + 1) {
            sn++;
        } else if (day != sd) {
            sn = 1;
        }
        p.put("sd", day);
        p.put("sn", sn);
        if (sn > RecordUtil.getNum(p, "best", 0)) {
            p.put("best", sn);
        }
        if (RecordUtil.isCompleted(record)) {
            p.put("n", RecordUtil.getNum(p, "n", 0) + 1);
            var c = p.get("c");
            if (!(c instanceof Array)) {
                c = [];
            }
            while (c.size() < Models.CAT_COUNT) {
                c.add(0);
            }
            var cat = RecordUtil.getNum(record, Models.K_CAT, -1);
            if (cat >= 0 && cat < c.size()) {
                c[cat] += 1;
            }
            p.put("c", c);
            var ti = (p.get("td") == day && p.get("ti") instanceof Array) ? p.get("ti") : [];
            var id = record.get(Models.K_ID);
            if (id != null && ti.indexOf(id) < 0) {
                ti.add(id);
            }
            p.put("td", day);
            p.put("ti", ti);
        }
        var fresh = [];
        var bits = RecordUtil.getNum(p, "b", 0);
        for (var i = 0; i < BADGE_COUNT; i++) {
            if ((bits & (1 << i)) == 0) {
                var pr = badgeProgress(p, i);
                if (pr[0] >= pr[1]) {
                    bits |= (1 << i);
                    fresh.add(i);
                }
            }
        }
        p.put("b", bits);
        return fresh;
    }

    //! Record a saved session; returns the name of the first new badge or null.
    function record(record as Dictionary) {
        var p = ProgressStore.load();
        if (p.get("seeded") == null) {
            seed(p);
        }
        var fresh = add(p, record, RecordUtil.dayIndex(RecordUtil.getNum(record, Models.K_START, Time.now().value()),
            System.getClockTime().timeZoneOffset));
        ProgressStore.save(p);
        return (fresh.size() > 0) ? badgeName(fresh[0]) : null;
    }

    //! First use after an update: count the sessions already in the history,
    //! without announcing their badges.
    function seed(p as Dictionary) as Void {
        p.put("seeded", true);
        var h = HistoryRepository.load();
        var tz = System.getClockTime().timeZoneOffset;
        for (var i = 0; i < h.size(); i++) {
            add(p, h[i], RecordUtil.dayIndex(RecordUtil.getNum(h[i], Models.K_START, 0), tz));
        }
    }

    //! The stored totals, seeded from the history on first look.
    function current() as Dictionary {
        var p = ProgressStore.load();
        if (p.get("seeded") == null) {
            seed(p);
            ProgressStore.save(p);
        }
        return p;
    }

    //! [[sessions, minutes] this 7 days, [sessions, minutes] the 7 before, [7 x Boolean days with a session, oldest first]]
    function weeks(history as Array, now as Number, tz as Number) as Array {
        var today = RecordUtil.dayIndex(now, tz);
        var cur = [0, 0];
        var prev = [0, 0];
        var days = [false, false, false, false, false, false, false];
        for (var i = 0; i < history.size(); i++) {
            var s = history[i].get(Models.K_START);
            if (s == null) {
                continue;
            }
            var ago = today - RecordUtil.dayIndex(s, tz);
            var dur = RecordUtil.getNum(history[i], Models.K_DUR, 0);
            if (ago >= 0 && ago < 7) {
                cur[0] += 1;
                cur[1] += dur;
                days[6 - ago] = true;
            } else if (ago >= 7 && ago < 14) {
                prev[0] += 1;
                prev[1] += dur;
            }
        }
        cur[1] = RecordUtil.toMinutes(cur[1]);
        prev[1] = RecordUtil.toMinutes(prev[1]);
        return [cur, prev, days];
    }
}
