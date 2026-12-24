import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-03: a five second bonk fight decided by gear Power, then the result.
class BossClashView extends GameView {
    private const INTRO = 6; // frames of walking in
    private const END = 30; // 30 frames x 166 ms = 5 s

    private var _biome as Number;
    private var _won as Boolean;
    private var _power as Number;
    private var _knight as KnightSprite;
    private var _boss as Array<Number>;
    private var _scene as BiomeScene;
    private var _button as ButtonRow;
    private var _hint as String;

    function initialize() {
        GameView.initialize();
        var state = Game.state();
        _biome = state.activeBiomeId;
        _power = BossLogic.totalPower(state);
        _won = BossLogic.clash(state);
        if (_won) {
            Game.save(); // before the animation, so leaving early keeps the win
        }
        _hint = _won ? "" : makeHint(state);
        _knight = new KnightSprite();
        _boss = SpriteRenderer.load(GameData.bossSprite(_biome));
        _scene = new BiomeScene(_biome);
        _button = new ButtonRow([Ui.str(_won ? Rez.Strings.Claim : Rez.Strings.Ok)]);
    }

    private function makeHint(state as SaveState) as String {
        var slot = BossLogic.upgradeSlot(state);
        if (slot >= 0) {
            return Ui.fmt(Rez.Strings.HintEquip, [Ui.slotName(slot)]);
        }
        return Ui.fmt(Rez.Strings.HintFind, [Ui.slotName(BossLogic.weakestSlot(state))]);
    }

    protected function frameMs() as Number {
        return 166; // 6 FPS
    }

    protected function advance() as Void {
        if (_tick < END && _tick > INTRO && (_tick - INTRO) % 6 == 3) {
            Ui.buzz(60, 60);
        } else if (_tick == END) {
            Ui.buzz(_won ? 100 : 40, _won ? 300 : 120);
        }
    }

    function onSelectKey() as Boolean {
        if (_tick < END) {
            _tick = END;
            WatchUi.requestUpdate();
            return true;
        }
        return leave();
    }

    function onBackKey() as Boolean {
        return leave();
    }

    private function leave() as Boolean {
        if (_won && _biome == 4) {
            var hero = new HeroView();
            WatchUi.switchToView(hero, new GameDelegate(hero), WatchUi.SLIDE_IMMEDIATE);
            return true;
        }
        return close();
    }

    function onUpdate(dc as Dc) as Void {
        if (_tick < END) {
            drawFight(dc);
        } else {
            drawResult(dc);
        }
    }

    private function drawFight(dc as Dc) as Void {
        var w = dc.getWidth();
        var mid = w / 2;
        var px = Ui.s(dc, 4);
        var ground = Ui.s(dc, 282);
        Ui.clear(dc, _scene.sky());
        _scene.draw(dc, _tick < INTRO ? _tick : INTRO, ground, w / 78);

        var hx = Ui.s(dc, 112);
        var hy = ground + px;
        var bx = Ui.s(dc, 276);
        var by = ground + px;
        var bonk = false;
        if (_tick < INTRO) {
            hx -= (INTRO - _tick) * 5 * px;
            bx += (INTRO - _tick) * 5 * px;
        } else if (_tick < 24) {
            // Three dashes: wind-up, dash, bonk, bounce back.
            var step = (_tick - INTRO) % 6;
            var dash = ([0, -3, 6, 11, 5, 1] as Array<Number>)[step] * px;
            hx += dash;
            bonk = step == 3;
            if (step == 3 || step == 4) {
                bx += 2 * px;
            }
        } else {
            // Finale: the loser tumbles away in an arc.
            var t = _tick - 23;
            var arc = t * (8 - t) * 2 * px;
            if (_won) {
                bx += t * 5 * px;
                by -= arc;
            } else {
                hx -= t * 5 * px;
                hy -= arc;
            }
        }
        SpriteRenderer.draw(dc, _boss, bx - 16 * px, by - 31 * px - (_tick % 4 < 2 ? 0 : px), px);
        _knight.draw(dc, _tick, hx, hy, px);
        if (bonk) {
            star(dc, (hx + bx) / 2, ground - 16 * px, px * 3);
        }

        Ui.fit(dc, mid, Ui.s(dc, 60), Ui.medium(), Ui.str(GameData.bossName(_biome)), Ui.WHITE, Ui.s(dc, 280));
        Ui.text(dc, mid, Ui.s(dc, 334), Ui.medium(), _power + " vs " + GameData.BOSS_POWER[_biome], Ui.GOLD);
    }

    private function star(dc as Dc, x as Number, y as Number, r as Number) as Void {
        dc.setColor(Ui.GOLD, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - r * 2, y - r / 2, r * 4, r);
        dc.fillRectangle(x - r / 2, y - r * 2, r, r * 4);
        dc.fillRectangle(x - r, y - r, r * 2, r * 2);
        dc.setColor(Ui.WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - r / 2, y - r / 2, r, r);
    }

    private function drawResult(dc as Dc) as Void {
        var mid = dc.getWidth() / 2;
        var px = Ui.s(dc, 4);
        var maxW = Ui.s(dc, 340);
        Ui.clear(dc, 0x000000);
        Ui.text(dc, mid, Ui.s(dc, 62), Ui.large(), Ui.str(_won ? Rez.Strings.Victory : Rez.Strings.TryAgain), _won ? Ui.GOLD : 0xFF8FAB);
        _knight.draw(dc, _won ? _tick : 0, mid, Ui.s(dc, 202) - (_won && _tick % 4 < 2 ? px : 0), px);
        // The longer line goes first, where the round screen is wider.
        var first;
        var second;
        if (_won) {
            first = Ui.str(Rez.Strings.HeroBody);
            if (_biome < 4) {
                first = Ui.fmt(Rez.Strings.BiomeOpen, [Ui.str(GameData.biomeName(_biome + 1))]);
            }
            second = Ui.fmt(Rez.Strings.BonusChests, [GameData.BONUS_CHESTS]);
        } else {
            first = Ui.fmt(Rez.Strings.NeedPower, [GameData.BOSS_POWER[_biome] - _power]);
            second = _hint;
        }
        Ui.fit(dc, mid, Ui.s(dc, 230), Ui.medium(), first, _won ? Ui.GREEN : Ui.WHITE, maxW);
        Ui.fit(dc, mid, Ui.s(dc, 266), Ui.small(), second, Ui.SOFT, maxW);
        _button.draw(dc, Ui.s(dc, 294));
    }
}
