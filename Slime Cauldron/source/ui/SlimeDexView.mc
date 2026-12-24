import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-04: 12 Album Elemen.
class SlimeDexView extends Screen {
    private var _album as Number = 0;
    private var _counts as Array<Number>;

    function initialize() {
        Screen.initialize();
        var words = StorageManager.state().slimeBitmask;
        _counts = [] as Array<Number>;
        for (var e = 0; e < SlimeCodec.ELEMENTS; e++) {
            _counts.add(BitmaskStore.countRange(words, e * SlimeCodec.PER_ALBUM, (e + 1) * SlimeCodec.PER_ALBUM));
        }
    }

    function draw(dc as Dc) as Void {
        Ui.backdrop(dc);
        Ui.fit(dc, Ui.px(60), Ui.MUTED, StorageManager.state().totalDiscoveredCount + "/" + SlimeCodec.TOTAL, false);
        for (var o = -1; o <= 1; o++) {
            var e = Ui.wrap(_album + o, SlimeCodec.ELEMENTS);
            var value = _counts[e] + "/" + SlimeCodec.PER_ALBUM;
            if (o != 0) {
                Ui.row(dc, o, Names.item(0, e), value);
                continue;
            }
            var width = Ui.room(Ui.cx, Ui.px(36));
            var left = Ui.cx - width / 2;
            Ui.panel(dc, Ui.cx, Ui.cx, width, Ui.px(72), Ui.PANEL_ON);
            var k = Ui.scale(64);
            SlimeRenderer.drawBody(dc, e, 0, left + Ui.px(52) - 16 * k, Ui.cx - 23 * k, k);
            var x = Ui.cx + Ui.px(42);
            Ui.fitIn(dc, x, Ui.cx - Ui.px(18), Ui.px(190), Ui.WHITE, Names.item(0, e), false);
            Ui.text(dc, x, Ui.cx + Ui.px(10), Ui.micro, Ui.GOLD, value);
            var bar = Ui.px(150);
            dc.setColor(Ui.SHADOW, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x - bar / 2, Ui.cx + Ui.px(22), bar, Ui.px(6));
            dc.setColor(Ui.GOLD, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x - bar / 2, Ui.cx + Ui.px(22), bar * _counts[e] / SlimeCodec.PER_ALBUM, Ui.px(6));
        }
    }

    function move(step as Number) as Void {
        _album = Ui.wrap(_album + step, SlimeCodec.ELEMENTS);
    }

    function select() as Void {
        Nav.open(new AlbumView(_album));
    }

    function tap(x as Number, y as Number) as Void {
        if ((y - Ui.cx).abs() <= Ui.px(36)) {
            select();
        } else {
            move(y < Ui.cx ? -1 : 1);
        }
    }
}

//! SCR-04: isi satu album. Satu halaman = satu resep dengan 4 ekspresinya, digambar hanya saat tampil.
class AlbumView extends Screen {
    private const GRID_Y = 203; // tengah kisi 2x2
    private const FILTER_Y = 326;

    private var _album as Number;
    private var _filter as Number = 0;  // 0 semua, 1 ditemukan, 2 Shiny
    private var _pages as Array<Number>; // slimeId ekspresi pertama tiap resep
    private var _page as Number = 0;
    private var _cell as Number = -1;   // -1 = pindah halaman, 0..3 = pilih slime

    function initialize(album as Number) {
        Screen.initialize();
        _album = album;
        _pages = [] as Array<Number>;
        collect();
    }

    private function shown(id as Number) as Boolean {
        var s = StorageManager.state();
        return _filter == 2 ? s.ownsShiny(id) : s.owns(id);
    }

    private function collect() as Void {
        _pages = [] as Array<Number>;
        _page = 0;
        _cell = -1;
        var first = _album * SlimeCodec.PER_ALBUM;
        for (var id = first; id < first + SlimeCodec.PER_ALBUM; id += SlimeCodec.EXPRESSIONS) {
            if (_filter == 0 || shown(id) || shown(id + 1) || shown(id + 2) || shown(id + 3)) {
                _pages.add(id);
            }
        }
    }

    function draw(dc as Dc) as Void {
        Ui.backdrop(dc);
        drawFilter(dc);
        if (_pages.size() == 0) {
            Ui.fit(dc, Ui.px(84), Ui.WHITE, Names.item(0, _album), false);
            Ui.fit(dc, Ui.cx, Ui.MUTED, Names.get(Rez.Strings.NothingHere), false);
            return;
        }
        var base = _pages[_page];
        Ui.text(dc, Ui.cx, Ui.px(54), Ui.micro, Ui.WHITE, Names.item(0, _album));
        Ui.text(dc, Ui.cx, Ui.px(74), Ui.micro, Ui.WHITE, Names.item(1, SlimeCodec.shapeOf(base)));
        Ui.text(dc, Ui.cx, Ui.px(94), Ui.micro, Ui.GOLD, Names.topping(base));
        var k = Ui.px(96) / SlimeRenderer.SIZE;
        var size = SlimeRenderer.SIZE * k;
        for (var i = 0; i < 4; i++) {
            var x = cellX(i);
            var y = cellY(i);
            var id = base + i;
            if (i == _cell) {
                Ui.panel(dc, x, y, Ui.px(92), Ui.px(92), Ui.PANEL_ON);
            }
            var top = y + Ui.px(42) - size;
            if (shown(id)) {
                SlimeRenderer.draw(dc, id, StorageManager.state().ownsShiny(id), 0, x - size / 2, top, k);
            } else {
                SlimeRenderer.drawSilhouette(dc, id, x - size / 2, top, k, i == _cell ? Ui.PANEL : Ui.SHADOW);
                Ui.text(dc, x, y + Ui.px(20), Ui.body, Ui.MUTED, "?");
            }
        }
        Ui.text(dc, Ui.cx, Ui.px(307), Ui.micro, Ui.MUTED, (_page + 1) + "/" + _pages.size());
    }

