import Toybox.Graphics;
import Toybox.Lang;

module PixelWidgets {
    // Procedural 4-bit greenhouse backdrop (zero full-screen bitmap RAM)
    function drawGreenhouseBackdrop(dc as Dc, lay as Layout, dimMode as Boolean) as Void {
        var bg = dimMode ? 0x0B1811 : Theme.COL_BG;
        var frameCol = dimMode ? 0x153022 : Theme.COL_INK;
        var glassCol = dimMode ? 0x10241A : Theme.COL_GLASS;

        dc.setColor(bg, bg);
        dc.clear();

        // Greenhouse glass vertical ribs
        dc.setColor(glassCol, Graphics.COLOR_TRANSPARENT);
        var ribXs = [lay.w * 14 / 100, lay.w * 24 / 100, lay.w * 76 / 100, lay.w * 86 / 100];
        for (var i = 0; i < ribXs.size(); i++) {
            dc.fillRectangle(ribXs[i], 0, 4, lay.h);
        }

        // Subtle 4-bit checkerboard dither accent blocks near side glass
        dc.setColor(frameCol, Graphics.COLOR_TRANSPARENT);
        for (var y = lay.h * 26 / 100; y < lay.h * 74 / 100; y += 8) {
            var xL = lay.w * 9 / 100;
            var xR = lay.w * 87 / 100;
            dc.fillRectangle(xL, y, 4, 4);
            dc.fillRectangle(xL + 4, y + 4, 4, 4);
            dc.fillRectangle(xR, y, 4, 4);
            dc.fillRectangle(xR + 4, y + 4, 4, 4);
        }
    }

