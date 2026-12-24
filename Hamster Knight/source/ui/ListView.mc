import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Three-row picker: the middle row is the one Select or a tap activates.
class ListView extends GameView {
    protected var _index as Number = 0;
    private var _height as Number = 390;

    function initialize() {
        GameView.initialize();
    }

    protected function frameMs() as Number {
        return 0;
    }

    protected function itemCount() as Number {
        return 0;
    }

    protected function itemTitle(i as Number) as String {
        return "";
    }

    protected function itemNote(i as Number) as String {
        return "";
    }

    protected function noteColor(i as Number) as Number {
        return Ui.SOFT;
    }

    protected function drawHeader(dc as Dc) as Void {
    }

    protected function activate(i as Number) as Void {
    }

    function onSelectKey() as Boolean {
        activate(_index);
        WatchUi.requestUpdate();
        return true;
    }

    function onPage(direction as Number) as Boolean {
        var n = itemCount();
        _index = (_index + direction + n) % n;
        WatchUi.requestUpdate();
        return true;
    }

    function onTapAt(x as Number, y as Number) as Boolean {
        if (y < _height * 40 / 100) {
            return onPage(-1);
        }
        return y > _height * 67 / 100 ? onPage(1) : onSelectKey();
    }

    function onUpdate(dc as Dc) as Void {
        var mid = dc.getWidth() / 2;
        _height = dc.getHeight();
        Ui.clear(dc, 0x000000);

        var top = Ui.s(dc, 160);
        var h = Ui.s(dc, 96);
        var w = Ui.s(dc, 350);
        dc.setColor(Ui.PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(mid - w / 2, top, w, h, 18);
        dc.setColor(Ui.GOLD, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        dc.drawRoundedRectangle(mid - w / 2, top, w, h, 18);
        Ui.fit(dc, mid, top + h * 34 / 100, Ui.medium(), itemTitle(_index), Ui.WHITE, w - 24);
        Ui.fit(dc, mid, top + h * 72 / 100, Ui.small(), itemNote(_index), noteColor(_index), w - 24);

        if (_index > 0) {
            Ui.fit(dc, mid, Ui.s(dc, 132), Ui.small(), itemTitle(_index - 1), Ui.DIM, w);
        }
        if (_index + 1 < itemCount()) {
            Ui.fit(dc, mid, Ui.s(dc, 284), Ui.small(), itemTitle(_index + 1), Ui.DIM, w);
        }
        drawHeader(dc);
    }
}
