import Toybox.Application.Storage;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-00. Drawn from primitives and system fonts only; reads three Storage keys.
(:glance)
class BentoGlance extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setAntiAlias(true);
        var h = dc.getHeight();
        var r = (h * 0.3).toNumber();
        if (r > 34) {
            r = 34;
        }
        drawBox(dc, r + 2, h / 2, r);

        var x = 2 * r + 12;
        var title = WatchUi.loadResource(Rez.Strings.AppName) as String;
        var font = Graphics.FONT_GLANCE;
        if (dc.getTextWidthInPixels(title, font) > dc.getWidth() - x) {
            font = Graphics.FONT_XTINY;
        }
        var line = dc.getFontHeight(font);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h / 2 - line, font, title, Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(0xFFD23F, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h / 2, font, countDishes() + "/48 " + (WatchUi.loadResource(Rez.Strings.GlanceDishes) as String),
            Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawBox(dc as Dc, cx as Number, cy as Number, r as Number) as Void {
        var rims = [0xD69A58, 0x4A3A40, 0xC4302A] as Array<Number>;
        var theme = Storage.getValue("boxThemeId");
        var rim = rims[theme instanceof Number && theme >= 0 && theme < 3 ? theme : 0];
        var colors = Storage.getValue("glanceColors");
        // Defaults match the three starter dishes.
        var fill = [0xFFFFFF, 0xFFD84D, 0xEE3B32] as Array<Number>;
        if (colors instanceof Array && colors.size() == 3) {
            for (var i = 0; i < 3; i++) {
                var c = colors[i];
                if (c instanceof Number) {
                    fill[i] = c;
                }
            }
        }
        // Same layout as the real box: carb bottom, main right, side left.
        var starts = [210, 330, 90] as Array<Number>;
        var inner = r - 4;
        dc.setPenWidth(inner);
        for (var i = 0; i < 3; i++) {
            dc.setColor(fill[i], Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, cy, inner / 2, Graphics.ARC_COUNTER_CLOCKWISE, starts[i], (starts[i] + 120) % 360);
        }
        dc.setColor(rim, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(5);
        dc.drawCircle(cx, cy, r - 2);
        dc.setPenWidth(4);
        dc.drawLine(cx, cy, cx, cy - inner);
        dc.drawLine(cx, cy, cx - inner * 0.866, cy + inner * 0.5);
        dc.drawLine(cx, cy, cx + inner * 0.866, cy + inner * 0.5);
        dc.setPenWidth(1);
    }

    private function countDishes() as Number {
        var mask = Storage.getValue("dishBitmask");
        if (!(mask instanceof Array)) {
            return 3;
        }
        var n = 0;
        for (var i = 0; i < mask.size(); i++) {
            var word = mask[i];
            if (word instanceof Number) {
                for (var bit = 0; bit < 30; bit++) {
                    n += (word >> bit) & 1;
                }
            }
        }
        return n;
    }
}
