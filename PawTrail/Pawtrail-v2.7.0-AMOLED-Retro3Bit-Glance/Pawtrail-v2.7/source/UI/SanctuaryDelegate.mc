import Toybox.Lang;
import Toybox.WatchUi;

// Hybrid Touch + Physical Button Input Delegate for SanctuaryView (Responsive Dock Hit-Testing)
class SanctuaryDelegate extends WatchUi.BehaviorDelegate {
    var _state as GameState;
    var _engine as SanctuaryEngine;
    var _view as SanctuaryView;

    function initialize(st as GameState, eng as SanctuaryEngine, view as SanctuaryView) {
        BehaviorDelegate.initialize();
        _state = st;
        _engine = eng;
        _view = view;
    }

    function onNextPage() as Boolean {
        _engine.selectedDock = (_engine.selectedDock + 1) % 4;
        WatchUi.requestUpdate();
        return true;
    }

    function onPreviousPage() as Boolean {
        _engine.selectedDock = (_engine.selectedDock + 3) % 4;
        WatchUi.requestUpdate();
        return true;
    }

    function onSelect() as Boolean {
        triggerDock(_engine.selectedDock);
        return true;
    }

    function onMenu() as Boolean {
        MainMenuHub.openMainMenu(_state, _engine);
        return true;
    }

    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        var coords = clickEvent.getCoordinates();
        var tx = coords[0] as Number;
        var ty = coords[1] as Number;
        var w = _engine.screenW;
        var h = _engine.screenH;

        var dr = LayoutMetrics.getDockRect(w, h);
        var startX = dr[0] as Number;
        var dockY = dr[1] as Number;
        var dockW = dr[2] as Number;
        if (ty >= dockY - 6) {
            var btnW = dockW / 4;
            var idx = (tx - startX) / btnW;
            if (idx < 0) { idx = 0; }
            if (idx > 3) { idx = 3; }
            _engine.selectedDock = idx;
            triggerDock(idx);
            WatchUi.requestUpdate();
            return true;
        }

        if (_engine.tryPetAt(tx, ty)) {
            WatchUi.requestUpdate();
            return true;
        }
        return false;
    }

    function triggerDock(idx as Number) as Void {
        if (idx == 0) {
            _engine.actionFeed();
        } else if (idx == 1) {
            _engine.actionGroom();
        } else if (idx == 2) {
            MainMenuHub.openPlayPicker(_state, _engine);
        } else {
            MainMenuHub.openMainMenu(_state, _engine);
        }
    }
}
