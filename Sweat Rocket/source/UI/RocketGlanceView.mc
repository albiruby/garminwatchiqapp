import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-00: a mini rocket on a progress bar and the distance left. Reads the save and
//! today's activity but never writes; the app itself collects the fuel.
(:glance)
class RocketGlanceView extends WatchUi.GlanceView {
    private var _font as FontResource?;

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        if (_font == null) {
            _font = WatchUi.loadResource(Rez.Fonts.PixG) as FontResource;
        }
        var font = _font as FontResource;
        var state = StorageManager.load();
        FuelEngine.collectFromWatch(state);

        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var name = PlanetNames.get(state.activePlanetId);
        var left = PlanetNames.remaining(state);
        var line = name + ": " + left;
        var lineH = dc.getFontHeight(font);
        var barY = h - 16;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        if (dc.getTextWidthInPixels(line, font) <= w || h < 2 * lineH + 20) {
            dc.drawText(0, (barY - lineH) / 2, font, line, Graphics.TEXT_JUSTIFY_LEFT);
        } else {
            dc.drawText(0, 0, font, name, Graphics.TEXT_JUSTIFY_LEFT);
            dc.drawText(0, lineH - 2, font, left, Graphics.TEXT_JUSTIFY_LEFT);
        }

        var target = MissionLogic.targetMeters(state.activePlanetId);
        var barW = w - 24;
        var filled = barW * (target - MissionLogic.remainingMeters(state)) / target;
        dc.setColor(0x2A3454, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, barY + 4, barW, 6);
        dc.setColor(0xFF9F1C, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, barY + 4, filled, 6);
        drawMiniRocket(dc, filled, barY);
    }

    //! 24 x 14 px rocket flying right.
    private function drawMiniRocket(dc as Dc, x as Number, y as Number) as Void {
        dc.setColor(0xE5383B, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, 6, 14);
        dc.fillRectangle(x + 18, y + 4, 6, 6);
        dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + 4, y + 2, 14, 10);
        dc.setColor(0x4CC9F0, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + 10, y + 4, 6, 6);
    }
}
