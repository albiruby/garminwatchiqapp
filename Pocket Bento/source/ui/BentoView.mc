import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-01: the active bento box.
class BentoView extends WatchUi.View {
    static const FRAME_MS = 250;
    static const TOAST_TICKS = 10;
    static const MENU_TICKS = 24;
    static const ITEMS = [GameData.ICON_ARRANGE, GameData.ICON_COOK, GameData.ICON_DEX, GameData.ICON_SETTINGS] as Array<Number>;
    static const LABELS = [Rez.Strings.Arrange, Rez.Strings.Kitchen, Rez.Strings.BentoDex, Rez.Strings.Settings] as Array<ResourceId>;

    //! Highlighted bottom-menu item, or -1 while the menu is hidden.
    public var menuIndex as Number = -1;
    public var box as BentoRenderer?;

    private var _timer as Timer.Timer = new Timer.Timer();
    private var _phase as Number = 0;
    private var _menuTicks as Number = 0;
    private var _earned as Number = 0;
    private var _toastTicks as Number = 0;

    function initialize() {
        View.initialize();
    }

    function onLayout(dc as Dc) as Void {
        box = new BentoRenderer(dc.getWidth(), dc.getHeight());
    }

    function onShow() as Void {
        _earned = StepEconomy.claim();
        if (_earned > 0) {
            _toastTicks = TOAST_TICKS;
            Ui.buzz(40, 60);
        }
        menuIndex = -1;
        _timer.start(method(:onTick), FRAME_MS, true);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTick() as Void {
        _phase = (_phase + 1) % 64;
        if (_toastTicks > 0) {
            _toastTicks--;
        }
        if (menuIndex >= 0) {
            _menuTicks--;
            if (_menuTicks <= 0) {
                menuIndex = -1;
            }
        }
        if (Store.shouldCelebrateMaster()) {
            Store.markMasterShown();
            Flow.openMaster();
            return;
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var b = box;
        if (b == null) {
            return;
        }
        b.draw(dc, Store.slots, Store.boxThemeId, -1);
        b.drawSteam(dc, _phase);
        if (menuIndex >= 0) {
            drawMenu(dc, b);
        } else {
            drawCoins(dc, b);
        }
        if (_toastTicks > 0) {
            drawToast(dc, b);
        }
    }

    //! Moves the bottom-menu highlight, opening the menu on the first press.
    function moveMenu(step as Number) as Void {
        if (menuIndex < 0) {
            menuIndex = step > 0 ? 1 : ITEMS.size() - 1;
        } else {
            menuIndex = (menuIndex + step + ITEMS.size()) % ITEMS.size();
        }
        _menuTicks = MENU_TICKS;
        WatchUi.requestUpdate();
    }

    function hideMenu() as Void {
        menuIndex = -1;
        WatchUi.requestUpdate();
    }

    function menuTop(b as BentoRenderer) as Number {
        return b.cy + b.cy * 24 / 100;
    }

    //! Menu item under a touch, or -1.
    function menuItemAt(x as Number, y as Number) as Number {
        var b = box;
        if (b == null || menuIndex < 0 || y < menuTop(b)) {
            return -1;
        }
        var step = itemStep(b);
        var i = (x - (b.cx - step * 2)) / step;
        return i >= 0 && i < ITEMS.size() && x >= b.cx - step * 2 ? i : -1;
    }

    private function itemStep(b as BentoRenderer) as Number {
        return b.cx * 32 / 100;
    }

    //! Coin clasp on the front of the box.
    private function drawCoins(dc as Dc, b as BentoRenderer) as Void {
        var y = b.cy + b.inner - 14;
        var w = dc.getTextWidthInPixels(Store.coins.toString(), Ui.medium()) + 52;
        dc.setColor(BentoRenderer.THEMES[Store.boxThemeId][1], Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(b.cx - w / 2, y - 17, w, 34, 8);
        Ui.coins(dc, b.cx, y, Store.coins, Ui.TEXT);
    }

    private function drawMenu(dc as Dc, b as BentoRenderer) as Void {
        var top = menuTop(b);
        dc.setColor(Ui.PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, top, b.cx * 2, b.cy * 2 - top);
        dc.setColor(BentoRenderer.THEMES[Store.boxThemeId][0], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, top, b.cx * 2, 4);
        var step = itemStep(b);
        for (var i = 0; i < ITEMS.size(); i++) {
            var x = b.cx - step * 2 + step * i + step / 2;
            var y = top + 38;
            if (i == menuIndex) {
                dc.setColor(0x6B4630, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(x - 29, y - 28, 58, 56, 12);
            }
            Sprites.centered(dc, ITEMS[i], x, y, 2);
        }
        Ui.write(dc, b.cx, top + 84, Ui.medium(), Ui.TEXT, Ui.text(LABELS[menuIndex]), Ui.CENTER);
        Ui.coins(dc, b.cx, top + 118, Store.coins, Ui.GOLD);
    }

    private function drawToast(dc as Dc, b as BentoRenderer) as Void {
        var label = "+" + _earned;
        var w = dc.getTextWidthInPixels(label, Ui.medium()) + 78;
        var y = b.cy - (TOAST_TICKS - _toastTicks) * 2;
        dc.setColor(Ui.GOLD, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(b.cx - w / 2 - 3, y - 27, w + 6, 54, 16);
        dc.setColor(Ui.PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(b.cx - w / 2, y - 24, w, 48, 14);
        Sprites.centered(dc, GameData.ICON_COIN, b.cx - w / 2 + 32, y, 1);
        Ui.write(dc, b.cx - w / 2 + 52, y, Ui.medium(), Ui.GOLD, label, Ui.LEFT);
    }
}

class BentoDelegate extends WatchUi.BehaviorDelegate {
    private var _view as BentoView;

    function initialize(view as BentoView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.moveMenu(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.moveMenu(-1);
        return true;
    }

    function onMenu() as Boolean {
        _view.moveMenu(1);
        return true;
    }

    // onSelect() also fires for taps, so buttons and touch are handled apart.
    function onKey(event as KeyEvent) as Boolean {
        if (event.getKey() != WatchUi.KEY_ENTER) {
            return false;
        }
        open(_view.menuIndex < 0 ? 0 : _view.menuIndex, 0);
        return true;
    }

    function onTap(event as ClickEvent) as Boolean {
        var b = _view.box;
        if (b == null) {
            return false;
        }
        var at = event.getCoordinates();
        if (_view.menuIndex >= 0) {
            var item = _view.menuItemAt(at[0], at[1]);
            if (item >= 0) {
                open(item, 0);
            } else {
                _view.hideMenu();
            }
            return true;
        }
        if (at[1] > b.cy + b.inner - 34) {
            _view.moveMenu(1);
            return true;
        }
        var slot = b.slotAt(at[0], at[1]);
        if (slot >= 0) {
            open(0, slot);
        }
        return true;
    }

    function onBack() as Boolean {
        if (_view.menuIndex >= 0) {
            _view.hideMenu();
            return true;
        }
        return false;
    }

    private function open(item as Number, slot as Number) as Void {
        if (item == 0) {
            Flow.openArrange(slot);
        } else if (item == 1) {
            Flow.openKitchen(true);
        } else if (item == 2) {
            Flow.openDex(0, true);
        } else {
            Flow.openSettings(true);
        }
    }
}
