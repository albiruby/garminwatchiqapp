import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// SCR-04: every guest, met or still a silhouette with a hint
class GuestbookView extends ListScreen {
    function initialize() {
        ListScreen.initialize();
    }

    function count() { return GuestData.COUNT; }
    function title() { return Ui.str(Rez.Strings.Guestbook); }

    function subtitle() {
        var st = Onsen.state;
        return Lang.format(Ui.str(Rez.Strings.BookLine), [st.met(), GuestData.COUNT, Milestones.rankOf(st.totalVisits())]);
    }

    function rowName(i) {
        return Onsen.state.visits[i] > 0 ? Ui.str(GuestData.nameRes(i)) : "???";
    }

    function rowNote(i) {
        var n = Onsen.state.visits[i];
        if (n == 0) { return GuestData.hint(i, false); }
        return GuestData.visitText(n);
    }

    function rowNoteColor(i) {
        return Onsen.state.visits[i] > 0 ? Ui.GOOD : Ui.MUTED;
    }

    function rowIcon(dc, i, x, y) {
        var b = 1;
        if (Ui.B == 4) { b = 2; }
        var half = (SpriteData.CELL * b) / 2;
        if (b == 1) {
            // 24 px heads look lost in the row on 360-416 px screens, so draw them at 3/2 size.
            miniGuest(dc, i, x, y);
            return;
        }
        SpriteRenderer.drawGuest(dc, i, x - half, y - half + b, b, Onsen.state.visits[i] > 0 ? -1 : Ui.DIM);
    }

    function miniGuest(dc, i, x, y) {
        dc.setClip(x - 24, y - 26, 48, 50);
        SpriteRenderer.drawGuest(dc, i, x - 24, y - 20, 2, Onsen.state.visits[i] > 0 ? -1 : Ui.DIM);
        dc.clearClip();
    }

    function open(i) {
        Ui.open(new GuestDetailView(i));
    }
}

// One guest; UP/DOWN turns the page.
class GuestDetailView extends Screen {
    var _id;

    function initialize(id) {
        Screen.initialize();
        _id = id;
    }

    function step(d) {
        _id = (_id + d + GuestData.COUNT) % GuestData.COUNT;
        WatchUi.requestUpdate();
    }

    function pick() {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    // Upper half: previous, lower half: next
    function touch(x, y) {
        step(y < Ui.H / 2 ? -1 : 1);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var n = Onsen.state.visits[_id];
        var known = n > 0;
        var b = Ui.B + 1;
        var size = SpriteData.CELL * b;
        Ui.center(dc, Ui.s(62), Ui.medium(), known ? Ui.str(GuestData.nameRes(_id)) : "???", known ? Ui.ACCENT : Ui.MUTED);

        var foot = Ui.s(196);
        Ui.puddle(dc, foot);
        SpriteRenderer.drawGuest(dc, _id, Ui.W / 2 - size / 2, foot - size, b, known ? -1 : 0x3A3430);
        Ui.ripples(dc, foot);

        var lh = Ui.s(24);
        if (known) {
            Ui.paragraph(dc, Ui.s(230), Ui.small(), Ui.str(GuestData.noteRes(_id)), Ui.TEXT, lh, Ui.s(310));
            drawStamps(dc, Ui.s(286), n);
            Ui.center(dc, Ui.s(314), Ui.small(), GuestData.visitText(n), Ui.MUTED);
        } else {
            Ui.center(dc, Ui.s(232), Ui.small(), Ui.str(Rez.Strings.Likes), Ui.MUTED);
            Ui.paragraph(dc, Ui.s(260), Ui.small(), GuestData.hint(_id, true), Ui.TEXT, lh, Ui.s(270));
        }
    }

    // Four stamps: met, familiar, regular, best friend
    function drawStamps(dc, y, visits) {
        var have = Milestones.stamps(visits);
        var gap = Ui.s(34);
        var art = SpriteData.ICON[SpriteData.ICON_STAMP];
        for (var i = 0; i < Config.STAMP_AT.size(); i++) {
            var x = Ui.W / 2 + ((2 * i - 3) * gap) / 2;
            if (i < have) {
                SpriteRenderer.drawIcon(dc, SpriteData.ICON_STAMP, x, y, Ui.B);
            } else {
                dc.setColor(Ui.EDGE, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(2);
                dc.drawRoundedRectangle(x - (art[1] * Ui.B) / 2, y - (art[2] * Ui.B) / 2, 9 * Ui.B, art[2] * Ui.B, Ui.s(5));
                dc.setPenWidth(1);
            }
        }
    }
}
