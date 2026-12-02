import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

(:glance)
class GardenGlanceView extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();

        // Deep Forest Ink greenhouse backdrop (text-free, <8 KB RAM)
        dc.setColor(0x0F2319, 0x0F2319);
        dc.clear();

        // Glass rib lines
        dc.setColor(0x1D402F, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(w * 15 / 100, 0, 3, h);
        dc.fillRectangle(w * 50 / 100, 0, 3, h);
        dc.fillRectangle(w * 85 / 100, 0, 3, h);

        // Wooden greenhouse shelf across lower third
        var shelfY = (h * 74) / 100;
        dc.setColor(0x4A3222, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, shelfY, w, 6);
        dc.setColor(0x261810, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, shelfY + 6, w, h - shelfY - 6);

        // Three mini 4-bit terracotta pots with colorful mushrooms on shelf
        var xs = [w * 24 / 100, w * 50 / 100, w * 76 / 100];
        var capCols = [0xFF654F, 0x38CDBB, 0x9862E8];
        for (var i = 0; i < 3; i++) {
            var cx = xs[i];
            // Pot
            dc.setColor(0xB85A34, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 10, shelfY - 12, 20, 12);
            dc.setColor(0xD47448, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 12, shelfY - 15, 24, 4);
            // Stem
            dc.setColor(0xFFF1C2, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 3, shelfY - 22, 6, 8);
            // Cap
            dc.setColor(capCols[i], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 9, shelfY - 30, 18, 9);
            dc.fillRectangle(cx - 6, shelfY - 33, 12, 4);
        }

        // Tiny golden pixel sparkles
        dc.setColor(0xFFC83D, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(w * 37 / 100, h * 26 / 100, 3, 3);
        dc.fillRectangle(w * 63 / 100, h * 22 / 100, 3, 3);
    }
}
