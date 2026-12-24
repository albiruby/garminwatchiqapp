import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Base for every screen. Buttons and touch arrive as the same few calls:
// UP/DOWN or swipe = step, START = pick, tap = touch, BACK or swipe right = leave.
class Screen extends WatchUi.View {
    function initialize() {
        View.initialize();
    }

    function step(d) {
    }

    function pick() {
    }

    function touch(x, y) {
    }

    // True when the screen handled BACK itself
    function leave() {
        return false;
    }
}

class ScreenDelegate extends WatchUi.BehaviorDelegate {
    var _screen;

    function initialize(screen) {
        BehaviorDelegate.initialize();
        _screen = screen;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        var c = evt.getCoordinates();
        _screen.touch(c[0], c[1]);
        return true;
    }

    function onSelect() as Boolean {
        _screen.pick();
        return true;
    }

    function onNextPage() as Boolean {
        _screen.step(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _screen.step(-1);
        return true;
    }

    function onBack() as Boolean {
        return _screen.leave();
    }
}

// Scrolling list with four rows on screen. Subclasses fill in the rows.
class ListScreen extends Screen {
    const ROWS = 4;
    var _sel = 0;
    var _top = 0;

    function initialize() {
        Screen.initialize();
    }

    function count() { return 0; }
    function title() { return ""; }
    function subtitle() { return null; }
    function rowName(i) { return ""; }
    function rowNote(i) { return null; }
    function rowNoteColor(i) { return Ui.MUTED; }
    // Draws an icon centred on x, y
    function rowIcon(dc, i, x, y) { }
    function open(i) { }

    function step(d) {
        var n = count();
        if (n == 0) { return; }
        _sel = (_sel + d + n) % n;
        WatchUi.requestUpdate();
    }

    function pick() {
        if (count() > 0) { open(_sel); }
        WatchUi.requestUpdate();
    }

    function touch(x, y) {
        var i = (y - Ui.s(102)) / Ui.s(60);
        if (y < Ui.s(102) || i >= ROWS || _top + i >= count()) { return; }
        _sel = _top + i;
        pick();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var n = count();
        // The focused row stays on the three wide lines; the narrow fourth only previews.
        if (_sel < _top + 1) { _top = _sel - 1; }
        if (_sel > _top + 2) { _top = _sel - 2; }
        if (_top > n - ROWS + 1) { _top = n - ROWS + 1; }
        if (_top < 0) { _top = 0; }

        var sub = subtitle();
        Ui.center(dc, Ui.s(sub == null ? 74 : 62), Ui.medium(), title(), Ui.ACCENT);
        if (sub != null) { Ui.center(dc, Ui.s(87), Ui.small(), sub, Ui.MUTED); }

        for (var r = 0; r < ROWS && _top + r < n; r++) {
            row(dc, _top + r, Ui.s(102) + r * Ui.s(60));
        }
        if (n >= ROWS) { scrollMark(dc, n); }
    }

    function row(dc, i, y) {
        var h = Ui.s(56);
        var half = Ui.halfChord(y, y + h, Ui.s(12));
        var cap = Ui.s(158);
        if (half > cap) { half = cap; }
        var x = Ui.W / 2 - half;
        var on = (i == _sel);
        Ui.panel(dc, x, y, half * 2, h, on);
        rowIcon(dc, i, x + Ui.s(30), y + h / 2);

        var tx = x + Ui.s(54);
        if (tx < x + 57) { tx = x + 57; }   // guest heads are 48 px wide on every screen
        var room = x + half * 2 - Ui.s(5) - tx;
        var name = rowName(i);
        var font = Ui.medium();
        if (dc.getTextWidthInPixels(name, font) > room) { font = Ui.small(); }
        var note = rowNote(i);
        var ny = (note == null) ? y + h / 2 : y + Ui.s(19);
        Ui.text(dc, tx, ny, font, Ui.fit(dc, name, font, room), on ? Ui.TEXT : Ui.MUTED, Graphics.TEXT_JUSTIFY_LEFT);
        if (note != null) {
            Ui.text(dc, tx, y + Ui.s(40), Ui.small(), Ui.fit(dc, note, Ui.small(), room), rowNoteColor(i),
                    Graphics.TEXT_JUSTIFY_LEFT);
        }
    }

    // Position mark on the right bezel
    function scrollMark(dc, n) {
        var r = Ui.W / 2 - Ui.s(6);
        dc.setPenWidth(Ui.s(4));
        dc.setColor(Ui.EDGE, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(Ui.W / 2, Ui.H / 2, r, Graphics.ARC_CLOCKWISE, 24, 336);
        var a = 24 - (_sel * 40) / (n - 1);
        dc.setColor(Ui.ACCENT, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(Ui.W / 2, Ui.H / 2, r, Graphics.ARC_CLOCKWISE, (a + 360) % 360, (a - 8 + 360) % 360);
        dc.setPenWidth(1);
    }
}
