import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Yes / No question. The callback runs after this screen has closed.
class ConfirmView extends Screen {
    var _question;
    var _callback;
    var _yes;

    function initialize(question, callback, yesFirst) {
        Screen.initialize();
        _question = question;
        _callback = callback;
        _yes = yesFirst;
    }

    function step(d) {
        _yes = !_yes;
        WatchUi.requestUpdate();
    }

    function pick() {
        var yes = _yes;
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        if (yes) { _callback.invoke(); }
    }

    function box(yes) {
        return [yes ? Ui.s(82) : Ui.s(200), Ui.s(246), Ui.s(108), Ui.s(56)];
    }

    function touch(x, y) {
        for (var i = 0; i < 2; i++) {
            if (Ui.inside(x, y, box(i == 0))) {
                _yes = (i == 0);
                pick();
                return;
            }
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var font = Ui.medium();
        var lh = Ui.s(34);
        var lines = Ui.wrap(dc, _question, font, Ui.s(290));
        Ui.paragraph(dc, Ui.s(160) - ((lines.size() - 1) * lh) / 2, font, _question, Ui.TEXT, lh, Ui.s(290));
        for (var i = 0; i < 2; i++) {
            var b = box(i == 0);
            var on = (_yes == (i == 0));
            Ui.panel(dc, b[0], b[1], b[2], b[3], on);
            Ui.text(dc, b[0] + b[2] / 2, b[1] + b[3] / 2, font, Ui.str(i == 0 ? Rez.Strings.Yes : Rez.Strings.No),
                    on ? Ui.ACCENT : Ui.MUTED, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }
}

// One message; any key or tap closes it.
class NoticeView extends Screen {
    var _text;

    function initialize(text) {
        Screen.initialize();
        _text = text;
    }

    function pick() {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function touch(x, y) {
        pick();
    }

    // The capybara in a small bath
    function host(dc, foot, b) {
        Ui.puddle(dc, foot);
        SpriteRenderer.drawArt(dc, [SpriteData.MAIN, SpriteData.MAIN_W, SpriteData.MAIN_H, SpriteData.MAIN_PAL],
                               Ui.W / 2, foot, b);
        Ui.ripples(dc, foot);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        host(dc, Ui.s(178), Ui.B);
        var y = Ui.paragraph(dc, Ui.s(226), Ui.medium(), _text, Ui.TEXT, Ui.s(32), Ui.s(280));
        Ui.center(dc, y + Ui.s(12), Ui.small(), Ui.str(Rez.Strings.Ok), Ui.ACCENT);
    }
}

// SCR-07: a guestbook milestone or a new onsen rank. The pool goes on afterwards.
class CelebrationView extends NoticeView {
    var _party;

    function initialize(party) {
        NoticeView.initialize("");
        _party = party;
    }

    function onShow() as Void {
        Ui.buzz([[50, 120], [0, 100], [50, 120], [0, 100], [70, 250]]);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var full = (_party[0] == Milestones.BOOK && _party[1] == GuestData.COUNT);
        // Confetti
        var c = [Ui.ACCENT, 0xFF8FB8, 0x8FE4EC, 0x8FE08A];
        for (var i = 0; i < 40; i++) {
            var x = 40 + (i * 219) % 310;
            var yy = 100 + (i * 85) % 100;
            if (i % 5 == 0) { yy = 34 + (i * 7) % 22; }
            if ((x - 195).abs() > 120 && yy < 60) { continue; }
            dc.setColor(c[i % 4], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(Ui.s(x), Ui.s(yy), (1 + i % 2) * Ui.B, (1 + (i / 2) % 2) * Ui.B);
        }
        var title;
        if (_party[0] == Milestones.RANK) {
            title = Lang.format(Ui.str(Rez.Strings.RankUp), [_party[1]]);
        } else if (full) {
            title = Ui.str(Rez.Strings.GrandOnsen);
        } else {
            title = Lang.format(Ui.str(Rez.Strings.BookUp), [_party[1], GuestData.COUNT]);
        }
        Ui.center(dc, Ui.s(78), Ui.large(), title, Ui.ACCENT);
        host(dc, Ui.s(208), Ui.B + 1);
        var text = Ui.str(_party[0] == Milestones.RANK ? Rez.Strings.RankText
                          : (full ? Rez.Strings.GrandText : Rez.Strings.BookText));
        var y = Ui.paragraph(dc, Ui.s(242), Ui.small(), text, Ui.TEXT, Ui.s(24), Ui.s(290));
        Ui.center(dc, y + Ui.s(8), Ui.medium(), "+" + _party[2] + " Yuzu", Ui.ACCENT);
    }
}
