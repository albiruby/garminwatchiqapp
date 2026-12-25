import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Fonts, colors and small helpers shared by the screens.
module Ui {
    const WHITE = 0xFFFFFF;
    const SOFT = 0xAEB9D6;
    const GOLD = 0xFFD23E;
    const GREEN = 0x6FE07A;
    const PANEL = 0x1D2947;

    var fonts as Array<WatchUi.FontResource?> = [null, null, null];

    function small() as WatchUi.FontResource {
        return font(0, Rez.Fonts.PixS);
    }

    function medium() as WatchUi.FontResource {
        return font(1, Rez.Fonts.PixM);
    }

    function large() as WatchUi.FontResource {
        return font(2, Rez.Fonts.PixL);
    }

    function font(index as Number, id as ResourceId) as WatchUi.FontResource {
        var loaded = fonts[index];
        if (loaded == null) {
            loaded = WatchUi.loadResource(id) as WatchUi.FontResource;
            fonts[index] = loaded;
        }
        return loaded;
    }

    function str(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function format(id as ResourceId, values as Array) as String {
        return Lang.format(str(id), values);
    }

    //! Centered text; steps down to the next smaller font when it is too wide.
    function center(dc as Graphics.Dc, y as Number, text as String, size as Number, maxWidth as Number, color as Number) as Void {
        var chosen = size == 2 ? large() : (size == 1 ? medium() : small());
        while (size > 0 && dc.getTextWidthInPixels(text, chosen) > maxWidth) {
            size--;
            chosen = size == 1 ? medium() : small();
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(195, y, chosen, text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function buzz(state as ClimbState, milliseconds as Number) as Void {
        if (state.hapticEnabled && (Attention has :vibrate)) {
            Attention.vibrate([new Attention.VibeProfile(75, milliseconds)]);
        }
    }

    function toast(id as ResourceId) as Void {
        if (WatchUi has :showToast) {
            WatchUi.showToast(id, null);
        }
    }
}
