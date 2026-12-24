import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-05: page 0 hatches a bee of the active garden, page 1 speeds up filling.
class NurseryView extends PagerView {

    function initialize(game as Game) {
        PagerView.initialize(game);
    }

    function count() as Number {
        return 2;
    }

    function activate() as Void {
        var s = _game.state;
        if (index == 0) {
            var id = HiveLogic.hatch(s);
            if (id >= 0) {
                _game.commit();
                Haptics.sweet();
                open(new RevealView(_game, [new RevealCard(RevealCard.BEE, id, 0, 0)] as Array<RevealCard>));
                return;
            }
        } else if (HiveLogic.upgrade(s)) {
            _game.commit();
            Haptics.sweet();
            WatchUi.requestUpdate();
            return;
        }
        Haptics.deny();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var s = _game.state;
        var x = Ui.px(195);
        Ui.drops(dc, x, Ui.px(36), s.honeyDrops.toString(), Ui.TEXT);
        Ui.hexagon(dc, x, Ui.px(134), Ui.px(76), Ui.WALL[s.hiveTheme]);
        Ui.hexagon(dc, x, Ui.px(134), Ui.px(69), Ui.EMPTY);
        if (index == 0) {
            var garden = s.activeGardenId;
            var left = HiveLogic.beesLeft(s, garden);
            Ui.egg(dc, x, Ui.px(134), Ui.px(44), 0xFFF3DC, GameData.GARDEN_COLOR[garden]);
            Ui.large(dc, x, Ui.px(236), Ui.str(Rez.Strings.HatchEgg), Ui.TEXT);
            Ui.small(dc, x, Ui.px(268), Ui.str(GameData.GARDEN_NAME[garden]) + " " + (HiveLogic.BEES_PER_GARDEN - left) + "/6", Ui.DIM);
            if (left == 0) {
                Ui.small(dc, x, Ui.px(300), Ui.str(Rez.Strings.AllHatched), Ui.GOLD);
            } else {
                Shop.drawPrice(dc, x, Ui.px(300), Ui.str(Rez.Strings.HatchEgg), HiveLogic.eggCost(garden), s.honeyDrops);
            }
        } else {
            var level = s.nectarUpgradeLevel;
            Ui.drop(dc, x, Ui.px(124), Ui.px(25), Ui.GOLD);
            for (var i = 0; i < GameState.MAX_UPGRADE; i++) {
                Ui.ink(dc, i < level ? Ui.GOLD : 0x5E3A10);
                dc.fillRectangle(x + Ui.px((i - 2) * 16 - 6), Ui.px(166), Ui.px(12), Ui.px(6));
            }
            Ui.large(dc, x, Ui.px(236), Ui.str(Rez.Strings.Upgrade), Ui.TEXT);
            Ui.small(dc, x, Ui.px(268), Ui.fmt(Rez.Strings.PerCell, StepEconomy.stepsPerCell(level)), Ui.DIM);
            var cost = HiveLogic.upgradeCost(s);
            if (cost < 0) {
                Ui.small(dc, x, Ui.px(300), Ui.str(Rez.Strings.Max), Ui.GOLD);
            } else {
                Shop.drawPrice(dc, x, Ui.px(300), Ui.fmt(Rez.Strings.Level, level + 1), cost, s.honeyDrops);
            }
        }
        Ui.dots(dc, Ui.px(336), count(), index);
    }
}
