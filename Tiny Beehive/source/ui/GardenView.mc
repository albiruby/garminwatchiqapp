import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-04: unlock a garden and move the hive there.
class GardenView extends PagerView {

    function initialize(game as Game) {
        PagerView.initialize(game);
        index = game.state.activeGardenId;
    }

    function count() as Number {
        return GameState.GARDEN_COUNT;
    }

    function activate() as Void {
        var s = _game.state;
        if (index == s.activeGardenId) {
            Haptics.tick();
        } else if (HiveLogic.enterGarden(s, index)) {
            _game.commit();
            Haptics.sweet();
        } else {
            Haptics.deny();
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var s = _game.state;
        var x = Ui.px(195);
        Ui.drops(dc, x, Ui.px(36), s.honeyDrops.toString(), Ui.TEXT);
        var open = s.hasGarden(index);
        Ui.hexagon(dc, x, Ui.px(134), Ui.px(76), index == s.activeGardenId ? Ui.GOLD : Ui.WALL[s.hiveTheme]);
        Ui.hexagon(dc, x, Ui.px(134), Ui.px(69), Ui.EMPTY);
        drawScene(dc, x, Ui.px(134), index);
        Ui.large(dc, x, Ui.px(236), Ui.str(GameData.GARDEN_NAME[index]), open ? Ui.TEXT : Ui.DIM);
        var honey = index * HiveLogic.HONEY_PER_GARDEN;
        var bees = index * HiveLogic.BEES_PER_GARDEN;
        Ui.small(dc, x, Ui.px(268),
            Ui.str(Rez.Strings.TabHoney) + " " + s.countRange(true, honey, honey + HiveLogic.HONEY_PER_GARDEN) + "/9   "
            + Ui.str(Rez.Strings.TabBees) + " " + s.countRange(false, bees, bees + HiveLogic.BEES_PER_GARDEN) + "/6", Ui.DIM);
        if (index == s.activeGardenId) {
            Ui.small(dc, x, Ui.px(300), Ui.str(Rez.Strings.Active), Ui.GOLD);
        } else if (open) {
            Ui.small(dc, x, Ui.px(300), Ui.str(Rez.Strings.MoveHere), Ui.TEXT);
        } else {
            Shop.drawPrice(dc, x, Ui.px(300), Ui.str(Rez.Strings.Unlock), HiveLogic.GARDEN_COST[index], s.honeyDrops);
        }
        Ui.dots(dc, Ui.px(336), count(), index);
    }

    private function drawScene(dc as Graphics.Dc, x as Number, y as Number, garden as Number) as Void {
        if (garden == 0) {
            Ui.flower(dc, x - Ui.px(22), y + Ui.px(8), Ui.px(15), 0xFFFFFF, Ui.GOLD);
            Ui.flower(dc, x + Ui.px(24), y - Ui.px(14), Ui.px(13), 0xFFB000, 0x7A3B00);
            Ui.flower(dc, x + Ui.px(20), y + Ui.px(28), Ui.px(9), 0xF39A1E, 0xFFF3CC);
        } else if (garden == 1) {
            Ui.ink(dc, 0x4FAE45);
            dc.fillEllipse(x, y - Ui.px(26), Ui.px(26), Ui.px(9));
            var berry = [0xF0435A, 0x5E7BEF, 0xE8407F] as Array<Number>;
            for (var i = 0; i < 3; i++) {
                var bx = x + Ui.px((i - 1) * 26);
                var by = y + Ui.px(i == 1 ? 24 : -2);
                Ui.ink(dc, berry[i]);
                dc.fillCircle(bx, by, Ui.px(19));
                Ui.ink(dc, 0xFFFFFF);
                dc.fillCircle(bx - Ui.px(6), by - Ui.px(6), Ui.px(4));
            }
        } else if (garden == 2) {
            Ui.ink(dc, 0xFFE9A0);
            dc.fillCircle(x, y, Ui.px(32));
            Ui.ink(dc, Ui.EMPTY);
            dc.fillCircle(x + Ui.px(14), y - Ui.px(8), Ui.px(27));
            Ui.sparkle(dc, x + Ui.px(18), y - Ui.px(12), Ui.px(8));
            Ui.sparkle(dc, x + Ui.px(36), y + Ui.px(14), Ui.px(5));
            Ui.sparkle(dc, x - Ui.px(38), y - Ui.px(26), Ui.px(5));
        } else {
            Ui.ink(dc, 0xDDEBFF);
            dc.fillCircle(x - Ui.px(24), y + Ui.px(8), Ui.px(18));
            dc.fillCircle(x, y - Ui.px(8), Ui.px(24));
            dc.fillCircle(x + Ui.px(26), y + Ui.px(8), Ui.px(17));
            dc.fillRoundedRectangle(x - Ui.px(40), y + Ui.px(6), Ui.px(82), Ui.px(20), Ui.px(10));
            Ui.flower(dc, x + Ui.px(4), y - Ui.px(2), Ui.px(7), 0xFFB7D0, Ui.GOLD);
        }
    }
}

module Shop {
    //! "Unlock [drop] 150", or how many drops are missing.
    function drawPrice(dc as Graphics.Dc, x as Number, y as Number, verb as String, cost as Number, owned as Number) as Void {
        if (owned < cost) {
            Ui.drops(dc, x, y, Ui.fmt(Rez.Strings.NeedMore, cost - owned), Ui.WARN);
        } else {
            Ui.price(dc, x, y, verb, cost);
        }
    }
}
