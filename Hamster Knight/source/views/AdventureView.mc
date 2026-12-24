import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-01: the hamster walks through the active biome; one action pill below.
class AdventureView extends GameView {
    enum {
        ACT_CHEST,
        ACT_BOSS,
        ACT_ARMORY,
        ACT_MAP,
        ACT_SETTINGS
    }

    private var _knight as KnightSprite;
    private var _coin as Array<Number>;
    private var _chest as Array<Number>;
    private var _scene as BiomeScene?;
    private var _sceneId as Number = -1;
    private var _biomeName as String = "";
    private var _action as Number = ACT_CHEST;

    function initialize() {
        GameView.initialize();
        _knight = new KnightSprite();
        _coin = SpriteRenderer.load(Rez.JsonData.Coin);
        _chest = SpriteRenderer.load(Rez.JsonData.ChestClosed);
    }

    function onShow() as Void {
        Game.syncSteps();
        _knight.refresh();
        var biome = Game.state().activeBiomeId;
        if (biome != _sceneId) {
            _scene = null; // free the old biome before loading the next one
            _scene = new BiomeScene(biome);
            _sceneId = biome;
            _biomeName = Ui.str(GameData.biomeName(biome));
        }
        _action = mainAction();
        GameView.onShow();
    }

    //! Waiting chests first (better gear before the fight), then the boss.
    private function mainAction() as Number {
        var state = Game.state();
        return state.pendingChests == 0 && BossLogic.isBossReady(state) ? ACT_BOSS : ACT_CHEST;
    }

    protected function advance() as Void {
        if (_tick % 50 == 0) {
            Game.syncSteps(); // every 10 s while the trail is open
        }
    }

    function onSelectKey() as Boolean {
        var state = Game.state();
        if (_action == ACT_CHEST) {
            var loot = LootEngine.openChest(state);
            if (loot == null) {
                return true;
            }
            Game.save();
            return open(new ChestRevealView(loot));
        } else if (_action == ACT_BOSS) {
            return open(new BossClashView());
        } else if (_action == ACT_ARMORY) {
            return open(new ArmoryView());
        } else if (_action == ACT_MAP) {
            return open(new MapShopView());
        }
        return open(new SettingsView());
    }

    function onPage(direction as Number) as Boolean {
        do {
            _action = (_action + direction + 5) % 5;
        } while (_action == ACT_BOSS && !BossLogic.isBossReady(Game.state()));
        WatchUi.requestUpdate();
        return true;
    }

    function onUpdate(dc as Dc) as Void {
        var state = Game.state();
        var scene = _scene as BiomeScene;
        var w = dc.getWidth();
        var mid = w / 2;
        var px = w / 78;
        var ground = Ui.s(dc, 282);

        Ui.clear(dc, scene.sky());
        scene.draw(dc, _tick, ground, px);
        _knight.draw(dc, _tick, mid - 2 * px, ground + px, px);

        // Biome progress
        Ui.text(dc, mid, Ui.s(dc, 48), Ui.small(), _biomeName, Ui.WHITE);
        var barW = Ui.s(dc, 210);
        var biome = state.activeBiomeId;
        var target = GameData.BIOME_TARGETS[biome];
        var progress = state.biomeStepsProgress[biome];
        var cleared = state.isBiomeCleared(biome);
        Ui.bar(dc, mid - barW / 2, Ui.s(dc, 68), barW, Ui.s(dc, 14), progress, target, cleared ? Ui.GREEN : Ui.GOLD);
        var label = cleared ? Ui.str(Rez.Strings.BiomeCleared) : progress >= target ? Ui.str(Rez.Strings.BossReady) : progress + "/" + target;
        Ui.text(dc, mid, Ui.s(dc, 98), Ui.small(), label, cleared ? Ui.GREEN : Ui.SOFT);

        // Coins left, chest queue right
        var iconY = Ui.s(dc, 142);
        var left = Ui.s(dc, 48);
        var right = w - left;
        SpriteRenderer.draw(dc, _coin, left - 15, iconY - 16, 3);
        Ui.text(dc, left, iconY + Ui.s(dc, 34), Ui.small(), state.acornCoins.toString(), Ui.WHITE);
        SpriteRenderer.draw(dc, _chest, right - 20, iconY - 16, 2);
        Ui.text(dc, right, iconY + Ui.s(dc, 34), Ui.small(), "x" + state.pendingChests, state.pendingChests > 0 ? Ui.GOLD : Ui.WHITE);

        drawPill(dc, state);
    }

    private function drawPill(dc as Dc, state as SaveState) as Void {
        var mid = dc.getWidth() / 2;
        var y = Ui.s(dc, 311);
        var w = Ui.s(dc, 226);
        var h = Ui.s(dc, 44);
        var label;
        var accent = Ui.GOLD;
        var enabled = true;
        if (_action == ACT_CHEST) {
            enabled = state.pendingChests > 0;
            label = enabled ? Ui.str(Rez.Strings.OpenChest) : Ui.fmt(Rez.Strings.StepsToChest, [StepEconomy.stepsToNextChest(state)]);
        } else if (_action == ACT_BOSS) {
            label = Ui.str(Rez.Strings.Boss);
            accent = _tick % 4 < 2 ? Ui.RED : 0xFF8A2A;
        } else if (_action == ACT_ARMORY) {
            label = Ui.str(Rez.Strings.Armory);
        } else if (_action == ACT_MAP) {
            label = Ui.str(Rez.Strings.MapShop);
        } else {
            label = Ui.str(Rez.Strings.Settings);
        }
        Ui.pill(dc, mid - w / 2, y, w, h, label, enabled, accent);

        // Page dots
        var boss = BossLogic.isBossReady(state);
        var count = boss ? 5 : 4;
        var x = mid - (count - 1) * 7;
        for (var i = 0; i < 5; i++) {
            if (i != ACT_BOSS || boss) {
                dc.setColor(i == _action ? Ui.WHITE : 0x4A5262, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x - 3, y + h + 8, 6, 6);
                x += 14;
            }
        }
    }
}
