import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Pixel-art list used by the kitchen and the BentoDex. Rows are drawn on
//! demand, so only visible dishes are decoded.
class PixelMenu extends WatchUi.CustomMenu {
    static const ROW_HEIGHT = 84;

    function initialize(title as String, showCoins as Boolean, focus as Number) {
        CustomMenu.initialize(ROW_HEIGHT, Ui.BG, {
            :title => new MenuTitle(title, showCoins),
            :titleItemHeight => 96,
            :focus => focus
        });
    }
}

class MenuTitle extends WatchUi.Drawable {
    private var _text as String;
    private var _coins as Boolean;

    function initialize(text as String, coins as Boolean) {
        Drawable.initialize({});
        _text = text;
        _coins = coins;
    }

    function draw(dc as Dc) as Void {
        dc.setColor(Ui.BG, Ui.BG);
        dc.clear();
        var cx = dc.getWidth() / 2;
        var h = dc.getHeight();
        if (_coins) {
            Ui.coins(dc, cx, h * 34 / 100, Store.coins, Ui.GOLD);
        }
        Ui.write(dc, cx, h * (_coins ? 74 : 62) / 100, Ui.fit(dc, _text, dc.getWidth() * 96 / 100), Ui.TEXT, _text, Ui.CENTER);
    }
}

//! Sprite on the left, title and one small line on the right.
class RowItem extends WatchUi.CustomMenuItem {
    protected var _title as String;
    protected var _sub as String;
    protected var _subColor as Number;
    protected var _sprite as Number;
    protected var _locked as Boolean;

    function initialize(id as Number, sprite as Number, locked as Boolean, title as String, sub as String, subColor as Number) {
        CustomMenuItem.initialize(id, {});
        _sprite = sprite;
        _locked = locked;
        _title = title;
        _sub = sub;
        _subColor = subColor;
    }

    function draw(dc as Dc) as Void {
        var w = dc.getWidth();
        var cy = dc.getHeight() / 2;
        dc.setColor(Ui.BG, Ui.BG);
        dc.clear();
        dc.setAntiAlias(true);
        if (isFocused()) {
            dc.setColor(0x4A3022, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(w * 7 / 100, 3, w * 86 / 100, dc.getHeight() - 6, 18);
        }
        var sx = w * 19 / 100;
        if (_locked) {
            Sprites.silhouette(dc, _sprite, sx, cy, 2);
        } else {
            Sprites.centered(dc, _sprite, sx, cy, 2);
        }
        var x = sx + 34;
        var room = w * 91 / 100 - x;
        var titleColor = _locked ? Ui.MUTED : Ui.TEXT;
        if (_sub.length() == 0) {
            Ui.write(dc, x, cy, Ui.fit(dc, _title, room), titleColor, _title, Ui.LEFT);
        } else {
            Ui.write(dc, x, cy - 13, Ui.fit(dc, _title, room), titleColor, _title, Ui.LEFT);
            Ui.write(dc, x, cy + 19, Ui.small(), _subColor, _sub, Ui.LEFT);
        }
    }
}
