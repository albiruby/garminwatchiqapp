import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

// 100% Cohesive 16-Bit Pixel Art Room Renderer (Uniform 3px Block Grid + Dark #24160E Outlines)
// Renders 4-pane centered window (with dynamic day/sunset/night sky), horizontal wood plank floor,
// stepped oval terracotta rug with gold trim, potted indoor plants, wooden shelves with brackets,
// right-side Cat Tree, and Build Mode placed furniture.
module RoomRenderer {
    const B = 3;
    const OUTLINE = 0x24160E;

    function drawRoom(dc as Graphics.Dc, state as GameState, w as Number, h as Number) as Void {
        var themeIdx = state.roomTheme;
        if (themeIdx < 0 || themeIdx >= ContentCatalog.THEME_COLORS.size()) {
            themeIdx = 0;
        }
        var tc = ContentCatalog.THEME_COLORS[themeIdx] as Array;
        var wallTop = tc[0] as Number;
        var wallBot = tc[1] as Number;
        var flLight = tc[2] as Number;
        var flDark  = tc[3] as Number;
        var rugMain = tc[4] as Number;
        var rugTrim = tc[5] as Number;

        // Art style tinting (0=Cozy 16-Bit, 1=Warm Retro, 2=Midnight AMOLED)
        var ev = EventManager.getActiveEvent(state);
        var evId = ev.get("id") as Number;
        if (state.artStyle == 2 || evId == EventManager.EV_HALLOWEEN) {
            wallTop = (evId == EventManager.EV_HALLOWEEN) ? 0x3A2C4A : 0x1D2033;
            wallBot = (evId == EventManager.EV_HALLOWEEN) ? 0x2A1F38 : 0x141726;
        }

        var floorTopY = PlatformGraph.sy(234, h);

        // 1. Pixelated Wall Background (two-tone warm horizontal band + baseboard)
        dc.setColor(wallTop, wallTop);
        dc.fillRectangle(0, 0, w, floorTopY);
        dc.setColor(wallBot, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, PlatformGraph.sy(168, h), w, floorTopY - PlatformGraph.sy(168, h));

        // Subtle pixel wainscoting stripe
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, floorTopY - B, w, B);

        // Framed cat portrait and warm curtains flanking the window
        drawWallDecor(dc, w, h, rugTrim);