    // 8-bit stepped-corner panel (no smooth curves)
    function drawSteppedPanel(
        dc as Dc, x as Number, y as Number, w as Number, h as Number,
        fillCol as Number, borderCol as Number
    ) as Void {
        var c = 4;
        // Shadow
        dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + 2, y + 4, w - 2, h - 2);
        // Border
        dc.setColor(borderCol, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + c, y, w - c * 2, h);
        dc.fillRectangle(x, y + c, w, h - c * 2);
        // Inner fill
        dc.setColor(fillCol, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + c, y + c, w - c * 2, h - c * 2);
    }

    function drawPrimaryButton(
        dc as Dc, rect as Array<Number>, label as String, focused as Boolean
    ) as Void {
        var x = rect[0]; var y = rect[1]; var w = rect[2]; var h = rect[3];
        var border = focused ? Theme.COL_GOLD : Theme.COL_BLACK;
        drawSteppedPanel(dc, x, y, w, h, Theme.COL_CORAL, border);
        dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + w / 2, y + h / 2, Theme.fntSm, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawSecondaryButton(
        dc as Dc, rect as Array<Number>, label as String, focused as Boolean
    ) as Void {
        var x = rect[0]; var y = rect[1]; var w = rect[2]; var h = rect[3];
        var fill = focused ? Theme.COL_GOLD : Theme.COL_BG;
        var txtCol = focused ? Theme.COL_BLACK : Theme.COL_GOLD;
        drawSteppedPanel(dc, x, y, w, h, fill, Theme.COL_GOLD);
        dc.setColor(txtCol, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + w / 2, y + h / 2, Theme.fntXs, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Standard 3-button bottom dock inside circular chord safe zone
    function getDockRects(lay as Layout) as Array<Array<Number>> {
        var safeW = lay.safeWidthAt(lay.dockY + lay.dockH, 16);
        var gap = 6;
        var sideW = (safeW * 28) / 100;
        var midW = safeW - (sideW * 2) - (gap * 2);
        var startX = lay.cx - safeW / 2;
        return [
            [startX, lay.dockY, sideW, lay.dockH],
            [startX + sideW + gap, lay.dockY, midW, lay.dockH],
            [startX + sideW + gap + midW + gap, lay.dockY, sideW, lay.dockH]
        ];
    }

    // Standard 2-button bottom bar (Primary + Back)
    function getTwoButtonRects(lay as Layout) as Array<Array<Number>> {
        var safeW = lay.safeWidthAt(lay.dockY + lay.dockH, 20);
        var gap = 8;
        var leftW = (safeW * 54) / 100;
        var rightW = safeW - leftW - gap;
        var startX = lay.cx - safeW / 2;
        return [
            [startX, lay.dockY, leftW, lay.dockH],
            [startX + leftW + gap, lay.dockY, rightW, lay.dockH]
        ];
    }

    // Single centered bottom button
    function getSingleButtonRect(lay as Layout) as Array<Number> {
        var btnW = (lay.w * 34) / 100;
        return [lay.cx - btnW / 2, lay.dockY, btnW, lay.dockH];
    }

    // Draw a single 8-bit Zen Garden terracotta pot + growth stage + sprite
    function drawPotSlot(
        dc as Dc, rect as Array<Number>, potIdx as Number, state as GameState, selected as Boolean
    ) as Void {
        var x = rect[0]; var y = rect[1]; var w = rect[2]; var h = rect[3];
        var cx = x + w / 2;
        var pState = state.getPotState(potIdx);
        var spIdx = state.getPotSpecies(potIdx);
        var growth = state.getPotGrowth(potIdx);

        // Wooden shelf bar under pot
        dc.setColor(Theme.COL_SHELF_DK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - 4, y + h - 8, w + 8, 8);
        dc.setColor(Theme.COL_SHELF, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - 4, y + h - 8, w + 8, 4);

        // Bamboo mat
        var matW = (w * 84) / 100;
        var matX = cx - matW / 2;
        var matY = y + h - 18;
        var matFill = selected ? Theme.COL_GOLD : Theme.COL_CREAM;
        var matBorder = selected ? Theme.COL_CORAL : Theme.COL_BLACK;
        drawSteppedPanel(dc, matX, matY, matW, 14, matFill, matBorder);

        if (pState == GameConfig.POT_LOCKED) {
            // Locked pot silhouette
            dc.setColor(Theme.COL_INK, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 18, y + h - 46, 36, 28);
            dc.setColor(Theme.COL_MINT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, y + h - 32, Theme.fntSm, "LOCK", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }

        // Terracotta pot body
        var potW = (w * 64) / 100;
        var potH = (h * 40) / 100;
        var potX = cx - potW / 2;
        var potY = y + h - potH - 12;

        // Selection frame around pot
        if (selected) {
            dc.setColor(Theme.COL_CORAL, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(potX - 4, potY - 4, potW + 8, potH + 8);
            dc.setColor(Theme.COL_GOLD, Graphics.COLOR_TRANSPARENT);
            dc.drawRectangle(potX - 2, potY - 2, potW + 4, potH + 4);
        }

        // Pot body & rim
        dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(potX + 2, potY + 8, potW - 4, potH - 8);
        dc.setColor(selected ? Theme.COL_CORAL : Theme.COL_POT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(potX + 4, potY + 10, potW - 8, potH - 12);
        dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(potX - 2, potY, potW + 4, 12);
        dc.setColor(Theme.COL_POT_RIM, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(potX, potY + 2, potW, 8);

        // Dark soil oval/rect inside rim
        dc.setColor(Theme.COL_SOIL, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(potX + 4, potY + 3, potW - 8, 5);

        // Mushroom growth visual
        if (pState == GameConfig.POT_EMPTY) {
            dc.setColor(Theme.COL_MINT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, potY - 12, Theme.fntXs, "+", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else if (pState == GameConfig.POT_SPORE) {
            // Stage 1: Tiny spore mound
            dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 8, potY - 6, 16, 10);
            dc.setColor(Theme.COL_MINT, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 6, potY - 4, 12, 6);
        } else if (pState == GameConfig.POT_SPROUT) {
            // Stage 2: Cute growing mushroom bud
            dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 6, potY - 12, 12, 14);
            dc.fillRectangle(cx - 12, potY - 20, 24, 12);
            dc.setColor(Theme.COL_CREAM, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 4, potY - 10, 8, 12);
            dc.setColor(Theme.COL_GREEN, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 10, potY - 18, 20, 8);
        } else if (pState == GameConfig.POT_BLOOM) {
            // Stage 3: Full 32x32 species sprite + harvest sparkles!
            var bmp = SpriteLoader.getSpeciesBitmap(spIdx);
            if (bmp != null) {
                dc.drawBitmap(cx - 16, potY - 28, bmp);
            }
            // Golden harvest sparkles
            dc.setColor(Theme.COL_GOLD, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 22, potY - 26, 4, 4);
            dc.fillRectangle(cx + 18, potY - 22, 4, 4);
            dc.fillRectangle(cx, potY - 34, 4, 4);
        }

        // Aqua water droplet badge if pot needs water
        if (state.canWaterPot(potIdx)) {
            var dx = potX + potW - 6;
            var dy = potY - 14;
            dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(dx - 2, dy - 2, 10, 12);
            dc.setColor(Theme.COL_AQUA, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(dx, dy, 6, 8);
        }

        // Tiny progress bar under growing pot
        if (pState == GameConfig.POT_SPORE || pState == GameConfig.POT_SPROUT) {
            var barW = potW - 8;
            var fillW = (barW * growth) / GameConfig.GROWTH_BLOOM;
            dc.setColor(Theme.COL_BLACK, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(potX + 4, potY + potH - 8, barW, 5);
            dc.setColor(Theme.COL_AQUA, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(potX + 4, potY + potH - 8, fillW, 5);
        }
    }
}
