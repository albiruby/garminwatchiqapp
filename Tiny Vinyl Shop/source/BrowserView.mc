import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-04 / SCR-05 tingkat kedua: menelusuri satu genre (0-5) atau Hewan DJ (6).
class BrowserView extends Screen {
    private var _tab as Number;
    private var _isShop as Boolean;
    private var _items as Array<Number> = [] as Array<Number>;
    private var _index as Number = 0;
    private var _confirm as Boolean = false;
    private var _notice as ResourceId?;
    private var _art as BitmapType?; // hanya satu bitmap termuat (NFR-002)
    private var _artFor as Number = -1;

    function initialize(tab as Number, isShop as Boolean) {
        Screen.initialize();
        _tab = tab;
        _isShop = isShop;
        fill();
        var active = _items.indexOf(isDj() ? Game.s().activeDjId : Game.s().activeVinylId);
        if (active > 0) {
            _index = active;
        }
    }

    private function isDj() as Boolean {
        return _tab == Catalog.GENRES;
    }

    //! Shelf menampilkan semua slot; Shop hanya yang belum dimiliki.
    private function fill() as Void {
        _items = [] as Array<Number>;
        var n = isDj() ? Catalog.GENRES : Catalog.PER_GENRE;
        for (var i = 0; i < n; i++) {
            var id = isDj() ? i : _tab * Catalog.PER_GENRE + i;
            if (!_isShop || !owns(id)) {
                _items.add(id);
            }
        }
        if (_index >= _items.size()) {
            _index = 0;
        }
    }

    private function owns(id as Number) as Boolean {
        return isDj() ? Game.s().ownsDj(id) : Game.s().ownsVinyl(id);
    }

    function onUp() as Void {
        move(-1);
    }

    function onDown() as Void {
        move(1);
    }

    private function move(delta as Number) as Void {
        var n = _items.size();
        if (n > 0) {
            _index = (_index + delta + n) % n;
        }
        _confirm = false;
        _notice = null;
        WatchUi.requestUpdate();
    }

    function onEnter() as Void {
        if (_items.size() == 0) {
            return;
        }
        var id = _items[_index];
        if (_isShop) {
            buy(id);
        } else if (owns(id)) {
            use(id);
        }
        WatchUi.requestUpdate();
    }

    private function use(id as Number) as Void {
        var s = Game.s();
        if (isDj()) {
            s.activeDjId = id;
        } else {
            s.activeVinylId = id;
            s.isSpinning = true;
        }
        s.saveTurntable();
        Nav.home();
    }

    private function buy(id as Number) as Void {
        var s = Game.s();
        if (s.vinylCoins < price()) {
            _notice = Rez.Strings.NotEnough;
            return;
        }
        if (!_confirm) {
            _confirm = true;
            return;
        }
        _confirm = false;
        if (isDj()) {
            CrateEngine.buyDj(s, id);
        } else {
            var result = CrateEngine.buyVinyl(s, id);
            if (result != null && result.completed) {
                Nav.replace(new GoldenView());
                return;
            }
        }
        Ui.haptic([[50, 80]] as Array< Array<Number> >);
        _notice = Rez.Strings.Bought;
        fill();
    }

    private function price() as Number {
        return isDj() ? CrateEngine.PRICE_DJ : CrateEngine.PRICE_VINYL;
    }

    function onBackKey() as Boolean {
        Nav.replace(new PixelListView(new CollectionModel(_isShop)));
        return true;
    }

    function onUpdate(dc as Dc) as Void {
        var s = Game.s();
        var cx = dc.getWidth() / 2;
        Ui.clear(dc);
        if (_isShop) {
            Ui.amount(dc, cx, 40, s.vinylCoins.toString(), false, Ui.TEXT);
        } else {
            Ui.text(dc, cx, 40, Ui.small(), Ui.str(isDj() ? Rez.Strings.DjTab : CatalogApp.genreNameId(_tab)), Ui.DIM);
        }
        if (_items.size() == 0) {
            Ui.text(dc, cx, 180, Ui.medium(), Ui.str(_notice == null ? Rez.Strings.SoldOut : _notice as ResourceId), Ui.ACCENT);
            return;
        }
        var id = _items[_index];
        var owned = owns(id);
        var visible = owned || _isShop;
        drawArt(dc, cx, 148, id, visible);
        var name = isDj() ? CatalogApp.djNameId(id) : Catalog.titleId(id);
        Ui.text(dc, cx, 262, Ui.medium(), visible ? Ui.str(name) : "???", visible ? Ui.TEXT : Ui.DIM);
        drawStatus(dc, cx, 302, id, owned);
        for (var i = 0; i < _items.size(); i++) {
            var color = owns(_items[i]) ? 0x6E7686 : 0x2E323D;
            dc.setColor(i == _index ? Ui.ACCENT : color, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - _items.size() * 8 + i * 16 + 4, 338, 8, 8);
        }
    }

    private function drawArt(dc as Dc, cx as Number, cy as Number, id as Number, visible as Boolean) as Void {
        if (_artFor != id) {
            _art = null;
            _art = WatchUi.loadResource(isDj() ? Catalog.djId(id) : CatalogApp.labelId(id)) as BitmapType;
            _artFor = id;
        }
        if (isDj()) {
            if (visible) {
                Ui.sprite(dc, cx, cy, _art as BitmapType, 0, 20, 8, 0.0f);
            } else {
                Ui.text(dc, cx, cy, Ui.medium(), "?", Ui.DIM);
            }
            return;
        }
        var colors = Catalog.discColors(id, Game.s().isColored(id));
        VinylArt.disc(dc, cx, cy, 90, 50, 8, colors, visible ? Catalog.genreColor(_tab) : 0x1F222A, 0);
        if (visible) {
            Ui.sprite(dc, cx, cy, _art as BitmapType, 0, 24, 4, 0.0f);
        } else {
            Ui.text(dc, cx, cy, Ui.medium(), "?", Ui.DIM);
        }
    }

    private function drawStatus(dc as Dc, cx as Number, y as Number, id as Number, owned as Boolean) as Void {
        if (_isShop) {
            if (_notice != null) {
                Ui.text(dc, cx, y, Ui.small(), Ui.str(_notice as ResourceId), Ui.ACCENT);
            } else if (_confirm) {
                Ui.text(dc, cx, y, Ui.small(), Ui.str(Rez.Strings.Confirm), 0x7CFF9B);
            } else {
                Ui.amount(dc, cx, y, price().toString(), false, Game.s().vinylCoins >= price() ? Ui.TEXT : 0xFF6B6B);
            }
            return;
        }
        var active = id == (isDj() ? Game.s().activeDjId : Game.s().activeVinylId);
        Ui.text(dc, cx, y, Ui.small(), Ui.str(!owned ? Rez.Strings.Locked : (active ? Rez.Strings.Active : Rez.Strings.Use)), active ? 0x7CFF9B : Ui.DIM);
    }
}