        // 2. Warm Horizontal Wooden Floor Planks (ZERO aquarium gravel!)
        dc.setColor(flLight, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, floorTopY, w, h - floorTopY);
        var plankY = floorTopY + (B * 4);
        while (plankY < h) {
            dc.setColor(flDark, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(0, plankY, w, B);
            plankY += (B * 5);
        }

        // Sun patch cast by the window onto the floorboards
        drawSunPatch(dc, w, h);

        // 3. Stepped Pixel Oval Terracotta Rug with Gold Border & Dark Outline
        drawPixelOvalRug(dc, w, h, rugMain, rugTrim);

        // 4. Centered 4-Pane Window (with seasonal/holiday sky & weather)
        drawWindow(dc, w, h, state.activeHabitat, evId);

        // 5. Potted Indoor Houseplants (two silhouettes, terracotta pots with dark outline)
        drawPottedPlant(dc, PlatformGraph.sx(66, w), PlatformGraph.sy(249, h), 0);
        drawPottedPlant(dc, PlatformGraph.sx(264, w), PlatformGraph.sy(249, h), 1);

        // 6. Placed Build Mode Furniture (subtle pixel props matching slots)
        drawPlacedFurniture(dc, state, w, h);

        // 7. All Realistic Jump Platforms (with pixel wood brackets & dark #24160E outlines)
        // P1: Low Step Shelf
        drawShelf(dc, PlatformGraph.P_LOW_STEP, w, h);
        // P2: Window Sill (drawn solid along window bottom)
        drawShelf(dc, PlatformGraph.P_WINDOW, w, h);
        // P3: Left Wall Shelf
        drawShelf(dc, PlatformGraph.P_LEFT_SHELF, w, h);
        drawShelfProps(dc, PlatformGraph.P_LEFT_SHELF, w, h, rugTrim);
        // P4a & P4b: Right Mid Shelf + Pixel Cat Tree
        drawCatTree(dc, w, h);

        // 8. Seasonal & holiday pixel decorations
        drawEventDecorations(dc, evId, w, h);

        // 9. Visible fur tufts on floor if room needs grooming
        if (state.messLevel > 25) {
            dc.setColor(0xD8C7B4, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(PlatformGraph.sx(138, w), PlatformGraph.sy(273, h), B * 2, B);
            dc.fillRectangle(PlatformGraph.sx(234, w), PlatformGraph.sy(276, h), B * 2, B);
            if (state.messLevel > 55) {
                dc.fillRectangle(PlatformGraph.sx(174, w), PlatformGraph.sy(279, h), B * 3, B);
            }
        }
    }

    // Framed pixel cat portrait + terracotta curtains around the window.
    function drawWallDecor(dc as Graphics.Dc, w as Number, h as Number, trimCol as Number) as Void {
        var wx = PlatformGraph.sx(108, w);
        var wy = PlatformGraph.sy(72, h);
        var ww = PlatformGraph.sx(138, w);
        var wh = PlatformGraph.sy(120, h);
        var cw = B * 4;
        var top = wy - (B * 3);
        var bot = wy + wh + B;

        // Curtain panels with two dark folds each.
        dc.setColor(0xC96A4A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx - cw, top, cw, bot - top);
        dc.fillRectangle(wx + ww, top, cw, bot - top);
        dc.setColor(0x8E3F2A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx - cw + B, top, B, bot - top);
        dc.fillRectangle(wx - cw + (B * 3), top, B, bot - top);
        dc.fillRectangle(wx + ww + B, top, B, bot - top);
        dc.fillRectangle(wx + ww + (B * 3), top, B, bot - top);

        // Gold tiebacks pull the curtain panels in at mid-window.
        var mid = top + ((((bot - top) / 2) / B) * B);
        dc.setColor(trimCol, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx - cw, mid, cw, B);
        dc.fillRectangle(wx + ww, mid, cw, B);
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx - cw, mid + B, cw, B);
        dc.fillRectangle(wx + ww, mid + B, cw, B);

        // Valance across the top.
        dc.setColor(0xE08A5A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx - cw, top, ww + (cw * 2), B * 3);
        dc.setColor(0x8E3F2A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx - cw, top + (B * 3), ww + (cw * 2), B);

        // Wall portrait: dark frame, light mat, orange cat face with ears.
        var px = PlatformGraph.sx(44, w);
        var py = PlatformGraph.sy(92, h);
        var pw = B * 12;
        var ph = B * 14;
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(px - B, py - B, pw + (B * 2), ph + (B * 2));
        dc.setColor(0x8C5830, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(px, py, pw, ph);
        dc.setColor(0xE6CCA0, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(px + B, py + B, pw - (B * 2), ph - (B * 2));

        var ccx = px + (pw / 2);
        var ccy = py + (ph / 2) + B;

        // Ears first, then a rounded head silhouette.
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ccx - (B * 4), ccy - (B * 7), B * 2, B * 3);
        dc.fillRectangle(ccx + (B * 2), ccy - (B * 7), B * 2, B * 3);
        dc.setColor(0xEB8A34, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ccx - (B * 3), ccy - (B * 6), B, B * 2);
        dc.fillRectangle(ccx + (B * 2), ccy - (B * 6), B, B * 2);

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ccx - (B * 3), ccy - (B * 5), B * 6, B);
        dc.fillRectangle(ccx - (B * 4), ccy - (B * 4), B * 8, B * 6);
        dc.fillRectangle(ccx - (B * 3), ccy + (B * 2), B * 6, B);

        dc.setColor(0xEB8A34, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ccx - (B * 2), ccy - (B * 4), B * 4, B);
        dc.fillRectangle(ccx - (B * 3), ccy - (B * 3), B * 6, B * 4);
        dc.fillRectangle(ccx - (B * 2), ccy + B, B * 4, B);

        // Cream muzzle, dark eyes and a pink nose.
        dc.setColor(0xFFF2DC, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ccx - (B * 2), ccy + B, B * 4, B * 2);
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ccx - (B * 2), ccy - (B * 2), B, B);
        dc.fillRectangle(ccx + B, ccy - (B * 2), B, B);
        dc.setColor(0xE86A8A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ccx - B, ccy + B, B * 2, B);
    }

    // Warm stepped sunbeam from the window, drawn over the floor planks.
    function drawSunPatch(dc as Graphics.Dc, w as Number, h as Number) as Void {
        var wx = PlatformGraph.sx(108, w);
        var ww = PlatformGraph.sx(138, w);
        var topY = PlatformGraph.sy(234, h);
        var botY = PlatformGraph.sy(261, h);
        dc.setColor(0xE9C795, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 9; i++) {
            var py = topY + (i * B);
            if (py >= botY) { break; }
            var inset = B * (4 - (i / 2));
            dc.fillRectangle(wx + inset, py, ww - (inset * 2), B);
        }
    }

    function drawEventDecorations(dc as Graphics.Dc, evId as Number, w as Number, h as Number) as Void {
        if (evId == EventManager.EV_NONE) { return; }

        if (evId == EventManager.EV_CHRISTMAS) {
            // Cute 16-bit Mini Christmas Tree on left floor with twinkling pixel bulbs!
            var tx = PlatformGraph.sx(84, w);
            var ty = PlatformGraph.sy(258, h);
            dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(tx - 12, ty - 24, 24, 21);
            dc.fillRectangle(tx - 6, ty - 33, 12, 9);
            dc.setColor(0x2F7D44, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(tx - 9, ty - 21, 18, 15);
            dc.fillRectangle(tx - 3, ty - 30, 6, 9);
            dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(tx - 3, ty - 36, 6, 6);
            dc.fillRectangle(tx + 3, ty - 15, B, B);
            dc.setColor(0xFF4D4D, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(tx - 6, ty - 18, B, B);
            dc.fillRectangle(tx, ty - 12, B, B);
        } else if (evId == EventManager.EV_LUNAR_NY) {
            // Red & Gold Hanging Paper Lanterns flanking the window!
            var lx1 = PlatformGraph.sx(90, w);
            var lx2 = PlatformGraph.sx(258, w);
            var ly  = PlatformGraph.sy(92, h);
            for (var i = 0; i < 2; i++) {
                var lx = (i == 0) ? lx1 : lx2;
                dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(lx, ly - 9, B, 9);
                dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(lx - 6, ly, 15, 15);
                dc.setColor(0xE63939, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(lx - 3, ly + 3, 9, 9);
                dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(lx, ly + 15, B, 6);
            }
        } else if (evId == EventManager.EV_EID) {
            // Warm Glowing Eid Lantern + Pixel Ketupat above window!
            var kx = PlatformGraph.sx(258, w);
            var ky = PlatformGraph.sy(96, h);
            dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(kx - 6, ky, 15, 15);
            dc.setColor(0x63C76A, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(kx - 3, ky + 3, 9, 9);
            dc.setColor(0xD4F57A, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(kx, ky + 3, B, B);
            dc.fillRectangle(kx - 3, ky + 6, B, B);
            var ex = PlatformGraph.sx(90, w);
            dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(ex - 6, ky, 15, 18);
            dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(ex - 3, ky + 3, 9, 12);
        } else if (evId == EventManager.EV_HALLOWEEN) {
            // Glowing Jack-o'-Lantern Pumpkin near the potted plant!
            var px = PlatformGraph.sx(90, w);
            var py = PlatformGraph.sy(249, h);
            dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(px - 9, py - 15, 21, 15);
            dc.setColor(0xE87A24, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(px - 6, py - 12, 15, 9);
            dc.setColor(0x3D8A4E, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(px, py - 18, B, B);
            dc.setColor(0xFFE866, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(px - 3, py - 9, B, B);
            dc.fillRectangle(px + 3, py - 9, B, B);
        } else if (evId == EventManager.EV_EASTER) {
            // Pastel Pixel Easter Eggs tucked near floor plants!
            var ey = PlatformGraph.sy(249, h);
            dc.setColor(0xFF9EC4, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(PlatformGraph.sx(84, w), ey - 9, 6, 9);
            dc.setColor(0x99E6FF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(PlatformGraph.sx(246, w), ey - 9, 6, 9);
            dc.setColor(0xFFE885, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(PlatformGraph.sx(255, w), ey - 6, 6, 6);
        } else if (evId == EventManager.EV_DIWALI) {
            // Warm Glowing Diya Lamps along the Window Sill!
            var dy = PlatformGraph.sy(186, h);
            var dxs = [PlatformGraph.sx(126, w), PlatformGraph.sx(177, w), PlatformGraph.sx(228, w)];
            for (var d = 0; d < 3; d++) {
                var dx = dxs[d] as Number;
                dc.setColor(0xC95B38, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(dx - 3, dy, 9, 3);
                dc.setColor(0xFFE866, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(dx, dy - 6, B, 6);
            }
        } else if (evId == EventManager.EV_VALENTINE) {
            // Floating Pink Pixel Hearts flanking window
            var hy = PlatformGraph.sy(105, h);
            dc.setColor(0xFF6B9D, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(PlatformGraph.sx(84, w), hy, 9, 6);
            dc.fillRectangle(PlatformGraph.sx(87, w), hy + 6, 3, 3);
            dc.fillRectangle(PlatformGraph.sx(258, w), hy + 12, 9, 6);
            dc.fillRectangle(PlatformGraph.sx(261, w), hy + 18, 3, 3);
        } else if (evId == EventManager.EV_CAT_DAY || evId == EventManager.EV_BLACK_CAT || evId == EventManager.EV_GINGER_CAT || evId == EventManager.EV_ANNIVERSARY) {
            // Festive Party Bunting Flags across upper wall!
            var by = PlatformGraph.sy(66, h);
            var flagCols = [0xFF6B8B, 0xFFE066, 0x63E6BE, 0x74C0FC];
            for (var f = 0; f < 8; f++) {
                var fx = PlatformGraph.sx(78 + (f * 30), w);
                dc.setColor(flagCols[f % 4] as Number, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(fx, by, 9, 6);
                dc.fillRectangle(fx + 3, by + 6, 3, 3);
            }
        }
    }

    function drawPixelOvalRug(dc as Graphics.Dc, w as Number, h as Number, mainCol as Number, trimCol as Number) as Void {
        var cx = w / 2;
        var ry = PlatformGraph.sy(261, h);
        // Stepped 16-bit oval profile (width per 3px row)
        var halfWidths = [54, 78, 93, 102, 105, 102, 93, 78, 54];
        for (var i = 0; i < halfWidths.size(); i++) {
            var hw = PlatformGraph.sx(halfWidths[i] as Number, w);
            var py = ry + (i * B);
            // Outer dark outline
            dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - hw - B, py, (hw + B) * 2, B);
            // Gold trim ring
            dc.setColor(trimCol, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - hw, py, hw * 2, B);
            // Inner terracotta fill
            if (i >= 1 && i <= (halfWidths.size() - 2)) {
                var ihw = hw - (B * 2);
                if (ihw > 0) {
                    dc.setColor(mainCol, Graphics.COLOR_TRANSPARENT);
                    dc.fillRectangle(cx - ihw, py, ihw * 2, B);
                }
            }
        }

        // Centered pixel-diamond inlay and short tassels at both ends.
        for (var m = 0; m < 3; m++) {
            var mw = ((m == 1) ? (B * 4) : (B * 2));
            dc.setColor(trimCol, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - (mw / 2), ry + ((m + 3) * B), mw, B);
        }
        for (var f = 3; f <= 5; f++) {
            var fw = PlatformGraph.sx(halfWidths[f] as Number, w);
            dc.setColor(trimCol, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - fw - (B * 2), ry + (f * B), B, B);
            dc.fillRectangle(cx + fw + B, ry + (f * B), B, B);
        }
    }

    function drawWindow(dc as Graphics.Dc, w as Number, h as Number, habitat as Number, evId as Number) as Void {
        var wx = PlatformGraph.sx(108, w);
        var wy = PlatformGraph.sy(72, h);
        var ww = PlatformGraph.sx(138, w);
        var wh = PlatformGraph.sy(120, h);

        var clock = System.getClockTime();
        var hr = clock.hour;
        var skyTop = 0x5AB2FF;
        var skyBot = 0x9AD9FF;
        var isNight = (hr < 6 || hr >= 19 || habitat == 2 || habitat == 4 ||
                       evId == EventManager.EV_NEW_YEAR || evId == EventManager.EV_HALLOWEEN ||
                       evId == EventManager.EV_EID || evId == EventManager.EV_FULL_MOON);
        var isSunset = (hr >= 17 && hr < 19 && !isNight);

        if (evId == EventManager.EV_HALLOWEEN) {
            skyTop = 0x261547; skyBot = 0x4E2B7A;
        } else if (evId == EventManager.EV_FULL_MOON) {
            skyTop = 0x151D42; skyBot = 0x2E3F82;
        } else if (evId == EventManager.EV_CHRISTMAS || evId == EventManager.EV_SEASON_WINTER) {
            skyTop = 0x6AA8D9; skyBot = 0xCBE8FF;
        } else if (isNight) {
            skyTop = 0x161E42; skyBot = 0x2B3970;
        } else if (isSunset || evId == EventManager.EV_SEASON_AUTUMN) {
            skyTop = 0xE67A45; skyBot = 0xFFC278;
        } else if (habitat == 3) {
            skyTop = 0x8CC4E8; skyBot = 0xD4EDFF;
        }

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx - B, wy - B, ww + (B * 2), wh + (B * 2));
        dc.setColor(0x8C5830, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(wx, wy, ww, wh);

        var gx = wx + (B * 2);
        var gy = wy + (B * 2);
        var gw = ww - (B * 4);
        var gh = wh - (B * 4);
        dc.setColor(skyTop, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(gx, gy, gw, gh);
        dc.setColor(skyBot, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(gx, gy + (gh / 2), gw, gh - (gh / 2));

        // Event-specific celestial & weather details in the window
        if (evId == EventManager.EV_NEW_YEAR) {
            dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 8), gy + (B * 6), B * 2, B * 2);
            dc.fillRectangle(gx + (B * 6), gy + (B * 4), B, B);
            dc.fillRectangle(gx + (B * 11), gy + (B * 4), B, B);
            dc.setColor(0xFF6B8B, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 24), gy + (B * 8), B * 2, B * 2);
            dc.fillRectangle(gx + (B * 22), gy + (B * 6), B, B);
            dc.fillRectangle(gx + (B * 27), gy + (B * 6), B, B);
        } else if (evId == EventManager.EV_FULL_MOON) {
            dc.setColor(0xFFF6C4, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 24), gy + (B * 3), B * 7, B * 7);
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 25), gy + (B * 4), B * 5, B * 5);
        } else if (evId == EventManager.EV_CHRISTMAS || evId == EventManager.EV_SEASON_WINTER) {
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 5), gy + (B * 5), B, B);
            dc.fillRectangle(gx + (B * 14), gy + (B * 11), B, B);
            dc.fillRectangle(gx + (B * 26), gy + (B * 6), B, B);
            dc.fillRectangle(gx + (B * 31), gy + (B * 18), B, B);
            dc.fillRectangle(gx + (B * 9), gy + (B * 22), B, B);
        } else if (isNight) {
            dc.setColor(0xFFF3B0, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 4), gy + (B * 3), B * 4, B * 4);
            if (evId == EventManager.EV_EID) {
                dc.setColor(skyTop, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(gx + (B * 6), gy + (B * 3), B * 2, B * 3);
            }
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 18), gy + (B * 5), B, B);
            dc.fillRectangle(gx + (B * 28), gy + (B * 9), B, B);
        } else {
            dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + gw - (B * 9), gy + (B * 3), B * 5, B * 5);
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 4), gy + (B * 8), B * 8, B * 3);
            dc.fillRectangle(gx + (B * 6), gy + (B * 6), B * 4, B * 2);
            if (evId == EventManager.EV_SEASON_SPRING) {
                dc.setColor(0xFFB8D0, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(gx + (B * 14), gy + (B * 12), B, B);
                dc.fillRectangle(gx + (B * 24), gy + (B * 18), B, B);
            }
        }

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(gx + (gw / 2) - B, gy, B * 2, gh);
        dc.fillRectangle(gx, gy + (gh / 2) - B, gw, B * 2);
        dc.setColor(0xA66C3E, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(gx + (gw / 2) - 1, gy, B, gh);
        dc.fillRectangle(gx, gy + (gh / 2) - 1, gw, B);
    }

    function drawShelf(dc as Graphics.Dc, platId as Number, w as Number, h as Number) as Void {
        var b = PlatformGraph.getBounds(platId, w, h);
        var x1 = b[0] as Number;
        var x2 = b[1] as Number;
        var fy = b[2] as Number;
        var sw = x2 - x1;

        // Shadow under shelf
        dc.setColor(0x3B2618, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1 + B, fy + (B * 3), sw - (B * 2), B);

        // Wooden brackets (left & right)
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1 + (B * 2), fy + (B * 2), B * 3, B * 4);
        dc.fillRectangle(x2 - (B * 5), fy + (B * 2), B * 3, B * 4);
        dc.setColor(0x754726, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1 + (B * 3), fy + (B * 2), B, B * 3);
        dc.fillRectangle(x2 - (B * 4), fy + (B * 2), B, B * 3);

        // Plank outline + wood fill + top highlight
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1 - B, fy - B, sw + (B * 2), B * 4);
        dc.setColor(0xA86E3E, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1, fy, sw, B * 2);
        dc.setColor(0xCF945D, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1, fy, sw, B);
    }

    function drawCatTree(dc as Graphics.Dc, w as Number, h as Number) as Void {
        var bTop = PlatformGraph.getBounds(PlatformGraph.P_TREE_TOP, w, h);
        var floorY = PlatformGraph.sy(261, h);

        var postX = PlatformGraph.sx(312, w);
        var topY = bTop[2] as Number;

        // Sisal-wrapped vertical scratching post with dark outline
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(postX - B, topY, B * 6, floorY - topY);
        dc.setColor(0xD9B98B, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(postX, topY, B * 4, floorY - topY);
        // Horizontal rope weave stripes
        var ry = topY + (B * 2);
        while (ry < floorY) {
            dc.setColor(0xB58E5B, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(postX, ry, B * 4, B);
            ry += (B * 3);
        }

        // Base pad on floor
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(postX - (B * 5), floorY - B, B * 14, B * 4);
        dc.setColor(0x966038, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(postX - (B * 4), floorY, B * 12, B * 2);

        // Cozy cubby at the base, tucked against the scratching post.
        var cubbyW = B * 9;
        var cubbyH = B * 9;
        var cubbyX = postX + (B * 2);
        var cubbyY = floorY - cubbyH;
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cubbyX - B, cubbyY - B, cubbyW + (B * 2), cubbyH + B);
        dc.setColor(0xB58E5B, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cubbyX, cubbyY, cubbyW, cubbyH);
        dc.setColor(0xC79F6B, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cubbyX, cubbyY, cubbyW, B * 2);
        var doorW = B * 3;
        var doorH = B * 4;
        dc.setColor(0x3B2618, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cubbyX + ((cubbyW - doorW) / 2), cubbyY + cubbyH - doorH, doorW, doorH);

        // Lower & Upper perches
        drawShelf(dc, PlatformGraph.P_TREE_LOW, w, h);
        drawShelf(dc, PlatformGraph.P_TREE_TOP, w, h);

        // Dangling pom-pom toy under the upper perch.
        var toyX = PlatformGraph.sx(294, w);
        var toyTop = topY + (B * 3);
        var toyBot = toyTop + (B * 4);
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(toyX, toyTop, B, toyBot - toyTop);
        dc.fillRectangle(toyX - B, toyBot - B, B * 3, B * 3);
        dc.setColor(0xE86A8A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(toyX, toyBot, B * 2, B * 2);
        dc.setColor(0xFFB0C0, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(toyX, toyBot, B, B);
    }

    function drawPottedPlant(dc as Graphics.Dc, cx as Number, baseY as Number, variant as Number) as Void {
        if (variant == 0) {
            // Tall snake plant silhouette with three upright leaves.
            dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - B, baseY - (B * 14), B * 2, B * 10);
            dc.fillRectangle(cx - (B * 4), baseY - (B * 11), B * 2, B * 7);
            dc.fillRectangle(cx + (B * 2), baseY - (B * 12), B * 2, B * 8);

            dc.setColor(0x2F6E3E, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - (B * 3), baseY - (B * 10), B, B * 5);
            dc.setColor(0x3D8A4E, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx, baseY - (B * 13), B, B * 8);
            dc.fillRectangle(cx + (B * 3), baseY - (B * 11), B, B * 6);
            dc.setColor(0x62B86A, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx, baseY - (B * 13), B, B * 2);
            dc.fillRectangle(cx - (B * 3), baseY - (B * 10), B, B);
            dc.fillRectangle(cx + (B * 3), baseY - (B * 11), B, B);
        } else {
            // Rounded bushy plant with a tiny pink flower.
            dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - (B * 4), baseY - (B * 10), B * 8, B * 6);
            dc.fillRectangle(cx - (B * 3), baseY - (B * 12), B * 6, B * 2);

            dc.setColor(0x3D8A4E, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - (B * 3), baseY - (B * 9), B * 6, B * 5);
            dc.setColor(0x62B86A, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - (B * 2), baseY - (B * 11), B * 4, B * 3);
            dc.fillRectangle(cx - (B * 3), baseY - (B * 8), B * 2, B * 2);

            dc.setColor(0xE86A8A, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - (B * 3), baseY - (B * 12), B, B);
            dc.fillRectangle(cx - B, baseY - (B * 12), B, B);
            dc.fillRectangle(cx - (B * 2), baseY - (B * 13), B, B);
            dc.fillRectangle(cx - (B * 2), baseY - (B * 11), B, B);
            dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - (B * 2), baseY - (B * 12), B, B);
        }

        // Terracotta pot with dark #24160E outline
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (B * 4), baseY - (B * 5), B * 8, B * 5);
        dc.setColor(0xC95B38, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (B * 3), baseY - (B * 4), B * 6, B * 3);
        dc.setColor(0xE67E53, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (B * 3), baseY - (B * 4), B * 6, B);
    }

    // Small shelf props: a candle and three slim books on the left wall shelf.
    function drawShelfProps(dc as Graphics.Dc, platId as Number, w as Number, h as Number, trimCol as Number) as Void {
        if (platId != PlatformGraph.P_LEFT_SHELF) { return; }
        var b = PlatformGraph.getBounds(platId, w, h);
        var x1 = b[0] as Number;
        var x2 = b[1] as Number;
        var fy = b[2] as Number;

        // Candle near the left end.
        var cx = x1 + (B * 4);
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - B, fy - (B * 4), B * 3, B * 4);
        dc.setColor(0xF5EBD8, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx, fy - (B * 3), B * 2, B * 3);
        dc.setColor(0xE67E53, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx, fy - (B * 3), B, B);
        dc.setColor(0xFFB347, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx, fy - (B * 5), B, B);
        dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx, fy - (B * 6), B, B);

        // Three books at the right end, standing on the shelf surface.
        var bx = x2 - (B * 10);
        drawShelfBook(dc, bx, fy, 4, trimCol, 0xB8862F);
        drawShelfBook(dc, bx + (B * 3), fy, 3, 0x5AB5A6, 0x2F7F76);
        drawShelfBook(dc, bx + (B * 6), fy, 4, 0xE6CCA0, 0xB89A6E);
    }

    function drawShelfBook(dc as Graphics.Dc, x as Number, footY as Number, hCells as Number, col as Number, shade as Number) as Void {
        var bh = hCells * B;
        dc.setColor(shade, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, footY - bh, B, bh);
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + B, footY - bh, B, bh);
        dc.setColor(0xF5EBD8, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + B, footY - bh, B, B);
    }

    function drawPlacedFurniture(dc as Graphics.Dc, state as GameState, w as Number, h as Number) as Void {
        // Draw subtle pixel plush cushion / lamp / yarn basket from Build Mode slot 0
        var s0 = state.placedSlots[0] as Number;
        if (s0 >= 0) {
            var fx = PlatformGraph.sx(114, w);
            var fy = PlatformGraph.sy(252, h);
            dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(fx - B, fy - B, B * 9, B * 4);
            var fCol = ((s0 % 3) == 0) ? 0xE66A78 : (((s0 % 3) == 1) ? 0x5AB5A6 : 0xF0C25B);
            dc.setColor(fCol, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(fx, fy, B * 7, B * 2);
        }
    }
}
