import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-01 Mountain Climb: the active peak, the trail and the climber.
class MountainView extends WatchUi.View {
    const FRAME_MS = 200;       // 5 frames per second
    const CLIMB_FRAMES = 12;
    const RING_RADIUS = 190;

    // Bottom menu. Focus 0 is the climb itself.
    const FOCUS_CLIMB = 0;
    const FOCUS_PEAKS = 1;
    const FOCUS_LOG = 2;
    const FOCUS_SHOP = 3;
    const ICON_Y = 356;
    const ICON_GAP = 56;

    private var _path as MountainPath;
    private var _timer as Timer.Timer;
    private var _icons as Array<Array<Number>>;
    private var _tent as Array<Number>;
    private var _climber as Climber?;
    private var _scene as Graphics.BufferedBitmapReference?;
    private var _sceneKey as Number = -1;
    private var _focus as Number = 0;
    private var _tick as Number = 0;
    private var _shownPeak as Number = -1;
    private var _shownMeters as Number = 0;   // where the climber is drawn; catches up with the state
    private var _climbStep as Number = 1;

    function initialize() {
        View.initialize();
        _path = new MountainPath();
        _timer = new Timer.Timer();
        _icons = [
            Sprite.icon(Rez.JsonData.IconPeaks), Sprite.icon(Rez.JsonData.IconFlag), Sprite.icon(Rez.JsonData.IconShop)
        ];
        _tent = Sprite.icon(Rez.JsonData.Tent);
    }

