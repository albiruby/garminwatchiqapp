import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

// Dark list renderer used by Biomes, Gear & Decor and Settings. Five rows stay
// visible at once; the focused row is the only coral surface and neighbours stay
// quiet. BACK is always at the bottom.
class Screen {
    function initialize() {}
    function title() as String { return ""; }
    function subtitle() as String { return ""; }
    function accent() as Number { return MushroomPalette.AQUA; }
    function footer() as String { return ""; }
    function action() as String { return "Tap again to select"; }
    function actionAt(i as Number) as String { return action(); }
    function rows() as Array<Array> { return [] as Array<Array>; }
    function pick(i as Number, view as ListView) as Void {}
    function emptyText() as String { return "Nothing here yet"; }
}

class ListView extends WatchUi.View {
    const VISIBLE = 5;
    const Y0 = 138;
    const PITCH = 34;

    var screen as Screen;
    var rows as Array<Array> = [] as Array<Array>;
    var sel as Number = 0;
    var _top as Number = 0;
    var _flash as String or Null = null;
    var _flashT as Number = 0;
    var _timer as Timer.Timer? = null;

    function initialize(s as Screen) {
        View.initialize();
        screen = s;
    }

    function onShow() as Void {
        refresh();
        if (Preview.ON && Preview.SCREEN == 4 && screen.title().equals("SETTINGS")) {
            sel = 0;
        } else if (Preview.ON && Preview.SCREEN == 18 && screen.title().equals("GEAR & DECOR")) {
            sel = 7;
        } else if (Preview.ON && Preview.SCREEN == 21 && screen.title().equals("GEAR & DECOR")) {
            sel = 24;
        } else if (Preview.ON && Preview.SCREEN == 19 && screen.title().equals("BIOMES")) {
            sel = 4;
        } else if (Preview.ON && Preview.SCREEN == 20 && screen.title().equals("SETTINGS")) {
            sel = 3;
        }
        clampTop();
    }

    function refresh() as Void {
        rows = screen.rows();
        if (sel >= rows.size()) { sel = rows.size() - 1; }
        if (sel < 0) { sel = 0; }
        clampTop();
        WatchUi.requestUpdate();
    }

    function clampTop() as Void {
        _top = sel - 2;
        if (_top > rows.size() - VISIBLE) { _top = rows.size() - VISIBLE; }
        if (_top < 0) { _top = 0; }
    }

    function flash(text as String) as Void {
        _flash = text;
        _flashT = 8;
        if (_timer == null) { _timer = new Timer.Timer(); }
        _timer.stop();
        _timer.start(method(:onTick), 250, true);
        WatchUi.requestUpdate();
    }

    function onTick() as Void {
        if (_flashT > 0) {
            _flashT -= 1;
            WatchUi.requestUpdate();
        }
        if (_flashT <= 0 && _timer != null) { _timer.stop(); }
    }

    function onHide() as Void {
        if (_timer != null) { _timer.stop(); }
    }

    function move(d as Number) as Void {
        if (rows.size() == 0) { return; }
        _flashT = 0;
        sel = (sel + d + rows.size()) % rows.size();
        clampTop();
        WatchUi.requestUpdate();
    }

    function pickSel() as Void {
        _flashT = 0;
        Util.buzz(Globals.engine, 25);
        if (sel < rows.size()) { screen.pick(sel, self); }
    }

    function pickAt(i as Number) as Void {
        if (i < 0 || i >= rows.size()) { return; }
        if (i == sel) { pickSel(); return; }
        sel = i;
        clampTop();
        _flashT = 0;
        Util.buzz(Globals.engine, 20);
        WatchUi.requestUpdate();
    }

    function rowAt(y as Number) as Number {
        if (y < Y0 - PITCH / 2 || y > Y0 + (VISIBLE - 1) * PITCH + PITCH / 2) {
            return -1;
        }
        var i = _top + (y - Y0 + PITCH / 2) / PITCH;
        if (i < 0 || i >= rows.size()) { return -1; }
        return i;
    }

