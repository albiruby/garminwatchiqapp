import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-02: memilih satu dari enam kotak genre.
class CrateView extends Screen {
    private var _genre as Number;

    function initialize() {
        Screen.initialize();
        _genre = Game.s().activeVinylId / Catalog.PER_GENRE;
    }

    function onUp() as Void {
        _genre = (_genre + Catalog.GENRES - 1) % Catalog.GENRES;
        WatchUi.requestUpdate();
    }

    function onDown() as Void {
        _genre = (_genre + 1) % Catalog.GENRES;
        WatchUi.requestUpdate();
    }

    function onEnter() as Void {
        var result = CrateEngine.dig(Game.s(), _genre);
        if (result != null) {
            Nav.replace(new RevealView(result));
        }
    }

    function onUpdate(dc as Dc) as Void {
        var s = Game.s();
        var cx = dc.getWidth() / 2;
        var color = Catalog.genreColor(_genre);
        Ui.clear(dc);
        Ui.amount(dc, cx, 36, s.crateTokens.toString(), true, Ui.TEXT);
        drawCrate(dc, cx, 150, color);
        Ui.text(dc, cx, 250, Ui.medium(), Ui.str(CatalogApp.genreNameId(_genre)), color);
        Ui.text(dc, cx, 286, Ui.small(), s.genreCount(_genre) + "/" + Catalog.PER_GENRE, Ui.DIM);
        if (s.crateTokens > 0) {
            Ui.pill(dc, cx, 330, 130, 40, color);
            Ui.text(dc, cx, 330, Ui.small(), Ui.str(Rez.Strings.Dig), 0x0B0B0E);
        } else {
            Ui.text(dc, cx, 330, Ui.small(), Ui.str(Rez.Strings.NoToken), Ui.DIM);
        }
    }

    //! Peti kayu dengan deretan sampul, pada grid 6 px.
    private function drawCrate(dc as Dc, cx as Number, cy as Number, color as Number) as Void {
        var sleeves = [color, 0xE8ECF4, 0x3A3F4C, color, 0xFFD84A, 0x5C667C] as Array<Number>;
        for (var i = 0; i < 6; i++) {
            dc.setColor(sleeves[i], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 72 + i * 24, cy - 66 + (i * 5 % 3) * 6, 22, 90);
            dc.setColor(0x0B0B0E, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 66 + i * 24, cy - 54 + (i * 5 % 3) * 6, 10, 10);
        }
        dc.setColor(0x6B3F1E, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - 90, cy - 24, 180, 90);
        dc.setColor(0xB07A48, Graphics.COLOR_TRANSPARENT);
        for (var p = 0; p < 3; p++) {
            dc.fillRectangle(cx - 90, cy - 24 + p * 30, 180, 24);
        }
        dc.setColor(0x8A5A34, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - 90, cy - 24, 12, 90);
        dc.fillRectangle(cx + 78, cy - 24, 12, 90);
        dc.setColor(0x2E1C10, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(cx - 24, cy - 16, 48, 12, 6);
    }
}
