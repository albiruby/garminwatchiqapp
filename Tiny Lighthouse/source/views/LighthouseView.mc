import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-01. Dark sea, sweeping beam, up to three visitors, shell balance and the bottom menu.
class LighthouseView extends WatchUi.View {
    enum MenuItem { MENU_NONE = -1, MENU_LOG, MENU_SHOP, MENU_LAMP, MENU_SETTINGS, MENU_COUNT }

    private const TICK_MS = 200;            // 5 FPS (NFR-001)
    private const PX = 3;                   // one sprite pixel on screen
    private const ANGLES = 72;              // lookup table: one entry per 5 degrees
    private const WAVES = 22;
    private const FOCUS_TICKS = 25;         // menu focus falls back to the sea after 5 s
    private const RESYNC_TICKS = 150;       // re-read the step counter every 30 s

    private var _timer as Timer.Timer = new Timer.Timer();
    private var _tick as Number = 0;
    private var _beam as Number = 0;
    private var _focus as Number = MENU_NONE;
    private var _focusUntil as Number = 0;
    private var _hint as String?;
    private var _hintUntil as Number = 0;

    // Filled once in onLayout().
    private var _cx as Number = 0;
    private var _w as Number = 0;
    private var _cos as Array<Float> = [] as Array<Float>;
    private var _sin as Array<Float> = [] as Array<Float>;
    private var _berths as Array<Array<Number>> = [] as Array<Array<Number>>;
    private var _waves as Array<Array<Number>> = [] as Array<Array<Number>>;
    private var _shell as SpriteBank.Sprite = [] as Array;
    private var _icons as Array<BufferedBitmap> = [] as Array<BufferedBitmap>;

    // Rebuilt when the harbor changes.
    private var _sea as Number = Palette.NIGHT;
    private var _beamColors as Array<Number> = [0, 0, 0] as Array<Number>;
    private var _island as BufferedBitmap?;
    private var _spriteIds as Array<Number> = [Catalog.EMPTY, Catalog.EMPTY, Catalog.EMPTY] as Array<Number>;
    private var _lit as Array<BufferedBitmap?> = [null, null, null] as Array<BufferedBitmap?>;
    private var _dim as Array<BufferedBitmap?> = [null, null, null] as Array<BufferedBitmap?>;

    function initialize() {
        View.initialize();
    }

    function onLayout(dc as Dc) as Void {
        if (_w != 0) { return; }
        _w = dc.getWidth();
        _cx = _w / 2;
        for (var i = 0; i < ANGLES; i++) {
            var a = i * 2 * Math.PI / ANGLES;
            _cos.add((_cx * Math.cos(a)).toFloat());
            _sin.add((_cx * Math.sin(a)).toFloat());
        }
        for (var i = 0; i < HarborSpawnEngine.SLOT_STEPS.size(); i++) {
            var a = HarborSpawnEngine.SLOT_STEPS[i] * 2;
            _berths.add([_cx + (_cos[a] * 0.55).toNumber(), _cx + (_sin[a] * 0.55).toNumber()] as Array<Number>);
        }
        // Wave dashes scattered by the golden angle: [x, y, angle index].
        for (var i = 0; i < WAVES; i++) {
            var a = (i * 55 / 2) % ANGLES;
            var r = 0.42 + 0.52 * ((i * 7) % WAVES) / WAVES;
            _waves.add([_cx + (_cos[a] * r).toNumber(), _cx + (_sin[a] * r).toNumber(), a] as Array<Number>);
        }
        _shell = SpriteBank.load(Rez.JsonData.shell);
        var icons = [Rez.JsonData.icLog, Rez.JsonData.icShop, Rez.JsonData.icLamp, Rez.JsonData.icGear] as Array<ResourceId>;
        for (var i = 0; i < icons.size(); i++) {
            _icons.add(SpriteBank.render(SpriteBank.load(icons[i]), PX, null, 0));
        }
    }