    function onUpdate(dc) as Void {
        dc = Scale.wrap(dc);
        UIKit.background(dc);
        var w = dc.getWidth();
        UIKit.title(dc, screen.title(), screen.accent());
        UIKit.subtitle(dc, screen.subtitle(), MushroomPalette.MUTED);

        if (rows.size() == 0) {
            drawEmpty(dc, w);
        } else {
            var last = _top + VISIBLE - 1;
            if (last > rows.size() - 1) { last = rows.size() - 1; }
            for (var i = _top; i <= last; i++) {
                drawRow(dc, rows[i] as Array, Y0 + (i - _top) * PITCH, i == sel);
            }
            drawRail(dc, 354, 124, 162);
        }

        if (_flashT > 0 && _flash != null) {
            var fl = UIKit.wrap(dc, _flash as String, UIKit.font(0), 220, 2);
            var fh = dc.getFontHeight(UIKit.font(0)) * fl.size() + 12;
            UIKit.panel(dc, 70, 104, 250, fh, MushroomPalette.PANEL,
                        MushroomPalette.GOLD, 8);
            UIKit.lines(dc, 195, 110, UIKit.font(0), fl,
                        MushroomPalette.CREAM);
        } else if (rows.size() > 0) {
            var desc = rows[sel][1] as String;
            if (desc.length() > 0) {
                UIKit.text(dc, 195, 300, UIKit.font(0),
                           UIKit.fit(dc, desc, UIKit.font(0), 300),
                           MushroomPalette.MUTED, UIKit.CENTER);
            }
            UIKit.text(dc, 195, 316, UIKit.font(0),
                       UIKit.fit(dc, screen.actionAt(sel), UIKit.font(0), 300),
                       MushroomPalette.GOLD, UIKit.CENTER);
        } else {
            var foot = screen.footer();
            if (foot.length() > 0 && foot.length() <= 46) {
                UIKit.text(dc, 195, 306, UIKit.font(0),
                           UIKit.fit(dc, foot, UIKit.font(0), 260),
                           MushroomPalette.MUTED, UIKit.CENTER);
            }
        }
        UIKit.backButton(dc, false);
    }

    function drawEmpty(dc, w as Number) as Void {
        IconFactory.draw(dc, IconFactory.MUSH, w / 2, 150, 3,
                         MushroomPalette.CREAM, -1);
        UIKit.text(dc, w / 2, 210, UIKit.font(1), "Nothing here yet",
                   MushroomPalette.CREAM, UIKit.CENTER);
        var ls = UIKit.wrap(dc, screen.emptyText(), UIKit.font(0), 250, 2);
        UIKit.lines(dc, w / 2, 238, UIKit.font(0), ls, MushroomPalette.MUTED);
    }

    function drawRail(dc, x as Number, y as Number, h as Number) as Void {
        if (rows.size() <= VISIBLE) { return; }
        UIKit.rect(dc, MushroomPalette.PANEL2, x, y, 2, h);
        var th = h * VISIBLE / rows.size();
        if (th < 14) { th = 14; }
        if (th > h) { th = h; }
        var ty = y + (h - th) * _top / (rows.size() - VISIBLE);
        UIKit.rect(dc, MushroomPalette.GOLD, x, ty, 2, th);
    }

    function statusColor(s as String) as Number {
        if (s == "ON" || s == "OPEN" || s == "ACTIVE" || s == "OWNED" ||
            s == "PLACED") { return MushroomPalette.GREEN; }
        if (s == "OFF" || s == "LOCK") { return MushroomPalette.MUTED; }
        if (s == "RESET") { return MushroomPalette.CORAL; }
        return MushroomPalette.GOLD;
    }

