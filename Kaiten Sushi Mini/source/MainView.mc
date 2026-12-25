import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-01: rel konveyor melingkar, tamu, dekorasi, dan saldo Coins.
class MainView extends WatchUi.View {
    const TICK_MS = 200;
    const SYNC_TICKS = 50;
    const MESSAGE_TICKS = 12;
    const RAIL_HALF = 22;
    // Kotak tombol menu bawah untuk sentuhan.
    const MENU_TOP = 268;

    private var _timer as Timer.Timer?;
    private var _ticks as Number = 0;
    private var _radius as Number = 0;
    private var _plates as Array<Number> = [] as Array<Number>;
    private var _slatIn as Array<Number> = [] as Array<Number>;
    private var _slatOut as Array<Number> = [] as Array<Number>;
    private var _message as String = "";
    private var _messageLeft as Number = 0;
    private var _messageColor as Number = Ui.INK;

    private var _sEmpty as String = "";
    private var _sWait as String = "";
    private var _sNow as String = "";
    private var _sMenu as String = "";

    function initialize() {
        View.initialize();
        _sEmpty = Ui.text(Rez.Strings.EmptyBelt);
        _sWait = Ui.text(Rez.Strings.Waiting);
        _sNow = Ui.text(Rez.Strings.ServeNow);
        _sMenu = Ui.text(Rez.Strings.Menu);
    }

    function onLayout(dc as Dc) as Void {
        var c = dc.getWidth() / 2;
        _radius = dc.getWidth() * 38 / 100;
        _plates = ConveyorMath.buildTable(c, c, _radius);
        _slatIn = ConveyorMath.buildTable(c, c, _radius - RAIL_HALF + 2);
        _slatOut = ConveyorMath.buildTable(c, c, _radius + RAIL_HALF - 2);
    }

    function onShow() as Void {
        Ui.freeSprites();
        $.game().fillSeats();
        syncSteps();
        var t = new Timer.Timer();
        t.start(method(:onTick), TICK_MS, true);
        _timer = t;
    }

    //! NFR-003: tidak ada timer yang hidup di luar layar ini.
    function onHide() as Void {
        if (_timer != null) {
            (_timer as Timer.Timer).stop();
            _timer = null;
        }
    }

    function syncSteps() as Void {
        var got = StepEconomy.sync($.game().state);
        if (got[0] > 0) {
            say(Ui.textWith(Rez.Strings.Packs, [got[0]]), Ui.GOOD, 20);
        } else if (got[1] > 0) {
            say(Ui.textWith(Rez.Strings.StepCoins, [got[1]]), Ui.GOOD, 20);
        }
    }

    function say(message as String, color as Number, ticks as Number) as Void {
        _message = message;
        _messageColor = color;
        _messageLeft = ticks;
    }

    function onTick() as Void {
        var g = $.game();
        _ticks++;
        if (_messageLeft > 0) {
            _messageLeft--;
        }
        if (g.tick()) {
            celebrate();
        }
        if (_ticks % SYNC_TICKS == 0) {
            syncSteps();
        }
        var reveal = g.nextReveal();
        if (reveal != null) {
            var view = new RevealView(reveal[0], reveal[1]);
            WatchUi.pushView(view, new RevealDelegate(), WatchUi.SLIDE_IMMEDIATE);
            return;
        }
        WatchUi.requestUpdate();
    }

    function serve() as Void {
        if ($.game().tryServe()) {
            celebrate();
            WatchUi.requestUpdate();
        }
    }

    private function celebrate() as Void {
        var g = $.game();
        var id = g.lastTimed ? Rez.Strings.Perfect : Rez.Strings.Yum;
        say(Ui.textWith(id, [g.lastGain]), Ui.GOLD, MESSAGE_TICKS);
        Ui.buzz(g.lastTimed ? 75 : 40, g.lastTimed ? 90 : 50);
    }

    function onUpdate(dc as Dc) as Void {
        var g = $.game();
        Ui.clear(dc);
        drawRail(dc, g);
        drawRoom(dc, g);
        drawPlates(dc, g);
        drawHud(dc, g);
    }

