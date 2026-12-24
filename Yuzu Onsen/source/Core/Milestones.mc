import Toybox.Lang;

// Long-term goals that keep the pool going without content updates: familiarity stamps
// per guest, guestbook milestones, and an onsen rank with no upper limit.
module Milestones {
    const RANK = 0;
    const BOOK = 1;

    // 0 not met, 1 new, 2 familiar, 3 regular, 4 best friend
    function stamps(visits) {
        var n = 0;
        for (var i = 0; i < Config.STAMP_AT.size(); i++) {
            if (visits >= Config.STAMP_AT[i]) { n = i + 1; }
        }
        return n;
    }

    function rankAt(rank) {
        return Config.RANK_STEP * rank * (rank + 1);
    }

    function rankOf(totalVisits) {
        var r = 0;
        while (rankAt(r + 1) <= totalVisits) { r++; }
        return r;
    }

    function rankYuzu(rank) {
        var y = 10 + rank * 5;
        return (y > Config.RANK_YUZU_MAX) ? Config.RANK_YUZU_MAX : y;
    }

    // Counts one visit. Returns [guest id, met for the first time, new stamp count or 0, yuzu].
    function visit(st, id) {
        var before = stamps(st.visits[id]);
        st.visits[id] = st.visits[id] + 1;
        var after = stamps(st.visits[id]);
        var yuzu = 0;
        if (after > before) {
            yuzu = Config.STAMP_YUZU[after - 1];
            st.addYuzu(yuzu);
        }
        return [id, before == 0, (after > before && after > 1) ? after : 0, yuzu];
    }

    // Pays every rank and guestbook milestone reached and queues its celebration.
    function settle(st) {
        var met = st.met();
        while (st.bookPaid < Config.BOOK_AT.size() && met >= Config.BOOK_AT[st.bookPaid]) {
            var b = Config.BOOK_YUZU[st.bookPaid];
            st.addYuzu(b);
            st.parties.add([BOOK, Config.BOOK_AT[st.bookPaid], b]);
            st.bookPaid += 1;
        }
        var rank = rankOf(st.totalVisits());
        while (st.rankPaid < rank) {
            st.rankPaid += 1;
            var y = rankYuzu(st.rankPaid);
            st.addYuzu(y);
            st.parties.add([RANK, st.rankPaid, y]);
        }
    }
}
