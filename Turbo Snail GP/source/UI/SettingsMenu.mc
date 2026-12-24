import Toybox.Lang;
import Toybox.WatchUi;

// SCR-05, built on the native menu
module SettingsMenu {
    function build() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => Rez.Strings.Settings});
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Target, targetLabel(), :target, null));
        menu.addItem(new WatchUi.ToggleMenuItem(Rez.Strings.Haptic, null, :haptic, Game.state.hapticEnabled, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Reset, null, :reset, null));
        return menu;
    }

    // Shows the values of a freshly reset save.
    function refresh(menu as WatchUi.Menu2) as Void {
        var target = menu.getItem(0);
        var haptic = menu.getItem(1);
        if (target != null) {
            target.setSubLabel(targetLabel());
        }
        if (haptic instanceof WatchUi.ToggleMenuItem) {
            haptic.setEnabled(Game.state.hapticEnabled);
        }
    }

    function targetLabel() as String {
        var next = Game.state.nextTargetMinutes;
        var pending = next != Game.state.weeklyTargetMinutes;
        return Ui.fmt(pending ? Rez.Strings.TargetNext : Rez.Strings.TargetNow, [next]);
    }
}

class SettingsDelegate extends WatchUi.Menu2InputDelegate {
    private var _menu as WatchUi.Menu2;

    function initialize(menu as WatchUi.Menu2) {
        Menu2InputDelegate.initialize();
        _menu = menu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :target) {
            var next = Game.state.nextTargetMinutes;
            RaceStandingsEngine.setNextTarget(Game.state, next == 300 ? 150 : next + 75);
            Game.save();
            item.setSubLabel(SettingsMenu.targetLabel());
            WatchUi.requestUpdate();
        } else if (id == :haptic) {
            Game.state.hapticEnabled = (item as WatchUi.ToggleMenuItem).isEnabled();
            Game.save();
        } else if (id == :reset) {
            var dialog = new WatchUi.Confirmation(Ui.str(Rez.Strings.ResetAsk));
            WatchUi.pushView(dialog, new ResetDelegate(_menu), WatchUi.SLIDE_UP);
        }
    }
}

class ResetDelegate extends WatchUi.ConfirmationDelegate {
    private var _menu as WatchUi.Menu2;

    function initialize(menu as WatchUi.Menu2) {
        ConfirmationDelegate.initialize();
        _menu = menu;
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            // The circuit screen starts the new save when it reappears.
            Game.state = StorageManager.reset();
            SettingsMenu.refresh(_menu);
        }
        return true;
    }
}
