import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-02 Camp / Summit Reveal, and the Grand Mountaineer page after peak 12.
class RevealView extends WatchUi.View {
    const FRAME_MS = 200;
    const DROP_FRAMES = 5;
    const GROUND_Y = 262;

    private var _rewards as Number;
    private var _peakId as Number;
    private var _grand as Boolean = false;
    private var _tick as Number = 0;
    private var _timer as Timer.Timer;
    private var _climber as Climber;
    private var _tent as Array<Number>;
    private var _mug as Array<Number>;

    function initialize(rewards as Number, peakId as Number) {
        View.initialize();
        _rewards = rewards;
        _peakId = peakId;
        _timer = new Timer.Timer();
        _climber = new Climber(getApp().state());
        _tent = Sprite.icon(Rez.JsonData.Tent);
        _mug = Sprite.icon(Rez.JsonData.Mug);
    }

    function onShow() as Void {
        _timer.start(method(:onTimer), FRAME_MS, true);
        if (!isSummit()) {
            Ui.buzz(getApp().state(), 200);
        }
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTimer() as Void {
        _tick++;
        if (isSummit() && _tick == DROP_FRAMES) {
            Ui.buzz(getApp().state(), 500);   // the flag hits the ground
        }
        WatchUi.requestUpdate();
    }

    function isSummit() as Boolean {
        return (_rewards & SummitLogic.REWARD_SUMMIT) != 0;
    }

    //! Leaves this page: on to Grand Mountaineer, the Peak Map or back.
    function next(toPeakMap as Boolean) as Void {
        if ((_rewards & SummitLogic.REWARD_ALL_PEAKS) != 0 && !_grand) {
            _grand = true;
            Ui.buzz(getApp().state(), 800);
            WatchUi.requestUpdate();
        } else if (isSummit() && !_grand && toPeakMap) {
            var menu = new PeakMenu();
            WatchUi.switchToView(menu, new PeakMenuDelegate(), WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        PeakArt.drawSky(dc, isSummit() ? 7 : 3);
        dc.setColor(PeakArt.GROUND, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, GROUND_Y, 390, 390 - GROUND_Y);
        if (_grand) {
            drawGrand(dc);
        } else if (isSummit()) {
            drawSummit(dc);
        } else {
            drawCamp(dc);
        }
    }

    private function drawCamp(dc as Graphics.Dc) as Void {
        var camp = (_rewards & 4) != 0 ? 3 : ((_rewards & 2) != 0 ? 2 : 1);
        Sprite.drawCentered(dc, _tent, 130, GROUND_Y - 36, 8);
        _climber.draw(dc, 250, GROUND_Y + 6, 4, (_tick / 3) % 2);
        Sprite.drawCentered(dc, _mug, 316, GROUND_Y - 14, 3);
        dc.setColor(Ui.SOFT, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 3; i++) {
            dc.fillRectangle(304 + i * 9, GROUND_Y - 38 - (_tick + i * 2) % 5 * 4, 3, 8);   // steam
        }
        Ui.center(dc, 74, Ui.format(Rez.Strings.CampReached, [camp]), 2, 280, Ui.WHITE);
        Ui.center(dc, 108, Ui.str(Rez.Strings.WarmDrink), 0, 310, Ui.SOFT);
        drawReward(dc, Rez.Strings.Continue);
    }

    private function drawSummit(dc as Graphics.Dc) as Void {
        var colors = PeakArt.MOUNTAINS[_peakId];
        for (var i = 0; i < 6; i++) {
            dc.setColor(PeakArt.mix(colors[2], colors[0], i, 5), Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(120 - i * 18, GROUND_Y - 36 + i * 6, 150 + i * 36, 6);
        }
        var drop = _tick < DROP_FRAMES ? (DROP_FRAMES - _tick) * 34 : 0;
        PeakArt.drawFlag(dc, _peakId, 222, GROUND_Y - 34 - drop, 7, _tick);
        _climber.draw(dc, 164, GROUND_Y - 32 - (_tick % 4 == 0 && drop == 0 ? 6 : 0), 4, (_tick / 2) % 2);
        Ui.center(dc, 58, Ui.str(Rez.Strings.AtSummit), 2, 250, Ui.GOLD);
        Ui.center(dc, 92, Names.peak(_peakId), 1, 300, Ui.WHITE);
        drawReward(dc, (_rewards & SummitLogic.REWARD_ALL_PEAKS) != 0 ? Rez.Strings.Continue : Rez.Strings.NextPeak);
    }

    private function drawReward(dc as Graphics.Dc, hint as ResourceId) as Void {
        Ui.center(dc, 296, Ui.format(Rez.Strings.PlusCoins, [SummitLogic.rewardCoins(_rewards)]), 1, 280, Ui.GOLD);
        Ui.center(dc, 332, Ui.str(hint), 0, 240, Ui.SOFT);
    }

    private function drawGrand(dc as Graphics.Dc) as Void {
        for (var id = 0; id < PeakCatalog.COUNT; id++) {
            PeakArt.drawFlag(dc, id, 75 + id % 6 * 43, id < 6 ? 158 : 212, 3, _tick + id);
        }
        _climber.draw(dc, 195, GROUND_Y + 14, 2, (_tick / 2) % 2);
        Ui.center(dc, 62, Ui.str(Rez.Strings.Grand), 2, 270, Ui.GOLD);
        Ui.center(dc, 94, Ui.str(Rez.Strings.AllPeaks), 0, 300, Ui.WHITE);
        Ui.center(dc, 304, Ui.format(Rez.Strings.Coins, [getApp().state().summitCoins]), 1, 280, Ui.GOLD);
        Ui.center(dc, 338, Ui.str(Rez.Strings.Continue), 0, 230, Ui.SOFT);
    }
}

class RevealDelegate extends WatchUi.BehaviorDelegate {
    private var _view as RevealView;

    function initialize(view as RevealView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.next(true);
        return true;
    }

    function onBack() as Boolean {
        _view.next(false);
        return true;
    }
}
