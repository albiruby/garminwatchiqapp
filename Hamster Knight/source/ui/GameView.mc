import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! Base screen: one animation timer that always stops in onHide() (NFR-003),
//! and the same input verbs for buttons and touch.
class GameView extends WatchUi.View {
    protected var _tick as Number = 0;
    private var _timer as Timer.Timer?;

    function initialize() {
        View.initialize();
    }

    //! Milliseconds per frame; 0 = static screen.
    protected function frameMs() as Number {
        return 200; // 5 FPS
    }

    function onShow() as Void {
        if (_timer == null && frameMs() > 0) {
            var timer = new Timer.Timer();
            timer.start(method(:onFrame), frameMs(), true);
            _timer = timer;
        }
    }

    function onHide() as Void {
        var timer = _timer;
        if (timer != null) {
            timer.stop();
            _timer = null;
        }
    }

    function onFrame() as Void {
        _tick++;
        advance();
        WatchUi.requestUpdate();
    }

    protected function advance() as Void {
    }

    function onSelectKey() as Boolean {
        return false;
    }

    //! direction: 1 = Down / swipe up, -1 = Up / swipe down.
    function onPage(direction as Number) as Boolean {
        return false;
    }

    function onTapAt(x as Number, y as Number) as Boolean {
        return onSelectKey();
    }

    //! Long press on Up.
    function onMenuKey() as Boolean {
        return false;
    }

    function onBackKey() as Boolean {
        return false;
    }

    protected function close() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        return true;
    }

    protected function open(view as GameView) as Boolean {
        WatchUi.pushView(view, new GameDelegate(view), WatchUi.SLIDE_IMMEDIATE);
        return true;
    }
}

class GameDelegate extends WatchUi.BehaviorDelegate {
    private var _view as GameView;

    function initialize(view as GameView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    // onSelect is left alone on purpose: it also fires for taps, without a position.
    function onKey(event as WatchUi.KeyEvent) as Boolean {
        var key = event.getKey();
        if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) {
            return _view.onSelectKey();
        }
        return false;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        var at = event.getCoordinates();
        return _view.onTapAt(at[0], at[1]);
    }

    function onNextPage() as Boolean {
        return _view.onPage(1);
    }

    function onPreviousPage() as Boolean {
        return _view.onPage(-1);
    }

    function onMenu() as Boolean {
        return _view.onMenuKey();
    }

    function onBack() as Boolean {
        return _view.onBackKey();
    }
}
