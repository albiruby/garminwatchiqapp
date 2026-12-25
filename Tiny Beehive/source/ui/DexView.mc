import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-03: 36 honeys, then 24 bees, as one list. Each page shows one garden.
class DexView extends PagerView {
    private const NOTHING = -1;
    private const LOCKED = -2;

    private var _portrait as WatchUi.BitmapResource?;
    //! Bee id of the loaded portrait, LOCKED for the silhouette.
    private var _portraitId as Number = NOTHING;

    function initialize(game as Game) {
        PagerView.initialize(game);
    }

    function onHide() as Void {
        PagerView.onHide();
        _portrait = null;
        _portraitId = NOTHING;
    }

    function count() as Number {
        return GameState.HONEY_COUNT + GameState.BEE_COUNT;
    }

    private function onBees() as Boolean {
        return index >= GameState.HONEY_COUNT;
    }

    private function perPage() as Number {
        return onBees() ? HiveLogic.BEES_PER_GARDEN : HiveLogic.HONEY_PER_GARDEN;
    }

    //! Position within the current tab.
    private function item() as Number {
        return onBees() ? index - GameState.HONEY_COUNT : index;
    }

    //! A swipe jumps to the first entry of the next or previous garden.
    function swipe(step as Number) as Void {
        var page = (onBees() ? GameState.GARDEN_COUNT : 0) + item() / perPage();
        page = (page + step + 2 * GameState.GARDEN_COUNT) % (2 * GameState.GARDEN_COUNT);
        index = page < GameState.GARDEN_COUNT
            ? page * HiveLogic.HONEY_PER_GARDEN
            : GameState.HONEY_COUNT + (page - GameState.GARDEN_COUNT) * HiveLogic.BEES_PER_GARDEN;
        WatchUi.requestUpdate();
    }

    function secondary() as Void {
        index = onBees() ? 0 : GameState.HONEY_COUNT;
        WatchUi.requestUpdate();
    }

    //! Select: a bee starts or stops flying; on the honey tab it switches to the bees.
    function activate() as Void {
        if (!onBees()) {
            secondary();
            return;
        }
        if (HiveLogic.toggleBee(_game.state, item())) {
            _game.commit();
            Haptics.tick();
        } else {
            Haptics.deny();
        }
        WatchUi.requestUpdate();
    }

    function tap(x as Number, y as Number) as Void {
        if (y < Ui.px(76)) {
            secondary();
            return;
        }
        var first = index - item() % perPage();
        for (var i = 0; i < perPage(); i++) {
            var at = onBees() ? beeAt(i) : honeyAt(i);
            var dx = x - at[0];
            var dy = y - at[1];
            if (dx * dx + dy * dy < Ui.px(24) * Ui.px(24)) {
                index = first + i;
                WatchUi.requestUpdate();
                return;
            }
        }
        if (onBees()) {
            activate();
        }
    }

    private function honeyAt(i as Number) as Array<Number> {
        var row = i / 3;
        return [Ui.px(195 - 60 + (i % 3) * 48 + (row % 2) * 24), Ui.px(122 + row * 42)] as Array<Number>;
    }

    private function beeAt(i as Number) as Array<Number> {
        return [Ui.px(195 + (2 * i - 5) * 22), Ui.px(222)] as Array<Number>;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var s = _game.state;
        var x = Ui.px(195);
        var bees = onBees();
        Ui.hexagon(dc, x - Ui.px(18), Ui.px(22), Ui.px(11), bees ? Ui.EMPTY : Ui.GOLD);
        Ui.miniBee(dc, x + Ui.px(18), Ui.px(22), Ui.px(9), bees ? Ui.GOLD : Ui.EMPTY, bees ? Ui.DARK : Ui.EMPTY, bees ? 0xDFF3FF : Ui.EMPTY);
        var title = bees
            ? Ui.str(Rez.Strings.TabBees) + " " + s.beeCount() + "/" + GameState.BEE_COUNT
            : Ui.str(Rez.Strings.TabHoney) + " " + s.honeyCount() + "/" + GameState.HONEY_COUNT;
        Ui.small(dc, x, Ui.px(48), title, Ui.TEXT);
        Ui.small(dc, x, Ui.px(74), Ui.str(GameData.GARDEN_NAME[item() / perPage()]), Ui.DIM);
        if (bees) {
            drawBees(dc, x);
        } else {
            drawHoneys(dc, x);
        }
        Ui.dots(dc, Ui.px(340), GameState.GARDEN_COUNT, item() / perPage());
    }

