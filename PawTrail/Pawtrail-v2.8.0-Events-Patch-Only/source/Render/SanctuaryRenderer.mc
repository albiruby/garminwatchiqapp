import Toybox.Graphics;
import Toybox.Lang;

// Upgraded v2.8 Sanctuary Foreground Renderer:
// Uses EventManager for live event badge + 2x multiplier indicator!
module SanctuaryRenderer {
    const B = 3;
    const OUTLINE = 0x1A1008;

    function render(dc as Graphics.Dc, state as GameState, eng as SanctuaryEngine) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        if (w != eng.screenW || h != eng.screenH) {
            eng.rebuildCats(w, h);
        }

        RoomRenderer.drawRoom(dc, state, w, h);

        if (eng.feeding.active && eng.feeding.servings > 0) {
            drawFoodBowl(dc, eng.feeding);
        }

        var sorted = copyArray(eng.catEntities);
        for (var i = 0; i < sorted.size(); i++) {
            for (var j = i + 1; j < sorted.size(); j++) {
                var ci = sorted[i] as CatEntity;
                var cj = sorted[j] as CatEntity;
                if (cj.y < ci.y) {
                    sorted[i] = cj;
                    sorted[j] = ci;
                }
            }
        }

        var fXs = ThemeFonts.xs();
        var fSm = ThemeFonts.sm();
        for (var k = 0; k < sorted.size(); k++) {
            var cat = sorted[k] as CatEntity;
            drawCatShadow(dc, cat);
            SpriteManager.drawCat(
                dc,
                cat.species,
                cat.getFrame(),
                PlatformGraph.snap3(cat.x.toNumber()),
                PlatformGraph.snap3(cat.y.toNumber()),
                cat.facingRight,
                cat.dipY
            );
            if (cat.emote.length() > 0) {
                var eCol = (cat.emote.equals("♥")) ? 0xFF6B8B : ((cat.emote.equals("!")) ? 0xFFE066 : 0xFFFFFF);
                dc.setColor(eCol, Graphics.COLOR_TRANSPARENT);
                dc.drawText(cat.x.toNumber(), cat.y.toNumber() - 56, fXs, cat.emote, Graphics.TEXT_JUSTIFY_CENTER);
            }
        }

        if (eng.play.mode == PlaySystem.MODE_YARN) {
            drawYarnBall(dc, eng.play.x.toNumber(), eng.play.y.toNumber());
        } else if (eng.play.mode == PlaySystem.MODE_LASER) {
            drawLaserDot(dc, eng.play.x.toNumber(), eng.play.y.toNumber(), eng.tickCount);
        }

        for (var p = 0; p < eng.particles.size(); p++) {
            var pt = eng.particles[p] as Dictionary;
            dc.setColor(pt.get("col") as Number, Graphics.COLOR_TRANSPARENT);
            dc.drawText((pt.get("x") as Float).toNumber(), (pt.get("y") as Float).toNumber(), fXs, pt.get("txt") as String, Graphics.TEXT_JUSTIFY_CENTER);
        }

        drawTopHud(dc, state, w, h, fSm, fXs);
        drawBottomDock(dc, eng.selectedDock, w, h, fXs);

