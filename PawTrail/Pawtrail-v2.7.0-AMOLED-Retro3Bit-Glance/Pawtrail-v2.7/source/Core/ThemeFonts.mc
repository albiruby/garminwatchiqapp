import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Cached Pixelify Sans Custom Bitmap Font Manager (XS 12px, SM 16px, MD 24px, LG 32px)
module ThemeFonts {
    var _xs as Graphics.FontType or Null = null;
    var _sm as Graphics.FontType or Null = null;
    var _md as Graphics.FontType or Null = null;
    var _lg as Graphics.FontType or Null = null;

    function load() as Void {
        if (_xs == null) {
            _xs = WatchUi.loadResource(Rez.Fonts.PixelifyXs) as Graphics.FontType;
        }
        if (_sm == null) {
            _sm = WatchUi.loadResource(Rez.Fonts.PixelifySm) as Graphics.FontType;
        }
        if (_md == null) {
            _md = WatchUi.loadResource(Rez.Fonts.PixelifyMd) as Graphics.FontType;
        }
        if (_lg == null) {
            _lg = WatchUi.loadResource(Rez.Fonts.PixelifyLg) as Graphics.FontType;
        }
    }

    function xs() as Graphics.FontType {
        if (_xs != null) { return _xs as Graphics.FontType; }
        return Graphics.FONT_XTINY;
    }

    function sm() as Graphics.FontType {
        if (_sm != null) { return _sm as Graphics.FontType; }
        return Graphics.FONT_XTINY;
    }

    function md() as Graphics.FontType {
        if (_md != null) { return _md as Graphics.FontType; }
        return Graphics.FONT_SMALL;
    }

    function lg() as Graphics.FontType {
        if (_lg != null) { return _lg as Graphics.FontType; }
        return Graphics.FONT_MEDIUM;
    }
}