    function onShow() as Void {
        var s = harbor();
        _focus = MENU_NONE;
        _sea = Palette.currentSea();
        var lamp = Palette.LAMPS[s.lamp];
        _beamColors = [Palette.blend(_sea, lamp[0], 24), Palette.blend(_sea, lamp[1], 42), Palette.blend(_sea, lamp[2], 72)] as Array<Number>;
        _island = buildIsland(s);
        for (var i = 0; i < _spriteIds.size(); i++) { _spriteIds[i] = Catalog.EMPTY; }
        syncSteps();
        _timer.start(method(:onTick), TICK_MS, true);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTick() as Void {
        _tick++;
        _beam = (_beam + 1) % HarborSpawnEngine.BEAM_STEPS;
        if (_focus != MENU_NONE && _tick >= _focusUntil) { _focus = MENU_NONE; }
        if (_tick % RESYNC_TICKS == 0) { syncSteps(); }
        WatchUi.requestUpdate();
    }

    //! Greet the visitor in the light. A miss costs nothing, it only shows a hint.
    function greet() as Void {
        var s = harbor();
        var slot = HarborSpawnEngine.litSlot(s, _beam);
        if (slot == Catalog.EMPTY) {
            if (s.visitorCount() > 0) {
                _hint = Ui.str(Rez.Strings.WaitBeam);
                _hintUntil = _tick + 8;
            }
            return;
        }
        var id = s.sea[slot];
        var isNew = HarborSpawnEngine.claim(s, slot);
        StorageManager.save(s);
        Ui.buzz(s, 40, isNew ? 120 : 60);
        var view = new RevealView(id, isNew);
        WatchUi.pushView(view, new RevealDelegate(), WatchUi.SLIDE_IMMEDIATE);
    }

    function focus() as Number {
        return _focus;
    }

    //! Step through sea -> log -> shop -> lamp -> settings and round again.
    function moveFocus(by as Number) as Void {
        _focus = (_focus + 1 + by + MENU_COUNT + 1) % (MENU_COUNT + 1) - 1;
        _focusUntil = _tick + FOCUS_TICKS;
        WatchUi.requestUpdate();
    }

    function clearFocus() as Void {
        _focus = MENU_NONE;
        WatchUi.requestUpdate();
    }

    //! Menu item under a tap, or MENU_NONE for the sea.
    function menuAt(x as Number, y as Number) as Number {
        if (y < iconY() - 30) { return MENU_NONE; }
        var item = (x - _cx + 2 * iconGap()) / iconGap();
        return item < 0 ? 0 : (item >= MENU_COUNT ? MENU_COUNT - 1 : item);
    }

    function open(item as Number) as Void {
        if (item == MENU_LOG) {
            var view = new LogView();
            WatchUi.pushView(view, new LogDelegate(view), WatchUi.SLIDE_IMMEDIATE);
        } else if (item == MENU_SHOP || item == MENU_LAMP) {
            var s = harbor();
            var view = new ShopView(item == MENU_LAMP ? s.lamp : KeeperShop.firstUnowned(s));
            WatchUi.pushView(view, new ShopDelegate(view), WatchUi.SLIDE_IMMEDIATE);
        } else if (item == MENU_SETTINGS) {
            var view = new SettingsView();
            WatchUi.pushView(view, new SettingsDelegate(view), WatchUi.SLIDE_IMMEDIATE);
        }
    }

    function onUpdate(dc as Dc) as Void {
        var s = harbor();
        dc.setColor(_sea, _sea);
        dc.clear();
        drawBeam(dc);
        drawWaves(dc);
        var island = _island;
        if (island != null) { dc.drawBitmap(_cx - island.getWidth() / 2, _cx - 5 * PX - PX / 2, island); }
        var lit = HarborSpawnEngine.litSlot(s, _beam);
        for (var i = 0; i < s.sea.size(); i++) {
            if (s.sea[i] != Catalog.EMPTY) { drawVisitor(dc, i, s.sea[i], i == lit); }
        }
        drawHud(dc, s, lit);
    }

    private function syncSteps() as Void {
        var s = harbor();
        if (HarborSpawnEngine.sync(s, StepEconomy.currentSteps(), StepEconomy.today())) { StorageManager.save(s); }
    }

    //! Island, placed decor and tower flattened into one bitmap. The lamp room (sprite row 5)
    //! lands exactly on the screen centre, where the beam starts.
    private function buildIsland(s as HarborState) as BufferedBitmap {
        var bitmap = SpriteBank.canvas(38 * PX, 35 * PX);
        var dc = bitmap.getDc();
        SpriteBank.draw(dc, SpriteBank.load(Rez.JsonData.island), 0, 19 * PX, PX, null, 0);
        var spots = [[1, 9], [26, 14], [3, 25], [25, 23]] as Array<Array<Number>>;
        for (var i = 0; i < 2; i++) { drawDecor(dc, s, i, spots[i]); }
        SpriteBank.draw(dc, SpriteBank.tower(s.tower), 11 * PX, 0, PX, null, 0);
        for (var i = 2; i < 4; i++) { drawDecor(dc, s, i, spots[i]); }
        return bitmap;
    }

    private function drawDecor(dc as Dc, s as HarborState, i as Number, spot as Array<Number>) as Void {
        if ((s.decorPlaced & (1 << i)) != 0) {
            SpriteBank.draw(dc, SpriteBank.decor(i), spot[0] * PX, spot[1] * PX, PX, null, 0);
        }
    }

    //! FR-001: three nested wedges read from the lookup table.
    private function drawBeam(dc as Dc) as Void {
        wedge(dc, _beamColors[0], 4, 1.0);
        wedge(dc, _beamColors[1], 2, 0.92);
        wedge(dc, _beamColors[2], 1, 0.5);
    }

    private function wedge(dc as Dc, color as Number, half as Number, reach as Float) as Void {
        var mid = _beam * ANGLES / HarborSpawnEngine.BEAM_STEPS + ANGLES;
        var points = [[_cx, _cx]] as Array<Graphics.Point2D>;
        for (var d = -half; d <= half; d++) {
            var a = (mid + d) % ANGLES;
            points.add([_cx + _cos[a] * reach, _cx + _sin[a] * reach]);
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(points);
    }

    private function drawWaves(dc as Dc) as Void {
        var calm = Palette.blend(_sea, Palette.FOAM, 26);
        var bright = Palette.blend(_sea, Palette.LAMPS[harbor().lamp][2], 90);
        var mid = _beam * ANGLES / HarborSpawnEngine.BEAM_STEPS;
        for (var i = 0; i < _waves.size(); i++) {
            var wave = _waves[i];
            var phase = (_tick / 4 + i) % 4;
            if (phase == 0) { continue; }
            var off = (wave[2] - mid + ANGLES) % ANGLES;
            dc.setColor(off <= 3 || off >= ANGLES - 3 ? bright : calm, Graphics.COLOR_TRANSPARENT);
            var len = phase == 2 ? 6 * PX : 3 * PX;
            dc.fillRectangle(wave[0] - len / 2, wave[1], len, PX);
        }
        // Foam breathing around the shore.
        var swell = (_tick / 5) % 2 * PX;
        dc.setColor(calm, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(PX);
        dc.drawEllipse(_cx, _cx + 22 * PX, 20 * PX + swell, 8 * PX + swell);
        dc.setPenWidth(1);
        // Starry night: tiny reflections that twinkle.
        if (_sea == Palette.NIGHT) {
            dc.setColor(Palette.blend(_sea, Palette.TEXT, 45), Graphics.COLOR_TRANSPARENT);
            for (var i = 0; i < _waves.size(); i += 2) {
                if ((_tick / 6 + i) % 5 != 0) { dc.fillRectangle(_w - _waves[i][1], _waves[i][0], PX, PX); }
            }
        }
    }

    private function drawVisitor(dc as Dc, slot as Number, id as Number, isLit as Boolean) as Void {
        if (_spriteIds[slot] != id) {
            var sprite = SpriteBank.entry(id);
            _lit[slot] = SpriteBank.render(sprite, PX, null, 0);
            _dim[slot] = SpriteBank.render(sprite, PX, _sea, 58);
            _spriteIds[slot] = id;
        }
        var bitmap = isLit ? _lit[slot] : _dim[slot];
        if (bitmap == null) { return; }
        var x = _berths[slot][0];
        var y = _berths[slot][1] + ((_tick + slot * 3) / 4 % 2) * PX;
        dc.drawBitmap(x - bitmap.getWidth() / 2, y - bitmap.getHeight() / 2, bitmap);
        if (isLit) {
            dc.setColor(Palette.TEXT, Graphics.COLOR_TRANSPARENT);
            sparkle(dc, x - 13 * PX, y - (8 + _tick % 3) * PX);
            sparkle(dc, x + 13 * PX, y + (4 - _tick % 3) * PX);
        }
    }

    private function sparkle(dc as Dc, x as Number, y as Number) as Void {
        dc.fillRectangle(x - PX, y, 3 * PX, PX);
        dc.fillRectangle(x, y - PX, PX, 3 * PX);
    }

    private function iconY() as Number { return _cx + _w * 36 / 100; }
    private function iconGap() as Number { return 48; }

    //! Always drawn last and on sea-coloured pills, so the beam never washes the text out.
    private function drawHud(dc as Dc, s as HarborState, lit as Number) as Void {
        Ui.shells(dc, _w * 8 / 100, s.shells.toString(), _shell, _sea);

        var y = iconY();
        dc.setColor(_sea, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(_cx - 2 * iconGap(), y - 21, 4 * iconGap(), 42, 21);
        for (var i = 0; i < _icons.size(); i++) {
            var x = _cx + (2 * i - 3) * iconGap() / 2;
            if (i == _focus) {
                dc.setColor(Palette.LAMPS[s.lamp][1], Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(x - 23, y - 23, 46, 46, 9);
                dc.setColor(_sea, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(x - 20, y - 20, 40, 40, 6);
            }
            dc.drawBitmap(x - _icons[i].getWidth() / 2, y - _icons[i].getHeight() / 2, _icons[i]);
        }

        var hint = hintText(s, lit);
        if (hint != null) { Ui.pill(dc, _cx + _w * 26 / 100, Ui.small(), hint, Palette.TEXT, _sea); }
    }

    private function hintText(s as HarborState, lit as Number) as String? {
        if (_focus != MENU_NONE) {
            var labels = [Rez.Strings.MenuLog, Rez.Strings.MenuShop, Rez.Strings.MenuLamp, Rez.Strings.MenuSettings] as Array<ResourceId>;
            return Ui.str(labels[_focus]);
        }
        if (lit != Catalog.EMPTY) { return Ui.str(Rez.Strings.Greet); }
        if (_hint != null && _tick < _hintUntil) { return _hint; }
        if (s.visitorCount() == 0) {
            return Ui.format(Rez.Strings.StepsToGo, StepEconomy.STEPS_PER_VISITOR - s.carrySteps);
        }
        return null;
    }
}

class LighthouseDelegate extends WatchUi.BehaviorDelegate {
    private var _view as LighthouseView;

    function initialize(view as LighthouseView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.moveFocus(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.moveFocus(-1);
        return true;
    }

    // Enter and tap are handled apart (not in onSelect) because a tap carries a position.
    function onKey(event as KeyEvent) as Boolean {
        if (event.getKey() != WatchUi.KEY_ENTER) { return false; }
        if (_view.focus() == LighthouseView.MENU_NONE) {
            _view.greet();
        } else {
            _view.open(_view.focus());
        }
        return true;
    }

    function onTap(event as ClickEvent) as Boolean {
        var at = event.getCoordinates();
        var item = _view.menuAt(at[0], at[1]);
        if (item == LighthouseView.MENU_NONE) {
            _view.greet();
        } else {
            _view.open(item);
        }
        return true;
    }

    function onMenu() as Boolean {
        _view.open(LighthouseView.MENU_SETTINGS);
        return true;
    }

    function onBack() as Boolean {
        if (_view.focus() == LighthouseView.MENU_NONE) { return false; }
        _view.clearFocus();
        return true;
    }
}
