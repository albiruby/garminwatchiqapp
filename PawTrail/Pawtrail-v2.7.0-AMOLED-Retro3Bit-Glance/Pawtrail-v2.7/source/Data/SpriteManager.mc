import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Per-Breed 4-Bit (16-Color) 48x48 Bitmap Sprite Manager (36 Breeds x 10 Directional Frames)
// Uses native mirrored left-facing 4-bit bitmaps via plain dc.drawBitmap() — 100% guaranteed
// left/right facing when walking or jumping on EVERY Garmin firmware without AffineTransform quirks!
module SpriteManager {
    var _cache as Dictionary = {};

    // slot: 0=Idle, 1=W1R, 2=W2R, 3=W3R, 4=Sleep, 5=JpR, 6=W1L, 7=W2L, 8=W3L, 9=JpL
    function getFrameResId(sp as Number, slot as Number) as ResourceId {
        if (sp == 0) { return pick10(slot, Rez.Drawables.Cat00, Rez.Drawables.Cat00W1, Rez.Drawables.Cat00W2, Rez.Drawables.Cat00W3, Rez.Drawables.Cat00Sl, Rez.Drawables.Cat00Jp, Rez.Drawables.Cat00W1L, Rez.Drawables.Cat00W2L, Rez.Drawables.Cat00W3L, Rez.Drawables.Cat00JpL); }
        if (sp == 1) { return pick10(slot, Rez.Drawables.Cat01, Rez.Drawables.Cat01W1, Rez.Drawables.Cat01W2, Rez.Drawables.Cat01W3, Rez.Drawables.Cat01Sl, Rez.Drawables.Cat01Jp, Rez.Drawables.Cat01W1L, Rez.Drawables.Cat01W2L, Rez.Drawables.Cat01W3L, Rez.Drawables.Cat01JpL); }
        if (sp == 2) { return pick10(slot, Rez.Drawables.Cat02, Rez.Drawables.Cat02W1, Rez.Drawables.Cat02W2, Rez.Drawables.Cat02W3, Rez.Drawables.Cat02Sl, Rez.Drawables.Cat02Jp, Rez.Drawables.Cat02W1L, Rez.Drawables.Cat02W2L, Rez.Drawables.Cat02W3L, Rez.Drawables.Cat02JpL); }
        if (sp == 3) { return pick10(slot, Rez.Drawables.Cat03, Rez.Drawables.Cat03W1, Rez.Drawables.Cat03W2, Rez.Drawables.Cat03W3, Rez.Drawables.Cat03Sl, Rez.Drawables.Cat03Jp, Rez.Drawables.Cat03W1L, Rez.Drawables.Cat03W2L, Rez.Drawables.Cat03W3L, Rez.Drawables.Cat03JpL); }
        if (sp == 4) { return pick10(slot, Rez.Drawables.Cat04, Rez.Drawables.Cat04W1, Rez.Drawables.Cat04W2, Rez.Drawables.Cat04W3, Rez.Drawables.Cat04Sl, Rez.Drawables.Cat04Jp, Rez.Drawables.Cat04W1L, Rez.Drawables.Cat04W2L, Rez.Drawables.Cat04W3L, Rez.Drawables.Cat04JpL); }
        if (sp == 5) { return pick10(slot, Rez.Drawables.Cat05, Rez.Drawables.Cat05W1, Rez.Drawables.Cat05W2, Rez.Drawables.Cat05W3, Rez.Drawables.Cat05Sl, Rez.Drawables.Cat05Jp, Rez.Drawables.Cat05W1L, Rez.Drawables.Cat05W2L, Rez.Drawables.Cat05W3L, Rez.Drawables.Cat05JpL); }
        if (sp == 6) { return pick10(slot, Rez.Drawables.Cat06, Rez.Drawables.Cat06W1, Rez.Drawables.Cat06W2, Rez.Drawables.Cat06W3, Rez.Drawables.Cat06Sl, Rez.Drawables.Cat06Jp, Rez.Drawables.Cat06W1L, Rez.Drawables.Cat06W2L, Rez.Drawables.Cat06W3L, Rez.Drawables.Cat06JpL); }
        if (sp == 7) { return pick10(slot, Rez.Drawables.Cat07, Rez.Drawables.Cat07W1, Rez.Drawables.Cat07W2, Rez.Drawables.Cat07W3, Rez.Drawables.Cat07Sl, Rez.Drawables.Cat07Jp, Rez.Drawables.Cat07W1L, Rez.Drawables.Cat07W2L, Rez.Drawables.Cat07W3L, Rez.Drawables.Cat07JpL); }
        if (sp == 8) { return pick10(slot, Rez.Drawables.Cat08, Rez.Drawables.Cat08W1, Rez.Drawables.Cat08W2, Rez.Drawables.Cat08W3, Rez.Drawables.Cat08Sl, Rez.Drawables.Cat08Jp, Rez.Drawables.Cat08W1L, Rez.Drawables.Cat08W2L, Rez.Drawables.Cat08W3L, Rez.Drawables.Cat08JpL); }
        if (sp == 9) { return pick10(slot, Rez.Drawables.Cat09, Rez.Drawables.Cat09W1, Rez.Drawables.Cat09W2, Rez.Drawables.Cat09W3, Rez.Drawables.Cat09Sl, Rez.Drawables.Cat09Jp, Rez.Drawables.Cat09W1L, Rez.Drawables.Cat09W2L, Rez.Drawables.Cat09W3L, Rez.Drawables.Cat09JpL); }
        if (sp == 10) { return pick10(slot, Rez.Drawables.Cat10, Rez.Drawables.Cat10W1, Rez.Drawables.Cat10W2, Rez.Drawables.Cat10W3, Rez.Drawables.Cat10Sl, Rez.Drawables.Cat10Jp, Rez.Drawables.Cat10W1L, Rez.Drawables.Cat10W2L, Rez.Drawables.Cat10W3L, Rez.Drawables.Cat10JpL); }
        if (sp == 11) { return pick10(slot, Rez.Drawables.Cat11, Rez.Drawables.Cat11W1, Rez.Drawables.Cat11W2, Rez.Drawables.Cat11W3, Rez.Drawables.Cat11Sl, Rez.Drawables.Cat11Jp, Rez.Drawables.Cat11W1L, Rez.Drawables.Cat11W2L, Rez.Drawables.Cat11W3L, Rez.Drawables.Cat11JpL); }
        if (sp == 12) { return pick10(slot, Rez.Drawables.Cat12, Rez.Drawables.Cat12W1, Rez.Drawables.Cat12W2, Rez.Drawables.Cat12W3, Rez.Drawables.Cat12Sl, Rez.Drawables.Cat12Jp, Rez.Drawables.Cat12W1L, Rez.Drawables.Cat12W2L, Rez.Drawables.Cat12W3L, Rez.Drawables.Cat12JpL); }
        if (sp == 13) { return pick10(slot, Rez.Drawables.Cat13, Rez.Drawables.Cat13W1, Rez.Drawables.Cat13W2, Rez.Drawables.Cat13W3, Rez.Drawables.Cat13Sl, Rez.Drawables.Cat13Jp, Rez.Drawables.Cat13W1L, Rez.Drawables.Cat13W2L, Rez.Drawables.Cat13W3L, Rez.Drawables.Cat13JpL); }
        if (sp == 14) { return pick10(slot, Rez.Drawables.Cat14, Rez.Drawables.Cat14W1, Rez.Drawables.Cat14W2, Rez.Drawables.Cat14W3, Rez.Drawables.Cat14Sl, Rez.Drawables.Cat14Jp, Rez.Drawables.Cat14W1L, Rez.Drawables.Cat14W2L, Rez.Drawables.Cat14W3L, Rez.Drawables.Cat14JpL); }
        if (sp == 15) { return pick10(slot, Rez.Drawables.Cat15, Rez.Drawables.Cat15W1, Rez.Drawables.Cat15W2, Rez.Drawables.Cat15W3, Rez.Drawables.Cat15Sl, Rez.Drawables.Cat15Jp, Rez.Drawables.Cat15W1L, Rez.Drawables.Cat15W2L, Rez.Drawables.Cat15W3L, Rez.Drawables.Cat15JpL); }
        if (sp == 16) { return pick10(slot, Rez.Drawables.Cat16, Rez.Drawables.Cat16W1, Rez.Drawables.Cat16W2, Rez.Drawables.Cat16W3, Rez.Drawables.Cat16Sl, Rez.Drawables.Cat16Jp, Rez.Drawables.Cat16W1L, Rez.Drawables.Cat16W2L, Rez.Drawables.Cat16W3L, Rez.Drawables.Cat16JpL); }
        if (sp == 17) { return pick10(slot, Rez.Drawables.Cat17, Rez.Drawables.Cat17W1, Rez.Drawables.Cat17W2, Rez.Drawables.Cat17W3, Rez.Drawables.Cat17Sl, Rez.Drawables.Cat17Jp, Rez.Drawables.Cat17W1L, Rez.Drawables.Cat17W2L, Rez.Drawables.Cat17W3L, Rez.Drawables.Cat17JpL); }
        if (sp == 18) { return pick10(slot, Rez.Drawables.Cat18, Rez.Drawables.Cat18W1, Rez.Drawables.Cat18W2, Rez.Drawables.Cat18W3, Rez.Drawables.Cat18Sl, Rez.Drawables.Cat18Jp, Rez.Drawables.Cat18W1L, Rez.Drawables.Cat18W2L, Rez.Drawables.Cat18W3L, Rez.Drawables.Cat18JpL); }
        if (sp == 19) { return pick10(slot, Rez.Drawables.Cat19, Rez.Drawables.Cat19W1, Rez.Drawables.Cat19W2, Rez.Drawables.Cat19W3, Rez.Drawables.Cat19Sl, Rez.Drawables.Cat19Jp, Rez.Drawables.Cat19W1L, Rez.Drawables.Cat19W2L, Rez.Drawables.Cat19W3L, Rez.Drawables.Cat19JpL); }
        if (sp == 20) { return pick10(slot, Rez.Drawables.Cat20, Rez.Drawables.Cat20W1, Rez.Drawables.Cat20W2, Rez.Drawables.Cat20W3, Rez.Drawables.Cat20Sl, Rez.Drawables.Cat20Jp, Rez.Drawables.Cat20W1L, Rez.Drawables.Cat20W2L, Rez.Drawables.Cat20W3L, Rez.Drawables.Cat20JpL); }
        if (sp == 21) { return pick10(slot, Rez.Drawables.Cat21, Rez.Drawables.Cat21W1, Rez.Drawables.Cat21W2, Rez.Drawables.Cat21W3, Rez.Drawables.Cat21Sl, Rez.Drawables.Cat21Jp, Rez.Drawables.Cat21W1L, Rez.Drawables.Cat21W2L, Rez.Drawables.Cat21W3L, Rez.Drawables.Cat21JpL); }
        if (sp == 22) { return pick10(slot, Rez.Drawables.Cat22, Rez.Drawables.Cat22W1, Rez.Drawables.Cat22W2, Rez.Drawables.Cat22W3, Rez.Drawables.Cat22Sl, Rez.Drawables.Cat22Jp, Rez.Drawables.Cat22W1L, Rez.Drawables.Cat22W2L, Rez.Drawables.Cat22W3L, Rez.Drawables.Cat22JpL); }
        if (sp == 23) { return pick10(slot, Rez.Drawables.Cat23, Rez.Drawables.Cat23W1, Rez.Drawables.Cat23W2, Rez.Drawables.Cat23W3, Rez.Drawables.Cat23Sl, Rez.Drawables.Cat23Jp, Rez.Drawables.Cat23W1L, Rez.Drawables.Cat23W2L, Rez.Drawables.Cat23W3L, Rez.Drawables.Cat23JpL); }
        if (sp == 24) { return pick10(slot, Rez.Drawables.Cat24, Rez.Drawables.Cat24W1, Rez.Drawables.Cat24W2, Rez.Drawables.Cat24W3, Rez.Drawables.Cat24Sl, Rez.Drawables.Cat24Jp, Rez.Drawables.Cat24W1L, Rez.Drawables.Cat24W2L, Rez.Drawables.Cat24W3L, Rez.Drawables.Cat24JpL); }
        if (sp == 25) { return pick10(slot, Rez.Drawables.Cat25, Rez.Drawables.Cat25W1, Rez.Drawables.Cat25W2, Rez.Drawables.Cat25W3, Rez.Drawables.Cat25Sl, Rez.Drawables.Cat25Jp, Rez.Drawables.Cat25W1L, Rez.Drawables.Cat25W2L, Rez.Drawables.Cat25W3L, Rez.Drawables.Cat25JpL); }
        if (sp == 26) { return pick10(slot, Rez.Drawables.Cat26, Rez.Drawables.Cat26W1, Rez.Drawables.Cat26W2, Rez.Drawables.Cat26W3, Rez.Drawables.Cat26Sl, Rez.Drawables.Cat26Jp, Rez.Drawables.Cat26W1L, Rez.Drawables.Cat26W2L, Rez.Drawables.Cat26W3L, Rez.Drawables.Cat26JpL); }
        if (sp == 27) { return pick10(slot, Rez.Drawables.Cat27, Rez.Drawables.Cat27W1, Rez.Drawables.Cat27W2, Rez.Drawables.Cat27W3, Rez.Drawables.Cat27Sl, Rez.Drawables.Cat27Jp, Rez.Drawables.Cat27W1L, Rez.Drawables.Cat27W2L, Rez.Drawables.Cat27W3L, Rez.Drawables.Cat27JpL); }
        if (sp == 28) { return pick10(slot, Rez.Drawables.Cat28, Rez.Drawables.Cat28W1, Rez.Drawables.Cat28W2, Rez.Drawables.Cat28W3, Rez.Drawables.Cat28Sl, Rez.Drawables.Cat28Jp, Rez.Drawables.Cat28W1L, Rez.Drawables.Cat28W2L, Rez.Drawables.Cat28W3L, Rez.Drawables.Cat28JpL); }
        if (sp == 29) { return pick10(slot, Rez.Drawables.Cat29, Rez.Drawables.Cat29W1, Rez.Drawables.Cat29W2, Rez.Drawables.Cat29W3, Rez.Drawables.Cat29Sl, Rez.Drawables.Cat29Jp, Rez.Drawables.Cat29W1L, Rez.Drawables.Cat29W2L, Rez.Drawables.Cat29W3L, Rez.Drawables.Cat29JpL); }
        if (sp == 30) { return pick10(slot, Rez.Drawables.Cat30, Rez.Drawables.Cat30W1, Rez.Drawables.Cat30W2, Rez.Drawables.Cat30W3, Rez.Drawables.Cat30Sl, Rez.Drawables.Cat30Jp, Rez.Drawables.Cat30W1L, Rez.Drawables.Cat30W2L, Rez.Drawables.Cat30W3L, Rez.Drawables.Cat30JpL); }
        if (sp == 31) { return pick10(slot, Rez.Drawables.Cat31, Rez.Drawables.Cat31W1, Rez.Drawables.Cat31W2, Rez.Drawables.Cat31W3, Rez.Drawables.Cat31Sl, Rez.Drawables.Cat31Jp, Rez.Drawables.Cat31W1L, Rez.Drawables.Cat31W2L, Rez.Drawables.Cat31W3L, Rez.Drawables.Cat31JpL); }
        if (sp == 32) { return pick10(slot, Rez.Drawables.Cat32, Rez.Drawables.Cat32W1, Rez.Drawables.Cat32W2, Rez.Drawables.Cat32W3, Rez.Drawables.Cat32Sl, Rez.Drawables.Cat32Jp, Rez.Drawables.Cat32W1L, Rez.Drawables.Cat32W2L, Rez.Drawables.Cat32W3L, Rez.Drawables.Cat32JpL); }
        if (sp == 33) { return pick10(slot, Rez.Drawables.Cat33, Rez.Drawables.Cat33W1, Rez.Drawables.Cat33W2, Rez.Drawables.Cat33W3, Rez.Drawables.Cat33Sl, Rez.Drawables.Cat33Jp, Rez.Drawables.Cat33W1L, Rez.Drawables.Cat33W2L, Rez.Drawables.Cat33W3L, Rez.Drawables.Cat33JpL); }
        if (sp == 34) { return pick10(slot, Rez.Drawables.Cat34, Rez.Drawables.Cat34W1, Rez.Drawables.Cat34W2, Rez.Drawables.Cat34W3, Rez.Drawables.Cat34Sl, Rez.Drawables.Cat34Jp, Rez.Drawables.Cat34W1L, Rez.Drawables.Cat34W2L, Rez.Drawables.Cat34W3L, Rez.Drawables.Cat34JpL); }
        return pick10(slot, Rez.Drawables.Cat35, Rez.Drawables.Cat35W1, Rez.Drawables.Cat35W2, Rez.Drawables.Cat35W3, Rez.Drawables.Cat35Sl, Rez.Drawables.Cat35Jp, Rez.Drawables.Cat35W1L, Rez.Drawables.Cat35W2L, Rez.Drawables.Cat35W3L, Rez.Drawables.Cat35JpL);
    }

