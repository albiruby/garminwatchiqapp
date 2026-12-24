import Toybox.Lang;
import Toybox.WatchUi;

// Semua menu daftar. Menu diganti (switchToView), bukan ditumpuk, sehingga
// Back dari layar mana pun langsung kembali ke bola salju.
module Menus {
    function text(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function openMain(state as GameState) as Void {
        var menu = new WatchUi.Menu2({:title => text(Rez.Strings.MenuTitle)});
        menu.addItem(new WatchUi.MenuItem(text(Rez.Strings.Gallery), state.ownedCount() + "/" + THEME_COUNT, :gallery, null));
        menu.addItem(new WatchUi.MenuItem(text(Rez.Strings.Workshop), state.starflakes + " Starflakes", :workshop, null));
        menu.addItem(new WatchUi.MenuItem(text(Rez.Strings.Settings), null, :settings, null));
        WatchUi.pushView(menu, new MainMenuDelegate(state), WatchUi.SLIDE_LEFT);
    }

    function openCategories(state as GameState) as Void {
        var menu = new WatchUi.Menu2({:title => text(Rez.Strings.Gallery)});
        for (var c = 0; c < ThemeCatalog.CATEGORIES.size(); c++) {
            var first = c * ThemeCatalog.PER_CATEGORY;
            var owned = 0;
            for (var i = 0; i < ThemeCatalog.PER_CATEGORY; i++) {
                if (state.ownsTheme(first + i)) {
                    owned++;
                }
            }
            menu.addItem(new WatchUi.MenuItem(text(ThemeCatalog.CATEGORIES[c]), owned + "/" + ThemeCatalog.PER_CATEGORY, first, null));
        }
        WatchUi.switchToView(menu, new CategoryMenuDelegate(state), WatchUi.SLIDE_LEFT);
    }

    function openWorkshop(state as GameState) as Void {
        var menu = new WatchUi.Menu2({:title => text(Rez.Strings.Workshop)});
        var progress = state.ownedCount() < THEME_COUNT
            ? state.ownedCount() + "/" + THEME_COUNT
            : text(Rez.Strings.AllOwned);
        menu.addItem(new WatchUi.MenuItem(text(Rez.Strings.Themes), progress, :themes, null));
        menu.addItem(new WatchUi.MenuItem(text(Rez.Strings.Particles), null, :particles, null));
        menu.addItem(new WatchUi.MenuItem(text(Rez.Strings.Bases), null, :bases, null));
        WatchUi.switchToView(menu, new WorkshopMenuDelegate(state), WatchUi.SLIDE_LEFT);
    }

    function openBrowser(state as GameState, shop as Boolean, firstId as Number) as Void {
        var view = new ThemeBrowserView(state, shop, firstId);
        WatchUi.switchToView(view, new ThemeBrowserDelegate(view), WatchUi.SLIDE_LEFT);
    }

    function openSettings(state as GameState) as Void {
        var menu = new WatchUi.Menu2({:title => text(Rez.Strings.Settings)});
        var labels = {:enabled => text(Rez.Strings.On), :disabled => text(Rez.Strings.Off)};
        menu.addItem(new WatchUi.ToggleMenuItem(text(Rez.Strings.Haptic), labels, :haptic, state.hapticEnabled, null));
        menu.addItem(new WatchUi.ToggleMenuItem(text(Rez.Strings.AutoSky), labels, :autoSky, state.autoTimeSkyEnabled, null));
        menu.addItem(new WatchUi.MenuItem(text(Rez.Strings.ResetSave), null, :reset, null));
        WatchUi.switchToView(menu, new SettingsMenuDelegate(state), WatchUi.SLIDE_LEFT);
    }

    // Tahap 1 dari 2 sebelum save dihapus.
    function openReset(state as GameState) as Void {
        var menu = new WatchUi.Menu2({:title => text(Rez.Strings.ResetTitle)});
        menu.addItem(new WatchUi.MenuItem(text(Rez.Strings.ResetCancel), null, :cancel, null));
        menu.addItem(new WatchUi.MenuItem(text(Rez.Strings.ResetGo), null, :go, null));
        WatchUi.switchToView(menu, new ResetMenuDelegate(state), WatchUi.SLIDE_LEFT);
    }

    function askPurchase(name as String, price as Number, onYes as Method() as Void) as Void {
        var message = Lang.format(text(Rez.Strings.BuyAsk), [name, price]);
        WatchUi.pushView(new WatchUi.Confirmation(message), new YesDelegate(onYes), WatchUi.SLIDE_UP);
    }

    function toast(id as ResourceId) as Void {
        if (WatchUi has :showToast) {
            WatchUi.showToast(text(id), null);
        }
    }
}

class YesDelegate extends WatchUi.ConfirmationDelegate {
    private var _onYes as Method() as Void;

    function initialize(onYes as Method() as Void) {
        ConfirmationDelegate.initialize();
        _onYes = onYes;
    }

    function onResponse(response as Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _onYes.invoke();
        }
        return true;
    }
}

class MainMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _state as GameState;

    function initialize(state as GameState) {
        Menu2InputDelegate.initialize();
        _state = state;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :gallery) {
            Menus.openCategories(_state);
        } else if (id == :workshop) {
            Menus.openWorkshop(_state);
        } else {
            Menus.openSettings(_state);
        }
    }
}

class CategoryMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _state as GameState;

    function initialize(state as GameState) {
        Menu2InputDelegate.initialize();
        _state = state;
    }

    function onSelect(item as MenuItem) as Void {
        Menus.openBrowser(_state, false, item.getId() as Number);
    }
}

class WorkshopMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _state as GameState;

    function initialize(state as GameState) {
        Menu2InputDelegate.initialize();
        _state = state;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :themes) {
            for (var i = 0; i < THEME_COUNT; i++) {
                if (!_state.ownsTheme(i)) {
                    Menus.openBrowser(_state, true, i);
                    return;
                }
            }
            Menus.toast(Rez.Strings.AllOwned);
        } else {
            var menu = new PartsMenu(_state, id == :bases);
            WatchUi.switchToView(menu, new PartsMenuDelegate(menu), WatchUi.SLIDE_LEFT);
        }
    }
}

// Daftar partikel atau alas: beli & pasang, atau ikuti bawaan tema (-1).
class PartsMenu extends WatchUi.Menu2 {
    private var _state as GameState;
    private var _bases as Boolean;
    private var _pending as Number = -1;

    function initialize(state as GameState, bases as Boolean) {
        Menu2.initialize({:title => Menus.text(bases ? Rez.Strings.Bases : Rez.Strings.Particles)});
        _state = state;
        _bases = bases;
        addItem(new WatchUi.MenuItem(Menus.text(Rez.Strings.FollowTheme), status(-1), -1, null));
        var names = bases ? ThemeCatalog.BASES : ThemeCatalog.PARTICLES;
        for (var i = 0; i < names.size(); i++) {
            addItem(new WatchUi.MenuItem(Menus.text(names[i]), status(i), i, null));
        }
    }

    private function owns(id as Number) as Boolean {
        return id < 0 || (_bases ? _state.ownsBase(id) : _state.ownsParticle(id));
    }

    private function price(id as Number) as Number {
        return _bases ? ThemeCatalog.BASE_PRICE[id] : ThemeCatalog.PARTICLE_PRICE[id];
    }

    private function status(id as Number) as String {
        if (id == (_bases ? _state.customBaseId : _state.customParticleId)) {
            return Menus.text(Rez.Strings.InUse);
        }
        if (id < 0) {
            return "";
        }
        return owns(id) ? Menus.text(Rez.Strings.Owned) : price(id) + " Starflakes";
    }

    function choose(id as Number) as Void {
        if (owns(id)) {
            if (_bases) {
                _state.useBase(id);
            } else {
                _state.useParticle(id);
            }
            refresh();
        } else if (_state.starflakes < price(id)) {
            Menus.toast(Rez.Strings.NotEnough);
        } else {
            _pending = id;
            var names = _bases ? ThemeCatalog.BASES : ThemeCatalog.PARTICLES;
            Menus.askPurchase(Menus.text(names[id]), price(id), method(:buyPending));
        }
    }

    function buyPending() as Void {
        if (_bases) {
            _state.buyBase(_pending);
        } else {
            _state.buyParticle(_pending);
        }
        refresh();
    }

    private function refresh() as Void {
        var count = (_bases ? BASE_KINDS : PARTICLE_KINDS) + 1;
        for (var i = 0; i < count; i++) {
            var item = getItem(i);
            if (item != null) {
                item.setSubLabel(status(i - 1));
            }
        }
        WatchUi.requestUpdate();
    }
}

class PartsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _menu as PartsMenu;

    function initialize(menu as PartsMenu) {
        Menu2InputDelegate.initialize();
        _menu = menu;
    }

    function onSelect(item as MenuItem) as Void {
        _menu.choose(item.getId() as Number);
    }
}

// SCR-05.
class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _state as GameState;

    function initialize(state as GameState) {
        Menu2InputDelegate.initialize();
        _state = state;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :haptic) {
            _state.setHaptic((item as ToggleMenuItem).isEnabled());
        } else if (id == :autoSky) {
            _state.setAutoTimeSky((item as ToggleMenuItem).isEnabled());
        } else {
            Menus.openReset(_state);
        }
    }
}

class ResetMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _state as GameState;

    function initialize(state as GameState) {
        Menu2InputDelegate.initialize();
        _state = state;
    }

    function onSelect(item as MenuItem) as Void {
        if (item.getId() == :go) {
            var message = Menus.text(Rez.Strings.ResetConfirm);
            WatchUi.pushView(new WatchUi.Confirmation(message), new YesDelegate(method(:confirmed)), WatchUi.SLIDE_UP);
        } else {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }

    function confirmed() as Void {
        _state.reset();
        Menus.toast(Rez.Strings.ResetDone);
    }
}
