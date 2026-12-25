import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-04 Summit Log & Gear: flags, climber and the three gear slots.
class LogMenu extends PixelMenu {
    function initialize() {
        PixelMenu.initialize(Ui.str(Rez.Strings.MenuLog), false);
        addItem(new LogRow(Menus.ROW_FLAGS, Ui.str(Rez.Strings.Flags)));
        addItem(new LogRow(Menus.ROW_CLIMBER, Ui.str(Rez.Strings.Climber)));
        for (var slot = 0; slot < GearCatalog.SLOT_COUNT; slot++) {
            addItem(new SlotRow(slot));
        }
    }
}

class LogRow extends PixelRow {
    private var _row as Number;
    private var _shownAnimal as Number = -1;

    function initialize(row as Number, name as String) {
        PixelRow.initialize(row, name);
        _row = row;
    }

    function update(state as ClimbState) as Void {
        if (_row == Menus.ROW_FLAGS) {
            _sub = Menus.flagCount(state) + "/" + PeakCatalog.COUNT;
            if (_sprite == null) {
                _sprite = Sprite.icon(Rez.JsonData.IconFlag);
                _spriteSize = 4;
            }
        } else if (_shownAnimal != state.activeAnimalId) {
            _shownAnimal = state.activeAnimalId;
            _sub = Names.animal(_shownAnimal);
            _sprite = Sprite.animal(_shownAnimal)[0];
        }
    }
}

//! One gear slot, used in the log and in the shop.
class SlotRow extends PixelRow {
    private var _slot as Number;
    private var _shownGear as Number = -1;

    function initialize(slot as Number) {
        PixelRow.initialize(slot, Names.slot(slot));
        _slot = slot;
    }

    function update(state as ClimbState) as Void {
        var owned = 0;
        var first = _slot * GearCatalog.ITEMS_PER_SLOT;
        for (var i = 0; i < GearCatalog.ITEMS_PER_SLOT; i++) {
            if (ClimbEconomy.ownsGear(state, first + i)) {
                owned++;
            }
        }
        _sub = owned + "/" + GearCatalog.ITEMS_PER_SLOT;
        var gear = state.equippedGearIds[_slot] >= 0 ? state.equippedGearIds[_slot] : first;
        if (_shownGear != gear) {
            _shownGear = gear;
            _sprite = Sprite.gear(gear);
        }
    }
}

class LogMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var row = item.getId() as Number;
        if (row == Menus.ROW_FLAGS) {
            WatchUi.pushView(new FlagsView(), new WatchUi.BehaviorDelegate(), WatchUi.SLIDE_LEFT);
        } else if (row == Menus.ROW_CLIMBER) {
            WatchUi.pushView(new AnimalMenu(), new AnimalMenuDelegate(), WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.pushView(new GearMenu(row, false), new GearMenuDelegate(false), WatchUi.SLIDE_LEFT);
        }
    }
}

//! All 12 summit flags; empty poles for peaks still to climb.
class FlagsView extends WatchUi.View {
    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var state = getApp().state();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        Ui.center(dc, 56, Ui.str(Rez.Strings.Flags), 2, 250, Ui.WHITE);
        for (var id = 0; id < PeakCatalog.COUNT; id++) {
            var x = 74 + id % 4 * 66;
            var y = 154 + id / 4 * 76;
            if (SummitLogic.isSummited(state, id)) {
                PeakArt.drawFlag(dc, id, x, y, 4, 0);
            } else {
                dc.setColor(0x3A4466, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x, y - 52, 4, 52);
                dc.fillRectangle(x - 4, y - 4, 12, 4);
            }
        }
        Ui.center(dc, 342, Menus.flagCount(state) + "/" + PeakCatalog.COUNT, 1, 200, Ui.GOLD);
    }
}

class AnimalMenu extends PixelMenu {
    function initialize() {
        PixelMenu.initialize(Ui.str(Rez.Strings.Climber), false);
        for (var id = 0; id < AnimalCatalog.COUNT; id++) {
            addItem(new AnimalRow(id));
        }
        setFocus(getApp().state().activeAnimalId);
    }
}

class AnimalRow extends PixelRow {
    private var _animalId as Number;

    function initialize(animalId as Number) {
        PixelRow.initialize(animalId, Names.animal(animalId));
        _animalId = animalId;
        _subColor = Ui.GREEN;
    }

    function update(state as ClimbState) as Void {
        if (_sprite == null) {
            _sprite = Sprite.animal(_animalId)[0];
        }
        _sub = state.activeAnimalId == _animalId ? Ui.str(Rez.Strings.Worn) : "";
    }
}

class AnimalMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var app = getApp();
        app.state().activeAnimalId = item.getId() as Number;
        app.save();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
