import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-00: seven procedural mini hexagons plus two lines of text. Uses no bitmap or
//! custom font. New steps are previewed here and saved only by the app itself.
(:glance)
class HiveGlanceView extends WatchUi.GlanceView {
    private var _state as GameState;

    function initialize() {
        GlanceView.initialize();
        _state = StorageManager.load();
    }

    function onShow() as Void {
        _state = StorageManager.load();
        StepEconomy.syncFromDevice(_state);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        var r = h / 8;
        var hw = r * 866 / 1000;
        var cx = 3 * hw + 2;
        var cy = h / 2;
        var up = r * 3 / 2;
        hexagon(dc, cx, cy, r - 1, 0xFFC629);
        cell(dc, 0, cx + hw, cy - up, r);
        cell(dc, 1, cx + 2 * hw, cy, r);
        cell(dc, 2, cx + hw, cy + up, r);
        cell(dc, 3, cx - hw, cy + up, r);
        cell(dc, 4, cx - 2 * hw, cy, r);
        cell(dc, 5, cx - hw, cy - up, r);

        var x = cx + 3 * hw + h / 10;
        var ready = Lang.format(WatchUi.loadResource(Rez.Strings.GlanceReady) as String, [_state.readyCells()]);
        var honey = Lang.format(WatchUi.loadResource(Rez.Strings.GlanceHoney) as String, [_state.honeyCount()]);
        var left = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        var font = Graphics.FONT_GLANCE;
        if (x + dc.getTextWidthInPixels(honey, font) > dc.getWidth()) {
            font = Graphics.FONT_XTINY;
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 32 / 100, font, ready, left);
        dc.setColor(0xFFC629, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 68 / 100, font, honey, left);
    }

    //! Outline in amber; the inside grows with the level and turns gold when full.
    private function cell(dc as Graphics.Dc, i as Number, x as Number, y as Number, r as Number) as Void {
        var level = _state.cellProgress[i];
        hexagon(dc, x, y, r - 1, 0xE8A317);
        if (level < 100) {
            hexagon(dc, x, y, r - 3, 0x3A230A);
            hexagon(dc, x, y, (r - 3) * level / 100, 0xF39A1E);
        } else {
            hexagon(dc, x, y, r - 3, 0xFFE480);
        }
    }

    private function hexagon(dc as Graphics.Dc, x as Number, y as Number, r as Number, color as Number) as Void {
        if (r < 2) {
            return;
        }
        var hw = r * 866 / 1000;
        var h = r / 2;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[x, y - r], [x + hw, y - h], [x + hw, y + h], [x, y + r], [x - hw, y + h], [x - hw, y - h]] as Array<Graphics.Point2D>);
    }
}
