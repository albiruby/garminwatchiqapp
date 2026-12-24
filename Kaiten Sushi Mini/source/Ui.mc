import Toybox.Application;
import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Warna, font, sprite, dan potongan gambar yang dipakai semua layar.
module Ui {
    const BG = 0x000000;
    const WOOD_DARK = 0x201410;
    const RAIL = 0x4A2E24;
    const RAIL_EDGE = 0x8A5A3C;
    const SLAT = 0x382018;
    const CARD = 0x3A241C;
    const INK = 0xFFF4E0;
    const MUTED = 0xC0A890;
    const GOLD = 0xFFCE40;
    const GOOD = 0x9CE070;
    const BAD = 0xFF8070;

    //! Batas isi cache; layar utama memakai paling banyak 20 sprite.
    const MAX_SPRITES = 28;

    var fontS as FontType = Graphics.FONT_XTINY;
    var fontM as FontType = Graphics.FONT_TINY;
    var sprites as Dictionary<ResourceId, BitmapType> = {} as Dictionary<ResourceId, BitmapType>;

    function loadFonts() as Void {
        fontS = WatchUi.loadResource(Rez.Fonts.PixS) as FontType;
        fontM = WatchUi.loadResource(Rez.Fonts.PixM) as FontType;
    }

    //! Lazy-load: sprite hanya dimuat saat pertama digambar.
    function sprite(id as ResourceId) as BitmapType {
        var b = sprites[id];
        if (b == null) {
            if (sprites.size() >= MAX_SPRITES) {
                freeSprites();
            }
            b = WatchUi.loadResource(id) as BitmapType;
            sprites[id] = b;
        }
        return b;
    }

    function freeSprites() as Void {
        sprites = {} as Dictionary<ResourceId, BitmapType>;
    }

    function text(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function textWith(id as ResourceId, args as Array) as String {
        return Lang.format(text(id), args);
    }

    //! Gambar sprite dengan pusat di (cx, cy), diperbesar bilangan bulat.
    function draw(dc as Dc, id as ResourceId, cx as Number, cy as Number, scale as Number) as Void {
        var b = sprite(id);
        var x = cx - b.getWidth() * scale / 2;
        var y = cy - b.getHeight() * scale / 2;
        if (scale == 1) {
            dc.drawBitmap(x, y, b);
            return;
        }
        var t = new Graphics.AffineTransform();
        t.scale(scale.toFloat(), scale.toFloat());
        dc.drawBitmap2(x, y, b, { :transform => t, :filterMode => Graphics.FILTER_MODE_POINT });
    }

    function drawDish(dc as Dc, dish as Number, cx as Number, cy as Number, scale as Number) as Void {
        draw(dc, GameData.PLATE_ART[GameData.rarity(dish)], cx, cy, scale);
        draw(dc, GameData.SUSHI_ART[dish], cx, cy, scale);
    }

    //! Teks terpusat; pindah ke font kecil bila lebih lebar dari maxWidth.
    function label(dc as Dc, y as Number, str as String, color as Number, big as Boolean, maxWidth as Number) as Void {
        var font = fontS;
        if (big && dc.getTextWidthInPixels(str, fontM) <= maxWidth) {
            font = fontM;
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, y, font, str, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Ikon diikuti teks, terpusat sebagai satu kesatuan.
    function iconLabel(dc as Dc, y as Number, icon as ResourceId, str as String, color as Number) as Void {
        var w = dc.getTextWidthInPixels(str, fontS);
        var x = (dc.getWidth() - w - 30) / 2;
        draw(dc, icon, x + 12, y, 1);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + 30, y, fontS, str, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function coins(value as Number) as String {
        return value < 10000 ? value.toString() : (value / 1000) + "k";
    }

    function clear(dc as Dc) as Void {
        dc.setColor(INK, BG);
        dc.clear();
    }

    //! Panah atas/bawah penanda bisa digulir.
    function chevrons(dc as Dc) as Void {
        var cx = dc.getWidth() / 2;
        var h = dc.getHeight();
        dc.setColor(MUTED, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[cx - 9, 20], [cx + 9, 20], [cx, 11]] as Array<Point2D>);
        dc.fillPolygon([[cx - 9, h - 20], [cx + 9, h - 20], [cx, h - 11]] as Array<Point2D>);
    }

    function buzz(strength as Number, ms as Number) as Void {
        if ($.game().state.hapticEnabled && Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(strength, ms)] as Array<Attention.VibeProfile>);
        }
    }
}
