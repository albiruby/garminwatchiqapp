import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Shared pixel list: Up/Down moves, Select or tap activates. Redraws only on input.
class ListView extends WatchUi.View {
    const ROWS = 5;
    const ROW_H = 44;
    const TOP = 98;
    const LEFT = 58;
    const WIDTH = 274;

    var sel = 0;
    var msg = null;

    function initialize() {
        View.initialize();
    }

    // Overridden by each screen.
    function title() { return ""; }
    function count() { return 0; }
    function icon(i) { return null; }
    function label(i) { return ""; }
    function value(i) { return ""; }
    function activate(i) { }
    function showCoins() { return true; }

    function first() {
        var f = sel - ROWS / 2;
        if (f > count() - ROWS) { f = count() - ROWS; }
        return f < 0 ? 0 : f;
    }

    function move(step) {
        sel = (sel + step + count()) % count();
        msg = null;
        WatchUi.requestUpdate();
    }

    function select() {
        activate(sel);
        WatchUi.requestUpdate();
    }

    function tap(x, y) {
        if (y < TOP) { return; }
        var i = first() + (y - TOP) / ROW_H;
        if ((y - TOP) / ROW_H >= ROWS || i >= count()) { return; }
        if (i != sel) { move(i - sel); }
        select();
    }

    function say(res) {
        msg = BirdCatalog.str(res);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(0x000000, 0x000000);
        dc.clear();
        var f = UiFonts.small();
        var mid = Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(0xFFF4DC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(Scene.CX, 42, UiFonts.medium(), title(), Graphics.TEXT_JUSTIFY_CENTER | mid);
        if (showCoins()) {
            var c = StorageManager.d["featherCoins"].toString();
            var w = dc.getTextWidthInPixels(c, f) + 20;
            BirdArt.icon(dc, "coin", Scene.CX - w / 2 + 8, 66, 2);
            dc.setColor(0xFFD84A, Graphics.COLOR_TRANSPARENT);
            dc.drawText(Scene.CX - w / 2 + 20, 74, f, c, Graphics.TEXT_JUSTIFY_LEFT | mid);
        }
        var start = first();
        for (var r = 0; r < ROWS && start + r < count(); r++) {
            var i = start + r;
            var y = TOP + r * ROW_H;
            dc.setColor(i == sel ? Scene.WOOD : 0x20140C, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(LEFT, y, WIDTH, ROW_H - 4, 8);
            if (i == sel) {
                dc.setColor(0xFFD84A, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(2);
                dc.drawRoundedRectangle(LEFT, y, WIDTH, ROW_H - 4, 8);
            }
            var tx = LEFT + 14;
            var k = icon(i);
            if (k != null) {
                BirdArt.icon(dc, k, LEFT + 24, y + 10, k.substring(0, 1).equals("d") ? 1 : 2);
                tx = LEFT + 44;
            }
            dc.setColor(0xFFF4DC, Graphics.COLOR_TRANSPARENT);
            dc.drawText(tx, y + 20, f, label(i), Graphics.TEXT_JUSTIFY_LEFT | mid);
            dc.setColor(0xFFD84A, Graphics.COLOR_TRANSPARENT);
            dc.drawText(LEFT + WIDTH - 10, y + 20, f, value(i), Graphics.TEXT_JUSTIFY_RIGHT | mid);
        }
        if (msg != null) {
            dc.setColor(0xFFB3CB, Graphics.COLOR_TRANSPARENT);
            dc.drawText(Scene.CX, 338, f, msg, Graphics.TEXT_JUSTIFY_CENTER | mid);
        }
    }
}

class ListDelegate extends WatchUi.BehaviorDelegate {
    var _v;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _v = view;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        var c = evt.getCoordinates();
        _v.tap(c[0], c[1]);
        return true;
    }

    // START only. onSelect would also swallow screen taps before onTap sees them.
    function onKey(evt as WatchUi.KeyEvent) as Boolean {
        if (evt.getKey() != WatchUi.KEY_ENTER) { return false; }
        _v.select();
        return true;
    }

    function onNextPage() as Boolean {
        _v.move(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _v.move(-1);
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}

// SCR-02: put one of the four seeds in the tray.
class FeedView extends ListView {
    function initialize() {
        ListView.initialize();
    }

    function title() { return BirdCatalog.str(Rez.Strings.Feed); }
    function count() { return BirdCatalog.SEEDS; }
    function icon(i) { return "seed" + i; }
    function label(i) { return BirdCatalog.seedName(i); }
    function value(i) { return "x" + StorageManager.d["seedStock"][i]; }

    function activate(i) {
        if (StorageManager.traySeed() == i) {
            say(Rez.Strings.InTray);
        } else if (BirdSpawnEngine.placeSeed(i)) {
            StorageManager.buzz(30, 60);
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        } else {
            say(Rez.Strings.OutOfStock);
        }
    }
}

// SCR-04: seeds first, then decor. Owned decor is put up or taken down with Select.
class ShopView extends ListView {
    function initialize() {
        ListView.initialize();
    }

    function title() { return BirdCatalog.str(Rez.Strings.Shop); }
    function count() { return BirdCatalog.SEEDS + BirdCatalog.DECORS; }

    function icon(i) {
        return i < BirdCatalog.SEEDS ? "seed" + i : "decor" + (i - BirdCatalog.SEEDS);
    }

    function label(i) {
        return i < BirdCatalog.SEEDS ? BirdCatalog.seedName(i) : BirdCatalog.decorName(i - BirdCatalog.SEEDS);
    }

    function value(i) {
        if (i < BirdCatalog.SEEDS) { return BirdCatalog.SEED_PRICE[i].toString(); }
        var k = i - BirdCatalog.SEEDS;
        if (StorageManager.d["activeDecorId"] == k) { return BirdCatalog.str(Rez.Strings.Placed); }
        if (StorageManager.ownsDecor(k)) { return BirdCatalog.str(Rez.Strings.Owned); }
        return BirdCatalog.DECOR_PRICE[k].toString();
    }

    function activate(i) {
        var d = StorageManager.d;
        if (i < BirdCatalog.SEEDS) {
            if (!StorageManager.spend(BirdCatalog.SEED_PRICE[i])) { say(Rez.Strings.NoCoins); return; }
            d["seedStock"][i] += 1;
            msg = BirdCatalog.str(Rez.Strings.Bought) + " x" + d["seedStock"][i];
        } else {
            var k = i - BirdCatalog.SEEDS;
            if (StorageManager.ownsDecor(k)) {
                d.put("activeDecorId", d["activeDecorId"] == k ? -1 : k);
                msg = null;
            } else {
                if (!StorageManager.spend(BirdCatalog.DECOR_PRICE[k])) { say(Rez.Strings.NoCoins); return; }
                d.put("ownedDecorBitmask", d["ownedDecorBitmask"] | (1 << k));
                d.put("activeDecorId", k);
                say(Rez.Strings.Bought);
            }
        }
        StorageManager.save();
        StorageManager.buzz(30, 60);
    }
}

// SCR-05: haptic toggle, and a save reset that asks twice.
class SettingsView extends ListView {
    var _stage = 0;

    function initialize() {
        ListView.initialize();
    }

    function title() { return BirdCatalog.str(Rez.Strings.Settings); }
    function count() { return 2; }
    function showCoins() { return false; }

    function label(i) {
        if (i == 0) { return BirdCatalog.str(Rez.Strings.Haptic); }
        return BirdCatalog.str([Rez.Strings.Reset, Rez.Strings.Reset1, Rez.Strings.Reset2][_stage]);
    }

    function value(i) {
        if (i == 1) { return ""; }
        return BirdCatalog.str(StorageManager.d["hapticEnabled"] ? Rez.Strings.On : Rez.Strings.Off);
    }

    function move(step) {
        _stage = 0;
        ListView.move(step);
    }

    function activate(i) {
        if (i == 0) {
            StorageManager.d.put("hapticEnabled", !StorageManager.d["hapticEnabled"]);
            StorageManager.save();
            StorageManager.buzz(30, 60);
        } else if (_stage < 2) {
            _stage += 1;
        } else {
            _stage = 0;
            StorageManager.reset();
            say(Rez.Strings.ResetDone);
        }
    }
}
