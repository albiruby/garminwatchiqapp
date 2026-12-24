import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Timer;
import Toybox.WatchUi;

//! Twinkling pixel crosses left and right of the centre, clear of the text
//! above and below.
module Sparkles {
    function draw(dc as Dc, cx as Number, cy as Number, radius as Number, tick as Number) as Void {
        var colors = [0xFFD23F, 0xFFFFFF, 0xFF9BA8, 0x9DE8FF] as Array<Number>;
        for (var i = 0; i < 10; i++) {
            // 5 per side, within 32 degrees of horizontal
            var a = Math.toRadians((i % 2) * 180 - 32 + (i / 2) * 16);
            var r = radius + (i % 3) * 7;
            var x = (cx + r * Math.cos(a)).toNumber();
            var y = (cy - r * Math.sin(a)).toNumber();
            var size = (tick + i) % 4;
            if (size == 3) {
                continue;
            }
            dc.setColor(colors[i % 4], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x - 2, y - 2, 4, 4);
            if (size > 0) {
                var arm = size * 4;
                dc.fillRectangle(x - 2, y - 2 - arm, 4, arm);
                dc.fillRectangle(x - 2, y + 2, 4, arm);
                dc.fillRectangle(x - 2 - arm, y - 2, arm, 4);
                dc.fillRectangle(x + 2, y - 2, arm, 4);
            }
        }
    }
}

//! Three dishes side by side, shared by the set screens.
module SetRow {
    function draw(dc as Dc, set as Number, cx as Number, cy as Number, scale as Number, locked as Boolean) as Void {
        var step = 26 * scale;
        for (var i = 0; i < 3; i++) {
            var id = GameData.SETS[set * 3 + i];
            if (locked) {
                Sprites.silhouette(dc, id, cx + (i - 1) * step, cy, scale);
            } else {
                Sprites.centered(dc, id, cx + (i - 1) * step, cy, scale);
            }
        }
    }
}

//! "Set Discovered!" with the +30 bonus (FR-003).
class SetFoundView extends WatchUi.View {
    private var _set as Number;
    private var _tick as Number = 0;
    private var _timer as Timer.Timer = new Timer.Timer();

    function initialize(set as Number) {
        View.initialize();
        _set = set;
    }

    function onShow() as Void {
        Ui.buzz(80, 250);
        _timer.start(method(:onTick), BentoView.FRAME_MS, true);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTick() as Void {
        _tick++;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        Ui.clear(dc);
        Sparkles.draw(dc, w / 2, h / 2, w * 41 / 100, _tick);
        Ui.write(dc, w / 2, h * 23 / 100, Ui.fit(dc, Ui.text(Rez.Strings.SetFound), w * 74 / 100), Ui.GOLD,
            Ui.text(Rez.Strings.SetFound), Ui.CENTER);
        SetRow.draw(dc, _set, w / 2, h * 45 / 100, 3, false);
        var name = Ui.text(GameData.SET_NAMES[_set]);
        Ui.write(dc, w / 2, h * 66 / 100, Ui.fit(dc, name, w * 78 / 100), Ui.TEXT, name, Ui.CENTER);
        Sprites.centered(dc, GameData.ICON_COIN, w / 2 - 32, h * 78 / 100, 1);
        Ui.write(dc, w / 2 - 12, h * 78 / 100, Ui.medium(), Ui.GOLD, "+" + ComboEngine.BONUS, Ui.LEFT);
    }
}

//! "Master Bento Chef!" once 48/48 dishes and 12/12 sets are complete.
class MasterView extends WatchUi.View {
    private var _tick as Number = 0;
    private var _timer as Timer.Timer = new Timer.Timer();

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        Ui.buzz(100, 400);
        _timer.start(method(:onTick), BentoView.FRAME_MS, true);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTick() as Void {
        _tick++;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        Ui.clear(dc);
        Sparkles.draw(dc, w / 2, h / 2, w * 41 / 100, _tick);
        Ui.write(dc, w / 2, h * 22 / 100, Ui.medium(), Ui.GOLD, Ui.text(Rez.Strings.MasterTitle), Ui.CENTER);
        Ui.write(dc, w / 2, h * 32 / 100, Ui.medium(), Ui.GOLD, Ui.text(Rez.Strings.MasterTitle2), Ui.CENTER);
        // Parade: a new trio every second.
        SetRow.draw(dc, (_tick / 4) % GameData.SET_COUNT, w / 2, h * 53 / 100, 3, false);
        Ui.write(dc, w / 2, h * 75 / 100, Ui.small(), Ui.TEXT, Ui.text(Rez.Strings.MasterSub), Ui.CENTER);
    }
}
