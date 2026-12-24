import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// SCR-01: the round pool with the capybara, up to two guests and three actions.
class OnsenView extends Screen {
    const TOSS = 0;
    const BREATHE = 1;
    const MENU = 2;

    // Frames
    const FLY = 5;
    const SPLASH = 5;
    const RISE = 6;
    const TOAST_FRAMES = 13;

    var _pool;
    var _timer = null;
    var _frame = 0;
    var _focus = TOSS;
    var _labels;
    var _moods;
    var _mood = Biometrics.UNAVAILABLE;
    var _nudged = false;

    // Guests on screen (they change after the splash) and how far they have risen
    var _shown = [];
    var _rise = RISE;
    var _item = -1;
    var _itemFrame = 0;

    var _toasts = [];
    var _toastLeft = 0;
    var _minute = -1;

    function initialize() {
        Screen.initialize();
        _pool = new PoolRenderer();
        _labels = [Ui.str(Rez.Strings.Toss), Ui.str(Rez.Strings.Breathe), Ui.str(Rez.Strings.Menu)];
        _moods = [Ui.str(Rez.Strings.MoodCalm), Ui.str(Rez.Strings.MoodRelaxed), Ui.str(Rez.Strings.MoodTense)];
    }

    function onShow() as Void {
        var st = Onsen.state;
        if (Onsen.note != null) {
            toast(Onsen.note);
            Onsen.note = null;
        }
        if (Onsen.thrown >= 0) {
            _item = Onsen.thrown;
            _itemFrame = 0;
            Onsen.thrown = -1;
        } else {
            _shown = st.guests;
            _rise = RISE;
        }
        refresh();
        if (_timer == null) { _timer = new Timer.Timer(); }
        _timer.start(method(:onFrame), Config.FRAME_MS, true);
    }

    // Nothing may keep running off screen (NFR-003).
    function onHide() as Void {
        if (_timer != null) { _timer.stop(); }
        _pool.release();
    }

    // Steps, guests, light and mood; on opening and once a minute after that
    function refresh() {
        var st = Onsen.state;
        var now = DayClock.now();
        _minute = System.getClockTime().min;
        var coins = StepEconomy.sync(st, DayClock.dateKey(), StepEconomy.readSteps());
        if (coins > 0) { toast(Lang.format(Ui.str(Rez.Strings.FromSteps), [coins])); }
        if (_item < 0 && SpawnEngine.due(st, now)) {
            Onsen.arrivals = SpawnEngine.run(st, SpawnEngine.context(st, now), now);
            welcome();
        }
        var t = DayClock.today();
        _pool.setLook(DayClock.currentPeriod(), DayClock.season(t[1]));
        _mood = Biometrics.mood();
        if (_mood == Biometrics.TENSE && !_nudged) {
            _nudged = true;
            _focus = BREATHE;
        }
    }

    // Shows the guests that were just picked and their news.
    function welcome() {
        var news = Onsen.arrivals;
        Onsen.arrivals = [];
        _shown = Onsen.state.guests;
        _rise = 0;
        SpriteRenderer.keepOnly(_shown);
        for (var i = 0; i < news.size(); i++) {
            var n = news[i];
            var name = Ui.str(GuestData.nameRes(n[0]));
            if (n[1]) {
                toast(Lang.format(Ui.str(Rez.Strings.NewGuest), [name]));
                Ui.buzz([[50, 80], [0, 80], [50, 80]]);
            } else if (n[2] > 0) {
                toast(Lang.format(Ui.str(Rez.Strings.StampUp), [name, n[3]]));
            }
        }
    }

    function toast(t) {
        _toasts.add(t);
    }

