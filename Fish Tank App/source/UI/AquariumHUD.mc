import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

// Overlay drawing: effects, play HUD, style/theme picker, daily reward card.
module AquariumHUD {
    // Action dock geometry, recomputed from the screen size each frame and read by the
    // view's tap handling so hit areas always match what is drawn.
    var BTN_X = [151, 195, 239];
    var BTN_Y = 333;
    var BTN_R = 20;
    const PANEL = 0x0B1226;
    const BORDER = 0x2A4A7A;
    const DIM = 0x8EA3C0;
    const GOLD = 0xFFC93C;
    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

    // Pixelify Sans bitmap fonts (tools/make-fonts.py): 0 small, 1 medium, 2 large.
    var _fonts = null;

    function font(i) {
        if (_fonts == null) {
            _fonts = [WatchUi.loadResource(Rez.Fonts.PixS), WatchUi.loadResource(Rez.Fonts.PixM), WatchUi.loadResource(Rez.Fonts.PixL)];
        }
        return _fonts[i];
    }

    function icon(dc, rows, x, y, b) {
        PixelKit.drawGridOn(dc, rows, SpriteData.ICON_KEYS, SpriteData.ICON_COLS, x, y, b, false, PANEL);
    }

    // Floating effects must not carry the dock panel behind them.
    function iconFx(dc, rows, x, y, b) {
        PixelKit.drawGrid(dc, rows, SpriteData.ICON_KEYS, SpriteData.ICON_COLS, x, y, b, false);
    }

