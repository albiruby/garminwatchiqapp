import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-00: a pocket lens with twinkling stars, the pinned or latest object, and X/48.
(:glance)
class SkyGlanceView extends WatchUi.GlanceView {
    private var _timer as Timer.Timer = new Timer.Timer();
    private var _frame as Number = 0;
    private var _found as Number = 0;
    private var _sprite as BitmapType or Null = null;

    function initialize() {
        GlanceView.initialize();
    }

    function onShow() as Void {
        var summary = StorageManager.glanceSummary();
        _found = summary[0];
        _sprite = summary[1] > 0 ? Sprites.load(summary[1]) : null;
        _timer.start(method(:onTick), 1500, true); // Garmin asks Glances to stay under 1 Hz
    }

    function onHide() as Void {
        _timer.stop();
        _sprite = null;
    }

    function onTick() as Void {
        _frame++;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var cy = dc.getHeight() / 2;
        var r = cy < 50 ? cy - 4 : 46;
        var cx = r + 2;
        dc.setColor(0x2A3557, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r);
        dc.setColor(0x05070E, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r - 3);

        for (var i = 0; i < 9; i++) {
            var x = cx + (i * 37 + 11) % 60 - 30;
            var y = cy + (i * 53 + 7) % 60 - 30;
            dc.setColor((i + _frame) % 4 == 0 ? 0x5A6B9A : 0xF4F7FF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x, y, 2, 2);
        }
        var sprite = _sprite;
        if (sprite != null) {
            Sprites.draw(dc, sprite, cx, cy, r > 40 ? 2 : 1);
        } else {
            dc.setColor(0xFFD34D, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(cx, cy, 12);
            dc.fillRectangle(cx - 18, cy, 37, 1);
            dc.fillRectangle(cx, cy - 18, 1, 37);
        }

        var left = cx + r + 12;
        var align = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(0xE6EBFF, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, cy - 22, Graphics.FONT_GLANCE, WatchUi.loadResource(Rez.Strings.GlanceTitle) as String, align);
        dc.setColor(0xFFD34D, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, cy + 20, Graphics.FONT_GLANCE_NUMBER, _found + "/" + Atlas.TOTAL, align);
    }
}
