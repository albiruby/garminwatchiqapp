import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-00: mini-rel prosedural tanpa bitmap, plus progres X/48.
(:glance)
class SushiGlance extends WatchUi.GlanceView {
    // Garmin menyarankan pembaruan Glance di bawah 1 Hz.
    const PERIOD_MS = 1500;
    const TOTAL = 48;

    private var _timer as Timer.Timer?;
    private var _tick as Number = 0;
    private var _title as String = "";
    private var _progress as String = "";

    function initialize() {
        GlanceView.initialize();
    }

    function onShow() as Void {
        _title = WatchUi.loadResource(Rez.Strings.AppName) as String;
        _progress = DexBits.savedCount() + "/" + TOTAL + " " + (WatchUi.loadResource(Rez.Strings.GlanceSushi) as String);
        var t = new Timer.Timer();
        t.start(method(:onTick), PERIOD_MS, true);
        _timer = t;
    }

    function onHide() as Void {
        if (_timer != null) {
            (_timer as Timer.Timer).stop();
            _timer = null;
        }
    }

    function onTick() as Void {
        _tick++;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cy = h / 2;
        var fish = [0xFF8A54, 0xDA3442, 0xFFCE40] as Array<Number>;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, 0, Graphics.FONT_GLANCE, _title, Graphics.TEXT_JUSTIFY_LEFT);

        dc.setColor(0x4A2E24, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(0, cy - 14, w, 28, 14);
        var span = w - 32;
        for (var i = 0; i < 3; i++) {
            var x = 16 + (_tick * 16 + i * span / 3) % span;
            dc.setColor(0xFFF4E0, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, cy, 12);
            dc.setColor(fish[i], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x - 7, cy - 5, 14, 5);
            dc.setColor(0xC8B4A4, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x - 6, cy, 12, 4);
        }

        dc.setColor(0xFFCE40, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, h - dc.getFontHeight(Graphics.FONT_GLANCE), Graphics.FONT_GLANCE, _progress, Graphics.TEXT_JUSTIFY_LEFT);
    }
}
