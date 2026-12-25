import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

//! Font pixel, teks, dan bentuk kecil yang dipakai bersama.
module Ui {
    const BG = 0x000000;
    const TEXT = 0xFFFFFF;
    const DIM = 0x9AA3B5;
    const ACCENT = 0xFFD84A;

    var _small as FontType?;
    var _medium as FontType?;

    function small() as FontType {
        if (_small == null) {
            _small = WatchUi.loadResource(Rez.Fonts.PixelS) as FontType;
        }
        return _small as FontType;
    }

    function medium() as FontType {
        if (_medium == null) {
            _medium = WatchUi.loadResource(Rez.Fonts.PixelM) as FontType;
        }
        return _medium as FontType;
    }

    //! Font besar bila muat di lebar w, selain itu font kecil.
    function fit(dc as Dc, value as String, w as Number) as FontType {
        return dc.getTextWidthInPixels(value, medium()) <= w ? medium() : small();
    }

    function str(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function clear(dc as Dc) as Void {
        dc.setAntiAlias(true);
        dc.setColor(BG, BG);
        dc.clear();
    }

    //! Teks rata tengah; y adalah titik tengah vertikal.
    function text(dc as Dc, x as Number, y as Number, font as FontType, value as String, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function pill(dc as Dc, cx as Number, cy as Number, w as Number, h as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(cx - w / 2, cy - h / 2, w, h, h / 2);
    }

    //! Ikon + angka, rata tengah di cx.
    function amount(dc as Dc, cx as Number, cy as Number, value as String, isToken as Boolean, color as Number) as Void {
        var w = dc.getTextWidthInPixels(value, small());
        var x = cx - (w + 26) / 2;
        if (isToken) {
            dc.setColor(0xB07A48, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x, cy - 6, 18, 14);
            dc.setColor(0x6B3F1E, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x, cy, 18, 2);
            dc.setColor(0xFF5FA2, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x + 4, cy - 10, 4, 4);
            dc.setColor(0x5CE0D8, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x + 10, cy - 10, 4, 4);
        } else {
            dc.setColor(ACCENT, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x + 9, cy, 9);
            dc.setColor(0x8A5A00, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x + 9, cy, 3);
        }
        text(dc, x + 26 + w / 2, cy, small(), value, color);
    }

    //! Gambar bitmap pixel art diperbesar tanpa blur, dengan putaran opsional (radian).
    function sprite(dc as Dc, cx as Number, cy as Number, bitmap as BitmapType, srcX as Number, size as Number, scale as Number, angle as Float) as Void {
        var t = new Graphics.AffineTransform();
        if (angle != 0.0f) {
            t.rotate(angle);
        }
        t.scale(scale.toFloat(), scale.toFloat());
        t.translate(-size / 2.0f, -size / 2.0f);
        dc.drawBitmap2(cx, cy, bitmap, {
            :bitmapX => srcX, :bitmapY => 0, :bitmapWidth => size, :bitmapHeight => size,
            :transform => t, :filterMode => Graphics.FILTER_MODE_POINT
        });
    }

    //! Getaran singkat (hanya bila Haptic aktif). Pasangan: [kekuatan %, durasi ms].
    function haptic(pattern as Array< Array<Number> >) as Void {
        if (!Game.s().hapticEnabled || !(Attention has :vibrate)) {
            return;
        }
        var profiles = [] as Array<Attention.VibeProfile>;
        for (var i = 0; i < pattern.size(); i++) {
            profiles.add(new Attention.VibeProfile(pattern[i][0], pattern[i][1]));
        }
        Attention.vibrate(profiles);
    }
}
