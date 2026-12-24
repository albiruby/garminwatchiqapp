import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Isi sebuah daftar bergaya pixel.
class ListModel {
    function initialize() {
    }

    function header() as String {
        return "";
    }

    function count() as Number {
        return 0;
    }

    function label(i as Number) as String {
        return "";
    }

    function color(i as Number) as Number {
        return Ui.ACCENT;
    }

    function onPick(i as Number) as Void {
    }

    //! Dipanggil saat pilihan bergeser atau layar ditinggalkan.
    function onMove() as Void {
    }
}

//! Daftar tiga baris: Up/Down atau tap baris atas/bawah menggeser, Select memilih.
class PixelListView extends Screen {
    private const ROW = 62;

    private var _model as ListModel;
    private var _index as Number = 0;

    function initialize(model as ListModel) {
        Screen.initialize();
        _model = model;
    }

    function onUp() as Void {
        move(-1);
    }

    function onDown() as Void {
        move(1);
    }

    private function move(delta as Number) as Void {
        var n = _model.count();
        _index = (_index + delta + n) % n;
        _model.onMove();
        WatchUi.requestUpdate();
    }

    function onEnter() as Void {
        _model.onPick(_index);
        WatchUi.requestUpdate();
    }

    function onTapAt(x as Number, y as Number) as Void {
        if (y < 195 - ROW / 2) {
            onUp();
        } else if (y > 195 + ROW / 2) {
            onDown();
        } else {
            onEnter();
        }
    }

    function onUpdate(dc as Dc) as Void {
        var cx = dc.getWidth() / 2;
        var cy = dc.getHeight() / 2;
        var n = _model.count();
        Ui.clear(dc);
        Ui.text(dc, cx, 58, Ui.small(), _model.header(), Ui.DIM);
        Ui.text(dc, cx, cy - ROW, Ui.small(), _model.label((_index + n - 1) % n), Ui.DIM);
        Ui.text(dc, cx, cy + ROW, Ui.small(), _model.label((_index + 1) % n), Ui.DIM);
        Ui.pill(dc, cx, cy, 340, 56, 0x1F222A);
        var label = _model.label(_index);
        Ui.text(dc, cx, cy, Ui.fit(dc, label, 316), label, _model.color(_index));
        for (var i = 0; i < n; i++) {
            dc.setColor(i == _index ? Ui.ACCENT : 0x3A3F4C, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - n * 8 + i * 16 + 4, 324, 8, 8);
        }
    }
}

//! Menu utama dari SCR-01.
class MenuModel extends ListModel {
    function initialize() {
        ListModel.initialize();
    }

    function header() as String {
        return Ui.str(Rez.Strings.Menu);
    }

    function count() as Number {
        return 4;
    }

    function label(i as Number) as String {
        return Ui.str(([Rez.Strings.Crates, Rez.Strings.Shelf, Rez.Strings.Shop, Rez.Strings.Settings] as Array<ResourceId>)[i]);
    }

    function onPick(i as Number) as Void {
        switch (i) {
            case 0: Nav.replace(new CrateView()); break;
            case 1: Nav.replace(new PixelListView(new CollectionModel(false))); break;
            case 2: Nav.replace(new PixelListView(new CollectionModel(true))); break;
            default: Nav.replace(new PixelListView(new SettingsModel())); break;
        }
    }
}

//! SCR-04 dan SCR-05 tingkat pertama: 6 genre + tab Hewan DJ.
class CollectionModel extends ListModel {
    private var _isShop as Boolean;

    function initialize(isShop as Boolean) {
        ListModel.initialize();
        _isShop = isShop;
    }

    function header() as String {
        var s = Game.s();
        if (_isShop) {
            return Ui.str(Rez.Strings.Shop) + " " + s.vinylCoins;
        }
        return Ui.str(Rez.Strings.Shelf) + " " + s.total() + "/" + Catalog.VINYLS;
    }

    function count() as Number {
        return Catalog.GENRES + 1;
    }

    function label(i as Number) as String {
        var s = Game.s();
        if (i == Catalog.GENRES) {
            return Ui.str(Rez.Strings.DjTab) + " " + BitMask.count([s.ownedDj] as Array<Number>) + "/" + Catalog.GENRES;
        }
        return Ui.str(CatalogApp.genreNameId(i)) + " " + s.genreCount(i) + "/" + Catalog.PER_GENRE;
    }

    function color(i as Number) as Number {
        return i == Catalog.GENRES ? Ui.ACCENT : Catalog.genreColor(i);
    }

    function onPick(i as Number) as Void {
        Nav.replace(new BrowserView(i, _isShop));
    }
}

//! SCR-06.
class SettingsModel extends ListModel {
    private var _confirm as Boolean = false;
    private var _done as Boolean = false;

    function initialize() {
        ListModel.initialize();
    }

    function header() as String {
        return Ui.str(Rez.Strings.Settings);
    }

    function count() as Number {
        return 4;
    }

    function label(i as Number) as String {
        var s = Game.s();
        switch (i) {
            case 0: return Ui.str(Rez.Strings.Haptic) + ": " + Ui.str(s.hapticEnabled ? Rez.Strings.On : Rez.Strings.Off);
            case 1: return Ui.str(Rez.Strings.Speed) + ": " + s.rpmMode;
            case 2: return Ui.str(Rez.Strings.Tonearm) + ": " + Ui.str(([Rez.Strings.ArmSilver, Rez.Strings.ArmGold, Rez.Strings.ArmNeon] as Array<ResourceId>)[s.tonearmStyle]);
            default: return Ui.str(_done ? Rez.Strings.ResetDone : (_confirm ? Rez.Strings.Confirm : Rez.Strings.Reset));
        }
    }

    function color(i as Number) as Number {
        return i == 3 ? 0xFF6B6B : Ui.ACCENT;
    }

    function onPick(i as Number) as Void {
        var s = Game.s();
        switch (i) {
            case 0: s.hapticEnabled = !s.hapticEnabled; break;
            case 1: s.rpmMode = s.rpmMode == 33 ? 45 : 33; break;
            case 2: s.tonearmStyle = (s.tonearmStyle + 1) % 3; break;
            default:
                if (_confirm) {
                    s.reset();
                    _done = true;
                }
                _confirm = !_confirm;
                return;
        }
        s.saveSettings();
    }

    function onMove() as Void {
        _confirm = false;
        _done = false;
    }
}
