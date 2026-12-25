import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Timer;
import Toybox.WatchUi;

//! Shown once, when the 24th souvenir is found: all planets circle the rocket.
class CelebrationView extends WatchUi.View {
    private var _timer as Timer.Timer;
    private var _rocket as RocketArt;
    private var _tick as Number = 0;

    function initialize(state as GameState) {
        View.initialize();
        _timer = new Timer.Timer();
        _rocket = new RocketArt(state);
    }

    function onShow() as Void {
        _timer.start(method(:onFrame), 200, true);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onFrame() as Void {
        _tick++;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc);
        Ui.stars(dc, _tick * 3);
        for (var i = 0; i < MissionLogic.PLANET_COUNT; i++) {
            var angle = Math.toRadians(i * 45 + _tick * 2);
            PlanetArt.draw(dc, i, 195 + (150 * Math.cos(angle)).toNumber(), 195 + (150 * Math.sin(angle)).toNumber(), 10, 2);
        }
        _rocket.draw(dc, 195, 88, 3, 6, _tick);
        Ui.text(dc, 195, 216, Ui.medium(), Ui.GOLD, Names.text(Rez.Strings.Explorer1), Ui.CENTER);
        Ui.text(dc, 195, 248, Ui.large(), Ui.WHITE, Names.text(Rez.Strings.Explorer2), Ui.CENTER);
        Ui.text(dc, 195, 282, Ui.small(), Ui.GREEN, "24/24", Ui.CENTER);
    }
}

class CelebrationDelegate extends WatchUi.BehaviorDelegate {
    private var _state as GameState;

    function initialize(state as GameState) {
        BehaviorDelegate.initialize();
        _state = state;
    }

    function onSelect() as Boolean {
        var map = new MapView(_state);
        WatchUi.switchToView(map, new ListDelegate(map), WatchUi.SLIDE_UP);
        return true;
    }
}
