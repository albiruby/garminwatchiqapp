import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

// SCR-02: this week's order and all trophies. Select shows the prizes.
class StandingsView extends WatchUi.View {
    static const CUPS = [0xFFD23F, 0xC8CDD4, 0xD9A066] as Array<Number>;

    private var _prizes as Boolean = false;

    function initialize() {
        View.initialize();
    }

    function toggle() as Void {
        _prizes = !_prizes;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var state = Game.state;
        Ui.clear(dc);
        Ui.text(dc, 195, 48, Ui.str(_prizes ? Rez.Strings.Rewards : Rez.Strings.Standings), Ui.THEMES[state.activeTrackId][3], Ui.CENTER);

        var target = state.weeklyTargetMinutes;
        var elapsed = WeekClock.elapsedMinutes(Time.now());
        var order = RaceStandingsEngine.raceOrder(state.lastClaimedMinutes, target, elapsed);
        var rank = RaceStandingsEngine.playerRank(state.lastClaimedMinutes, target, elapsed);
        var rival = 0;
        for (var place = 1; place <= 4; place++) {
            var y = 58 + place * 48;
            var colour = place == rank && !_prizes ? Ui.GREEN : Ui.WHITE;
            Ui.text(dc, 50, y, "P" + place, colour, Ui.LEFT);
            if (_prizes) {
                Ui.text(dc, 200, y, "+" + RaceStandingsEngine.REWARD_COINS[place - 1], Ui.GOLD, Ui.RIGHT);
                if (place <= 3) {
                    Ui.trophy(dc, 250, y, CUPS[place - 1]);
                }
                continue;
            }
            var car = state.activeCarId;
            var name = Rez.Strings.You;
            if (place != rank) {
                car = RaceStandingsEngine.rivalCar(rival, state.activeCarId);
                name = ItemNames.car(car);
                rival += 1;
            }
            CarSprites.draw(dc, car, Ui.px(dc, 108), Ui.px(dc, y), 2);
            Ui.text(dc, 134, y, Ui.str(name), colour, Ui.LEFT);
            Ui.text(dc, 345, y, order[place - 1].toString(), colour, Ui.RIGHT);
        }

        var counts = [state.trophyGoldCount, state.trophySilverCount, state.trophyBronzeCount] as Array<Number>;
        for (var i = 0; i < 3; i++) {
            Ui.trophy(dc, 110 + i * 70, 312, CUPS[i]);
            Ui.text(dc, 128 + i * 70, 312, counts[i].toString(), Ui.WHITE, Ui.LEFT);
        }
    }
}

class StandingsDelegate extends WatchUi.BehaviorDelegate {
    private var _view as StandingsView;

    function initialize(view as StandingsView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.toggle();
        return true;
    }
}
