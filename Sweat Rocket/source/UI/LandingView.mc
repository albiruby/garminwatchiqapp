import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-02: the rocket comes down, a flag goes up, then the souvenir and coins are shown.
class LandingView extends WatchUi.View {
    private const FRAME_MS = 167;
    private const TOUCHDOWN = 8;
    private const REVEAL = 12;
    private const LAST_FRAME = 16;

    private var _state as GameState;
    private var _result as LandingResult;
    private var _timer as Timer.Timer;
    private var _rocket as RocketArt;
    private var _souvenir as Sprite;
    private var _frame as Number = 0;

    function initialize(state as GameState, result as LandingResult) {
        View.initialize();
        _state = state;
        _result = result;
        _timer = new Timer.Timer();
        _rocket = new RocketArt(state);
        _souvenir = new Sprite(SpriteData.SOUVENIRS[result.souvenirId], SpriteData.SOUVENIR_W);
    }

    function onShow() as Void {
        if (_frame < LAST_FRAME) {
            _timer.start(method(:onFrame), FRAME_MS, true);
        }
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onFrame() as Void {
        _frame++;
        if (_frame == TOUCHDOWN) {
            Ui.vibrate(_state, [new Attention.VibeProfile(100, 300)] as Array<Attention.VibeProfile>);
        }
        if (_frame >= LAST_FRAME) {
            _timer.stop();
        }
        WatchUi.requestUpdate();
    }

    //! First press skips the animation, the next one moves on (24/24 party, then the map).
    function next() as Void {
        if (_frame < REVEAL) {
            _frame = REVEAL;
            WatchUi.requestUpdate();
        } else if (!_result.isDuplicate && MissionLogic.isCollectionComplete(_state)) {
            var party = new CelebrationView(_state);
            WatchUi.switchToView(party, new CelebrationDelegate(_state), WatchUi.SLIDE_UP);
        } else {
            var map = new MapView(_state);
            WatchUi.switchToView(map, new ListDelegate(map), WatchUi.SLIDE_UP);
        }
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc);
        Ui.stars(dc, 0);

        var ground = PlanetArt.COLORS[_result.planetId];
        dc.setColor(ground[2], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(195, 700, 400);
        dc.setColor(ground[0], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(195, 706, 400);

        var falling = _frame < TOUCHDOWN;
        var top = falling ? 246 - (TOUCHDOWN - _frame) * 28 : 246;
        _rocket.draw(dc, 150, top, 2, falling ? 9 : 0, _frame);

        if (_frame > TOUCHDOWN) {
            drawFlag(dc, 236, 304);
        }
        if (_frame >= REVEAL) {
            drawReward(dc);
        } else {
            Ui.text(dc, 195, 62, Ui.large(), Ui.WHITE, PlanetNames.get(_result.planetId), Ui.CENTER);
        }
    }

    private function drawFlag(dc as Dc, x as Number, ground as Number) as Void {
        dc.setColor(Ui.WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, ground - 48, 4, 48);
        dc.setColor(Ui.ORANGE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + 4, ground - 48, 28, 18);
        // paw print
        dc.setColor(Ui.BG, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + 14, ground - 39, 8, 6);
        dc.fillRectangle(x + 11, ground - 44, 3, 3);
        dc.fillRectangle(x + 16, ground - 45, 3, 3);
        dc.fillRectangle(x + 21, ground - 44, 3, 3);
    }

    private function drawReward(dc as Dc) as Void {
        var isNew = !_result.isDuplicate;
        Ui.text(dc, 195, 34, Ui.small(), Ui.MUTED, PlanetNames.get(_result.planetId), Ui.CENTER);
        _souvenir.draw(dc, 195 - 48, 52, 8, Sprite.COLORS);
        Ui.text(dc, 195, 168, Ui.medium(), Ui.WHITE, Names.text(Names.SOUVENIRS[_result.souvenirId]), Ui.CENTER);
        Ui.text(dc, 195, 196, Ui.small(), isNew ? Ui.GREEN : Ui.MUTED,
            Names.text(isNew ? Rez.Strings.New : Rez.Strings.Duplicate), Ui.CENTER);
        Ui.text(dc, 195, 222, Ui.small(), Ui.GOLD, "+" + Names.format(Rez.Strings.Coins, _result.coinsEarned), Ui.CENTER);
        Ui.text(dc, 195, 342, Ui.small(), Ui.BG, Names.text(Rez.Strings.NextMission), Ui.CENTER);
    }
}

class LandingDelegate extends WatchUi.BehaviorDelegate {
    private var _view as LandingView;

    function initialize(view as LandingView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.next();
        return true;
    }
}
