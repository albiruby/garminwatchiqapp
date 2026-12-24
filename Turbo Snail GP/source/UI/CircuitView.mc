import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

// SCR-01: the round bezel is the race track.
class CircuitView extends WatchUi.View {
    const FRAME_MS = 200; // 5 FPS
    const BOOST_FRAMES = 15;
    const TRACK_WIDTH = 60;

    // 0 is BOOST, then the four other screens
    var action as Number = 0;

    private var _timer as Timer.Timer = new Timer.Timer();
    private var _background as Graphics.BufferedBitmapReference?;
    private var _backgroundTheme as Number = -1;
    private var _elapsed as Number = 0;
    private var _shown as Number = 0; // minutes at the player's drawn position
    private var _from as Number = 0;
    private var _frame as Number = 0; // 0 when not boosting
    private var _rank as Number = 4;
    private var _message as String?;
    private var _reward as WeekResult?;

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        refresh();
        _timer.start(method(:onMinute), 60000, true);
    }

    function onHide() as Void {
        _timer.stop();
        _frame = 0;
        _message = null;
        _background = null;
    }

    // Reads the watch, moves to a new week if needed and saves.
    function refresh() as Void {
        var state = Game.state;
        var result = RaceStandingsEngine.update(state, FuelEconomy.read());
        Game.save();
        if (result != null) {
            _reward = result;
            Ui.buzz(75, 600);
        }
        _elapsed = WeekClock.elapsedMinutes(Time.now());
        _shown = state.lastClaimedMinutes;
        _rank = RaceStandingsEngine.playerRank(_shown, state.weeklyTargetMinutes, _elapsed);
    }

    function onMinute() as Void {
        _message = null;
        refresh();
        WatchUi.requestUpdate();
    }

    function select() as Void {
        if (_reward != null) {
            _reward = null;
        } else if (_frame > 0) {
            return;
        } else if (action == 0) {
            boost();
        } else if (action == 1) {
            var standings = new StandingsView();
            WatchUi.pushView(standings, new StandingsDelegate(standings), WatchUi.SLIDE_UP);
        } else if (action == 4) {
            var menu = SettingsMenu.build();
            WatchUi.pushView(menu, new SettingsDelegate(menu), WatchUi.SLIDE_UP);
        } else {
            var shop = new ShopView(action == 3);
            WatchUi.pushView(shop, new ShopDelegate(shop), WatchUi.SLIDE_UP);
        }
        WatchUi.requestUpdate();
    }

    function move(step as Number) as Void {
        if (_reward == null && _frame == 0) {
            action = (action + step + 5) % 5;
            _message = null;
            WatchUi.requestUpdate();
        }
    }

    function boost() as Void {
        _from = Game.state.lastClaimedMinutes;
        if (FuelEconomy.claimBoost(Game.state) == 0) {
            _message = Ui.str(Rez.Strings.NoFuel);
            return;
        }
        Game.save();
        Ui.buzz(100, 400);
        _message = null;
        _frame = 1;
        _timer.stop();
        _timer.start(method(:onFrame), FRAME_MS, true);
    }

    function onFrame() as Void {
        var state = Game.state;
        _shown = _from + ((state.lastClaimedMinutes - _from) * _frame) / BOOST_FRAMES;
        var rank = RaceStandingsEngine.playerRank(_shown, state.weeklyTargetMinutes, _elapsed);
        if (rank < _rank) {
            _message = Ui.fmt(Rez.Strings.Overtake, [rank]);
            Ui.buzz(75, 150);
        }
        _rank = rank;
        if (_frame == BOOST_FRAMES) {
            _frame = 0;
            _timer.stop();
            _timer.start(method(:onMinute), 60000, true);
        } else {
            _frame += 1;
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var state = Game.state;
        drawBackground(dc, state.activeTrackId);
        drawCars(dc, state);
        var reward = _reward;
        if (reward != null) {
            drawReward(dc, reward);
            return;
        }

        var target = state.weeklyTargetMinutes;
        var accent = Ui.THEMES[state.activeTrackId][3];
        Ui.coins(dc, 100, state.turboCoins);
        dc.setColor(Ui.WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(Ui.px(dc, 195), Ui.px(dc, 146), Ui.bigFont(), "P" + _rank, Ui.CENTER as Graphics.TextJustification);
        Ui.text(dc, 195, 196, Ui.fmt(Rez.Strings.Minutes, [_shown, target]), Ui.WHITE, Ui.CENTER);
        Ui.text(dc, 195, 225, statusText(target), accent, Ui.CENTER);
        drawAction(dc, accent);
    }

    private function statusText(target as Number) as String {
        var message = _message;
        if (message != null) {
            return message;
        }
        if (_rank == 1) {
            return Ui.str(Rez.Strings.Leading);
        }
        var gap = RaceStandingsEngine.minutesToNextRank(_shown, target, _elapsed);
        return Ui.fmt(Rez.Strings.Gap, [gap, _rank - 1]);
    }

    private function drawAction(dc as Graphics.Dc, accent as Number) as Void {
        var fuel = FuelEconomy.unclaimedMinutes(Game.state);
        var label;
        var colour = accent;
        if (action == 0) {
            if (fuel > 0) {
                label = Ui.fmt(Rez.Strings.BoostReady, [fuel]);
            } else {
                label = Ui.str(Rez.Strings.Boost);
                colour = Ui.DIM;
            }
        } else {
            var labels = [Rez.Strings.Standings, Rez.Strings.Garage, Rez.Strings.Tracks, Rez.Strings.Settings] as Array<ResourceId>;
            label = Ui.str(labels[action - 1]);
            colour = Ui.WHITE;
        }
        Ui.button(dc, 262, label, colour);
        for (var i = 0; i < 5; i++) {
            dc.setColor(i == action ? Ui.WHITE : 0x555555, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(Ui.px(dc, 169 + i * 12), Ui.px(dc, 290), Ui.px(dc, 5), Ui.px(dc, 5));
        }
    }

    private function drawReward(dc as Graphics.Dc, reward as WeekResult) as Void {
        Ui.text(dc, 195, 108, Ui.fmt(Rez.Strings.LastWeek, [reward.rank]), Ui.WHITE, Ui.CENTER);
        if (reward.rank <= 3) {
            Ui.trophy(dc, 195, 146, StandingsView.CUPS[reward.rank - 1]);
            Ui.text(dc, 195, 180, Ui.fmt(Rez.Strings.TrophyReward, [reward.rank]), Ui.WHITE, Ui.CENTER);
        }
        Ui.text(dc, 195, 212, Ui.fmt(Rez.Strings.CoinReward, [reward.coins]), Ui.GOLD, Ui.CENTER);
        Ui.button(dc, 262, Ui.str(Rez.Strings.NewRace), Ui.GREEN);
    }

    private function drawCars(dc as Graphics.Dc, state as SaveState) as Void {
        var target = state.weeklyTargetMinutes;
        var c = dc.getWidth() / 2;
        var radius = c - Ui.px(dc, TRACK_WIDTH) / 2;
        var scale = Ui.px(dc, 2) > 2 ? 3 : 2;
        var degrees = RaceStandingsEngine.carDegrees(RaceStandingsEngine.raceOrder(_shown, target, _elapsed), target);
        var rival = 2;
        for (var place = 4; place >= 1; place--) {
            var deg = degrees[place - 1];
            var car = state.activeCarId;
            if (place != _rank) {
                car = RaceStandingsEngine.rivalCar(rival, state.activeCarId);
                rival -= 1;
            } else if (_frame > 0) {
                drawFlame(dc, deg, radius, c);
            }
            CarSprites.drawOnTrack(dc, car, TrackLut.x(deg, radius, c), TrackLut.y(deg, radius, c), deg, scale);
        }
    }

    // Turbo exhaust: puffs trailing behind the car, alternating every frame
    private function drawFlame(dc as Graphics.Dc, deg as Number, radius as Number, c as Number) as Void {
        var colours = [0xFFD23F, 0xF58A1F, 0xE23B2E] as Array<Number>;
        for (var i = 2; i >= 0; i--) {
            var back = deg - 7 - i * 3;
            var wobble = ((_frame + i) % 2) * Ui.px(dc, 6) - Ui.px(dc, 3);
            var size = Ui.px(dc, 14 - i * 3);
            dc.setColor(colours[i], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(TrackLut.x(back, radius + wobble, c) - size / 2, TrackLut.y(back, radius + wobble, c) - size / 2, size, size);
        }
    }

    // The track is drawn once into a bitmap; straight to the screen if the
    // graphics pool cannot hold one.
    private function drawBackground(dc as Graphics.Dc, theme as Number) as Void {
        var reference = _background;
        var bitmap = reference != null ? reference.get() : null;
        if (bitmap == null || _backgroundTheme != theme) {
            try {
                reference = Graphics.createBufferedBitmap({:width => dc.getWidth(), :height => dc.getHeight()});
                bitmap = reference.get();
            } catch (e) {
                reference = null;
                bitmap = null;
            }
            if (bitmap != null) {
                drawTrack((bitmap as Graphics.BufferedBitmap).getDc(), theme);
            }
            _background = reference;
            _backgroundTheme = theme;
        }
        if (bitmap != null) {
            dc.drawBitmap(0, 0, bitmap as Graphics.BufferedBitmap);
        } else {
            drawTrack(dc, theme);
        }
    }

    private function drawTrack(dc as Graphics.Dc, theme as Number) as Void {
        var c = dc.getWidth() / 2;
        Ui.clear(dc);
        Ui.ring(dc, c, c, c, Ui.px(dc, TRACK_WIDTH), theme);
    }
}

class CircuitDelegate extends WatchUi.BehaviorDelegate {
    private var _view as CircuitView;

    function initialize(view as CircuitView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.select();
        return true;
    }

    function onNextPage() as Boolean {
        _view.move(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.move(-1);
        return true;
    }
}