    function onShow() as Void {
        var app = getApp();
        var state = app.state();
        if (_shownPeak == -1) {
            _shownPeak = state.activePeakId;
            _shownMeters = state.peakProgressMeters;
        }
        app.refresh();
        state = app.state();
        // A new peak starts from the foot, even when overflow already moved it up.
        if (_shownPeak != state.activePeakId || _shownMeters > state.peakProgressMeters) {
            _shownPeak = state.activePeakId;
            _shownMeters = 0;
        }
        startClimb();
        _climber = new Climber(state);
        _timer.start(method(:onTimer), FRAME_MS, true);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTimer() as Void {
        var state = getApp().state();
        _tick++;
        if (_shownMeters < state.peakProgressMeters) {
            _shownMeters += _climbStep;
            if (_shownMeters > state.peakProgressMeters) {
                _shownMeters = state.peakProgressMeters;
            }
        } else {
            claim();
        }
        WatchUi.requestUpdate();
    }

    function moveFocus(step as Number) as Void {
        _focus = (_focus + step + 4) % 4;
        WatchUi.requestUpdate();
    }

    function select() as Void {
        activate(_focus);
    }

    function tap(x as Number, y as Number) as Void {
        if (y < ICON_Y - 28) {
            activate(FOCUS_CLIMB);
        } else if (x < 195 - ICON_GAP / 2) {
            activate(FOCUS_PEAKS);
        } else if (x < 195 + ICON_GAP / 2) {
            activate(FOCUS_LOG);
        } else {
            activate(FOCUS_SHOP);
        }
    }

    private function activate(focus as Number) as Void {
        _focus = focus;
        if (focus == FOCUS_PEAKS) {
            Menus.openPeaks();
        } else if (focus == FOCUS_LOG) {
            Menus.openLog();
        } else if (focus == FOCUS_SHOP) {
            Menus.openShop();
        } else {
            // Pick up fresh steps, skip the walk and claim right away.
            var state = getApp().refresh();
            _shownMeters = state.peakProgressMeters;
            if (!claim() && waitingForPeak(state)) {
                Menus.openPeaks();
            }
            WatchUi.requestUpdate();
        }
    }

    //! Pays and shows new camps or a summit. Returns false if there are none.
    private function claim() as Boolean {
        var app = getApp();
        var state = app.state();
        var rewards = SummitLogic.claimRewards(state);
        if (rewards == SummitLogic.REWARD_NONE) {
            return false;
        }
        app.save();
        var view = new RevealView(rewards, state.activePeakId);
        WatchUi.pushView(view, new RevealDelegate(view), WatchUi.SLIDE_UP);
        return true;
    }

    private function waitingForPeak(state as ClimbState) as Boolean {
        return SummitLogic.isSummited(state, state.activePeakId) && !SummitLogic.allPeaksDone(state);
    }

    private function startClimb() as Void {
        var distance = getApp().state().peakProgressMeters - _shownMeters;
        _climbStep = (distance + CLIMB_FRAMES - 1) / CLIMB_FRAMES;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var state = getApp().state();
        var peakId = state.activePeakId;
        var target = PeakCatalog.targetMeters(peakId);
        var climbing = _shownMeters < state.peakProgressMeters;

        drawScene(dc, peakId, PeakArt.skyLevel(peakId, _shownMeters));
        dc.setColor(PeakArt.TRAIL_DONE, Graphics.COLOR_TRANSPARENT);
        PeakArt.drawTrail(dc, _path, _shownMeters, target);
        drawCamps(dc, peakId);
        if (SummitLogic.isSummited(state, peakId)) {
            PeakArt.drawFlag(dc, peakId, 217, MountainShape.APEX_Y + 6, 3, _tick);
        }
        var foot = _path.pointAt(_shownMeters, target);
        var climber = _climber;
        if (climber != null) {
            climber.draw(dc, foot[0], foot[1] + 4, 2, climbing ? _tick % 2 : (_tick / 4) % 2);
        }
        PeakArt.drawWeather(dc, _shownMeters, orDay(state.lastStepDate), _tick);
        drawRing(dc, _shownMeters, target);

        Ui.center(dc, 46, _shownMeters + " / " + target + " m", 1, 210, Ui.WHITE);
        Ui.center(dc, 304, Names.peak(peakId), 0, 300, Ui.SOFT);
        Ui.center(dc, 328, statusLine(state), 1, 268, _focus == FOCUS_CLIMB ? Ui.GOLD : Ui.WHITE);
        drawMenu(dc);
    }

    private function statusLine(state as ClimbState) as String {
        if (_focus == FOCUS_PEAKS) {
            return Ui.str(Rez.Strings.MenuPeaks);
        } else if (_focus == FOCUS_LOG) {
            return Ui.str(Rez.Strings.MenuLog);
        } else if (_focus == FOCUS_SHOP) {
            return Ui.str(Rez.Strings.MenuShop);
        } else if (SummitLogic.allPeaksDone(state)) {
            return Ui.str(Rez.Strings.Grand);
        } else if (waitingForPeak(state)) {
            return Ui.str(Rez.Strings.PickPeak);
        }
        var goal = SummitLogic.nextGoal(state.activePeakId, _shownMeters);
        var name = goal == SummitLogic.CAMP_COUNT
            ? Ui.str(Rez.Strings.Summit) : Ui.format(Rez.Strings.Camp, [goal + 1]);
        return name + ": " + Ui.format(Rez.Strings.ToGo,
            [SummitLogic.metersToNextGoal(state.activePeakId, _shownMeters)]);
    }

    //! Sky and mountain change rarely, so they are drawn once into a bitmap.
    private function drawScene(dc as Graphics.Dc, peakId as Number, level as Number) as Void {
        var bitmap = _scene != null ? (_scene as Graphics.BufferedBitmapReference).get() : null;
        if (bitmap == null) {
            _sceneKey = -1;
            try {
                _scene = Graphics.createBufferedBitmap({:width => 390, :height => 390});
                bitmap = (_scene as Graphics.BufferedBitmapReference).get();
            } catch (e) {
                _scene = null;
            }
        }
        if (!(bitmap instanceof Graphics.BufferedBitmap)) {
            PeakArt.drawScene(dc, peakId, level, _path);
            return;
        }
        var key = peakId * PeakArt.SKY_LEVELS + level;
        if (key != _sceneKey) {
            PeakArt.drawScene(bitmap.getDc(), peakId, level, _path);
            _sceneKey = key;
        }
        dc.drawBitmap(0, 0, bitmap);
    }

    private function drawCamps(dc as Graphics.Dc, peakId as Number) as Void {
        for (var camp = 0; camp < SummitLogic.CAMP_COUNT; camp++) {
            var p = _path.pointAt(camp + 1, SummitLogic.CAMP_COUNT + 1);
            if (_shownMeters >= SummitLogic.campMeters(peakId, camp)) {
                Sprite.drawCentered(dc, _tent, p[0], p[1] - 6, 2);
            } else {
                dc.setColor(PeakArt.TRAIL, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(p[0] - 8, p[1] - 8, 16, 16);
                dc.setColor(Ui.SOFT, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(p[0] - 5, p[1] - 5, 10, 10);
            }
        }
    }

    //! Altitude ring around the bezel, clockwise from the top.
    private function drawRing(dc as Graphics.Dc, meters as Number, target as Number) as Void {
        dc.setPenWidth(6);
        dc.setColor(Ui.PANEL, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(195, 195, RING_RADIUS);
        dc.setColor(Ui.GOLD, Graphics.COLOR_TRANSPARENT);
        var degrees = 360 * meters / target;
        if (degrees >= 360) {
            dc.drawCircle(195, 195, RING_RADIUS);
        } else if (degrees > 0) {
            dc.drawArc(195, 195, RING_RADIUS, Graphics.ARC_CLOCKWISE, 90, 90 - degrees);
        }
        dc.setPenWidth(1);
    }

    private function drawMenu(dc as Graphics.Dc) as Void {
        for (var i = 0; i < 3; i++) {
            var x = 195 + (i - 1) * ICON_GAP;
            if (_focus == i + 1) {
                dc.setColor(0x3A4C7E, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x - 18, ICON_Y - 13, 36, 26);
            }
            Sprite.drawCentered(dc, _icons[i], x, ICON_Y, 2);
        }
    }

    private function orDay(day as Number?) as Number {
        return day == null ? 1 : day;
    }
}

//! UP/DOWN or swipe move the focus, START or tap activates.
class MountainDelegate extends WatchUi.BehaviorDelegate {
    private var _view as MountainView;

    function initialize(view as MountainView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    // START arrives here because onSelect is not handled; a tap goes to onTap,
    // which needs its position.
    function onKey(event as WatchUi.KeyEvent) as Boolean {
        if (event.getKey() == WatchUi.KEY_ENTER) {
            _view.select();
            return true;
        }
        return false;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        var at = event.getCoordinates();
        _view.tap(at[0], at[1]);
        return true;
    }

    function onNextPage() as Boolean {
        _view.moveFocus(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.moveFocus(-1);
        return true;
    }
}
