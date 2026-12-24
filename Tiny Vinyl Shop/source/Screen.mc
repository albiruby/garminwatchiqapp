import Toybox.Lang;
import Toybox.WatchUi;

//! Dasar semua layar SCR-01 s.d. SCR-06: input tombol dan sentuh yang seragam.
class Screen extends WatchUi.View {
    function initialize() {
        View.initialize();
    }

    function onUp() as Void {
    }

    function onDown() as Void {
    }

    function onEnter() as Void {
    }

    //! Tap dianggap sama dengan Select kecuali layar menimpanya.
    function onTapAt(x as Number, y as Number) as Void {
        onEnter();
    }

    //! true bila layar menangani Back sendiri; false = kembali satu tingkat.
    function onBackKey() as Boolean {
        return false;
    }
}

class ScreenDelegate extends WatchUi.BehaviorDelegate {
    private var _screen as Screen;

    function initialize(screen as Screen) {
        BehaviorDelegate.initialize();
        _screen = screen;
    }

    function onPreviousPage() as Boolean {
        _screen.onUp();
        return true;
    }

    function onNextPage() as Boolean {
        _screen.onDown();
        return true;
    }

    function onKey(event as WatchUi.KeyEvent) as Boolean {
        var key = event.getKey();
        if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) {
            _screen.onEnter();
            return true;
        }
        return false;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        var at = event.getCoordinates();
        _screen.onTapAt(at[0], at[1]);
        return true;
    }

    function onBack() as Boolean {
        return _screen.onBackKey();
    }
}

//! Kedalaman tumpukan view selalu maksimal dua: SCR-01 dan satu layar di atasnya.
module Nav {
    function open(screen as Screen) as Void {
        WatchUi.pushView(screen, new ScreenDelegate(screen), WatchUi.SLIDE_LEFT);
    }

    function replace(screen as Screen) as Void {
        WatchUi.switchToView(screen, new ScreenDelegate(screen), WatchUi.SLIDE_LEFT);
    }

    function home() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
