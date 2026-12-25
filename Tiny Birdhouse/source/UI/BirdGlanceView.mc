import Toybox.Application.Storage;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

// SCR-00: procedural glance. Uses only system fonts, three strings and one small record,
// and touches none of the app modules, so it stays far below the glance memory limit.
(:glance)
class BirdGlanceView extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function read() {
        return Storage.getValue("glance");
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var h = dc.getHeight();
        var rec = read();
        var book = 0;
        var left = 0;
        var birds = 1;
        if (rec instanceof Array && rec.size() == 4) {
            book = rec[0];
            if (rec[1] >= 0) { left = rec[2] - Time.now().value(); }
            birds = rec[3];
        }

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var branchY = h * 3 / 4;
        dc.setColor(0x8A5A36, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, branchY, 84, 5);
        if (birds > 0) { bird(dc, 24, branchY); }
        if (birds > 1) { bird(dc, 60, branchY); }

        var status = WatchUi.loadResource(Rez.Strings.GlanceEmpty) as String;
        if (left > 0) {
            status = (WatchUi.loadResource(Rez.Strings.GlanceSeeds) as String) + " "
                + (left / 3600) + ":" + ((left % 3600) / 60).format("%02d");
        }
        var just = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(0xFFD84A, Graphics.COLOR_TRANSPARENT);
        dc.drawText(96, h * 3 / 10, Graphics.FONT_GLANCE_NUMBER, book + "/40", just);
        dc.setColor(0xFFF4DC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(96, h * 7 / 10, Graphics.FONT_GLANCE, status, just);
    }

    // Round silhouette standing on the branch.
    function bird(dc, x, y) {
        dc.setColor(0xF2C6A0, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y - 14, 13);
        dc.fillRectangle(x - 18, y - 12, 8, 4);
        dc.fillRectangle(x - 5, y - 3, 2, 3);
        dc.fillRectangle(x + 3, y - 3, 2, 3);
        dc.setColor(0xE8903A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + 12, y - 16, 5, 3);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + 4, y - 19, 3, 3);
    }
}
