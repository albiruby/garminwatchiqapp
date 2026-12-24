import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-02. Who came by, the bottle's message if there is one, and the shells earned.
class RevealView extends WatchUi.View {
    private var _id as Number;
    private var _isNew as Boolean;
    private var _sprite as SpriteBank.Sprite;
    private var _shell as SpriteBank.Sprite;
    private var _timer as Timer.Timer = new Timer.Timer();
    private var _tick as Number = 0;

    function initialize(id as Number, isNew as Boolean) {
        View.initialize();
        _id = id;
        _isNew = isNew;
        _sprite = SpriteBank.entry(id);
        _shell = SpriteBank.load(Rez.JsonData.shell);
    }

    function onShow() as Void {
        _timer.start(method(:onTick), 200, true);
    }

    function onHide() as Void {
        _timer.stop();
    }

    //! Two seconds of sparkle, then the screen rests.
    function onTick() as Void {
        _tick++;
        if (_tick >= 10) { _timer.stop(); }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc);
        var w = dc.getWidth();
        var bottle = Catalog.isBottle(_id);
        var glow = Palette.LAMPS[Catalog.lampOf(_id)][1];
        var cy = w * (bottle ? 27 : 37) / 100;

        if (_tick < 10) { burst(dc, w / 2, cy, w * (bottle ? 12 : 19) / 100, glow); }
        SpriteBank.drawCentred(dc, _sprite, w / 2, cy, bottle ? 3 : 5);
        Ui.text(dc, w * (bottle ? 11 : 13) / 100, Ui.medium(), Ui.str(_isNew ? Rez.Strings.New : Rez.Strings.Again), glow);
        if (bottle) {
            Ui.text(dc, w * 43 / 100, Ui.small(), Ui.entryName(_id) + " " + Ui.entryNumber(_id), glow);
            Ui.paragraph(dc, w * 63 / 100, Ui.medium(), Ui.bottleMessage(_id), Palette.TEXT, 3);
        } else {
            Ui.paragraph(dc, w * 62 / 100, Ui.medium(), Ui.entryName(_id), Palette.TEXT, 1);
            Ui.text(dc, w * 71 / 100, Ui.small(), Ui.entryNumber(_id), Palette.MUTED);
        }
        Ui.shells(dc, w * (bottle ? 86 : 83) / 100, "+" + HarborSpawnEngine.rewardFor(_isNew), _shell, Palette.currentSea());
    }

    //! Sparkles left and right of the sprite, clear of the text above and below.
    private function burst(dc as Dc, cx as Number, cy as Number, r as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 8; i++) {
            var a = (i % 4 - 1.5) * 0.4 + (i < 4 ? 0 : Math.PI);
            var d = r + (_tick + i) % 4 * 5;
            var x = cx + (d * Math.cos(a)).toNumber();
            var y = cy + (d * Math.sin(a)).toNumber();
            dc.fillRectangle(x - 3, y, 9, 3);
            dc.fillRectangle(x, y - 3, 3, 9);
        }
    }
}

class RevealDelegate extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean {
        return close();
    }

    function onBack() as Boolean {
        return close();
    }

    //! Back to the lighthouse, or on to the ending the first time the log is full.
    private function close() as Boolean {
        var s = harbor();
        if (!s.keeperSeen && s.logged() == Catalog.ENTRY_COUNT) {
            s.keeperSeen = true;
            StorageManager.save(s);
            Ui.buzz(s, 60, 400);
            WatchUi.switchToView(new KeeperView(), new KeeperDelegate(), WatchUi.SLIDE_IMMEDIATE);
        } else {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
        return true;
    }
}

//! The ending: all 48 entries found.
class KeeperView extends WatchUi.View {
    private var _crown as SpriteBank.Sprite;

    function initialize() {
        View.initialize();
        _crown = SpriteBank.load(Rez.JsonData.crown);
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc);
        var w = dc.getWidth();
        SpriteBank.drawCentred(dc, _crown, w / 2, w * 24 / 100, 6);
        Ui.paragraph(dc, w * 45 / 100, Ui.medium(), Ui.str(Rez.Strings.KeeperTitle), 0xFFD23F, 1);
        Ui.text(dc, w * 55 / 100, Ui.small(), Catalog.ENTRY_COUNT + "/" + Catalog.ENTRY_COUNT, Palette.MUTED);
        Ui.paragraph(dc, w * 74 / 100, Ui.medium(), Ui.str(Rez.Strings.KeeperBody), Palette.TEXT, 3);
    }
}

class KeeperDelegate extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        return true;
    }
}
