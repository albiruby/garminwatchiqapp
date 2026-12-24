import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-03: piringan keluar dari sampul, lalu status New / Colored / Duplicate.
class RevealView extends Screen {
    private const STEPS = 8;

    private var _result as DigResult;
    private var _art as BitmapType;
    private var _timer as Timer.Timer = new Timer.Timer();
    private var _step as Number = 0;
    private var _choice as Number = 0; // 0 = Spin Now, 1 = Close

    function initialize(result as DigResult) {
        Screen.initialize();
        _result = result;
        _art = WatchUi.loadResource(CatalogApp.labelId(result.vinylId)) as BitmapType;
    }

    function onShow() as Void {
        if (_step < STEPS) {
            _timer.start(method(:onTick), 170, true);
        }
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTick() as Void {
        _step++;
        if (_step >= STEPS) {
            _timer.stop();
            Ui.haptic((_result.isNew ? [[70, 120], [0, 80], [70, 120]] : [[40, 60]]) as Array< Array<Number> >);
        }
        WatchUi.requestUpdate();
    }

    function onUp() as Void {
        _choice = 1 - _choice;
        WatchUi.requestUpdate();
    }

    function onDown() as Void {
        onUp();
    }

    function onTapAt(x as Number, y as Number) as Void {
        if (_step < STEPS) {
            onEnter();
        } else if (y >= 290) {
            _choice = y < 328 ? 0 : 1;
            onEnter();
        }
    }

    function onEnter() as Void {
        if (_step < STEPS) { // lewati animasi
            _step = STEPS - 1;
            onTick();
            return;
        }
        if (_choice == 0) {
            var s = Game.s();
            s.activeVinylId = _result.vinylId;
            s.isSpinning = true;
            s.saveTurntable();
        }
        leave();
    }

    function onBackKey() as Boolean {
        leave();
        return true;
    }

    private function leave() as Void {
        if (_result.completed) {
            Nav.replace(new GoldenView());
        } else {
            Nav.home();
        }
    }

    function onUpdate(dc as Dc) as Void {
        var id = _result.vinylId;
        var genre = id / Catalog.PER_GENRE;
        var color = Catalog.genreColor(genre);
        var done = _step >= STEPS;
        Ui.clear(dc);
        var out = _step * 74 / STEPS;
        VinylArt.disc(dc, 150 + out, 140, 62, 24, 6, Catalog.discColors(id, _result.isColored), color, _step * 30);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(84, 74, 132, 132);
        dc.setColor(0xF5F0E0, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(90, 80, 120, 120);
        Ui.sprite(dc, 150, 140, _art, 0, 24, 4, 0.0f);
        if (!done) {
            return;
        }
        var state = status();
        Ui.text(dc, 195, 44, Ui.fit(dc, state, 170), state, _result.isColored ? Ui.ACCENT : (_result.isNew ? 0x7CFF9B : Ui.DIM));
        Ui.text(dc, 195, 232, Ui.medium(), Ui.str(Catalog.titleId(id)), Ui.TEXT);
        if (_result.coins > 0) {
            Ui.amount(dc, 195, 268, "+" + _result.coins, false, Ui.ACCENT);
        } else {
            Ui.text(dc, 195, 268, Ui.small(), detail(id, genre), color);
        }
        button(dc, 308, Rez.Strings.SpinNow, _choice == 0);
        button(dc, 346, Rez.Strings.Close, _choice == 1);
    }

    //! Baris bawah judul: "Lo-Fi #07" atau DJ yang baru bergabung.
    private function detail(id as Number, genre as Number) as String {
        if (_result.unlockedDj >= 0) {
            return Ui.str(CatalogApp.djNameId(_result.unlockedDj)) + " " + Ui.str(Rez.Strings.Joined);
        }
        return Ui.str(CatalogApp.genreNameId(genre)) + " #0" + (id % Catalog.PER_GENRE + 1);
    }

    private function status() as String {
        if (_result.coins > 0) {
            return Ui.str(Rez.Strings.Duplicate);
        }
        return Ui.str(_result.isColored ? Rez.Strings.ColoredVinyl : Rez.Strings.NewVinyl);
    }

    private function button(dc as Dc, y as Number, text as ResourceId, selected as Boolean) as Void {
        if (selected) {
            Ui.pill(dc, 195, y, 170, 36, Ui.ACCENT);
        }
        Ui.text(dc, 195, y, Ui.small(), Ui.str(text), selected ? 0x0B0B0E : Ui.DIM);
    }
}

//! Perayaan Golden Record saat koleksi 48/48 lengkap.
class GoldenView extends Screen {
    private var _timer as Timer.Timer = new Timer.Timer();
    private var _angle as Number = 0;

    function initialize() {
        Screen.initialize();
    }

    function onShow() as Void {
        _timer.start(method(:onTick), 200, true);
        Ui.haptic([[100, 150], [0, 100], [100, 150], [0, 100], [100, 300]] as Array< Array<Number> >);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTick() as Void {
        _angle = (_angle + 15) % 360;
        WatchUi.requestUpdate();
    }

    function onEnter() as Void {
        Nav.home();
    }

    function onUpdate(dc as Dc) as Void {
        var cx = dc.getWidth() / 2;
        Ui.clear(dc);
        VinylArt.disc(dc, cx, 132, 100, 40, 8, [0xC8962A, 0x8A6214, 0xFFF3B8] as Array<Number>, 0xFFF3B8, _angle);
        dc.setColor(0x8A6214, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, 132, 5);
        Ui.text(dc, cx, 262, Ui.medium(), Ui.str(Rez.Strings.Golden1), Ui.ACCENT);
        Ui.text(dc, cx, 298, Ui.medium(), Ui.str(Rez.Strings.Golden2), Ui.ACCENT);
        Ui.text(dc, cx, 336, Ui.small(), Ui.str(Rez.Strings.Golden3), Ui.TEXT);
    }
}