    function onFrame() as Void {
        _frame++;
        if (_item >= 0) {
            _itemFrame++;
            if (_itemFrame == FLY) { Ui.buzz([[40, 60]]); }
            if (_itemFrame >= FLY + SPLASH) {
                var wasSnack = (_item != Onsen.HOT_WATER);
                _item = -1;
                if (wasSnack) { welcome(); }
            }
        }
        if (_rise < RISE) { _rise++; }
        if (_toastLeft > 0) {
            _toastLeft--;
            if (_toastLeft == 0) { _toasts = _toasts.slice(1, null); }
        }
        if (_toastLeft == 0 && _toasts.size() > 0) { _toastLeft = TOAST_FRAMES; }

        // Celebrate once the pool has settled down.
        if (_item < 0 && _toasts.size() == 0 && Onsen.state.parties.size() > 0) {
            var p = Onsen.state.parties[0];
            Onsen.state.parties = Onsen.state.parties.slice(1, null);
            Ui.open(new CelebrationView(p));
            return;
        }
        if (System.getClockTime().min != _minute) { refresh(); }
        WatchUi.requestUpdate();
    }

    // ---- Input

    function step(d) {
        _focus = (_focus + d + 3) % 3;
        WatchUi.requestUpdate();
    }

    function pick() {
        act(_focus);
    }

    function act(i) {
        if (_item >= 0) { return; }
        _focus = i;
        if (i == TOSS) {
            Ui.open(new TossView());
        } else if (i == BREATHE) {
            Ui.open(new BreatheView());
        } else {
            Ui.open(new MenuView());
        }
    }

    // [x, y, width, height] of action i
    function button(i) {
        return [Ui.s(195 + (i - 1) * 68 - 29), Ui.s(272), Ui.s(58), Ui.s(42)];
    }

    function touch(x, y) {
        for (var i = 0; i < 3; i++) {
            var r = button(i);
            var pad = Ui.s(5);
            if (Ui.inside(x, y, [r[0] - pad, r[1] - pad, r[2] + 2 * pad, r[3] + Ui.s(36)])) {
                act(i);
                return;
            }
        }
    }

    // ---- Drawing

    function onUpdate(dc as Graphics.Dc) as Void {
        var st = Onsen.state;
        var now = DayClock.now();
        var b = Ui.B;
        var warmth = st.warmth(now);
        _pool.drawBackground(dc, st.theme, st.decor);
        _pool.drawSteam(dc, warmth, _frame);   // behind the faces

        var bob = ((_frame / 4) % 2) * b;
        var y = Ui.s(248);
        SpriteRenderer.drawBather(dc, SpriteRenderer.MAIN_KEY, Ui.s(195), y + bob, b, _frame % 26 < 2);
        _pool.drawWaterline(dc, Ui.s(195), y, (SpriteData.MAIN_W * b) / 2, _frame);

        var gy = Ui.s(256);
        for (var i = 0; i < _shown.size(); i++) {
            var gx = Ui.s(i == 0 ? 90 : 302);
            var gb = (((_frame + 2 + i * 3) / 4) % 2) * b;
            // New guests come up from under the water.
            var under = ((RISE - _rise) * SpriteData.CELL * b) / RISE;
            dc.setClip(gx - Ui.s(60), 0, Ui.s(120), gy + b);
            SpriteRenderer.drawBather(dc, _shown[i], gx, gy + gb + under, b, (_frame + 9 + i * 11) % 31 < 2);
            dc.clearClip();
            _pool.drawWaterline(dc, gx, gy, (SpriteData.CELL * b) / 2, _frame + i);
        }

        drawItem(dc, st, now);
        _pool.drawParticles(dc, _frame);
        drawHud(dc, st, warmth);
        for (var k = 0; k < 3; k++) { drawButton(dc, k); }
        drawToast(dc);
    }

