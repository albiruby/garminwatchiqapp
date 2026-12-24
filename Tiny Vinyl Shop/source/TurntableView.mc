import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-01: seluruh layar adalah piringan hitam.
class TurntableView extends Screen {
    private const FRAME_MS = 200; // 5 FPS (NFR-001)

    private var _timer as Timer.Timer = new Timer.Timer();
    private var _running as Boolean = false;
    private var _angle as Number = 0;
    private var _frame as Number = 0;
    private var _claimed as Number;
    private var _labelFor as Number = -1;
    private var _djFor as Number = -1;
    private var _label as BitmapType?;
    private var _dj as BitmapType?;
    private var _title as String = "";

    function initialize(claimed as Number) {
        Screen.initialize();
        _claimed = claimed;
    }

    function onShow() as Void {
        syncTimer();
    }

    function onHide() as Void {
        stopTimer();
    }

    private function syncTimer() as Void {
        if (Game.s().isSpinning && !_running) {
            _timer.start(method(:onTick), FRAME_MS, true);
            _running = true;
        } else if (!Game.s().isSpinning) {
            stopTimer();
        }
    }

    private function stopTimer() as Void {
        if (_running) {
            _timer.stop();
            _running = false;
        }
    }

    function onTick() as Void {
        _angle = (_angle + (Game.s().rpmMode == 45 ? 20 : 15)) % 360; // rasio visual 45:33
        _frame++;
        WatchUi.requestUpdate();
    }

    function onUp() as Void {
        _claimed = 0;
        Nav.open(new PixelListView(new MenuModel()));
    }

    //! Ganti cepat ke vinyl berikutnya yang dimiliki.
    function onDown() as Void {
        var s = Game.s();
        var id = s.activeVinylId;
        do {
            id = (id + 1) % Catalog.VINYLS;
        } while (!s.ownsVinyl(id));
        s.activeVinylId = id;
        s.saveTurntable();
        _claimed = 0;
        WatchUi.requestUpdate();
    }

    function onEnter() as Void {
        var s = Game.s();
        s.isSpinning = !s.isSpinning;
        s.saveTurntable();
        _claimed = 0;
        if (s.isSpinning) {
            Ui.haptic([[60, 60], [0, 70], [30, 40], [0, 70], [30, 40]] as Array< Array<Number> >); // klik jarum turun
        }
        syncTimer();
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var s = Game.s();
        var id = s.activeVinylId;
        if (_labelFor != id) { // hanya satu label & satu DJ di memori (NFR-002)
            _label = WatchUi.loadResource(CatalogApp.labelId(id)) as BitmapType;
            _title = Ui.str(Catalog.titleId(id));
            _labelFor = id;
        }
        if (_djFor != s.activeDjId) {
            _dj = WatchUi.loadResource(Catalog.djId(s.activeDjId)) as BitmapType;
            _djFor = s.activeDjId;
        }
        var cx = dc.getWidth() / 2;
        var cy = dc.getHeight() / 2;
        Ui.clear(dc);
        VinylArt.disc(dc, cx, cy, cx, 58, 9, Catalog.discColors(id, s.isColored(id)), Catalog.genreColor(id / Catalog.PER_GENRE), _angle);
        Ui.sprite(dc, cx, cy, _label as BitmapType, 0, 24, 4, Math.toRadians(_angle).toFloat());
        dc.setColor(0xE8ECF4, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, 3);

        var nod = s.isSpinning ? (_frame / 2) % 2 : 0;
        Ui.sprite(dc, 92, 286, _dj as BitmapType, nod * 20, 20, 3, 0.0f);
        Ui.text(dc, cx, 333, Ui.small(), _title, Ui.TEXT);
        var tokens = s.crateTokens.toString();
        if (_claimed > 0) {
            Ui.amount(dc, 184, 36, tokens + " +" + _claimed, true, 0x7CFF9B);
        } else {
            Ui.amount(dc, 184, 36, tokens, true, Ui.TEXT);
        }
        Tonearm.draw(dc, s.isSpinning, s.tonearmStyle);
    }
}
