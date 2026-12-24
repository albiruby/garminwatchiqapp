import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class ListRow {
    var id as Number;
    var label as String;
    var sub as String;
    var ready as Boolean; // false = shown dimmed

    function initialize(rowId as Number, title as String, subtitle as String, isReady as Boolean) {
        id = rowId;
        label = title;
        sub = subtitle;
        ready = isReady;
    }
}

//! Three-row list for the round screen, shared by the menu, shop and settings.
class ListView extends WatchUi.View {
    static const ROW = 86;

    protected var _game as Game;
    protected var _index as Number = 0;
    protected var _title as String;
    private var _rows as Array<ListRow> = [] as Array<ListRow>;

    function initialize(game as Game, title as String) {
        View.initialize();
        _game = game;
        _title = title;
    }

    function rows() as Array<ListRow> {
        return [] as Array<ListRow>;
    }

    function onRow(id as Number) as Void {
    }

    function onShow() as Void {
        refresh();
    }

    function refresh() as Void {
        _rows = rows();
        WatchUi.requestUpdate();
    }

    function move(step as Number) as Void {
        var n = _rows.size();
        if (n > 0) {
            _index = (_index + step + n) % n;
        }
        WatchUi.requestUpdate();
    }

    function pick() as Void {
        if (_index < _rows.size()) {
            onRow(_rows[_index].id);
        }
    }

    function drawFooter(dc as Dc, cx as Number) as Void {
    }

    function onUpdate(dc as Dc) as Void {
        var cx = dc.getWidth() / 2;
        var cy = dc.getHeight() / 2;
        Theme.clear(dc);
        Theme.text(dc, cx, 52, Theme.small(), _title, Theme.MUTED);
        for (var i = _index - 1; i <= _index + 1; i++) {
            if (i < 0 || i >= _rows.size()) {
                continue;
            }
            var row = _rows[i];
            var y = cy + (i - _index) * ROW;
            if (i == _index) {
                dc.setColor(Theme.TUBE, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(cx - 160, y - 40, 320, 80, 16);
                dc.setPenWidth(3);
                dc.setColor(row.ready ? Theme.GOLD : Theme.RIM, Graphics.COLOR_TRANSPARENT);
                dc.drawRoundedRectangle(cx - 160, y - 40, 320, 80, 16);
                dc.setPenWidth(1);
                Theme.fitText(dc, cx, y - 14, 296, row.label, row.ready ? Theme.TEXT : Theme.MUTED);
                Theme.text(dc, cx, y + 18, Theme.small(), row.sub, row.ready ? Theme.GOLD : Theme.MUTED);
            } else {
                Theme.text(dc, cx, y, Theme.small(), row.label, Theme.MUTED);
            }
        }
        drawFooter(dc, cx);
    }
}

class ListDelegate extends InputBase {
    private var _view as ListView;

    function initialize(view as ListView) {
        InputBase.initialize();
        _view = view;
    }

    function onStep(step as Number) as Boolean {
        _view.move(step);
        return true;
    }

    function onPick() as Boolean {
        _view.pick();
        return true;
    }

    function onTouch(x as Number, y as Number) as Boolean {
        var off = y - System.getDeviceSettings().screenHeight / 2;
        if (off < -ListView.ROW / 2) {
            _view.move(-1);
        } else if (off > ListView.ROW / 2) {
            _view.move(1);
        } else {
            _view.pick();
        }
        return true;
    }
}
