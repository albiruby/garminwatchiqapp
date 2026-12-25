import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-00: piringan mini prosedural + DJ aktif + judul + X/48.
//! Membaca Storage langsung supaya StorageManager tidak ikut termuat di Glance.
(:glance)
class VinylGlanceView extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var id = number("activeVinylId", Catalog.VINYLS);
        var dj = number("activeDjId", Catalog.GENRES);
        var colored = mask("coloredVinylBitmask", 0);
        var owned = mask("ownedVinylBitmask", 1);
        var h = dc.getHeight();
        var r = h * 34 / 100;
        var cy = h / 2;

        dc.setAntiAlias(true);
        VinylArt.disc(dc, r + 2, cy, r, r * 2 / 5, 5, Catalog.discColors(id, BitMask.contains(colored, id)), Catalog.genreColor(id / Catalog.PER_GENRE), 0);
        dc.setColor(0x0B0B0E, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(r + 2, cy, 2);
        dc.drawBitmap2(r + 10, cy + r - 34, WatchUi.loadResource(Catalog.djId(dj)) as BitmapType, {
            :bitmapX => 0, :bitmapY => 0, :bitmapWidth => 20, :bitmapHeight => 20,
            :transform => scale2(), :filterMode => Graphics.FILTER_MODE_POINT
        });

        var x = r * 2 + 12;
        var title = WatchUi.loadResource(Catalog.titleId(id)) as String;
        var font = Graphics.FONT_GLANCE;
        if (dc.getTextWidthInPixels(title, font) > dc.getWidth() - x) {
            font = Graphics.FONT_XTINY;
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, cy - 16, font, title, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, cy + 18, Graphics.FONT_XTINY, BitMask.count(owned) + "/" + Catalog.VINYLS, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function scale2() as AffineTransform {
        var t = new Graphics.AffineTransform();
        t.setToScale(2.0f, 2.0f);
        return t;
    }

    private function number(key as String, limit as Number) as Number {
        var v = Application.Storage.getValue(key);
        return v instanceof Lang.Number && v >= 0 && v < limit ? v : 0;
    }

    private function mask(key as String, fallback as Number) as Array<Number> {
        var v = Application.Storage.getValue(key);
        if (v instanceof Lang.Array && v.size() == 2) {
            return v as Array<Number>;
        }
        return [fallback, 0] as Array<Number>;
    }
}
