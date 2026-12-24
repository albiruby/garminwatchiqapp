import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-02: chest opens, then the gear card with Equip / Keep / Next.
//! The loot is already saved before this screen appears (NFR-004).
class ChestRevealView extends GameView {
    private const OPEN_AT = 6; // frame when the lid pops
    private const CARD_AT = 9;

    private var _loot as LootResult;
    private var _gear as Array<Number>;
    private var _closed as Array<Number>;
    private var _opened as Array<Number>;
    private var _buttons as ButtonRow;
    private var _choosing as Boolean; // Equip / Keep still pending

    function initialize(loot as LootResult) {
        GameView.initialize();
        _closed = SpriteRenderer.load(Rez.JsonData.ChestClosed);
        _opened = SpriteRenderer.load(Rez.JsonData.ChestOpen);
        _loot = loot;
        _gear = SpriteRenderer.load(GameData.gearSprite(loot.gearId));
        _choosing = loot.isNew;
        _buttons = makeButtons();
    }

    private function show(loot as LootResult) as Void {
        _loot = loot;
        _gear = SpriteRenderer.load(GameData.gearSprite(loot.gearId));
        _choosing = loot.isNew;
        _buttons = makeButtons();
        _tick = 0;
        WatchUi.requestUpdate();
    }

    private function makeButtons() as ButtonRow {
        if (_choosing) {
            return new ButtonRow([Ui.str(Rez.Strings.Equip), Ui.str(Rez.Strings.Keep)]);
        }
        var chests = Game.state().pendingChests;
        if (chests > 0) {
            return new ButtonRow([Ui.fmt(Rez.Strings.Next, [chests]), Ui.str(Rez.Strings.Done)]);
        }
        return new ButtonRow([Ui.str(Rez.Strings.Done)]);
    }

    protected function advance() as Void {
        if (_tick == OPEN_AT) {
            Ui.buzz(_loot.isNew ? 75 : 40, _loot.isNew ? 200 : 80);
        }
    }

    function onSelectKey() as Boolean {
        if (_tick < CARD_AT) {
            _tick = CARD_AT; // skip the animation
            WatchUi.requestUpdate();
            return true;
        }
        return activate(_buttons.selected);
    }

    function onTapAt(x as Number, y as Number) as Boolean {
        if (_tick < CARD_AT) {
            return onSelectKey();
        }
        var button = _buttons.hit(x, y);
        return button < 0 ? true : activate(button);
    }

    function onPage(direction as Number) as Boolean {
        return _buttons.move();
    }

    private function activate(button as Number) as Boolean {
        var state = Game.state();
        if (_choosing) {
            if (button == 0) {
                state.equip(GameData.gearSlot(_loot.gearId), _loot.gearId);
                Game.save();
                Ui.buzz(50, 60);
            }
            if (state.pendingChests == 0) {
                return close();
            }
            _choosing = false;
            _buttons = makeButtons();
            WatchUi.requestUpdate();
            return true;
        }
        if (button == 0 && state.pendingChests > 0) {
            var loot = LootEngine.openChest(state);
            if (loot != null) {
                Game.save();
                show(loot);
                return true;
            }
        }
        return close();
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc, 0x000000);
        if (_tick < CARD_AT) {
            drawChest(dc);
        } else {
            drawCard(dc);
        }
    }

    private function drawChest(dc as Dc) as Void {
        var mid = dc.getWidth() / 2;
        var px = Ui.s(dc, 8);
        if (_tick < OPEN_AT) {
            var shake = (_tick % 2 == 0 ? -1 : 1) * _tick;
            SpriteRenderer.draw(dc, _closed, mid - 10 * px + shake, mid - 8 * px, px);
        } else {
            sparkle(dc, mid, mid - 4 * px, Ui.s(dc, 70 + 30 * (_tick - OPEN_AT)), false);
            SpriteRenderer.draw(dc, _opened, mid - 10 * px, mid - 12 * px, px);
        }
    }

    //! Square sparks on a ring; the card leaves out the two that would cover text.
    private function sparkle(dc as Dc, x as Number, y as Number, radius as Number, sidesOnly as Boolean) as Void {
        var dirs = [0, -10, 7, -7, 10, 0, 7, 7, 0, 10, -7, 7, -10, 0, -7, -7] as Array<Number>;
        var size = Ui.s(dc, 10);
        for (var i = 0; i < 16; i += 2) {
            if (!sidesOnly || dirs[i] != 0) {
                dc.setColor(i % 4 == 0 ? Ui.GOLD : Ui.tierColor(_loot.gearId), Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x + dirs[i] * radius / 10 - size / 2, y + dirs[i + 1] * radius / 10 - size / 2, size, size);
            }
        }
    }

    private function drawCard(dc as Dc) as Void {
        var w = dc.getWidth();
        var mid = w / 2;
        var id = _loot.gearId;
        var slot = GameData.gearSlot(id);
        var color = Ui.tierColor(id);
        var maxW = Ui.s(dc, 330);

        if (_loot.isNew) {
            sparkle(dc, mid, Ui.s(dc, 136), Ui.s(dc, 70 + 5 * (_tick % 3)), true);
        }
        Ui.text(dc, mid, Ui.s(dc, 48), Ui.medium(), Ui.str(_loot.isNew ? Rez.Strings.NewGear : Rez.Strings.Duplicate), _loot.isNew ? Ui.GOLD : Ui.SOFT);
        var px = Ui.s(dc, 7);
        SpriteRenderer.draw(dc, _gear, mid - GameData.GEAR_SIZE[slot * 2] * px / 2, Ui.s(dc, 136) - GameData.GEAR_SIZE[slot * 2 + 1] * px / 2, px);
        Ui.fit(dc, mid, Ui.s(dc, 220), Ui.medium(), Ui.str(GameData.gearName(id)), color, maxW);
        if (_loot.isNew) {
            Ui.text(dc, mid, Ui.s(dc, 254), Ui.small(), Ui.fmt(Rez.Strings.PowerOf, [Ui.tierName(id), GameData.gearPower(id)]), Ui.SOFT);
        } else {
            Ui.text(dc, mid, Ui.s(dc, 254), Ui.small(), Ui.fmt(Rez.Strings.Coins, [_loot.coins]), Ui.GOLD);
        }
        _buttons.draw(dc, Ui.s(dc, 288));
    }
}
