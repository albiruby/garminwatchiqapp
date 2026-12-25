import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Custom-drawn lists shared by SCR-03, SCR-04 and SCR-05.
class PixelMenu extends WatchUi.CustomMenu {
    private var _title as String;
    private var _showCoins as Boolean;

    function initialize(title as String, showCoins as Boolean) {
        CustomMenu.initialize(Menus.ROW_HEIGHT, Graphics.COLOR_BLACK, {:titleItemHeight => 140});
        _title = title;
        _showCoins = showCoins;
    }

    function drawTitle(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        Ui.center(dc, 78, _title, 2, 250, Ui.WHITE);
        if (_showCoins) {
            Ui.center(dc, 112, Ui.format(Rez.Strings.Coins, [getApp().state().summitCoins]), 1, 280, Ui.GOLD);
        }
    }
}

//! One row: a sprite or flag, a name and a status line. Subclasses decide what
//! they show in update(), which runs before every draw.
class PixelRow extends WatchUi.CustomMenuItem {
    protected var _name as String;
    protected var _sub as String = "";
    protected var _subColor as Number = 0xAEB9D6;
    protected var _sprite as Array<Number>?;
    protected var _spriteSize as Number = 2;
    protected var _flagPeak as Number = -1;

    function initialize(id as Number, name as String) {
        CustomMenuItem.initialize(id, {});
        _name = name;
    }

    function update(state as ClimbState) as Void {
    }

    function draw(dc as Graphics.Dc) as Void {
        update(getApp().state());
        var middle = dc.getHeight() / 2;
        // The row's dc can start right of a scroll indicator: turn screen x into dc x.
        var shift = System.getDeviceSettings().screenWidth - dc.getWidth();
        if (shift < 0) {
            shift = 0;
        }
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        if (isFocused()) {
            dc.setColor(Ui.PANEL, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(42 - shift, 6, 306, dc.getHeight() - 12);
            dc.setColor(Ui.GOLD, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(42 - shift, 6, 6, dc.getHeight() - 12);
        }
        var sprite = _sprite;
        if (sprite != null) {
            Sprite.drawCentered(dc, sprite, 84 - shift, middle, _spriteSize);
        } else if (_flagPeak >= 0) {
            PeakArt.drawFlag(dc, _flagPeak, 66 - shift, middle + 26, 4, 0);
        }
        var font = Ui.medium();
        if (dc.getTextWidthInPixels(_name, font) > 216) {
            font = Ui.small();
        }
        dc.setColor(Ui.WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(122 - shift, middle - 14, font, _name, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(_subColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(122 - shift, middle + 15, Ui.small(), _sub, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