    private function drawRail(dc as Dc, g as Game) as Void {
        var c = dc.getWidth() / 2;
        dc.setColor(Ui.RAIL_EDGE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(c, c, _radius + RAIL_HALF + 2);
        dc.setColor(Ui.RAIL, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(c, c, _radius + RAIL_HALF);
        dc.setColor(Ui.SLAT, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        for (var i = 0; i < ConveyorMath.STEPS; i += 10) {
            var p = (i + g.offset) % ConveyorMath.STEPS * 2;
            dc.drawLine(_slatIn[p], _slatIn[p + 1], _slatOut[p], _slatOut[p + 1]);
        }
        dc.setColor(Ui.RAIL_EDGE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(c, c, _radius - RAIL_HALF);
        dc.setColor(Ui.WOOD_DARK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(c, c, _radius - RAIL_HALF - 2);

        // Penanda jendela saji di tepi luar rel.
        dc.setPenWidth(5);
        for (var seat = 0; seat < g.state.seatCount(); seat++) {
            var deg = 360 - ConveyorMath.seatStep(seat, g.state.seatCount()) * 2;
            dc.setColor(g.slotAt(seat) >= 0 ? Ui.GOLD : Ui.MUTED, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(c, c, _radius + RAIL_HALF + 6, Graphics.ARC_COUNTER_CLOCKWISE, (deg - 14 + 360) % 360, (deg + 14) % 360);
        }
        dc.setPenWidth(1);
    }

    private function drawPlates(dc as Dc, g as Game) as Void {
        for (var i = 0; i < GameData.BELT_SLOTS; i++) {
            var dish = g.state.activeBeltPlates[i];
            if (dish >= 0) {
                var p = ConveyorMath.slotStep(g.offset, i) * 2;
                Ui.drawDish(dc, dish, _plates[p], _plates[p + 1], 1);
            }
        }
    }

    //! Tamu, meja, dan dekorasi di tempat tetap masing-masing.
    private function drawRoom(dc as Dc, g as Game) as Void {
        var c = dc.getWidth() / 2;
        var s = g.state;
        drawDecor(dc, s, 3, c - 54, 130);
        drawDecor(dc, s, 0, c, 128);
        drawDecor(dc, s, 4, c + 54, 130);
        drawDecor(dc, s, 1, c - 94, 196);
        drawDecor(dc, s, 5, c + 94, 192);

        var seats = s.seatCount();
        for (var seat = 0; seat < seats; seat++) {
            var guest = s.activeGuestIds[seat];
            if (guest < 0) {
                continue;
            }
            var x = seats == 1 ? c : (seat == 0 ? c - 33 : c + 33);
            var eating = g.mealTicks[seat] > 0;
            Ui.draw(dc, eating ? GameData.GUEST_HAPPY[guest] : GameData.GUEST_ART[guest], x, 186, 1);
        }

        var hinoki = DexBits.isSet(s.shownDecor, GameData.DECOR_HINOKI);
        dc.setColor(hinoki ? 0xFFD87C : Ui.RAIL_EDGE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(c - 114, 220, 228, 6);
        dc.setColor(hinoki ? 0xC2762C : Ui.RAIL, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(c - 112, 226, 224, 6);

        for (var seat = 0; seat < seats; seat++) {
            if (g.mealTicks[seat] > 0) {
                var x = seats == 1 ? c : (seat == 0 ? c - 33 : c + 33);
                Ui.draw(dc, GameData.SUSHI_ART[g.mealDish[seat]], x, 210, 1);
                Ui.draw(dc, Rez.Drawables.ic_heart, x + 24, 142 + g.mealTicks[seat], 1);
            }
        }
    }

    private function drawDecor(dc as Dc, s as GameState, id as Number, x as Number, y as Number) as Void {
        if (DexBits.isSet(s.shownDecor, id)) {
            Ui.draw(dc, GameData.DECOR_ART[id], x, y, 1);
        }
    }

    private function drawHud(dc as Dc, g as Game) as Void {
        Ui.iconLabel(dc, 92, Rez.Drawables.ic_coin, Ui.coins(g.state.sushiCoins), Ui.GOLD);

        var line = _message;
        var color = _messageColor;
        if (_messageLeft == 0) {
            if (g.slotAt(0) >= 0 || (g.state.seatCount() == 2 && g.slotAt(1) >= 0)) {
                line = _sNow;
                color = Ui.GOLD;
            } else {
                line = g.state.platesOnBelt() == 0 ? _sEmpty : _sWait;
                color = Ui.INK;
            }
        }
        Ui.label(dc, 250, line, color, false, 220);

        var c = dc.getWidth() / 2;
        dc.setColor(Ui.CARD, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(c - 54, MENU_TOP, 108, 30, 12);
        dc.setColor(Ui.MUTED, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[c - 42, MENU_TOP + 11], [c - 28, MENU_TOP + 11], [c - 35, MENU_TOP + 19]] as Array<Point2D>);
        dc.setColor(Ui.INK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(c + 10, MENU_TOP + 15, Ui.fontS, _sMenu, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

//! SELECT = Serve; UP, DOWN, tahan-UP, atau ketuk "Menu" = buka menu.
class MainDelegate extends WatchUi.BehaviorDelegate {
    private var _view as MainView;

    function initialize(view as MainView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    //! SELECT ditangani di sini, bukan di onSelect: onSelect juga dipicu ketukan layar, dan
    //! bila ia mengembalikan true, onTap (yang butuh koordinat) tidak pernah dipanggil.
    function onKey(evt as KeyEvent) as Boolean {
        if (evt.getKey() != WatchUi.KEY_ENTER) {
            return false;
        }
        _view.serve();
        return true;
    }

    function onTap(evt as ClickEvent) as Boolean {
        var xy = evt.getCoordinates();
        if (xy[1] >= _view.MENU_TOP - 10 && xy[1] <= _view.MENU_TOP + 40 && xy[0] > 125 && xy[0] < 265) {
            Nav.openMenu(true);
        } else {
            _view.serve();
        }
        return true;
    }

    function onNextPage() as Boolean {
        Nav.openMenu(true);
        return true;
    }

    function onPreviousPage() as Boolean {
        Nav.openMenu(true);
        return true;
    }

    function onMenu() as Boolean {
        Nav.openMenu(true);
        return true;
    }
}