    private function drawHoneys(dc as Graphics.Dc, x as Number) as Void {
        var first = item() - item() % perPage();
        for (var i = 0; i < perPage(); i++) {
            var at = honeyAt(i);
            var known = _game.state.hasHoney(first + i);
            var on = first + i == item();
            Ui.hexagon(dc, at[0], at[1], Ui.px(27), on ? 0xFFFFFF : Ui.WALL[_game.state.hiveTheme]);
            Ui.hexagon(dc, at[0], at[1], Ui.px(23), known ? GameData.HONEY_COLOR[first + i] : Ui.EMPTY);
            if (!known) {
                Ui.small(dc, at[0], at[1], "?", Ui.DIM);
            }
        }
        var found = _game.state.hasHoney(item());
        Ui.large(dc, x, Ui.px(270), found ? Ui.str(GameData.HONEY_NAME[item()]) : Ui.str(Rez.Strings.Locked), found ? Ui.TEXT : Ui.DIM);
        Ui.small(dc, x, Ui.px(304), (item() + 1) + "/" + GameState.HONEY_COUNT, Ui.DIM);
    }

    private function drawBees(dc as Graphics.Dc, x as Number) as Void {
        var s = _game.state;
        var id = item();
        var owned = s.hasBee(id);
        var portrait = owned ? id : LOCKED;
        if (_portraitId != portrait) {
            _portrait = WatchUi.loadResource(owned ? GameData.BEE_LARGE[id] : Rez.Drawables.BeeLocked) as WatchUi.BitmapResource;
            _portraitId = portrait;
        }
        var bee = _portrait;
        if (bee != null) {
            dc.drawBitmap(x - 40, Ui.px(140) - 40, bee);
        }
        if (!owned) {
            Ui.large(dc, x, Ui.px(146), "?", Ui.DIM);
        }
        var first = id - id % perPage();
        for (var i = 0; i < perPage(); i++) {
            var at = beeAt(i);
            var bid = first + i;
            if (bid == id) {
                Ui.ink(dc, 0x5E3A10);
                dc.fillCircle(at[0], at[1], Ui.px(21));
            }
            if (s.hasBee(bid)) {
                Ui.miniBee(dc, at[0], at[1], Ui.px(11), GameData.BEE_BODY[bid], GameData.BEE_STRIPE[bid], 0xDFF3FF);
            } else {
                Ui.miniBee(dc, at[0], at[1], Ui.px(11), Ui.EMPTY, Ui.EMPTY, Ui.EMPTY);
            }
            if (s.activeBeeIds.indexOf(bid) >= 0) {
                Ui.ink(dc, Ui.GOLD);
                dc.fillCircle(at[0], at[1] + Ui.px(27), Ui.px(3));
            }
        }
        Ui.large(dc, x, Ui.px(275), owned ? Ui.str(GameData.BEE_NAME[id]) : Ui.str(Rez.Strings.Locked), owned ? Ui.TEXT : Ui.DIM);
        if (owned) {
            var flying = s.activeBeeIds.indexOf(id) >= 0;
            Ui.small(dc, x, Ui.px(306), Ui.str(flying ? Rez.Strings.Rest : Rez.Strings.Fly), flying ? Ui.GOLD : Ui.DIM);
        }
    }
}
