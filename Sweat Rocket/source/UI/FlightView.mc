import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-01: the flight deck. IGNITE burns all fuel; the save is written the moment it is
//! pressed, so the 1.5 s animation only plays back something that already happened.
class FlightView extends WatchUi.View {
    //! 6 frames per second
    private const FRAME_MS = 167;
    private const BOOST_FRAMES = 9;
    private const TOAST_FRAMES = 12;
    private const COLLECT_FRAMES = 360;

    private var _state as GameState;
    private var _timer as Timer.Timer;
    private var _rocket as RocketArt;
    private var _tick as Number = 0;
    private var _starOffset as Number = 0;

    //! Frames left in the IGNITE animation; 0 = cruising.
    private var _boost as Number = 0;
    private var _boostPlanet as Number = 0;
    private var _boostFrom as Number = 0;
    private var _boostTo as Number = 0;
    private var _landing as LandingResult?;

    private var _toast as ResourceId?;
    private var _toastFrames as Number = 0;

    function initialize(state as GameState) {
        View.initialize();
        _state = state;
        _timer = new Timer.Timer();
        _rocket = new RocketArt(state);
    }

    function onShow() as Void {
        _rocket = new RocketArt(_state);
        collectFuel();
        _timer.start(method(:onFrame), FRAME_MS, true);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function getState() as GameState {
        return _state;
    }

    private function collectFuel() as Void {
        var day = _state.lastStepDate;
        if (FuelEngine.collectFromWatch(_state) > 0 || day != _state.lastStepDate) {
            save();
        }
    }

    private function save() as Void {
        if (!StorageManager.save(_state)) {
            showToast(Rez.Strings.SaveFailed);
        }
    }

    private function showToast(id as ResourceId) as Void {
        _toast = id;
        _toastFrames = TOAST_FRAMES;
    }

    function ignite() as Void {
        if (_boost > 0) {
            return;
        }
        if (!MissionLogic.canIgnite(_state)) {
            showToast(Rez.Strings.NoFuel);
            WatchUi.requestUpdate();
            return;
        }
        _boostPlanet = _state.activePlanetId;
        _boostFrom = _state.missionProgressMeters;
        _landing = MissionLogic.ignite(_state, Math.rand());
        _boostTo = _landing != null ? MissionLogic.targetMeters(_boostPlanet) : _state.missionProgressMeters;
        _boost = BOOST_FRAMES;
        save();
        Ui.vibrate(_state, [
            new Attention.VibeProfile(50, 300),
            new Attention.VibeProfile(75, 400),
            new Attention.VibeProfile(100, 800)
        ] as Array<Attention.VibeProfile>);
        WatchUi.requestUpdate();
    }

    function isBoosting() as Boolean {
        return _boost > 0;
    }

    function onFrame() as Void {
        _tick++;
        _starOffset += _boost > 0 ? 14 : 1;
        if (_toastFrames > 0) {
            _toastFrames--;
        }
        if (_boost > 0) {
            _boost--;
            var landing = _landing;
            if (_boost == 0 && landing != null) {
                _landing = null;
                var view = new LandingView(_state, landing);
                WatchUi.pushView(view, new LandingDelegate(view), WatchUi.SLIDE_UP);
                return;
            }
        } else if (_tick % COLLECT_FRAMES == 0) {
            collectFuel();
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var boosting = _boost > 0;
        var planetId = boosting ? _boostPlanet : _state.activePlanetId;
        var target = MissionLogic.targetMeters(planetId);
        var progress = boosting
            ? _boostTo - (_boostTo - _boostFrom) * _boost / BOOST_FRAMES
            : _state.missionProgressMeters;
        var fuel = boosting ? 0 : MissionLogic.availableFuel(_state);

        Ui.clear(dc);
        Ui.stars(dc, _starOffset);

        // ring: flown so far, then the stretch the waiting fuel will cover
        var reach = progress + fuel < target ? progress + fuel : target;
        Ui.ring(dc, 0, target, target, Ui.TRACK);
        Ui.ring(dc, progress, reach, target, 0x8A5A1A);
        Ui.ring(dc, 0, progress, target, Ui.ORANGE);

        PlanetArt.draw(dc, planetId, 195, 46, 11, 2);
        Ui.text(dc, 195, 84, Ui.small(), Ui.MUTED, PlanetNames.get(planetId), Ui.CENTER);
        var line = boosting
            ? PlanetNames.distance(target - progress)
            : PlanetNames.remaining(_state);
        Ui.text(dc, 195, 111, Ui.medium(), Ui.WHITE, line, Ui.CENTER);

        var shake = boosting ? (_tick % 2) * 4 - 2 : 0;
        _rocket.draw(dc, 195 + shake, 134, 4, boosting ? 15 : 5, _tick);

        Ui.coin(dc, 84, 176);
        Ui.text(dc, 84, 202, Ui.small(), Ui.GOLD, _state.starCoins.toString(), Ui.CENTER);
        drawSouvenirCount(dc);

        if (!boosting) {
            drawButton(dc, fuel);
        }
    }

    private function drawSouvenirCount(dc as Dc) as Void {
        var owned = MissionLogic.countBits(_state.souvenirsBitmask);
        Ui.text(dc, 306, 176, Ui.small(), Ui.GREEN, owned.toString(), Ui.CENTER);
        Ui.text(dc, 306, 202, Ui.small(), Ui.MUTED, "/24", Ui.CENTER);
    }

    private function drawButton(dc as Dc, fuel as Number) as Void {
        var toast = _toast;
        if (toast != null && _toastFrames > 0) {
            Ui.text(dc, 195, 303, Ui.medium(), Ui.GOLD, Names.text(toast), Ui.CENTER);
            return;
        }
        var ready = fuel > 0;
        dc.setColor(ready ? Ui.ORANGE : Ui.PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(111, 282, 168, 42);
        dc.fillRectangle(107, 286, 176, 34);
        Ui.text(dc, 195, 303, Ui.medium(), ready ? Ui.BG : Ui.MUTED, Names.text(Rez.Strings.Ignite), Ui.CENTER);
        if (ready) {
            Ui.text(dc, 195, 341, Ui.small(), Ui.ORANGE, "+" + PlanetNames.distance(fuel), Ui.CENTER);
        }
    }
}

//! Select = IGNITE, Up = Solar Map, Down = menu. Taps and the Select key are handled
//! separately because onSelect() would fire for both.
class FlightDelegate extends WatchUi.BehaviorDelegate {
    private var _view as FlightView;

    function initialize(view as FlightView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onKey(event as KeyEvent) as Boolean {
        if (event.getKey() == WatchUi.KEY_ENTER) {
            _view.ignite();
            return true;
        }
        return false;
    }

    function onTap(event as ClickEvent) as Boolean {
        _view.ignite();
        return true;
    }

    function onPreviousPage() as Boolean {
        return open(new MapView(_view.getState()));
    }

    function onNextPage() as Boolean {
        return open(new MenuView(_view.getState()));
    }

    function onMenu() as Boolean {
        return onNextPage();
    }

    private function open(list as ListView) as Boolean {
        if (!_view.isBoosting()) {
            WatchUi.pushView(list, new ListDelegate(list), WatchUi.SLIDE_IMMEDIATE);
        }
        return true;
    }
}
