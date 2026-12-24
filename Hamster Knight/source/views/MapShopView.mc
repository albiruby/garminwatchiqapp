import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-05: five biomes, then the Acorn Coin shop. Scrolling past the last biome
//! enters the shop; holding Up or tapping the header switches directly.
class MapShopView extends ListView {
    private const SHOP = 5; // first shop row

    private var _coin as Array<Number>;
    private var _missing as Array<Number> = [];
    private var _refused as Boolean = false; // last buy failed: show why

    function initialize() {
        ListView.initialize();
        _coin = SpriteRenderer.load(Rez.JsonData.Coin);
        _index = Game.state().activeBiomeId;
        _missing = missingGear();
    }

    function onShow() as Void {
        _missing = missingGear();
        if (_index >= itemCount()) {
            _index = itemCount() - 1;
        }
        ListView.onShow();
    }

    private function missingGear() as Array<Number> {
        var ids = [] as Array<Number>;
        for (var id = 0; id < GameData.GEAR_COUNT; id++) {
            if (!Game.state().ownsGear(id)) {
                ids.add(id);
            }
        }
        return ids;
    }

    protected function itemCount() as Number {
        return SHOP + 1 + _missing.size();
    }

    protected function itemTitle(i as Number) as String {
        if (i < SHOP) {
            return Ui.str(GameData.biomeName(i));
        }
        return Ui.str(i == SHOP ? Rez.Strings.SpecialChest : GameData.gearName(_missing[i - SHOP - 1]));
    }

    private function price(i as Number) as Number {
        return i == SHOP ? GameData.SPECIAL_CHEST_PRICE : GameData.CRAFT_PRICE[GameData.gearTier(_missing[i - SHOP - 1])];
    }

    protected function itemNote(i as Number) as String {
        var state = Game.state();
        if (i >= SHOP) {
            if (_missing.size() == 0) {
                return Ui.str(Rez.Strings.AllOwned);
            }
            return _refused ? Ui.str(Rez.Strings.NoCoins) : price(i) + " Acorn Coins";
        }
        if (!state.isBiomeUnlocked(i)) {
            return Ui.str(Rez.Strings.BiomeLocked);
        }
        if (i == state.activeBiomeId) {
            return Ui.str(Rez.Strings.BiomeHere);
        }
        if (state.isBiomeCleared(i)) {
            return Ui.str(Rez.Strings.BiomeCleared);
        }
        var target = GameData.BIOME_TARGETS[i];
        var steps = state.biomeStepsProgress[i];
        return steps >= target ? Ui.str(Rez.Strings.BossReady) : steps + "/" + target;
    }

    protected function noteColor(i as Number) as Number {
        var state = Game.state();
        if (i >= SHOP) {
            return _missing.size() > 0 && state.acornCoins >= price(i) ? Ui.GOLD : Ui.DIM;
        }
        return !state.isBiomeUnlocked(i) ? Ui.DIM : state.isBiomeCleared(i) ? Ui.GREEN : Ui.GOLD;
    }

    protected function drawHeader(dc as Dc) as Void {
        var mid = dc.getWidth() / 2;
        var shop = _index >= SHOP;
        var w = Ui.s(dc, 92);
        var h = Ui.s(dc, 40);
        var y = Ui.s(dc, 62);
        Ui.pill(dc, mid - w - 4, y, w, h, Ui.str(Rez.Strings.Map), !shop, Ui.GOLD);
        Ui.pill(dc, mid + 4, y, w, h, Ui.str(Rez.Strings.Shop), shop, Ui.GOLD);
        SpriteRenderer.draw(dc, _coin, mid - Ui.s(dc, 40), Ui.s(dc, 318), 3);
        dc.setColor(Ui.WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(mid, Ui.s(dc, 334), Ui.medium(), Game.state().acornCoins.toString(), Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function onPage(direction as Number) as Boolean {
        _refused = false;
        return ListView.onPage(direction);
    }

    function onMenuKey() as Boolean {
        _refused = false;
        _index = _index >= SHOP ? Game.state().activeBiomeId : SHOP;
        WatchUi.requestUpdate();
        return true;
    }

    function onTapAt(x as Number, y as Number) as Boolean {
        return y < 110 ? onMenuKey() : ListView.onTapAt(x, y);
    }

    protected function activate(i as Number) as Void {
        var state = Game.state();
        if (i < SHOP) {
            if (state.isBiomeUnlocked(i) && state.activeBiomeId != i) {
                state.activeBiomeId = i;
                Game.save();
                Ui.buzz(50, 60);
            }
            return;
        }
        if (_missing.size() == 0) {
            return;
        }
        var loot = i == SHOP ? LootEngine.buySpecialChest(state) : LootEngine.craftGear(state, _missing[i - SHOP - 1]);
        if (loot == null) {
            _refused = true;
            return;
        }
        Game.save();
        open(new ChestRevealView(loot));
    }
}
