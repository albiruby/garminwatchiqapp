import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// SCR-02 dan SCR-03: satu tema per halaman, sehingga hanya satu figurin dimuat.
class ThemeBrowserView extends WatchUi.View {
    public var state as GameState;
    public var themeId as Number;
    private var _shop as Boolean;
    private var _scene as ThemeScene?;
    private var _small as FontResource?;
    private var _large as FontResource?;
    private var _message as ResourceId?;

    // shop = true: hanya tema yang belum dimiliki, dengan harga.
    function initialize(gameState as GameState, shop as Boolean, firstId as Number) {
        View.initialize();
        state = gameState;
        _shop = shop;
        themeId = firstId;
    }

    function onLayout(dc as Dc) as Void {
        _small = WatchUi.loadResource(Rez.Fonts.PixelSmall) as FontResource;
        _large = WatchUi.loadResource(Rez.Fonts.PixelLarge) as FontResource;
    }

    function onHide() as Void {
        _scene = null;
    }

    function browse(direction as Number) as Void {
        var id = themeId;
        do {
            id = (id + direction + THEME_COUNT) % THEME_COUNT;
        } while (_shop && state.ownsTheme(id) && id != themeId);
        themeId = id;
        _scene = null;
        _message = null;
        WatchUi.requestUpdate();
    }

    function select() as Void {
        if (state.ownsTheme(themeId)) {
            state.displayTheme(themeId);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        } else if (!_shop) {
            showMessage(Rez.Strings.SeeWorkshop);
        } else if (state.starflakes < ThemeCatalog.price(themeId)) {
            showMessage(Rez.Strings.NotEnough);
        } else {
            Menus.askPurchase(ThemeCatalog.name(themeId), ThemeCatalog.price(themeId), method(:buy));
        }
    }

    function buy() as Void {
        if (state.buyTheme(themeId)) {
            showMessage(Rez.Strings.Bought);
        }
    }

    function toggleFavorite() as Void {
        if (state.ownsTheme(themeId)) {
            showMessage(state.toggleFavorite(themeId) ? Rez.Strings.FavoriteOn : Rez.Strings.FavoriteOff);
        }
    }

    private function showMessage(message as ResourceId) as Void {
        _message = message;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var small = _small;
        var large = _large;
        if (small == null || large == null) {
            return;
        }
        var w = dc.getWidth();
        var owned = state.ownsTheme(themeId);
        var scene = _scene;
        if (scene == null) {
            scene = new ThemeScene(themeId);
            _scene = scene;
        }
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(0x9FDCF5, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, w * 0.07, small, state.ownedCount() + "/" + THEME_COUNT, center);
        dc.setColor(0xC6DBEE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, w * 0.14, small, ThemeCatalog.categoryName(themeId), center);

        var globe = new GlobeRenderer(w / 2, (w * 0.415).toNumber(), (w * 0.215).toNumber());
        globe.drawScene(dc, scene, false, !owned && !_shop);
        globe.drawGlass(dc);
        if (state.isFavorite(themeId)) {
            StarflakeIcon.draw(dc, (w * 0.74).toNumber(), (w * 0.25).toNumber());
        }

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var name = ThemeCatalog.name(themeId);
        var font = dc.getTextWidthInPixels(name, large) > w * 0.86 ? small : large;
        dc.drawText(w / 2, w * 0.71, font, name, center);
        drawStatus(dc, small, w, owned, center);
    }

    private function drawStatus(dc as Dc, font as FontResource, w as Number, owned as Boolean, center as Number) as Void {
        var y = (w * 0.81).toNumber();
        var message = _message;
        if (message == null && !owned && _shop) {
            var price = ThemeCatalog.price(themeId).toString();
            dc.setColor(state.starflakes >= ThemeCatalog.price(themeId) ? 0xFFE08A : 0x8D93A6, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2 + 10, y, font, price, center);
            StarflakeIcon.draw(dc, w / 2 - 6 - dc.getTextWidthInPixels(price, font) / 2, y);
            return;
        }
        if (message == null) {
            if (!owned) {
                message = Rez.Strings.Locked;
            } else if (themeId == state.activeThemeId) {
                message = Rez.Strings.OnDisplay;
            } else {
                message = Rez.Strings.TapToDisplay;
            }
        }
        dc.setColor(owned ? 0x7ED6A5 : 0x8D93A6, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, y, font, WatchUi.loadResource(message as ResourceId) as String, center);
    }
}

class ThemeBrowserDelegate extends WatchUi.BehaviorDelegate {
    private var _view as ThemeBrowserView;

    function initialize(view as ThemeBrowserView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.select();
        return true;
    }

    function onNextPage() as Boolean {
        _view.browse(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.browse(-1);
        return true;
    }

    function onMenu() as Boolean {
        _view.toggleFavorite();
        return true;
    }

    function onHold(event as ClickEvent) as Boolean {
        return onMenu();
    }
}