    function pick10(slot as Number, r0 as ResourceId, r1 as ResourceId, r2 as ResourceId, r3 as ResourceId, r4 as ResourceId, r5 as ResourceId, r6 as ResourceId, r7 as ResourceId, r8 as ResourceId, r9 as ResourceId) as ResourceId {
        if (slot == 1) { return r1; }
        if (slot == 2) { return r2; }
        if (slot == 3) { return r3; }
        if (slot == 4) { return r4; }
        if (slot == 5) { return r5; }
        if (slot == 6) { return r6; }
        if (slot == 7) { return r7; }
        if (slot == 8) { return r8; }
        if (slot == 9) { return r9; }
        return r0;
    }

    function clearRoomCache() as Void {
        _cache = {};
    }

    function frameToSlot(frame as Number, facingRight as Boolean) as Number {
        if (frame == SpriteData.FR_IDLE)  { return 0; }
        if (frame == SpriteData.FR_SLEEP) { return 4; }
        if (facingRight) {
            if (frame == SpriteData.FR_WALK0) { return 1; }
            if (frame == SpriteData.FR_WALK1) { return 2; }
            if (frame == SpriteData.FR_WALK2) { return 3; }
            if (frame == SpriteData.FR_WALK3) { return 2; }
            return 5; // FR_JUMP right
        } else {
            if (frame == SpriteData.FR_WALK0) { return 6; }
            if (frame == SpriteData.FR_WALK1) { return 7; }
            if (frame == SpriteData.FR_WALK2) { return 8; }
            if (frame == SpriteData.FR_WALK3) { return 7; }
            return 9; // FR_JUMP left
        }
    }

    function drawCat(dc as Graphics.Dc, sp as Number, frame as Number, footX as Number, footY as Number, facingRight as Boolean, dipY as Number) as Void {
        var idx = CatCatalog.clampSp(sp);
        var slot = frameToSlot(frame, facingRight);
        var key = (idx * 16) + slot;

        var bmp = _cache.get(key);
        if (bmp == null) {
            // Keep max 22 small 4-bit bitmaps (~25 KB RAM) cached at once
            if (_cache.size() >= 22) {
                _cache = {};
            }
            bmp = WatchUi.loadResource(getFrameResId(idx, slot));
            if (bmp != null) {
                _cache.put(key, bmp);
            }
        }
        if (bmp == null) {
            SpriteData.drawCat(dc, idx, frame, footX, footY, 2, facingRight, dipY);
            return;
        }
        var b = bmp as Graphics.BitmapType;
        var dx = footX - (b.getWidth() / 2);
        var dy = footY - b.getHeight() + 2 + dipY;
        dc.drawBitmap(dx, dy, b);
    }
}
