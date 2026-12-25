import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-01: the round screen is the lens. Slide the sky, line up the reticle, snap.
class TelescopeView extends WatchUi.View {
    private const FRAME_MS = 200; // 5 FPS
    private const SECTOR_PX = 240;
    private const RETICLE = 60;
    private const TOAST_FRAMES = 14;
    private const MINUTE_FRAMES = 300;

    private var _game as Game;
    private var _timer as Timer.Timer = new Timer.Timer();
    private var _field as StarField;
    private var _fieldLevel as Number;
    private var _accent as Number = Theme.TEXT;
    private var _layerText as String = "";
    private var _snapText as String = "";
    private var _frame as Number = 0;
    private var _slide as Number = 0; // pixels left until the sector is centered
    private var _flash as Number = 0;
    private var _shot as SnapResult or Null = null;
    private var _toast as Number = 0;
    private var _gained as Number = 0;
    private var _clearNight as Boolean = false;
    private var _spriteIds as Array<Number> = [0, 0] as Array<Number>;
    private var _sprites as Array<BitmapType or Null> = [null, null] as Array<BitmapType or Null>;

    function initialize(game as Game) {
        View.initialize();
        _game = game;
        _fieldLevel = game.data.activeLensLevel;
        _field = new StarField(_fieldLevel);
    }

    function onShow() as Void {
        if (_fieldLevel != _game.data.activeLensLevel) {
            _fieldLevel = _game.data.activeLensLevel;
            _field = new StarField(_fieldLevel);
        }
        _accent = Theme.layer(_fieldLevel)[3];
        _layerText = Catalog.layerName(_fieldLevel);
        _snapText = Theme.str(Rez.Strings.Snap);
        _slide = 0;
        _flash = 0;
        _shot = null;
        syncDay();
        _timer.start(method(:onTick), FRAME_MS, true);
    }

    function onHide() as Void {
        _timer.stop();
        _spriteIds = [0, 0] as Array<Number>;
        _sprites = [null, null] as Array<BitmapType or Null>;
        _game.save(); // remembers the sector you were looking at
    }

    //! Turns the lens by one sector. +1 = clockwise.
    function turn(step as Number) as Void {
        if (_flash > 0) {
            return;
        }
        _game.moveSector(step);
        _slide = step * SECTOR_PX * 11 / 20;
        WatchUi.requestUpdate();
    }

    //! Snaps when an object is in the sector. False means there was nothing to photograph.
    function trySnap() as Boolean {
        if (_flash > 0) {
            return true;
        }
        var shot = _game.snap(Clock.today(), Clock.clearNow());
        if (shot == null) {
            return false;
        }
        _shot = shot;
        _slide = 0;
        _flash = 3;
        Haptics.pulse(_game.data.hapticEnabled, 75, 120);
        WatchUi.requestUpdate();
        return true;
    }

