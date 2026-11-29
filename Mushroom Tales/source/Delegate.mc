import Toybox.Lang;
import Toybox.WatchUi;

// M0 input mapping. Touch and the five FR165 buttons both route to the probe view.
// Tap/START select, UP/DOWN move focus, long-press UP opens the menu, BACK exits.
class MushroomTalesDelegate extends WatchUi.BehaviorDelegate {
    var _v;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _v = view;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        var c = Scale.canvas(evt.getCoordinates()) as Array<Number>;
        _v.handleTap(c[0], c[1]);
        return true;
    }

    function onSwipe(evt as WatchUi.SwipeEvent) as Boolean {
        return _v.handleSwipe(evt.getDirection());
    }

    function onSelect() as Boolean {
        _v.handleSelect();
        return true;
    }

    function onNextPage() as Boolean {
        _v.handleStep(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _v.handleStep(-1);
        return true;
    }

    function onMenu() as Boolean {
        _v.handleMenu();
        return true;
    }

    function onBack() as Boolean {
        return _v.handleBack();
    }
}
