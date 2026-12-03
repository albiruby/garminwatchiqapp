import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

// 100% Cohesive 16-Bit Pixel Art Room Renderer (v2.8 Seasonal & Holiday Decorations!)
// Automatically renders festive pixel ornaments in the window and room for active holidays,
// Cat Days, Full Moon, 4 Seasons, and Garmin Step Goal celebrations.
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

        var ev = EventManager.getActiveEvent(state);
        var evId = ev.get("id") as Number;

        if (state.artStyle == 2 || evId == EventManager.EV_HALLOWEEN) {
            wallTop = (evId == EventManager.EV_HALLOWEEN) ? 0x3A2C4A : 0x1D2033;
            wallBot = (evId == EventManager.EV_HALLOWEEN) ? 0x2A1F38 : 0x141726;
        }

        var floorTopY = PlatformGraph.sy(234, h);

        // 1. Pixelated Wall Background
        dc.setColor(wallTop, wallTop);
        dc.fillRectangle(0, 0, w, floorTopY);
        dc.setColor(wallBot, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, PlatformGraph.sy(168, h), w, floorTopY - PlatformGraph.sy(168, h));
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, floorTopY - B, w, B);

        // 2. Warm Horizontal Wooden Floor Planks
        dc.setColor(flLight, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, floorTopY, w, h - floorTopY);
        var plankY = floorTopY + (B * 4);
        while (plankY < h) {
            dc.setColor(flDark, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(0, plankY, w, B);
            plankY += (B * 5);
        }

        // 3. Stepped Pixel Oval Rug
        drawPixelOvalRug(dc, w, h, rugMain, rugTrim);

        // 4. Centered 4-Pane Window (with seasonal/holiday sky & weather!)
        drawWindow(dc, w, h, state.activeHabitat, evId);

        // 5. Potted Indoor Houseplants
        drawPottedPlant(dc, PlatformGraph.sx(66, w), PlatformGraph.sy(249, h));
        drawPottedPlant(dc, PlatformGraph.sx(264, w), PlatformGraph.sy(249, h));

        // 6. Placed Build Mode Furniture
        drawPlacedFurniture(dc, state, w, h);

        // 7. Jump Platforms & Cat Tree
        drawShelf(dc, PlatformGraph.P_LOW_STEP, w, h);
        drawShelf(dc, PlatformGraph.P_WINDOW, w, h);
        drawShelf(dc, PlatformGraph.P_LEFT_SHELF, w, h);
        drawCatTree(dc, w, h);

        // 8. v2.8 Seasonal & Holiday Pixel Ornaments!
        drawEventDecorations(dc, evId, w, h);

        // 9. Visible fur tufts if room needs grooming
        if (state.messLevel > 25) {
            dc.setColor(0xD8C7B4, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(PlatformGraph.sx(138, w), PlatformGraph.sy(273, h), B * 2, B);
            dc.fillRectangle(PlatformGraph.sx(234, w), PlatformGraph.sy(276, h), B * 2, B);
            if (state.messLevel > 55) {
                dc.fillRectangle(PlatformGraph.sx(174, w), PlatformGraph.sy(279, h), B * 3, B);
            }
        }
    }

    private function drawEventDecorations(dc as Graphics.Dc, evId as Number, w as Number, h as Number) as Void {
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
            // Gold star + red/yellow ornaments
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
            // Warm gold lantern left of window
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

    private function drawPixelOvalRug(dc as Graphics.Dc, w as Number, h as Number, mainCol as Number, trimCol as Number) as Void {
        var cx = w / 2;
        var ry = PlatformGraph.sy(261, h);
        var halfWidths = [54, 78, 93, 102, 105, 102, 93, 78, 54];
        for (var i = 0; i < halfWidths.size(); i++) {
            var hw = PlatformGraph.sx(halfWidths[i] as Number, w);
            var py = ry + (i * B);
            dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - hw - B, py, (hw + B) * 2, B);
            dc.setColor(trimCol, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - hw, py, hw * 2, B);
            if (i >= 1 && i <= (halfWidths.size() - 2)) {
                var ihw = hw - (B * 2);
                if (ihw > 0) {
                    dc.setColor(mainCol, Graphics.COLOR_TRANSPARENT);
                    dc.fillRectangle(cx - ihw, py, ihw * 2, B);
                }
            }
        }
    }

    private function drawWindow(dc as Graphics.Dc, w as Number, h as Number, habitat as Number, evId as Number) as Void {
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

        // Event-specific celestial & weather details in the window!
        if (evId == EventManager.EV_NEW_YEAR) {
            // Pixel fireworks burst!
            dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 8), gy + (B * 6), B * 2, B * 2);
            dc.fillRectangle(gx + (B * 6), gy + (B * 4), B, B);
            dc.fillRectangle(gx + (B * 11), gy + (B * 4), B, B);
            dc.setColor(0xFF6B8B, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 24), gy + (B * 8), B * 2, B * 2);
            dc.fillRectangle(gx + (B * 22), gy + (B * 6), B, B);
            dc.fillRectangle(gx + (B * 27), gy + (B * 6), B, B);
        } else if (evId == EventManager.EV_FULL_MOON) {
            // Big glowing pixel Full Moon!
            dc.setColor(0xFFF6C4, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 24), gy + (B * 3), B * 7, B * 7);
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 25), gy + (B * 4), B * 5, B * 5);
        } else if (evId == EventManager.EV_CHRISTMAS || evId == EventManager.EV_SEASON_WINTER) {
            // Gentle pixel snowflakes falling in window
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(gx + (B * 5), gy + (B * 5), B, B);
            dc.fillRectangle(gx + (B * 14), gy + (B * 11), B, B);
            dc.fillRectangle(gx + (B * 26), gy + (B * 6), B, B);
            dc.fillRectangle(gx + (B * 31), gy + (B * 18), B, B);
            dc.fillRectangle(gx + (B * 9), gy + (B * 22), B, B);
        } else if (isNight) {
            // Crescent moon & stars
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
                // Soft pink sakura petals drifting past window
                dc.setColor(0xFFB8D0, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(gx + (B * 14), gy + (B * 12), B, B);
                dc.fillRectangle(gx + (B * 24), gy + (B * 18), B, B);
            }
        }

        // 4-pane window mullions
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(gx + (gw / 2) - B, gy, B * 2, gh);
        dc.fillRectangle(gx, gy + (gh / 2) - B, gw, B * 2);
        dc.setColor(0xA66C3E, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(gx + (gw / 2) - 1, gy, B, gh);
        dc.fillRectangle(gx, gy + (gh / 2) - 1, gw, B);
    }

    private function drawShelf(dc as Graphics.Dc, platId as Number, w as Number, h as Number) as Void {
        var b = PlatformGraph.getBounds(platId, w, h);
        var x1 = b[0] as Number;
        var x2 = b[1] as Number;
        var fy = b[2] as Number;
        var sw = x2 - x1;

        dc.setColor(0x3B2618, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1 + B, fy + (B * 3), sw - (B * 2), B);
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1 + (B * 2), fy + (B * 2), B * 3, B * 4);
        dc.fillRectangle(x2 - (B * 5), fy + (B * 2), B * 3, B * 4);
        dc.setColor(0x754726, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1 + (B * 3), fy + (B * 2), B, B * 3);
        dc.fillRectangle(x2 - (B * 4), fy + (B * 2), B, B * 3);

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1 - B, fy - B, sw + (B * 2), B * 4);
        dc.setColor(0xA86E3E, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1, fy, sw, B * 2);
        dc.setColor(0xCF945D, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x1, fy, sw, B);
    }

    private function drawCatTree(dc as Graphics.Dc, w as Number, h as Number) as Void {
        var bTop = PlatformGraph.getBounds(PlatformGraph.P_TREE_TOP, w, h);
        var floorY = PlatformGraph.sy(261, h);
        var postX = PlatformGraph.sx(312, w);
        var topY = bTop[2] as Number;

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(postX - B, topY, B * 6, floorY - topY);
        dc.setColor(0xD9B98B, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(postX, topY, B * 4, floorY - topY);
        var ry = topY + (B * 2);
        while (ry < floorY) {
            dc.setColor(0xB58E5B, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(postX, ry, B * 4, B);
            ry += (B * 3);
        }

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(postX - (B * 5), floorY - B, B * 14, B * 4);
        dc.setColor(0x966038, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(postX - (B * 4), floorY, B * 12, B * 2);

        drawShelf(dc, PlatformGraph.P_TREE_LOW, w, h);
        drawShelf(dc, PlatformGraph.P_TREE_TOP, w, h);
    }

    private function drawPottedPlant(dc as Graphics.Dc, cx as Number, baseY as Number) as Void {
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (B * 4), baseY - (B * 10), B * 8, B * 6);
        dc.fillRectangle(cx - (B * 3), baseY - (B * 12), B * 6, B * 2);
        dc.setColor(0x3D8A4E, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (B * 3), baseY - (B * 9), B * 6, B * 5);
        dc.setColor(0x62B86A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (B * 2), baseY - (B * 11), B * 4, B * 3);
        dc.fillRectangle(cx - (B * 3), baseY - (B * 8), B * 2, B * 2);

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (B * 4), baseY - (B * 5), B * 8, B * 5);
        dc.setColor(0xC95B38, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (B * 3), baseY - (B * 4), B * 6, B * 3);
        dc.setColor(0xE67E53, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - (B * 3), baseY - (B * 4), B * 6, B);
    }

    private function drawPlacedFurniture(dc as Graphics.Dc, state as GameState, w as Number, h as Number) as Void {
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
