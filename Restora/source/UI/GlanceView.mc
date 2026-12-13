import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Glance in the watch's glance loop: today's pick (module and minutes) and
//! the streak. System fonts only, nothing from the main app is loaded.
(:glance)
class RestoraGlanceView extends WatchUi.GlanceView {

    hidden var _line1 as String = "";
    hidden var _line2 as String = "";

    function initialize() {
        WatchUi.GlanceView.initialize();
    }

    function onShow() as Void {
        var pick = SmartPick.today();
        var cats = [Rez.Strings.Cat0, Rez.Strings.Cat1, Rez.Strings.Cat2, Rez.Strings.Cat3, Rez.Strings.Cat4,
            Rez.Strings.Cat5, Rez.Strings.Cat6, Rez.Strings.Cat7, Rez.Strings.Cat8, Rez.Strings.Cat9,
            Rez.Strings.Cat10, Rez.Strings.Cat11, Rez.Strings.Cat12, Rez.Strings.Cat13];
        _line1 = Lang.format(WatchUi.loadResource(Rez.Strings.GlancePick) as String,
            [WatchUi.loadResource(cats[pick[1]]) as String, pick[2]]);
        var streak = ProgressStore.streak();
        _line2 = (streak > 0)
            ? Lang.format(WatchUi.loadResource(Rez.Strings.GlanceStreak) as String, [streak])
            : WatchUi.loadResource(Rez.Strings.GlanceNoStreak) as String;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        var h = dc.getHeight();
        var fh = dc.getFontHeight(Graphics.FONT_GLANCE);
        var top = (h - 3 * fh) / 2;
        if (top < 0) {
            top = 0;
        }
        dc.setColor(0x4FC97A, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, top, Graphics.FONT_GLANCE, "RESTORA", Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(0xF2F3EF, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, top + fh, Graphics.FONT_GLANCE, _line1, Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(0x8A918C, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, top + 2 * fh, Graphics.FONT_GLANCE, _line2, Graphics.TEXT_JUSTIFY_LEFT);
    }
}
