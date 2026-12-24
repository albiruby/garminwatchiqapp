import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-05: native menus for box colour, haptics, favourites and reset.
class SettingsMenu extends WatchUi.Menu2 {
    static const THEME_NAMES = [Rez.Strings.Theme0, Rez.Strings.Theme1, Rez.Strings.Theme2] as Array<ResourceId>;

    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.Settings });
        addItem(new MenuItem(Rez.Strings.BoxColor, THEME_NAMES[Store.boxThemeId], :theme, null));
        addItem(new ToggleMenuItem(Rez.Strings.Haptics, { :enabled => Rez.Strings.On, :disabled => Rez.Strings.Off },
            :haptic, Store.hapticEnabled, null));
        addItem(new MenuItem(Rez.Strings.Favorites, null, :favorites, null));
        addItem(new MenuItem(Rez.Strings.Reset, null, :reset, null));
    }
}

class SettingsDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :theme) {
            Store.setTheme((Store.boxThemeId + 1) % 3);
            item.setSubLabel(SettingsMenu.THEME_NAMES[Store.boxThemeId]);
            WatchUi.requestUpdate();
        } else if (id == :haptic) {
            Store.setHaptic((item as ToggleMenuItem).isEnabled());
            Ui.buzz(50, 80);
        } else if (id == :favorites) {
            Flow.openPresets();
        } else if (id == :reset) {
            Flow.openReset(1);
        }
    }

    function onBack() as Void {
        Flow.home();
    }
}

//! Three saved boxes (Could Have).
class PresetMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.Favorites });
        for (var i = 0; i < Store.PRESET_COUNT; i++) {
            addItem(new MenuItem(Ui.format(Rez.Strings.Preset, i + 1), describe(i), i, null));
        }
    }

    static function describe(index as Number) as String {
        if (!Store.hasPreset(index)) {
            return Ui.text(Rez.Strings.Empty);
        }
        return Ui.dishName(Store.presets[index * 3]) + ", " + Ui.dishName(Store.presets[index * 3 + 1]) + ", "
            + Ui.dishName(Store.presets[index * 3 + 2]);
    }
}

class PresetDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        Flow.openPreset(item.getId() as Number);
    }

    function onBack() as Void {
        Flow.openSettings(false);
    }
}

class PresetActionMenu extends WatchUi.Menu2 {
    function initialize(index as Number) {
        Menu2.initialize({ :title => Ui.format(Rez.Strings.Preset, index + 1) });
        if (Store.hasPreset(index)) {
            addItem(new MenuItem(Rez.Strings.UsePreset, null, :use, null));
        }
        addItem(new MenuItem(Rez.Strings.SavePreset, null, :save, null));
    }
}

class PresetActionDelegate extends WatchUi.Menu2InputDelegate {
    private var _index as Number;

    function initialize(index as Number) {
        Menu2InputDelegate.initialize();
        _index = index;
    }

    function onSelect(item as MenuItem) as Void {
        if (item.getId() == :use) {
            Store.usePreset(_index);
            Flow.finishBox();
        } else {
            Store.savePreset(_index);
            Ui.buzz(30, 40);
            Flow.openPresets();
        }
    }

    function onBack() as Void {
        Flow.openPresets();
    }
}

//! Two-step reset. Cancel is always the first, focused item.
class ResetMenu extends WatchUi.Menu2 {
    function initialize(stage as Number) {
        Menu2.initialize({ :title => stage == 1 ? Rez.Strings.ResetAsk1 : Rez.Strings.ResetAsk2 });
        addItem(new MenuItem(Rez.Strings.Cancel, null, :cancel, null));
        addItem(new MenuItem(stage == 1 ? Rez.Strings.Continue : Rez.Strings.Erase, null, :yes, null));
    }
}

class ResetDelegate extends WatchUi.Menu2InputDelegate {
    private var _stage as Number;

    function initialize(stage as Number) {
        Menu2InputDelegate.initialize();
        _stage = stage;
    }

    function onSelect(item as MenuItem) as Void {
        if (item.getId() != :yes) {
            onBack();
        } else if (_stage == 1) {
            Flow.openReset(2);
        } else {
            Store.reset();
            Ui.buzz(80, 200);
            Flow.home();
        }
    }

    function onBack() as Void {
        Flow.openSettings(false);
    }
}
