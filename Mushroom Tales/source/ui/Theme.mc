import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

module Theme {
    // 4-bit Vibrant Storybook Palette (AMOLED-first)
    const COL_OUTER     = 0x09130E;
    const COL_BG        = 0x10241A;
    const COL_GLASS     = 0x1B3B2B;
    const COL_INK       = 0x24533B;
    const COL_CREAM     = 0xFFF1C2;
    const COL_MINT      = 0xD9F2B2;
    const COL_GREEN     = 0x65B832;
    const COL_CORAL     = 0xFF654F;
    const COL_GOLD      = 0xFFC83D;
    const COL_VIOLET    = 0x9862E8;
    const COL_AQUA      = 0x38CDBB;
    const COL_POT       = 0xB85A34;
    const COL_POT_RIM   = 0xD47448;
    const COL_POT_DARK  = 0x6B2F18;
    const COL_SOIL      = 0x3A2418;
    const COL_SHELF     = 0x4A3222;
    const COL_SHELF_DK  = 0x261810;
    const COL_BLACK     = 0x08100C;

    var fntXs as FontResource? = null;
    var fntSm as FontResource? = null;
    var fntMd as FontResource? = null;
    var fntLg as FontResource? = null;

    function loadFonts() as Void {
        if (fntXs == null) {
            fntXs = WatchUi.loadResource(Rez.Fonts.PixelifyXs) as FontResource;
            fntSm = WatchUi.loadResource(Rez.Fonts.PixelifySm) as FontResource;
            fntMd = WatchUi.loadResource(Rez.Fonts.PixelifyMd) as FontResource;
            fntLg = WatchUi.loadResource(Rez.Fonts.PixelifyLg) as FontResource;
        }
    }

    function getRarityColor(rarity as Number) as Number {
        switch (rarity) {
            case 0: return COL_MINT;
            case 1: return COL_GREEN;
            case 2: return COL_AQUA;
            case 3: return COL_VIOLET;
            case 4: return COL_GOLD;
            default: return COL_CREAM;
        }
    }

    function tapFeedback(state as GameState) as Void {
        if (state.isVibrateOn() && (Attention has :vibrate)) {
            Attention.vibrate([new Attention.VibeProfile(35, 35)]);
        }
    }
}
