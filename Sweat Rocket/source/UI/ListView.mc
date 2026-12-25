import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! A pixel-font list with three rows on screen. Menu, Solar Map and Hangar fill it in.
class ListView extends WatchUi.View {
    private const ROWS = 3;
    private const ROW_X = 48;
    private const ROW_Y = 98;
    private const ROW_W = 294;
    private const ROW_H = 64;

    protected var _state as GameState;
    protected var _selected as Number = 0;

    function initialize(state as GameState) {
        View.initialize();
        _state = state;
    }

    // --- filled in by each list ---
    function count() as Number { return 0; }
    function heading() as String { return ""; }
    function info() as String { return ""; }
    function rowTitle(i as Number) as String { return ""; }
    function rowDetail(i as Number) as String { return ""; }
    function rowDetailColor(i as Number) as Number { return Ui.MUTED; }
    function drawIcon(dc as Dc, i as Number, cx as Number, cy as Number) as Void {}
    function pick(i as Number) as Void {}

    function move(delta as Number) as Void {
        _selected = (_selected + delta + count()) % count();
        WatchUi.requestUpdate();
    }

    function pickSelected() as Void {
        pick(_selected);
        WatchUi.requestUpdate();
    }

    //! A tap selects a row; tapping the selected row picks it.
    function tap(y as Number) as Void {
        var row = (y - ROW_Y) / ROW_H;
        if (y < ROW_Y || row >= ROWS || firstRow() + row >= count()) {
            return;
        }
        if (firstRow() + row == _selected) {
            pickSelected();
        } else {
            _selected = firstRow() + row;
            WatchUi.requestUpdate();
        }
    }

    private function firstRow() as Number {
        var last = count() - ROWS;
        var first = _selected - 1;
        if (first > last) {
            first = last;
        }
        return first > 0 ? first : 0;
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc);
        Ui.text(dc, 195, 42, Ui.medium(), Ui.WHITE, heading(), Ui.CENTER);
        Ui.text(dc, 195, 72, Ui.small(), Ui.GOLD, info(), Ui.CENTER);
        for (var row = 0; row < ROWS && firstRow() + row < count(); row++) {
            var i = firstRow() + row;
            var y = ROW_Y + row * ROW_H;
            if (i == _selected) {
                dc.setColor(Ui.PANEL, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(ROW_X, y, ROW_W, ROW_H - 4);
                dc.setColor(Ui.ORANGE, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(ROW_X, y, 4, ROW_H - 4);
            }
            drawIcon(dc, i, ROW_X + 38, y + 30);
            Ui.text(dc, ROW_X + 74, y + 18, Ui.small(), Ui.WHITE, rowTitle(i), Ui.LEFT);
            Ui.text(dc, ROW_X + 74, y + 42, Ui.small(), rowDetailColor(i), rowDetail(i), Ui.LEFT);
        }
        if (count() > ROWS) {
            Ui.text(dc, 195, 314, Ui.small(), Ui.MUTED, (_selected + 1) + "/" + count(), Ui.CENTER);
        }
    }
}

class ListDelegate extends WatchUi.BehaviorDelegate {
    private var _view as ListView;

    function initialize(view as ListView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onKey(event as KeyEvent) as Boolean {
        if (event.getKey() == WatchUi.KEY_ENTER) {
            _view.pickSelected();
            return true;
        }
        return false;
    }

    function onTap(event as ClickEvent) as Boolean {
        _view.tap(event.getCoordinates()[1]);
        return true;
    }

    function onNextPage() as Boolean {
        _view.move(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.move(-1);
        return true;
    }
}