    // The thrown item in flight, its splash, then the snack floating while it still attracts guests
    function drawItem(dc, st, now) {
        var b = Ui.B;
        var tx = Ui.s(247);
        var ty = Ui.s(262);
        var floating = st.activeSnack(now);
        if (_item >= 0) {
            var icon = (_item == Onsen.HOT_WATER) ? SpriteData.ICON_WATER : _item;
            if (_itemFrame < FLY) {
                var sx = Ui.s(127);
                var x = sx + ((tx - sx) * _itemFrame) / FLY;
                var lift = [0, 52, 78, 74, 42];
                SpriteRenderer.drawIcon(dc, icon, x, ty - Ui.s(lift[_itemFrame]), b);
                return;
            }
            _pool.drawSplash(dc, tx, ty, _itemFrame - FLY);
        }
        if (floating >= 0) {
            var bob = ((_frame / 5) % 2) * (b / 2);
            SpriteRenderer.drawIcon(dc, floating, tx, ty - 3 * b + bob, b / 2 + 1);
        }
    }

    // Yuzu balance, warmth of the water and mood, all inside the round safe zone
    function drawHud(dc, st, warmth) {
        var font = Ui.small();
        var t = st.yuzu.toString();
        var tw = dc.getTextWidthInPixels(t, font);
        var icon = Ui.s(26);
        var w = tw + icon + Ui.s(22);
        var x = Ui.W / 2 - w / 2;
        dc.setColor(0x1A120C, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x, Ui.s(47), w, Ui.s(28), Ui.s(13));
        SpriteRenderer.drawIcon(dc, SpriteData.ICON_YUZU, x + Ui.s(19), Ui.s(60), 2);
        Ui.text(dc, x + icon + Ui.s(8), Ui.s(61), font, t, Ui.TEXT, Graphics.TEXT_JUSTIFY_LEFT);

        // Mood line with a five-step warmth bar
        var mood = _moods[_mood];
        var mw = dc.getTextWidthInPixels(mood, font);
        var seg = Ui.s(6);
        var bar = 5 * (seg + 2);
        var line = mw + bar + Ui.s(26);
        var lx = Ui.W / 2 - line / 2;
        dc.setColor(0x1A120C, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(lx, Ui.s(79), line, Ui.s(26), Ui.s(12));
        var lit = (warmth + 19) / 20;
        for (var i = 0; i < 5; i++) {
            dc.setColor(i < lit ? 0xFF7A4A : 0x4A3A34, Graphics.COLOR_TRANSPARENT);
            var bh = Ui.s(5 + i * 2);
            dc.fillRectangle(lx + Ui.s(10) + i * (seg + 2), Ui.s(99) - bh, seg, bh);
        }
        Ui.text(dc, lx + bar + Ui.s(16), Ui.s(92), font, mood, _mood == Biometrics.TENSE ? Ui.ACCENT : Ui.TEXT,
                Graphics.TEXT_JUSTIFY_LEFT);
    }

    function drawButton(dc, i) {
        var r = button(i);
        var on = (i == _focus);
        Ui.panel(dc, r[0], r[1], r[2], r[3], on);
        var icons = [SpriteData.ICON_YUZU, SpriteData.ICON_BREATHE, SpriteData.ICON_MENU];
        SpriteRenderer.drawIcon(dc, icons[i], r[0] + r[2] / 2, r[1] + r[3] / 2, Ui.B - 1);
        if (on) {
            var w = dc.getTextWidthInPixels(_labels[i], Ui.small()) + Ui.s(20);
            dc.setColor(0x1A120C, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(Ui.W / 2 - w / 2, Ui.s(318), w, Ui.s(26), Ui.s(12));
            Ui.center(dc, Ui.s(331), Ui.small(), _labels[i], Ui.ACCENT);
        }
    }

    function drawToast(dc) {
        if (_toastLeft == 0 || _toasts.size() == 0) { return; }
        var font = Ui.small();
        var t = Ui.fit(dc, _toasts[0], font, Ui.s(300));
        var w = dc.getTextWidthInPixels(t, font) + Ui.s(28);
        var y = Ui.s(112);
        dc.setColor(Ui.ACCENT, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(Ui.W / 2 - w / 2, y, w, Ui.s(32), Ui.s(14));
        Ui.center(dc, y + Ui.s(16), font, t, 0x2A1A08);
    }
}
