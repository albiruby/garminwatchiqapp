import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! Base of all full screens: a list of pages, one input contract and one animation timer.
class PagerView extends WatchUi.View {
    protected var _game as Game;
    var index as Number = 0;
    //! Animation ticks since the screen was shown.
    var frame as Number = 0;
    private var _timer as Timer.Timer?;

    function initialize(game as Game) {
        View.initialize();
        _game = game;
    }

    function onLayout(dc as Graphics.Dc) as Void {
        Ui.setup(dc);
    }

    //! NFR-003: no timer outlives the visible screen.
    function onHide() as Void {
        stopAnimation();
    }

    protected function startAnimation() as Void {
        frame = 0;
        if (_timer == null) {
            var t = new Timer.Timer();
            t.start(method(:onTick), 200, true);
            _timer = t;
        }
    }

    protected function stopAnimation() as Void {
        var t = _timer;
        if (t != null) {
            t.stop();
            _timer = null;
        }
    }

    function isAnimating() as Boolean {
        return _timer != null;
    }

    function onTick() as Void {
        frame++;
        onFrame();
        WatchUi.requestUpdate();
    }

    protected function onFrame() as Void {
    }

    function count() as Number {
        return 1;
    }

    function move(step as Number) as Void {
        index = (index + step + count()) % count();
        WatchUi.requestUpdate();
    }

    //! Vertical swipe; the same as one key press unless a screen has larger pages.
    function swipe(step as Number) as Void {
        move(step);
    }

    function activate() as Void {
    }

    function tap(x as Number, y as Number) as Void {
        activate();
    }

    //! Swipe left or long press on UP.
    function secondary() as Void {
    }

    //! Return true to keep the screen open.
    function back() as Boolean {
        return false;
    }

    protected function open(view as PagerView) as Void {
        WatchUi.pushView(view, new PagerDelegate(view), WatchUi.SLIDE_IMMEDIATE);
    }
}

//! Works with buttons and touch. The behaviour callbacks are left unhandled on purpose:
//! a tap also arrives as onSelect, and only the raw events tell a tap from a button.
class PagerDelegate extends WatchUi.BehaviorDelegate {
    private var _view as PagerView;

    function initialize(view as PagerView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onKey(event as WatchUi.KeyEvent) as Boolean {
        var key = event.getKey();
        if (key == WatchUi.KEY_ENTER) {
            _view.activate();
        } else if (key == WatchUi.KEY_UP) {
            _view.move(-1);
        } else if (key == WatchUi.KEY_DOWN) {
            _view.move(1);
        } else {
            return false;
        }
        return true;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        var at = event.getCoordinates();
        _view.tap(at[0], at[1]);
        return true;
    }

    function onSwipe(event as WatchUi.SwipeEvent) as Boolean {
        var direction = event.getDirection();
        if (direction == WatchUi.SWIPE_UP) {
            _view.swipe(1);
        } else if (direction == WatchUi.SWIPE_DOWN) {
            _view.swipe(-1);
        } else if (direction == WatchUi.SWIPE_LEFT) {
            _view.secondary();
        } else {
            return false;
        }
        return true;
    }

    function onMenu() as Boolean {
        _view.secondary();
        return true;
    }

    function onBack() as Boolean {
        return _view.back();
    }
}