    function text(dc, x, y, font, s, col) {
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, s, CENTER);
    }

    function bar(dc, x, y, w, h, v, col) {
        PixelKit.rect(dc, 0x1A2238, x, y, w, h);
        var fw = (w * Util.clamp(v, 0, 100) / 100.0).toNumber();
        if (fw > 0) { PixelKit.rect(dc, col, x, y, fw, h); }
    }

    function levelColor(v) {
        if (v < 30) { return 0xFF5A5A; }
        if (v < 60) { return 0xFFC93C; }
        return 0x5EE36A;
    }

    function drawEffects(dc, eng) {
        for (var i = 0; i < eng.parts.size(); i++) {
            var p = eng.parts[i];
            var x = p[0].toNumber();
            var y = p[1].toNumber();
            if (p[6] == 1) { iconFx(dc, SpriteData.ICON_HEART, x - 7, y - 6, 2); }
            else if (p[6] == 2) { iconFx(dc, SpriteData.ICON_COIN, x - 8, y - 8, 2); }
            else { PixelKit.rect(dc, p[5], x - 1, y - 1, 3, 3); }
        }
        for (var i = 0; i < eng.pops.size(); i++) {
            var p = eng.pops[i];
            text(dc, p[0], p[1], font(0), p[2], p[4]);
        }
        if (eng.cleanT >= 0) {
            var sp = eng.spongePos();
            var sx = sp[0].toNumber();
            var sy = sp[1].toNumber();
            // the dock sponge, scrubbing (green side against the glass)
            IconKit.draw(dc, IconKit.GRID, SpriteData.ICON_CLEAN, sx, sy, 5);
        }
    }

    function drawPlay(dc, eng, focus) {
        // coins + level
        drawTopBar(dc, eng);

        drawDock(dc, eng, focus);

        if (eng.tutorialActive()) {
            drawCoach(dc, eng);
        } else if (eng.toastT > 0 && eng.toastText != null) {
            drawToast(dc, eng.toastText, eng.toastCol);
        } else if (eng.infoFish != null) {
            drawInfo(dc, eng.infoFish);
        }
    }

    // Feed / Clean / Menu in one rounded dock matching the top pill. Sized from the screen
    // and kept inside the round glass at its bottom edge.
    function drawDock(dc, eng, focus) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        // MIP screens are physically smaller; a 32 px cell with 2 px icon pixels keeps
        // the dock from overpowering the tank. AMOLED keeps the original 40 px cell.
        var small = Scale.mip;
        var cell = small ? 32 : 40;
        var gap = small ? 5 : 6;
        var pad = small ? 5 : 6;
        var iconS = small ? 2 : 3;
        var dockW = 3 * cell + 2 * gap + 2 * pad;
        var dockH = cell + 2 * pad;
        // Keep a clear gap above the black bezel; at 0.855 the dock's lower edge merged
        // into the bezel on Fenix-class MIP screens. 0.83 leaves the same visual margin
        // on every round resolution without moving the icons off the sand.
        var cy = (h * 0.83).toNumber();
        var r = w / 2;
        var dy = cy + dockH / 2 - r;
        var half = Math.sqrt((r * r - dy * dy).toFloat()).toNumber() - 8;
        if (dockW / 2 > half) { cy -= (dockW / 2 - half); }   // lift it on tighter screens

        var x0 = w / 2 - dockW / 2;
        var y0 = cy - dockH / 2;
        dc.setColor(PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x0, y0, dockW, dockH, 16);
        dc.setColor(BORDER, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(x0, y0, dockW, dockH, 16);

        var icons = [SpriteData.ICON_FEED, SpriteData.ICON_CLEAN, SpriteData.ICON_MENU];
        BTN_Y = cy;
        BTN_R = cell / 2;
        for (var i = 0; i < 3; i++) {
            var cx = x0 + pad + cell / 2 + i * (cell + gap);
            BTN_X[i] = cx;
            if (focus == i) {
                dc.setColor(0x173055, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(cx - cell / 2, cy - cell / 2, cell, cell, 10);
                dc.setPenWidth(2);
                dc.setColor(0x7FE7FF, Graphics.COLOR_TRANSPARENT);
                dc.drawRoundedRectangle(cx - cell / 2, cy - cell / 2, cell, cell, 10);
                dc.setPenWidth(1);
            }
            if (focus == i) {
                IconKit.draw(dc, IconKit.GRID, icons[i], cx, cy, iconS);
            } else {
                IconKit.drawOnPanel(dc, IconKit.GRID, icons[i], cx, cy, iconS, PANEL);
            }
        }

        // food stock badge on the Feed cell (flakes are unlimited, so no badge)
        var fc = eng.foodCount();
        if (fc >= 0) {
            var s = fc > 99 ? "99" : fc.toString();
            var bw = dc.getTextWidthInPixels(s, font(0)) + 8;
            var bx = BTN_X[0] + cell / 2 - bw + 4;
            var by = cy - cell / 2 - 6;
            dc.setColor(ItemDatabase.FOOD_COLOR[eng.selFood], Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(bx, by, bw, 16, 6);
            dc.setColor(0x0B1226, Graphics.COLOR_TRANSPARENT);
            dc.drawText(bx + bw / 2, by + 7, font(0), s, CENTER);
        }
    }

    // 1240 -> "1240", 12500 -> "12.5k", 250000 -> "250k": keeps the pill short.
    function compact(n) {
        if (n < 10000) { return n.toString(); }
        if (n < 100000) { return (n / 1000).toString() + "." + ((n % 1000) / 100).toString() + "k"; }
        if (n < 1000000) { return (n / 1000).toString() + "k"; }
        return (n / 1000000).toString() + "M";
    }

    // Coins and level share one centred pill, measured from the real text widths and
    // positioned from the screen size, so it never collides or leaves the round glass.
    // Text and widths are measured only when coins or level change, not every frame.
    var _tbCoins = -1;
    var _tbLv = -1;
    var _tbC = "";
    var _tbL = "";
    var _tbCw = 0;
    var _tbLw = 0;

    function drawTopBar(dc, eng) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var f = font(0);
        if (eng.coins != _tbCoins || eng.lv != _tbLv) {
            _tbCoins = eng.coins;
            _tbLv = eng.lv;
            _tbC = compact(eng.coins);
            _tbL = "LV " + eng.lv.toString();
            _tbCw = dc.getTextWidthInPixels(_tbC, f);
            _tbLw = dc.getTextWidthInPixels(_tbL, f);
        }
        var coinStr = _tbC;
        var lvStr = _tbL;
        var cw = _tbCw;
        var lw = _tbLw;
        var gap = 8;                      // icon->text and text->divider spacing
        var inner = 14 + 5 + cw + gap * 2 + 2 + lw;
        var pillW = inner + 24;
        var pillH = 26;
        var top = (h * 0.075).toNumber();

        // keep inside the circle: chord half-width at the pill's top edge
        var r = w / 2;
        var dy = r - top;
        var half = Math.sqrt((r * r - dy * dy).toFloat()).toNumber() - 6;
        if (pillW / 2 > half) {
            top += (pillW / 2 - half) / 2 + 4;
        }

        var x0 = cx - pillW / 2;
        var mid = top + pillH / 2 - 1;
        dc.setColor(PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x0, top, pillW, pillH, 10);
        // an active event tints the pill border in its color
        var evOn = eng.events != null && eng.events.size() > 0;
        dc.setColor(evOn ? EventSystem.UI[eng.events[0][0]] : BORDER, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(evOn ? 2 : 1);
        dc.drawRoundedRectangle(x0, top, pillW, pillH, 10);
        dc.setPenWidth(1);

        var x = x0 + 12;
        icon(dc, SpriteData.ICON_COIN, x, mid - 7, 2);   // 16px icon (8x8 at 2x)
        x += 14 + 5;
        dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, mid, f, coinStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        x += cw + gap;
        PixelKit.rect(dc, BORDER, x, top + 6, 2, pillH - 12);
        x += 2 + gap;
        dc.setColor(0x7FE7FF, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, mid, f, lvStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        // XP progress: a 2px line just under the pill, as wide as the pill
        var need = ProgressionSystem.need(eng.lv);
        var pct = eng.lv >= ProgressionSystem.MAX_LV ? 100 : eng.xp * 100 / need;
        bar(dc, x0 + 12, top + pillH + 3, pillW - 24, 2, pct, 0x7FE7FF);

        // tank condition: two short bars centred under the XP line
        var by = top + pillH + 12;
        var sat = eng.avgSat();
        PixelKit.rect(dc, ItemDatabase.FOOD_COLOR[0], cx - 46, by - 1, 4, 4);
        bar(dc, cx - 39, by, 32, 3, sat, levelColor(sat));
        PixelKit.rect(dc, 0x9FE3FF, cx + 7, by - 1, 4, 4);
        bar(dc, cx + 14, by, 32, 3, eng.clean, levelColor(eng.clean));
    }

    // Short messages sit on one line; longer ones wrap onto a second line instead of
    // running past the panel.
    var _toastSrc = null;
    var _toastLines = null;
    var _toastW = 0;

    function drawToast(dc, s, col) {
        var f = font(0);
        if (_toastSrc == null || !_toastSrc.equals(s)) {
            _toastSrc = s;
            _toastLines = UIKit.wrap(dc, s, f, 250, 2);
            _toastW = 0;
            for (var i = 0; i < _toastLines.size(); i++) {
                var lw = dc.getTextWidthInPixels(_toastLines[i], f);
                if (lw > _toastW) { _toastW = lw; }
            }
        }
        var ls = _toastLines;
        var tw = _toastW;
        var w = tw + 28;
        var h = dc.getFontHeight(f) * ls.size() + 10;
        var cx = dc.getWidth() / 2;
        var x0 = cx - w / 2;
        dc.setColor(PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x0, 86, w, h, 12);
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawRoundedRectangle(x0, 86, w, h, 12);
        UIKit.lines(dc, cx, 91, f, ls, col);
    }

    function drawInfo(dc, f) {
        var rar = FishDatabase.RARITY[f.sp];
        var cx = dc.getWidth() / 2;
        var x0 = cx - 100;
        dc.setColor(PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x0, 80, 200, 72, 14);
        dc.setColor(FishDatabase.RARITY_COLOR[rar], Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(x0, 80, 200, 72, 14);
        text(dc, cx, 97, font(0), UIKit.fit(dc, f.name() + (f.syn ? " +" : ""), font(0), 180), FishDatabase.RARITY_COLOR[rar]);
        text(dc, cx, 118, font(0), UIKit.fit(dc, "LV " + f.level().toString() + " " + f.stageName() + " - " + FishDatabase.PERS_NAME[f.personality()], font(0), 180), DIM);
        bar(dc, cx - 80, 138, 50, 5, f.sat, 0xFF9F43);
        bar(dc, cx - 25, 138, 50, 5, f.hap, 0xFF5A7A);
        bar(dc, cx + 30, 138, 50, 5, f.hp, 0x5EE36A);
    }

    // `idx` = style or theme shown, `pos`/`n` = its place among the options offered.
    function drawPicker(dc, eng, mode, idx, pos, n, onboarding) {
        var isStyle = mode == Modes.STYLE;
        var name = isStyle ? CustomizationManager.STYLE_NAME[idx] : ThemeDatabase.NAME[idx];
        var desc = isStyle ? CustomizationManager.STYLE_DESC[idx] : ThemeDatabase.DESC[idx];
        var accent = ThemeDatabase.PAL[eng.theme][9];
        var w = dc.getWidth();
        var cx = w / 2;
        var compact = Scale.s < 0.99;
        var panelY = compact ? 196 : 250;
        var panelH = compact ? 122 : 140;
        var stepY = compact ? 216 : 272;
        var nameY = compact ? 244 : 302;
        var descY = compact ? 272 : 330;
        var dotsY = compact ? 288 : 352;
        var tapY = compact ? 300 : 374;

        if (onboarding) {
            var titleW = compact ? 140 : 170;
            var titleY = compact ? 20 : 26;
            var titleH = compact ? 46 : 56;
            dc.setColor(PANEL, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(cx - titleW / 2, titleY, titleW, titleH, 14);
            text(dc, cx, titleY + (compact ? 14 : 18), font(2), "FISH TANK", accent);
            text(dc, cx, titleY + (compact ? 34 : 42), font(0), "Pocket Aquarium", DIM);
        }

        PixelKit.rect(dc, 0x060B1A, 0, panelY, w, panelH);
        PixelKit.rect(dc, accent, 0, panelY, w, 2);
        var step = isStyle ? "ART STYLE" : "AQUARIUM THEME";
        if (onboarding) { step = (isStyle ? "1/2  " : "2/2  ") + step; }
        text(dc, cx, stepY, font(0), step, accent);
        var nf = UIKit.bestFit(dc, name, [font(2), font(1), font(0)], 236, 1);
        text(dc, cx, nameY, nf[0], nf[1][0], 0xFFFFFF);
        text(dc, cx, descY, font(0), UIKit.fit(dc, desc, font(0), 280), DIM);
        text(dc, 46, nameY, font(2), "<", accent);
        text(dc, w - 46, nameY, font(2), ">", accent);
        var dx = cx - (n - 1) * 8;
        for (var i = 0; i < n; i++) {
            PixelKit.rect(dc, i == pos ? accent : BORDER, dx + i * 16 - 3, dotsY, 6, 6);
        }
        text(dc, cx, tapY, font(0), "TAP TO SELECT", DIM);
    }

    // ---- reward / info cards ----------------------------------------------------------
    // Card size follows its content. Text never runs off the card: the headline shrinks to
    // the small font or wraps onto a second line, detail lines wrap, and the card grows (up
    // to what fits inside the round glass at its width).
    const CARD_W = 260;
    const CARD_TEXT_W = 226;
    const CARD_MAX_H = 280;

    function drawCard(dc, eng) {
        if (eng.cards.size() == 0) { return; }
        var c = eng.cards[0];
        var col = c[:c];
        var cx = dc.getWidth() / 2;
        var f0 = font(0);

        // ---- measure (once per card, kept in the card) ----
        var m = c.get(:m);
        if (m == null) {
            m = measureCard(dc, c);
            c.put(:m, m);
        }
        var title = m[0];
        var big = m[1];
        var details = m[2];
        var iconH = m[3];
        var ch = m[4];
        var x0 = cx - CARD_W / 2;
        var y0 = dc.getHeight() / 2 + 4 - ch / 2;

        // ---- draw ----
        dc.setColor(PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x0, y0, CARD_W, ch, 18);
        dc.setPenWidth(2);
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(x0, y0, CARD_W, ch, 18);
        dc.setPenWidth(1);
        drawCardBody(dc, eng, c, cx, y0, title, big, details, iconH, col, f0);
    }

    // [title, [bigFont, bigLines], detailLines, iconH, cardHeight]
    function measureCard(dc, c) {
        var f0 = font(0);
        var lh0 = dc.getFontHeight(f0);
        var title = UIKit.fit(dc, c[:t], f0, CARD_TEXT_W);
        var big = UIKit.bestFit(dc, c[:b], [font(1), f0], CARD_TEXT_W, 2);
        var bigH = dc.getFontHeight(big[0]) * big[1].size();
        var details = [];
        var src = c[:l];
        for (var i = 0; i < src.size(); i++) {
            var w = UIKit.wrap(dc, src[i], f0, CARD_TEXT_W, 2);
            for (var j = 0; j < w.size(); j++) { details.add(w[j]); }
        }
        // a smaller icon area makes room before any detail line is dropped
        var iconH = 56;
        var fixed = 14 + lh0 + 4 + iconH + 6 + bigH + 6 + 8 + lh0 + 12;
        if (fixed + details.size() * lh0 > CARD_MAX_H) {
            iconH = 38;
            fixed -= 18;
        }
        while (details.size() > 0 && fixed + details.size() * lh0 > CARD_MAX_H) {
            details = details.slice(0, details.size() - 1);
        }
        return [title, big, details, iconH, fixed + details.size() * lh0];
    }

    function drawCardBody(dc, eng, c, cx, y0, title, big, details, iconH, col, f0) {
        var y = UIKit.lines(dc, cx, y0 + 14, f0, [title], col) + 4;

        var bob = (Math.sin(eng.t * 3) * 3).toNumber();
        var kind = c[:i];
        var iy = y + iconH / 2 + bob;
        var big2 = iconH >= 56;
        if (kind == RewardSystem.IC_FISH) {
            // Building a full species sprite can trip the watchdog on small MIP watches.
            if (Scale.mip) { IconKit.draw(dc, IconKit.GRID, SpriteData.ICON_FISH, cx, iy, big2 ? 3 : 2); }
            else { IconKit.draw(dc, IconKit.FISH, c[:a], cx, iy, big2 ? 3 : 2); }
        } else if (kind == RewardSystem.IC_EGG) {
            IconKit.draw(dc, IconKit.EGG, c[:a], cx, iy, big2 ? 5 : 4);
        } else if (kind == RewardSystem.IC_DECOR) {
            IconKit.draw(dc, IconKit.DECOR, c[:a], cx, iy, big2 ? 4 : 3);
        } else {
            IconKit.draw(dc, IconKit.GRID, c[:a], cx, iy, big2 ? 5 : 4);
        }
        y += iconH + 6;

        y = UIKit.lines(dc, cx, y, big[0], big[1], 0xFFFFFF) + 6;
        y = UIKit.lines(dc, cx, y, f0, details, DIM) + 8;
        var more = eng.cards.size() > 1 ? "TAP  (" + (eng.cards.size() - 1).toString() + " more)" : "TAP TO CONTINUE";
        UIKit.lines(dc, cx, y, f0, [more], col);
    }

    // ---- build mode ---------------------------------------------------------------------
    function drawBuild(dc, eng, slot) {
        var r = eng.renderer;
        var n = HabitatSystem.slotCount(eng);
        for (var i = 0; i < n; i++) {
            var x = ItemDatabase.SLOT_X[i];
            var y = r.slotBottom(eng, i);
            var sel = i == slot;
            var col = sel ? 0x7FE7FF : 0xB0BEC5;
            // pixel corner brackets around the slot
            PixelKit.rect(dc, col, x - 26, y - 56, 8, 3);
            PixelKit.rect(dc, col, x - 26, y - 56, 3, 8);
            PixelKit.rect(dc, col, x + 18, y - 56, 8, 3);
            PixelKit.rect(dc, col, x + 23, y - 56, 3, 8);
            PixelKit.rect(dc, col, x - 26, y + 1, 8, 3);
            PixelKit.rect(dc, col, x - 26, y - 6, 3, 8);
            PixelKit.rect(dc, col, x + 18, y + 1, 8, 3);
            PixelKit.rect(dc, col, x + 23, y - 6, 3, 8);
            if (eng.placed[i] < 0) {
                text(dc, x, y - 26, font(0), "+", col);
            }
        }
        var stars = HabitatSystem.rating(eng);
        var label = Scale.s < 0.99 ? "BUILD " + stars.format("%.1f") : "BUILD  " + stars.format("%.1f") + " stars";
        UIKit.titlePill(dc, label, 0xFFC93C);
        var id = eng.placed[slot];
        var name = id < 0 ? "Empty slot" : ItemDatabase.DECOR_NAME[id];
        dc.setColor(PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(105, 84, 180, 46, 12);
        dc.setColor(BORDER, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(105, 84, 180, 46, 12);
        var slotLabel = Scale.s < 0.99 ? "S" + (slot + 1).toString() + " " + name
                                       : "Slot " + (slot + 1).toString() + ": " + name;
        text(dc, 195, 98, font(0), UIKit.fit(dc, slotLabel, font(0), 166), 0xFFFFFF);
        text(dc, 195, 118, font(0), "TAP TO CHANGE", DIM);
    }

    // ---- tutorial coach ---------------------------------------------------------------
    // Short headline + a sentence that wraps. The bubble is sized to its text and sits just
    // above the dock, with the arrow on the button it talks about.
    const COACH = ["Tap FEED", "Tap CLEAN", "Go for a run", "Open the MENU"];
    const COACH2 = ["Drop food for hungry fish", "Scrub the glass for happy fish",
                    "Run: 100 m = 1 coin", "Shop, quests and games"];
    const COACH_BTN = [0, 1, -1, 2];
    const COACH_MAX_W = 250;

    function drawCoach(dc, eng) {
        var step = eng.tutorial;
        var f = font(0);
        var lh = dc.getFontHeight(f);
        var body = UIKit.wrap(dc, COACH2[step], f, COACH_MAX_W - 28, 2);
        var tw = dc.getTextWidthInPixels(COACH[step], f);
        for (var i = 0; i < body.size(); i++) {
            var lw = dc.getTextWidthInPixels(body[i], f);
            if (lw > tw) { tw = lw; }
        }
        var w = tw + 28;
        // the info-only step continues with a tap, so it says so
        if (COACH_BTN[step] < 0) { body.add("TAP TO CONTINUE"); }
        var h = 8 + lh + body.size() * (lh - 3) + 8;
        var bottom = BTN_Y - BTN_R - 6 - 18;     // leave room for the arrow above the dock
        var y0 = bottom - h;
        var cx = dc.getWidth() / 2;
        var x0 = cx - w / 2;
        dc.setColor(PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x0, y0, w, h, 14);
        dc.setPenWidth(2);
        dc.setColor(0x7FE7FF, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(x0, y0, w, h, 14);
        dc.setPenWidth(1);
        var y = UIKit.lines(dc, cx, y0 + 8, f, [COACH[step]], 0x7FE7FF);
        for (var i = 0; i < body.size(); i++) {
            var bc = (COACH_BTN[step] < 0 && i == body.size() - 1) ? 0x7FE7FF : DIM;
            text(dc, cx, y + (lh - 3) / 2 + i * (lh - 3), f, body[i], bc);
        }
        var b = COACH_BTN[step];
        if (b >= 0) {
            var bx = Util.clamp(BTN_X[b], x0 + 16, x0 + w - 16);
            var bob = (Math.sin(eng.t * 6) * 3).toNumber();
            dc.setColor(0x7FE7FF, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[bx - 8, bottom + 4 + bob], [bx + 8, bottom + 4 + bob], [bx, bottom + 14 + bob]]);
        }
    }
}