    function onTick() as Void {
        _frame++;
        if (_toast > 0) {
            _toast--;
        }
        if (_frame % MINUTE_FRAMES == 0) {
            syncDay();
        }
        if (_slide != 0) {
            _slide = _slide * 3 / 10;
            if (_slide > -8 && _slide < 8) {
                _slide = 0;
            }
            if (_slide == 0 && _game.objectAt(_game.data.currentSector) > 0) {
                Haptics.pulse(_game.data.hapticEnabled, 40, 60);
            }
        }
        var shot = _shot;
        if (_flash > 0) {
            _flash--;
            if (_flash == 0 && shot != null) {
                _shot = null;
                var reveal = new ObjectView(_game, shot.id, shot);
                WatchUi.pushView(reveal, new ObjectDelegate(_game, reveal), WatchUi.SLIDE_UP);
                return;
            }
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var cx = dc.getWidth() / 2;
        var cy = dc.getHeight() / 2;
        var sector = _game.data.currentSector;
        var locked = _slide == 0 && (_shot != null || _game.objectAt(sector) > 0);

        Theme.clear(dc);
        _field.draw(dc, sector * SECTOR_PX - _slide, _frame);
        drawObjects(dc, cx, cy, sector);
        drawReticle(dc, cx, cy, locked);
        if (_flash > 0) {
            dc.setPenWidth(8);
            dc.setColor(Theme.TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(cx, cy, 160 - _flash * 28);
            dc.setPenWidth(1);
        }
        drawTube(dc, cx, cy, sector, locked);
        drawSignals(dc, cx, cy, sector);

        var heading = (sector * 30).format("%03d") + "\u00B0";
        Theme.text(dc, cx, 44, Theme.medium(), heading, locked ? Theme.GOLD : Theme.TEXT);
        if (_clearNight) {
            drawMoon(dc, cx - 50, 43);
        }
        Theme.text(dc, cx, 74, Theme.small(), _layerText, _accent);
        if (locked && _flash == 0) {
            Theme.text(dc, cx, 286, Theme.medium(), _snapText, Theme.GOLD);
        }
        if (_toast > 0) {
            Theme.text(dc, cx, 328, Theme.small(), Lang.format(Theme.str(Rez.Strings.StepsGain), [_gained]), Theme.GOLD);
        } else {
            Theme.balance(dc, cx, 328, _game.data.stardust);
        }
    }

    //! Claims steps, checks the calendar and the hour.
    private function syncDay() as Void {
        var day = Clock.today();
        _clearNight = Clock.clearNow();
        var gained = _game.claimSteps(Clock.steps(), day);
        if (gained > 0) {
            _gained = gained;
            _toast = TOAST_FRAMES;
        }
        _game.refreshSky(day, _clearNight);
    }

    //! At most two sprites are on screen (and in memory): the centered one and the one leaving.
    private function drawObjects(dc as Dc, cx as Number, cy as Number, sector as Number) as Void {
        var shot = _shot;
        var id = shot != null ? shot.id : _game.objectAt(sector);
        if (id > 0) {
            Sprites.draw(dc, sprite(id, 0), cx + _slide, cy, 3);
        }
        if (_slide != 0) {
            var side = _slide > 0 ? -1 : 1;
            var other = _game.objectAt(sector + side);
            if (other > 0) {
                Sprites.draw(dc, sprite(other, 1), cx + _slide + side * SECTOR_PX, cy, 3);
            }
        }
    }

    private function sprite(id as Number, slot as Number) as BitmapType {
        if (_spriteIds[slot] != id || _sprites[slot] == null) {
            _sprites[slot] = Sprites.load(id);
            _spriteIds[slot] = id;
        }
        return _sprites[slot] as BitmapType;
    }

    private function drawReticle(dc as Dc, cx as Number, cy as Number, locked as Boolean) as Void {
        var blink = locked && _frame % 4 == 3;
        dc.setColor(locked ? (blink ? Theme.TEXT : Theme.GOLD) : Theme.MUTED, Graphics.COLOR_TRANSPARENT);
        var r = RETICLE;
        for (var i = 0; i < 4; i++) {
            var sx = i % 2 == 0 ? -1 : 1;
            var sy = i < 2 ? -1 : 1;
            var x = cx + sx * r;
            var y = cy + sy * r;
            dc.fillRectangle(sx < 0 ? x : x - 15, y - 1, 16, 3);
            dc.fillRectangle(x - 1, sy < 0 ? y : y - 15, 3, 16);
        }
        dc.setColor(locked ? Theme.GOLD : Theme.RIM, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - r - 26, cy, 18, 1);
        dc.fillRectangle(cx + r + 9, cy, 18, 1);
        dc.fillRectangle(cx, cy - r - 18, 1, 10);
        dc.fillRectangle(cx, cy + r + 9, 1, 10);
    }

    //! Bezel = telescope tube, with one mark per sector like the hours on a dial.
    private function drawTube(dc as Dc, cx as Number, cy as Number, sector as Number, locked as Boolean) as Void {
        dc.setPenWidth(24);
        dc.setColor(Theme.TUBE, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, cx - 11);
        dc.setPenWidth(2);
        dc.setColor(Theme.RIM, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, cx - 23);
        dc.setPenWidth(1);

        var steps = _game.radarSteps();
        var target = steps == null ? -1 : SkySectorEngine.wrap(sector + steps);
        for (var i = 0; i < SkySectorEngine.SECTORS; i++) {
            var a = Math.toRadians(i * 30);
            var x = (cx + (cx - 11) * Math.sin(a)).toNumber();
            var y = (cy - (cx - 11) * Math.cos(a)).toNumber();
            var color = Theme.MUTED;
            var size = 3;
            if (i == target && _frame % 4 < 3) {
                color = Theme.RADAR;
                size = 7;
            }
            if (i == sector) {
                color = locked ? Theme.GOLD : Theme.TEXT;
                size = 7;
            }
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, size);
        }
    }

    //! Arrows beside the reticle: something is one sector away, or where the radar points.
    private function drawSignals(dc as Dc, cx as Number, cy as Number, sector as Number) as Void {
        if (_slide != 0 || _flash > 0) {
            return;
        }
        var steps = _game.radarSteps();
        for (var side = -1; side <= 1; side += 2) {
            var radar = steps != null && steps * side > 0;
            if (!radar && _game.objectAt(sector + side) == 0) {
                continue;
            }
            var x = cx + side * (126 + _frame % 3 * 4);
            dc.setColor(radar ? Theme.RADAR : _accent, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[x, cy - 10], [x + side * 10, cy], [x, cy + 10]] as Array<Graphics.Point2D>);
        }
    }

    private function drawMoon(dc as Dc, x as Number, y as Number) as Void {
        dc.setColor(Theme.GOLD, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, 9);
        dc.setColor(Theme.BG, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x + 5, y - 4, 8);
    }
}

class TelescopeDelegate extends InputBase {
    private var _game as Game;
    private var _view as TelescopeView;

    function initialize(game as Game, view as TelescopeView) {
        InputBase.initialize();
        _game = game;
        _view = view;
    }

    function onStep(step as Number) as Boolean {
        _view.turn(step);
        return true;
    }

    //! Swiping sideways turns the lens too, so only the Back button leaves the app.
    function onSideSwipe(step as Number) as Boolean {
        _view.turn(step);
        return true;
    }

    function onPick() as Boolean {
        return _view.trySnap() || onMenu();
    }

    function onTouch(x as Number, y as Number) as Boolean {
        return onPick();
    }

    function onMenu() as Boolean {
        var menu = new MenuView(_game);
        WatchUi.pushView(menu, new ListDelegate(menu), WatchUi.SLIDE_LEFT);
        return true;
    }
}