    function drawRow(dc, r as Array, cy as Number, big as Boolean) as Void {
        var col = r[2] as Number;
        var icon = r.size() > 3 ? r[3] as Number : -1;
        var right = r.size() > 4 ? r[4] as String : "";
        var f0 = UIKit.font(0);
        var f1 = UIKit.font(1);

        if (big) {
            var x0 = 40;
            var x1 = 350;
            var hh = 36;
            UIKit.shadowPanel(dc, x0, cy - hh / 2, x1 - x0, hh,
                              MushroomPalette.CORAL, MushroomPalette.OUTLINE, 8);
            var textX = x0 + 18;
            if (icon >= 0) {
                IconFactory.draw(dc, icon, x0 + 18, cy, 1,
                                 MushroomPalette.OUTLINE, MushroomPalette.CORAL);
                textX = x0 + 34;
            } else {
                UIKit.chevron(dc, x0 + 8, cy, 1, MushroomPalette.OUTLINE);
            }
            var rightW = 0;
            if (right.length() > 0) {
                var rf = right;
                var ff = f0;
                if (rf.length() > 0 && rf.find("C") == rf.length() - 1) { ff = f1; }
                var rt = UIKit.fit(dc, right, ff, 84);
                rightW = dc.getTextWidthInPixels(rt, ff) + 8;
                UIKit.text(dc, x1 - 14, cy, ff, rt, MushroomPalette.OUTLINE, UIKit.RIGHT);
            }
            var maxW = x1 - textX - 16 - rightW;
            var label = r[0] as String;
            var w1 = dc.getTextWidthInPixels(label, f1);
            var lf = (w1 <= maxW && w1 <= 190) ? f1 : f0;
            UIKit.text(dc, textX, cy, lf, UIKit.fit(dc, label, lf, maxW),
                       MushroomPalette.OUTLINE, UIKit.LEFT);
            return;
        }

        var x0 = 48;
        var x1 = 342;
        var rightW = 0;
        if (right.length() > 0) {
            var ff2 = f0;
            if (right.length() > 0 && right.find("C") == right.length() - 1) { ff2 = f1; }
            var rt = UIKit.fit(dc, right, ff2, 84);
            rightW = dc.getTextWidthInPixels(rt, ff2) + 8;
            UIKit.text(dc, x1, cy, ff2, rt, statusColor(right), UIKit.RIGHT);
        }
        var textX = x0 + 16;
        if (icon >= 0) {
            IconFactory.draw(dc, icon, x0 + 10, cy, 1, col, -1);
            textX = x0 + 26;
        }
        UIKit.text(dc, textX, cy, f0,
                   UIKit.fit(dc, r[0] as String, f0, x1 - textX - rightW - 8),
                   MushroomPalette.CREAM, UIKit.LEFT);
        UIKit.rect(dc, MushroomPalette.OUTLINE, x0, cy + PITCH / 2 - 1,
                   x1 - x0, 1);
    }
}

class ListDelegate extends WatchUi.BehaviorDelegate {
    var _v as ListView;
    function initialize(v as ListView) {
        BehaviorDelegate.initialize();
        _v = v;
    }
    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        var c = Scale.canvas(evt.getCoordinates()) as Array<Number>;
        var y = c[1];
        if (y >= 326) { Nav.pop(); return true; }
        var i = _v.rowAt(y);
        if (i >= 0) { _v.pickAt(i); return true; }
        if (y < 120) { _v.move(-1); }
        else if (y < 326) { _v.move(1); }
        return true;
    }
    function onSwipe(evt as WatchUi.SwipeEvent) as Boolean {
        var d = evt.getDirection();
        if (d == WatchUi.SWIPE_UP) { _v.move(1); return true; }
        if (d == WatchUi.SWIPE_DOWN) { _v.move(-1); return true; }
        if (d == WatchUi.SWIPE_RIGHT) { Nav.pop(); return true; }
        return false;
    }
    function onSelect() as Boolean { _v.pickSel(); return true; }
    function onNextPage() as Boolean { _v.move(1); return true; }
    function onPreviousPage() as Boolean { _v.move(-1); return true; }
    function onMenu() as Boolean { Nav.toForest(); return true; }
    function onBack() as Boolean { Nav.pop(); return true; }
}
