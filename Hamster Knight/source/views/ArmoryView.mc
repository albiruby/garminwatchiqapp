import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-04: 3 tabs x 15 gear. Up/Down walks through all gear, holding Up or
//! tapping a tab icon jumps to the next slot, Select equips.
class ArmoryView extends GameView {
    private var _tabs as Array<Array<Number> >;
    private var _index as Number;
    private var _gear as Array<Number>;
    private var _name as String = "";

    function initialize() {
        GameView.initialize();
        _tabs = [] as Array<Array<Number> >;
        for (var slot = 0; slot < 3; slot++) {
            _tabs.add(SpriteRenderer.load(GameData.gearSprite(slot * 15)));
        }
        var worn = Game.state().equippedWeaponId;
        _index = worn < 0 ? 0 : worn;
        _gear = [];
        select(_index);
    }

    protected function frameMs() as Number {
        return 0;
    }

    private function select(index as Number) as Boolean {
        _index = (index + GameData.GEAR_COUNT) % GameData.GEAR_COUNT;
        _gear = SpriteRenderer.load(GameData.gearSprite(_index));
        _name = Ui.str(GameData.gearName(_index));
        WatchUi.requestUpdate();
        return true;
    }

    //! Opens a tab at the worn gear, or at its first entry.
    private function openTab(slot as Number) as Boolean {
        var worn = Game.state().equippedId(slot);
        return select(worn < 0 ? slot * 15 : worn);
    }

    function onPage(direction as Number) as Boolean {
        return select(_index + direction);
    }

    function onMenuKey() as Boolean {
        return openTab((GameData.gearSlot(_index) + 1) % 3);
    }

    function onSelectKey() as Boolean {
        var state = Game.state();
        var slot = GameData.gearSlot(_index);
        if (state.ownsGear(_index) && state.equippedId(slot) != _index) {
            state.equip(slot, _index);
            Game.save();
            Ui.buzz(50, 60);
            WatchUi.requestUpdate();
        }
        return true;
    }

    function onTapAt(x as Number, y as Number) as Boolean {
        var w = _width;
        if (y < w * 27 / 100) {
            return openTab(x < w * 40 / 100 ? 0 : x < w * 60 / 100 ? 1 : 2);
        }
        if (y > w * 72 / 100) {
            return onSelectKey();
        }
        if (x < w * 30 / 100) {
            return onPage(-1);
        }
        return x > w * 70 / 100 ? onPage(1) : true;
    }

    private var _width as Number = 390;

    function onUpdate(dc as Dc) as Void {
        var state = Game.state();
        var w = dc.getWidth();
        _width = w;
        var mid = w / 2;
        var slot = GameData.gearSlot(_index);
        var owned = state.ownsGear(_index);
        var worn = state.equippedId(slot) == _index;
        Ui.clear(dc, 0x000000);

        Ui.text(dc, mid, Ui.s(dc, 26), Ui.small(), state.ownedCount() + "/" + GameData.GEAR_COUNT, Ui.GOLD);
        var gap = Ui.s(dc, 74);
        for (var i = 0; i < 3; i++) {
            var x = mid + (i - 1) * gap;
            var half = Ui.s(dc, 26);
            dc.setColor(i == slot ? 0x4B2A7B : Ui.PANEL, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(x - half, Ui.s(dc, 46), half * 2, Ui.s(dc, 48), 8);
            SpriteRenderer.draw(dc, _tabs[i], x - GameData.GEAR_SIZE[i * 2], Ui.s(dc, 70) - GameData.GEAR_SIZE[i * 2 + 1], 2);
        }

        var px = Ui.s(dc, 7);
        var x0 = mid - GameData.GEAR_SIZE[slot * 2] * px / 2;
        var y0 = Ui.s(dc, 160) - GameData.GEAR_SIZE[slot * 2 + 1] * px / 2;
        if (owned) {
            SpriteRenderer.draw(dc, _gear, x0, y0, px);
        } else {
            SpriteRenderer.drawFlat(dc, _gear, x0, y0, px, 0x3A3350);
        }
        arrow(dc, Ui.s(dc, 60), Ui.s(dc, 160), -1);
        arrow(dc, w - Ui.s(dc, 60), Ui.s(dc, 160), 1);

        Ui.fit(dc, mid, Ui.s(dc, 236), Ui.medium(), owned ? _name : "???", owned ? Ui.tierColor(_index) : Ui.DIM, Ui.s(dc, 340));
        Ui.text(dc, mid, Ui.s(dc, 268), Ui.small(), Ui.fmt(Rez.Strings.PowerOf, [Ui.tierName(_index), GameData.gearPower(_index)]), Ui.SOFT);

        var bw = Ui.s(dc, 210);
        var label = !owned ? Rez.Strings.Locked : worn ? Rez.Strings.Equipped : Rez.Strings.Equip;
        Ui.pill(dc, mid - bw / 2, Ui.s(dc, 294), bw, Ui.s(dc, 46), Ui.str(label), owned && !worn, Ui.GOLD);
        Ui.text(dc, mid, Ui.s(dc, 362), Ui.small(), (_index % 15 + 1) + "/15", Ui.DIM);
    }

    private function arrow(dc as Dc, x as Number, y as Number, dir as Number) as Void {
        dc.setColor(Ui.DIM, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 4; i++) {
            dc.fillRectangle(x - dir * i * 6 - 3, y - i * 6 - 3, 6, i * 12 + 6);
        }
    }
}
