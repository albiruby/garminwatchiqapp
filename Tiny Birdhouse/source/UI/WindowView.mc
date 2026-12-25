import Toybox.Application.Storage;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// SCR-01: the birdhouse window.
class WindowView extends WatchUi.View {
    const FRAME_MS = 200;          // 5 fps
    const MENU = ["feed", "book", "shop", "gear"];
    const MENU_X = [117, 169, 221, 273];
    const MENU_Y = 288;

    var focus = -1;                // -1 = window (Select chirps), 0-3 = menu icon
    var _timer = null;
    var _tick = 0;
    var _art = [];                 // art of the birds on the branch, 2 at most
    var _artIds = null;         // null until the first refresh
    var _book = 0;
    var _news = [];                // new birds waiting for their banner
    var _toast = null;
    var _toastTop = null;
    var _toastTicks = 0;
    var _noteSlot = -1;
    var _noteAge = 0;

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        focus = -1;
        StepEconomy.sync();
        refresh();
        if (_timer == null) { _timer = new Timer.Timer(); }
        _timer.start(method(:onTick), FRAME_MS, true);
    }

    function onHide() as Void {
        if (_timer != null) { _timer.stop(); }
    }

    function refresh() {
        var fresh = BirdSpawnEngine.update();
        if (fresh != null) { _news.addAll(fresh); }
        var ids = StorageManager.d["activeBirdIds"];
        var same = _artIds != null && ids.size() == _artIds.size();
        for (var i = 0; same && i < ids.size(); i++) {
            if (ids[i] != _artIds[i]) { same = false; }
        }
        if (!same) {
            _art = [];
            _artIds = [];
            for (var i = 0; i < ids.size(); i++) {
                _art.add(BirdArt.load(ids[i]));
                _artIds.add(ids[i]);
            }
            var g = [];
            for (var i = 0; i < _art.size(); i++) { g.add([_art[i]["p"], _art[i]["i"]]); }
            Storage.setValue("glanceArt", g);
            _noteSlot = -1;
        }
        _book = StorageManager.bookCount();
    }

    function onTick() as Void {
        _tick += 1;
        if (_tick % 300 == 0) { StepEconomy.sync(); }
        if (_tick % 25 == 0) { refresh(); }
        if (_toastTicks > 0) { _toastTicks -= 1; }
        if (_noteSlot >= 0) {
            _noteAge += 1;
            if (_noteAge > 8) { _noteSlot = -1; }
        }
        if (_toastTicks == 0) {
            if (_news.size() > 0) {
                var id = _news[0];
                _news = _news.slice(1, null);
                toast(BirdCatalog.str(Rez.Strings.NewBird), BirdCatalog.name(id), 15);
                StorageManager.buzz(50, 120);
            } else if (_book == BirdCatalog.COUNT && !StorageManager.d["masterShown"]) {
                StorageManager.d.put("masterShown", true);
                StorageManager.save();
                var v = new MasterView();
                WatchUi.pushView(v, new MasterDelegate(), WatchUi.SLIDE_UP);
                return;
            }
        }
        WatchUi.requestUpdate();
    }

    function toast(top, text, ticks) {
        _toastTop = top;
        _toast = text;
        _toastTicks = ticks;
    }

    // slot -1: the first bird that has not been greeted yet
    function chirp(slot) {
        if (_art.size() == 0) {
            toast(null, BirdCatalog.str(Rez.Strings.NoBirds), 8);
            return;
        }
        if (slot < 0) {
            slot = 0;
            var flags = StorageManager.d["chirpedFlags"];
            for (var i = 0; i < flags.size(); i++) {
                if (!flags[i]) { slot = i; break; }
            }
        }
        if (slot >= _art.size()) { return; }
        var coins = BirdSpawnEngine.chirp(slot);
        _noteSlot = slot;
        _noteAge = 0;
        StorageManager.buzz(30, 60);
        if (coins > 0) { toast(null, "Chirp! +" + coins, 8); }
        else { toast(null, BirdCatalog.str(Rez.Strings.Chirped), 8); }
        WatchUi.requestUpdate();
    }

    function moveFocus(step) {
        focus = (focus + 1 + step + 5) % 5 - 1;
        WatchUi.requestUpdate();
    }

    function select() {
        if (focus < 0) { chirp(-1); } else { openMenu(focus); }
    }

    function openMenu(i) {
        if (i == 1) {
            var b = new BookView();
            WatchUi.pushView(b, new BookDelegate(b), WatchUi.SLIDE_UP);
            return;
        }
        var v = i == 0 ? new FeedView() : (i == 2 ? new ShopView() : new SettingsView());
        WatchUi.pushView(v, new ListDelegate(v), WatchUi.SLIDE_UP);
    }

    function tap(x, y) {
        if (y >= 276) {
            var i = (x - 91) / 52;
            if (x >= 91 && i < 4) { openMenu(i); }
            return;
        }
        for (var i = 0; i < _art.size(); i++) {
            var dx = x - Scene.PERCH_X[i];
            if (dx > -45 && dx < 45 && y > 140 && y < 235) { chirp(i); return; }
        }
        chirp(-1);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var p = StorageManager.period();
        Scene.sky(dc, p, _tick);
        Scene.branch(dc);
        Scene.decor(dc, StorageManager.d["activeDecorId"]);
        for (var i = 0; i < _art.size(); i++) { drawBird(dc, i); }
        Scene.tray(dc, StorageManager.traySeed());
        Scene.frame(dc);
        drawHud(dc);
        if (_toastTicks > 0 && _toast != null) {
            if (_toastTop != null) { Scene.label(dc, _toastTop, 92, 0xFFD84A); }
            Scene.label(dc, _toast, 122, 0xFFF4DC);
        }
    }

    // Each bird runs its own 40-tick loop: blink, look around, hop.
    function drawBird(dc, i) {
        var t = (_tick + i * 17) % 40;
        var hop = t >= 30 && t < 33;
        var lift = hop ? (t == 31 ? 10 : 5) : 0;
        if (_noteSlot == i && _noteAge < 6) {       // happy little hops when greeted
            hop = _noteAge % 2 == 0;
            lift = hop ? 8 : 0;
        }
        var flip = (i == 1) != (t >= 14 && t < 24);
        var x = Scene.PERCH_X[i];
        BirdArt.bird(dc, _art[i], x, Scene.BRANCH_Y + 2 - lift, BirdArt.BLOCK, hop, t == 6 || t == 26, flip, null);
        if (_noteSlot == i) {
            BirdArt.icon(dc, "note", x + 26 + (_noteAge % 4 < 2 ? 0 : 4), 164 - _noteAge * 4, 2);
        }
    }

    function drawHud(dc) {
        var f = UiFonts.small();
        var coins = StorageManager.d["featherCoins"].toString();
        var book = _book + "/" + BirdCatalog.COUNT;
        var cw = dc.getTextWidthInPixels(coins, f);
        var w = 20 + cw + 12 + dc.getTextWidthInPixels(book, f);
        var x = Scene.CX - w / 2;
        dc.setColor(0x1E120A, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x - 10, 54, w + 20, 28, 8);
        BirdArt.icon(dc, "coin", x + 8, 60, 2);
        var just = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(0xFFD84A, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + 20, 68, f, coins, just);
        dc.setColor(0xFFF4DC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + 32 + cw, 68, f, book, just);

        for (var i = 0; i < 4; i++) {
            if (i == focus) {
                dc.setColor(0xFFD84A, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(MENU_X[i] - 24, MENU_Y - 6, 48, 48, 8);
                dc.setColor(Scene.WOOD_DARK, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(MENU_X[i] - 21, MENU_Y - 3, 42, 42, 6);
            }
            BirdArt.icon(dc, MENU[i], MENU_X[i], MENU_Y, 3);
        }
    }
}

class WindowDelegate extends WatchUi.BehaviorDelegate {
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
        _v.moveFocus(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _v.moveFocus(-1);
        return true;
    }

    function onBack() as Boolean {
        return false;       // leaves the app; everything is already saved
    }
}
