import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-06: halaman 0 = 6 Rank Milestone, halaman berikutnya = favorit (maks 10).
class ShowcaseView extends Screen {
    private const BUTTON_Y = 290;

    private var _page as Number = 0;

    function initialize() {
        Screen.initialize();
    }

    private function pages() as Number {
        var n = StorageManager.state().showcaseIds.size();
        return 1 + (n > 0 ? n : 1);
    }

    function draw(dc as Dc) as Void {
        var s = StorageManager.state();
        Ui.backdrop(dc);
        if (_page >= pages()) {
            _page = pages() - 1; // favorit terakhir baru saja dilepas
        }
        if (_page == 0) {
            drawRanks(dc, s);
        } else if (s.showcaseIds.size() == 0) {
            Ui.fit(dc, Ui.px(94), Ui.WHITE, Names.get(Rez.Strings.Ac3), false);
            Ui.fit(dc, Ui.cx, Ui.MUTED, Names.get(Rez.Strings.NoFavorite), false);
        } else {
            drawFavorite(dc, s);
        }
    }

    private function drawRanks(dc as Dc, s as GameState) as Void {
        var found = s.totalDiscoveredCount;
        var have = Ranks.reached(found);
        Ui.fit(dc, Ui.px(62), Ui.WHITE, Names.get(Rez.Strings.Ranks), false);
        var font = Ui.micro as FontResource;
        for (var i = 0; i < Ranks.GOALS.size(); i++) {
            var y = Ui.px(96 + i * 30);
            var color = i <= have ? Ui.WHITE : i == have + 1 ? Ui.GOLD : Ui.MUTED;
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.drawText(Ui.cx - Ui.px(50), y, font, Names.get(Names.RANKS[i] as ResourceId),
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            if (i <= have) {
                SlimeRenderer.drawIcon(dc, 4, Ui.cx - Ui.px(76), y, 2);
            } else {
                dc.drawText(Ui.cx - Ui.px(60), y, font, (Ranks.GOALS[i] as Number).toString(),
                    Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }
        var next = have + 1 < Ranks.GOALS.size() ? (Ranks.GOALS[have + 1] as Number) : SlimeCodec.TOTAL;
        var bar = Ui.px(180);
        dc.setColor(Ui.SHADOW, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(Ui.cx - bar / 2, Ui.px(282), bar, Ui.px(8));
        dc.setColor(Ui.GOLD, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(Ui.cx - bar / 2, Ui.px(282), bar * found / next, Ui.px(8));
        Ui.fit(dc, Ui.px(308), Ui.GOLD, found + "/" + next, false);
    }

    private function drawFavorite(dc as Dc, s as GameState) as Void {
        var id = s.showcaseIds[_page - 1];
        var buddy = id == s.buddySlimeId;
        Ui.card(dc, id);
        Ui.text(dc, Ui.cx, Ui.px(322), Ui.micro, Ui.MUTED, _page + "/" + s.showcaseIds.size());
        Ui.button(dc, Ui.px(BUTTON_Y), Names.get(buddy ? Rez.Strings.IsBuddy : Rez.Strings.PinBuddy), buddy ? Ui.PANEL : Ui.PANEL_ON, false);
    }

    function move(step as Number) as Void {
        _page = Ui.wrap(_page + step, pages());
    }

    //! Jadikan Buddy; bila sudah Buddy, buka detail untuk mengatur favorit.
    function select() as Void {
        var s = StorageManager.state();
        if (_page == 0 || s.showcaseIds.size() == 0) {
            return;
        }
        var id = s.showcaseIds[_page - 1];
        if (id == s.buddySlimeId) {
            Nav.open(new SlimeDetailView(id));
        } else {
            StorageManager.pinBuddy(s, id);
        }
    }

    function tap(x as Number, y as Number) as Void {
        var s = StorageManager.state();
        if (_page > 0 && s.showcaseIds.size() > 0 && (x - Ui.cx).abs() < Ui.px(90)) {
            if ((y - Ui.px(BUTTON_Y)).abs() <= Ui.px(30)) {
                select();
            } else {
                Nav.open(new SlimeDetailView(s.showcaseIds[_page - 1]));
            }
        } else {
            move(x < Ui.cx ? -1 : 1);
        }
    }
}