    private function drawFilter(dc as Dc) as Void {
        var label = Names.get(_filter == 0 ? Rez.Strings.FilterAll : _filter == 1 ? Rez.Strings.FilterFound : Rez.Strings.FilterShiny);
        var y = Ui.px(FILTER_Y);
        var half = dc.getTextWidthInPixels(label, Ui.micro as FontResource) / 2;
        Ui.text(dc, Ui.cx + Ui.px(9), y, Ui.micro, Ui.GOLD, label);
        dc.setColor(Ui.GOLD, Graphics.COLOR_TRANSPARENT);
        for (var i = -1; i <= 1; i++) { // ikon menu: tahan UP atau ketuk untuk ganti filter
            dc.fillRectangle(Ui.cx - half - Ui.px(12), y + i * Ui.px(5) - 1, Ui.px(12), 2);
        }
    }

    private function cellX(i as Number) as Number {
        return Ui.cx + (i % 2 * 2 - 1) * Ui.px(48);
    }

    private function cellY(i as Number) as Number {
        return Ui.px(GRID_Y) + (i / 2 * 2 - 1) * Ui.px(47);
    }

    function move(step as Number) as Void {
        var n = _pages.size();
        if (n == 0) {
            return;
        }
        if (_cell < 0) {
            _page = Ui.wrap(_page + step, n);
            return;
        }
        _cell += step;
        if (_cell < 0 || _cell > 3) {
            _page = Ui.wrap(_page + step, n);
            _cell = step > 0 ? 0 : 3;
        }
    }

    function select() as Void {
        if (_pages.size() == 0) {
            return;
        }
        if (_cell < 0) {
            _cell = 0;
        } else {
            openCell(_cell);
        }
    }

    private function openCell(i as Number) as Void {
        var id = _pages[_page] + i;
        if (StorageManager.state().owns(id)) {
            Nav.open(new SlimeDetailView(id));
        }
    }

    function back() as Boolean {
        if (_cell < 0) {
            return Screen.back();
        }
        _cell = -1;
        return true;
    }

    function menu() as Boolean {
        _filter = (_filter + 1) % 3;
        collect();
        return true;
    }

    function tap(x as Number, y as Number) as Void {
        if (y > Ui.px(FILTER_Y - 28)) {
            menu();
            return;
        }
        for (var i = 0; i < 4 && _pages.size() > 0; i++) {
            if ((x - cellX(i)).abs() <= Ui.px(46) && (y - cellY(i)).abs() <= Ui.px(46)) {
                _cell = i;
                openCell(i);
            }
        }
    }
}

//! Detail satu slime: Pin as Buddy dan favorit Showcase.
class SlimeDetailView extends Screen {
    private const BUTTON_Y = 290;

    private var _id as Number;
    private var _action as Number = 0;
    private var _full as Boolean = false;

    function initialize(id as Number) {
        Screen.initialize();
        _id = id;
    }

    function draw(dc as Dc) as Void {
        var s = StorageManager.state();
        Ui.backdrop(dc);
        Ui.card(dc, _id);
        Ui.button(dc, Ui.px(BUTTON_Y), Names.get(label(s)), _action == 0 && s.buddySlimeId == _id ? Ui.PANEL : Ui.PANEL_ON, true);
    }

    private function label(s as GameState) as ResourceId {
        if (_action == 0) {
            return s.buddySlimeId == _id ? Rez.Strings.IsBuddy : Rez.Strings.PinBuddy;
        }
        if (_full) {
            return Rez.Strings.ShelfFull;
        }
        return s.showcaseIds.indexOf(_id) >= 0 ? Rez.Strings.DropFavorite : Rez.Strings.AddFavorite;
    }

    function move(step as Number) as Void {
        _action = 1 - _action;
        _full = false;
    }

    function select() as Void {
        var s = StorageManager.state();
        if (_action == 0) {
            StorageManager.pinBuddy(s, _id);
        } else {
            _full = !StorageManager.toggleShowcase(s, _id);
        }
    }

    function tap(x as Number, y as Number) as Void {
        var hit = Ui.hit(x, y, Ui.px(BUTTON_Y));
        if (hit == 0) {
            select();
        } else if (hit != null) {
            move(hit);
        }
    }
}