        if (eng.toastTimer > 0.0 && eng.toastText.length() > 0) {
            drawToast(dc, eng.toastText, w, h, fXs);
        }
    }

    private function drawCatShadow(dc as Graphics.Dc, cat as CatEntity) as Void {
        var sw = (cat.state == cat.ST_JUMP) ? 20 : 32;
        var sx = PlatformGraph.snap3(cat.x.toNumber() - (sw / 2));
        var sy = PlatformGraph.snap3(cat.shadowY.toNumber() - 3);
        dc.setColor(0x2B1B10, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(sx, sy, sw, B * 2);
    }

    private function drawFoodBowl(dc as Graphics.Dc, feed as FeedingSystem) as Void {
        var bx = PlatformGraph.snap3(feed.bowlX.toNumber());
        var by = PlatformGraph.snap3(feed.bowlY.toNumber());
        var foodCol = (feed.foodType == 2) ? 0xFF7B54 : ((feed.foodType == 1) ? 0xE89999 : 0x8C5327);
        var moundH = (feed.servings >= 3) ? 6 : 3;

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx - 9, by - 9 - moundH - B, 18, moundH + B);
        dc.setColor(foodCol, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx - 6, by - 9 - moundH, 12, moundH);

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx - 12, by - 9, 24, 12);
        dc.setColor(0xE85A4F, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx - 9, by - 6, 18, 6);
        dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx - 6, by - 6, B, B);

        var stOff = ((feed.steamPhase.toNumber()) % 3) * B;
        dc.setColor(0xFFF5E4, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx - 3, by - 21 - stOff, B, B);
        dc.fillRectangle(bx + 3, by - 24 - ((stOff + B) % 9), B, B);
    }

    private function drawYarnBall(dc as Graphics.Dc, yx as Number, yy as Number) as Void {
        var px = PlatformGraph.snap3(yx);
        var py = PlatformGraph.snap3(yy);
        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(px - 9, py - 9, 18, 18);
        dc.setColor(0xE84A5F, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(px - 6, py - 6, 12, 12);
        dc.setColor(0xFF9AA2, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(px - 6, py - 3, 9, B);
        dc.fillRectangle(px - 3, py - 6, B, 9);
    }

    private function drawLaserDot(dc as Graphics.Dc, lx as Number, ly as Number, tick as Number) as Void {
        var px = PlatformGraph.snap3(lx);
        var py = PlatformGraph.snap3(ly);
        var pulse = ((tick % 4) < 2);
        dc.setColor(0x990011, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(px - 6, py - 6, 12, 12);
        dc.setColor(pulse ? 0xFF1E38 : 0xFF5566, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(px - 3, py - 3, 6, 6);
        dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(px - 1, py - 1, 3, 3);
    }

    private function drawTopHud(dc as Graphics.Dc, state as GameState, w as Number, h as Number, fSm as Graphics.FontType, fXs as Graphics.FontType) as Void {
        var r = LayoutMetrics.getHudRect(w, h);
        var hx = r[0] as Number;
        var hy = r[1] as Number;
        var hw = r[2] as Number;
        var hh = r[3] as Number;

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(hx, hy, hw, hh);
        dc.setColor(0x3B281B, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(hx + B, hy + B, hw - (B * 2), hh - (B * 2));

        var hudTxt = state.coins.toString() + "c | " + state.getDiscoveredCount().toString() + "/36";
        dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, hy + ((hh - 16) / 2), fSm, hudTxt, Graphics.TEXT_JUSTIFY_CENTER);

        var ev = EventManager.getActiveEvent(state);
        var evName = ev.get("name") as String;
        if (evName.length() > 0) {
            var mult = ev.get("mult") as Number;
            var label = (mult > 1) ? (evName + " " + mult.toString() + "x") : evName;
            var evY = hy + hh + 2;
            var evW = PlatformGraph.sx(186, w);
            var evX = (w - evW) / 2;
            dc.setColor(0x2B1B12, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(evX, evY, evW, 16);
            dc.setColor(0x99F0C8, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, evY + 2, fXs, label, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    private function drawBottomDock(dc as Graphics.Dc, sel as Number, w as Number, h as Number, fXs as Graphics.FontType) as Void {
        var r = LayoutMetrics.getDockRect(w, h);
        var startX = r[0] as Number;
        var dockY = r[1] as Number;
        var dockW = r[2] as Number;
        var btnH = r[3] as Number;
        var btnW = dockW / 4;

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(startX - 3, dockY - 3, dockW + 6, btnH + 6);
        dc.setColor(0x4A3121, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(startX - 1, dockY - 1, dockW + 2, btnH + 2);

        var labels = [
            L.s(Rez.Strings.DockFeed),
            L.s(Rez.Strings.DockGroom),
            L.s(Rez.Strings.DockPlay),
            L.s(Rez.Strings.DockMenu)
        ];

        for (var i = 0; i < 4; i++) {
            var bx = startX + (i * btnW) + 2;
            var bw = btnW - 4;
            var isSel = (i == sel);
            var cx = bx + (bw / 2);

            dc.setColor(isSel ? 0xFFE066 : OUTLINE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(bx, dockY + 2, bw, btnH - 4);
            dc.setColor(isSel ? 0x453022 : 0x221710, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(bx + 2, dockY + 4, bw - 4, btnH - 8);

            drawDockIcon(dc, i, cx, dockY + 14);

            dc.setColor(isSel ? 0xFFE066 : 0xF5EBD8, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, dockY + btnH - 18, fXs, labels[i] as String, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    private function drawDockIcon(dc as Graphics.Dc, idx as Number, cx as Number, cy as Number) as Void {
        if (idx == 0) {
            dc.setColor(0xD98A4E, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 5, cy - 4, 10, 3);
            dc.setColor(0xE85A4F, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 7, cy - 1, 14, 5);
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 5, cy, 2, 2);
        } else if (idx == 1) {
            dc.setColor(0x5AB5A6, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 7, cy - 3, 14, 3);
            dc.setColor(0xB8F0E6, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 6, cy, 2, 4);
            dc.fillRectangle(cx - 2, cy, 2, 4);
            dc.fillRectangle(cx + 2, cy, 2, 4);
            dc.fillRectangle(cx + 5, cy, 2, 4);
        } else if (idx == 2) {
            dc.setColor(0xF0A830, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 5, cy - 4, 10, 8);
            dc.setColor(0xFFE08A, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 4, cy - 2, 6, 2);
            dc.fillRectangle(cx - 2, cy - 4, 2, 6);
        } else {
            dc.setColor(0xA696F0, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 6, cy - 4, 12, 2);
            dc.fillRectangle(cx - 6, cy - 1, 12, 2);
            dc.fillRectangle(cx - 6, cy + 2, 12, 2);
        }
    }

    private function drawToast(dc as Graphics.Dc, txt as String, w as Number, h as Number, fXs as Graphics.FontType) as Void {
        var r = LayoutMetrics.getToastRect(w, h);
        var tx = r[0] as Number;
        var ty = r[1] as Number;
        var tw = r[2] as Number;
        var th = r[3] as Number;

        dc.setColor(OUTLINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(tx, ty, tw, th);
        dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
        dc.drawRectangle(tx + 2, ty + 2, tw - 4, th - 4);
        dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, ty + ((th - 12) / 2), fXs, txt, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function copyArray(src as Array) as Array {
        var out = [];
        for (var i = 0; i < src.size(); i++) {
            out.add(src[i]);
        }
        return out;
    }
}
