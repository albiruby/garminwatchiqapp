import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-05 Camp Shop & Settings.
class ShopMenu extends PixelMenu {
    function initialize() {
        PixelMenu.initialize(Ui.str(Rez.Strings.MenuShop), true);
        for (var slot = 0; slot < GearCatalog.SLOT_COUNT; slot++) {
            addItem(new SlotRow(slot));
        }
        addItem(new SettingRow(Menus.ROW_HAPTIC, Ui.str(Rez.Strings.Haptic), Rez.JsonData.IconHaptic));
        addItem(new SettingRow(Menus.ROW_RESET, Ui.str(Rez.Strings.Reset), Rez.JsonData.IconReset));
    }
}

class SettingRow extends PixelRow {
    private var _row as Number;

    function initialize(row as Number, name as String, icon as ResourceId) {
        PixelRow.initialize(row, name);
        _row = row;
        _sprite = Sprite.icon(icon);
        _spriteSize = 4;
    }

    function update(state as ClimbState) as Void {
        if (_row == Menus.ROW_RESET) {
            _sub = Ui.str(Rez.Strings.ResetSub);
        } else {
            _sub = Ui.str(state.hapticEnabled ? Rez.Strings.On : Rez.Strings.Off);
            _subColor = state.hapticEnabled ? Ui.GREEN : Ui.SOFT;
        }
    }
}

class ShopMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var app = getApp();
        var state = app.state();
        var row = item.getId() as Number;
        if (row == Menus.ROW_HAPTIC) {
            state.hapticEnabled = !state.hapticEnabled;
            app.save();
            Ui.buzz(state, 200);
            WatchUi.requestUpdate();
        } else if (row == Menus.ROW_RESET) {
            WatchUi.pushView(new WatchUi.Confirmation(Ui.str(Rez.Strings.ResetAsk)), new ResetDelegate(), WatchUi.SLIDE_UP);
        } else {
            WatchUi.pushView(new GearMenu(row, true), new GearMenuDelegate(true), WatchUi.SLIDE_LEFT);
        }
    }
}

class ResetDelegate extends WatchUi.ConfirmationDelegate {
    function initialize() {
        ConfirmationDelegate.initialize();
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            getApp().reset();
        }
        return true;
    }
}
