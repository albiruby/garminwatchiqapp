import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// SCR-00: kubah kaca, 7 titik partikel, dan progres X/36 tanpa bitmap (FR-004).
(:glance)
class GlobeGlanceView extends WatchUi.GlanceView {

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var save = StorageManager.read();
        var owned = StorageManager.mask(save, "ownedThemesBitmask");
        ThemeMask.set(owned, 0, true);
        var category = StorageManager.number(save, "activeThemeId", 0) / 9;

        var h = dc.getHeight();
        var r = h * 38 / 100;
        var cx = r + 4;
        var cy = r + 2;
        drawDome(dc, cx, cy, r, category);

        var x = cx + r + 14;
        var left = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 0.30, Graphics.FONT_GLANCE, WatchUi.loadResource(Rez.Strings.GlanceTitle) as String, left);
        dc.setColor(0x9FDCF5, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 0.70, Graphics.FONT_GLANCE_NUMBER, ThemeMask.count(owned) + "/" + THEME_COUNT, left);
    }

    // Warna kubah mengikuti kategori globe yang sedang dipajang.
    private function drawDome(dc as Dc, cx as Number, cy as Number, r as Number, category as Number) as Void {
        var sky = 0x34508A;
        var ground = 0xF2F8FF;
        var dots = 0xFFFFFF;
        if (category == 1) {
            sky = 0x7A4A86;
            ground = 0x7CC576;
            dots = 0xFF9EBF;
        } else if (category == 2) {
            sky = 0x4A3F78;
            ground = 0x8D93A6;
            dots = 0xFFD98A;
        } else if (category == 3) {
            sky = 0x2B1F55;
            ground = 0x9BA3BD;
            dots = 0xFFE08A;
        }
        dc.setColor(ground, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r);
        dc.setClip(cx - r, cy - r, r * 2 + 1, r * 14 / 10);
        dc.setColor(sky, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r);
        dc.clearClip();
        // Rumah mungil di tengah.
        var u = r / 5;
        dc.setColor(0xC97B4A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - u, cy, u * 2, u * 2 + 1);
        dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[cx - u * 2, cy], [cx, cy - u * 2], [cx + u * 2, cy]] as Array<[Numeric, Numeric]>);
        // Posisi titik dalam persen radius.
        var spots = [-62, -20, -35, -58, 5, -74, 42, -48, 66, -8, -50, 22, 48, 26] as Array<Number>;
        dc.setColor(dots, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < spots.size(); i += 2) {
            dc.fillRectangle(cx + spots[i] * r / 100 - 1, cy + spots[i + 1] * r / 100 - 1, 3, 3);
        }
        dc.setPenWidth(2);
        dc.setColor(0xBFE8F5, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, r);
        dc.drawArc(cx, cy, r - 5, Graphics.ARC_COUNTER_CLOCKWISE, 120, 155);
        dc.setPenWidth(1);
        dc.setColor(0x8A5230, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - r * 6 / 10, cy + r - 3, r * 12 / 10, r / 3);
    }
}
