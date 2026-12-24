import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! Dasar semua layar. Masukan tombol dan sentuh sudah disatukan oleh ScreenDelegate.
class Screen extends WatchUi.View {
    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        Ui.setup(dc);
        draw(dc);
    }

    function draw(dc as Dc) as Void {
    }

    //! UP/DOWN atau swipe: -1 sebelumnya, 1 berikutnya.
    function move(step as Number) as Void {
    }

    //! SELECT/START.
    function select() as Void {
    }

    function tap(x as Number, y as Number) as Void {
    }

    //! BACK atau swipe kanan. false = serahkan ke sistem (keluar app).
    function back() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    //! Tahan UP.
    function menu() as Boolean {
        return false;
    }
}

//! Layar beranimasi 5 FPS. Timer hanya hidup selama layar terlihat (NFR-003).
class AnimatedScreen extends Screen {
    protected var _frame as Number = 0;
    private var _timer as Timer.Timer?;

    function initialize() {
        Screen.initialize();
    }

    function onShow() as Void {
        var t = _timer;
        if (t == null) {
            t = new Timer.Timer();
            _timer = t;
        }
        t.start(method(:onTick), 200, true);
    }

    function onHide() as Void {
        var t = _timer;
        if (t != null) {
            t.stop();
            _timer = null;
        }
    }

    function onTick() as Void {
        _frame += 1;
        tick();
        WatchUi.requestUpdate();
    }

    function tick() as Void {
    }
}

class ScreenDelegate extends WatchUi.BehaviorDelegate {
    private var _screen as Screen;

    function initialize(screen as Screen) {
        BehaviorDelegate.initialize();
        _screen = screen;
    }

    function onNextPage() as Boolean {
        _screen.move(1);
        WatchUi.requestUpdate();
        return true;
    }

    function onPreviousPage() as Boolean {
        _screen.move(-1);
        WatchUi.requestUpdate();
        return true;
    }

    // onSelect sengaja tidak dipakai: pada jam sentuh ia juga dipicu ketukan dan menelan koordinatnya
    function onKey(evt as KeyEvent) as Boolean {
        if (evt.getKey() != WatchUi.KEY_ENTER) {
            return false;
        }
        _screen.select();
        WatchUi.requestUpdate();
        return true;
    }

    function onTap(evt as ClickEvent) as Boolean {
        var at = evt.getCoordinates();
        _screen.tap(at[0], at[1]);
        WatchUi.requestUpdate();
        return true;
    }

    function onBack() as Boolean {
        var handled = _screen.back();
        WatchUi.requestUpdate();
        return handled;
    }

    function onMenu() as Boolean {
        var handled = _screen.menu();
        WatchUi.requestUpdate();
        return handled;
    }
}

module Nav {
    function open(screen as Screen) as Void {
        WatchUi.pushView(screen, new ScreenDelegate(screen), WatchUi.SLIDE_LEFT);
    }

    function replace(screen as Screen) as Void {
        WatchUi.switchToView(screen, new ScreenDelegate(screen), WatchUi.SLIDE_IMMEDIATE);
    }
}
