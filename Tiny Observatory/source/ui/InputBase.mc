import Toybox.Lang;
import Toybox.WatchUi;

//! One vocabulary for buttons and touch: step, side swipe, pick, touch.
//! Behaviors are left unhandled on purpose, so the raw key, tap or swipe arrives here.
class InputBase extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onStep(step as Number) as Boolean {
        return false;
    }

    //! +1 = swipe left (next). Unhandled right swipes go back, as everywhere on the watch.
    function onSideSwipe(step as Number) as Boolean {
        return false;
    }

    function onPick() as Boolean {
        return false;
    }

    function onTouch(x as Number, y as Number) as Boolean {
        return onPick();
    }

    function onKey(event as KeyEvent) as Boolean {
        switch (event.getKey()) {
            case WatchUi.KEY_UP:
                return onStep(-1);
            case WatchUi.KEY_DOWN:
                return onStep(1);
            case WatchUi.KEY_ENTER:
            case WatchUi.KEY_START:
                return onPick();
            default:
                return false;
        }
    }

    function onSwipe(event as SwipeEvent) as Boolean {
        switch (event.getDirection()) {
            case WatchUi.SWIPE_UP:
                return onStep(1);
            case WatchUi.SWIPE_DOWN:
                return onStep(-1);
            case WatchUi.SWIPE_LEFT:
                return onSideSwipe(1);
            case WatchUi.SWIPE_RIGHT:
                return onSideSwipe(-1);
            default:
                return false;
        }
    }

    function onTap(event as ClickEvent) as Boolean {
        var at = event.getCoordinates();
        return onTouch(at[0], at[1]);
    }
}
