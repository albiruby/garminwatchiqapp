import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-00. Drawn entirely from primitives and system fonts: no bitmaps, no custom font.
(:glance)
class HarborGlance extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var s = StorageManager.load();
        var h = dc.getHeight();
        var u = h / 26 > 2 ? h / 26 : 2; // one "pixel"
        var top = (h - 17 * u) / 2;
        var beamEnd = 9 * u;

        // Beam line, then the tower over it.
        dc.setColor(0x6B5A20, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[4 * u, top + 3 * u], [beamEnd, top], [beamEnd, top + 6 * u]] as Array<Graphics.Point2D>);
        dc.setColor(0xF2545B, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(2 * u, top, 4 * u, u);
        dc.fillRectangle(u, top + u, 6 * u, u);
        dc.setColor(0xFFD23F, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(2 * u, top + 2 * u, 4 * u, 3 * u);
        for (var i = 0; i < 4; i++) {
            dc.setColor(i % 2 == 0 ? 0xFFF7E6 : 0xF2545B, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(2 * u - (i > 1 ? u : 0), top + (5 + i * 2) * u, 4 * u + (i > 1 ? 2 * u : 0), 2 * u);
        }
        dc.setColor(0x5BC8FF, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, top + 13 * u, 9 * u, u);
        dc.fillRectangle(2 * u, top + 15 * u, 9 * u, u);

        var x = beamEnd + u;
        line(dc, x, h / 3 - u, visitorLine(s), 0xFFF7E6);
        line(dc, x, h * 2 / 3 + u, s.logged() + "/" + Catalog.ENTRY_COUNT, 0xFFD23F);
    }

    //! Visitors already waiting plus those today's steps will bring once the app opens.
    private function visitorLine(s as HarborState) as String {
        var bottles = 0;
        for (var i = 0; i < s.sea.size(); i++) {
            if (Catalog.isBottle(s.sea[i])) { bottles++; }
        }
        if (bottles > 0) { return Lang.format(WatchUi.loadResource(Rez.Strings.GlBottle) as String, [bottles]); }

        var delta = StepEconomy.delta(StepEconomy.currentSteps(), StepEconomy.today(), s.stepDate, s.lastSteps);
        var n = s.visitorCount() + StepEconomy.visitors(delta, s.carrySteps);
        if (n == 0) { return WatchUi.loadResource(Rez.Strings.GlCalm) as String; }
        return Lang.format(WatchUi.loadResource(Rez.Strings.GlVisitors) as String, [n > Catalog.MAX_VISITORS ? Catalog.MAX_VISITORS : n]);
    }

    //! Largest system font that fits the space right of the tower, cut short only as a last resort.
    private function line(dc as Dc, x as Number, y as Number, value as String, color as Number) as Void {
        var fonts = [Graphics.FONT_GLANCE, Graphics.FONT_XTINY] as Array<FontDefinition>;
        var font = fonts[0];
        for (var i = 0; i < fonts.size(); i++) {
            font = fonts[i];
            if (x + dc.getTextWidthInPixels(value, font) <= dc.getWidth()) { break; }
        }
        var fitted = Graphics.fitTextToArea(value, font, dc.getWidth() - x, dc.getFontHeight(font) + 2, true);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, fitted != null ? fitted : value, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
