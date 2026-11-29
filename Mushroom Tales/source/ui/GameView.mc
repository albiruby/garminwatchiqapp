import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// Seven-surface Watch-First game: Forest hub, Encounter, Field Note, MycoDex,
// Gear & Decor, Biomes and Settings. Menu and specimen detail are overlays.
class GameView extends WatchUi.View {
    var eng as GameEngine;
    var _timer as Timer.Timer? = null;
    var _lastMs as Number = 0;
    var _focus as Number = 1;
    var _press as Number = -1;
    var _pressT as Float = 0.0;
    var _previewDone as Boolean = false;
    var _sceneRef as Graphics.BufferedBitmapReference? = null;
    var _sceneStage as Number = 0;
    var _sceneBuilding as Boolean = false;
    var _sceneDirty as Boolean = true;

    const MENU_TITLE = "MENU";
    const MENU_ROWS = ["BIOMES", "GEAR & DECOR", "SETTINGS"];

    function initialize(e as GameEngine) {
        View.initialize();
        eng = e;
    }

    function onShow() as Void {
        _sceneDirty = true;
        startTimer();
        if (Preview.ON && !_previewDone) {
            _previewDone = true;
            if (Preview.SCREEN == 1 || Preview.SCREEN == 10 || Preview.SCREEN == 11) {
                Nav.pushDex();
            }
            else if (Preview.SCREEN == 2 || Preview.SCREEN == 18 ||
                     Preview.SCREEN == 21) { Nav.push(new GearScreen()); }
            else if (Preview.SCREEN == 3 || Preview.SCREEN == 19) { Nav.push(new BiomesScreen()); }
            else if (Preview.SCREEN == 4 || Preview.SCREEN == 20) { Nav.push(new SettingsScreen()); }
        }
    }

    function onHide() as Void {
        if (_timer != null) { _timer.stop(); }
        _lastMs = 0;
        _sceneRef = null;
        _sceneDirty = true;
    }

    function startTimer() as Void {
        var ms = eng.lowAnim ? 500 : 250;
        if (_timer == null) { _timer = new Timer.Timer(); }
        _timer.stop();
        _timer.start(method(:onTick), ms, true);
    }

    function onTick() as Void {
        var t0 = System.getTimer();
        var dt = _lastMs > 0 ? (t0 - _lastMs) / 1000.0 : 0.25;
        _lastMs = t0;
        if (dt > 0.6) { dt = 0.6; }
        if (_pressT > 0) { _pressT -= dt; }
        eng.tick(dt);
        WatchUi.requestUpdate();
    }

    function poke() as Void { WatchUi.requestUpdate(); }

    function onUpdate(dc) as Void {
        var raw = dc;
        dc = Scale.wrap(dc);
        if (eng.mode == Modes.FOREST && Scale.on && drawCachedForest(raw, dc)) { return; }
        if (eng.mode == Modes.ONBOARD) { drawOnboard(dc); return; }
        if (eng.mode == Modes.ENCOUNTER) { drawEncounter(dc); return; }
        if (eng.mode == Modes.CARD && eng.cards.size() > 0) {
            if (Scale.on) {
                UIKit.background(dc);
            } else {
                SceneRenderer.draw(dc, eng);
            }
            UIKit.card(dc, eng.cards[0] as Dictionary);
            return;
        }
        if (eng.mode == Modes.MENU) { drawMenu(dc); return; }
        drawForest(dc);
    }

    // ---- Forest -------------------------------------------------------------
    // On MIP watches a full diorama does not fit the watchdog budget. Build the
    // static scene into a screen-sized bitmap one stage per frame, then draw the
    // cached bitmap plus the hero and HUD. This mirrors the Fish Tank approach.
    function drawCachedForest(raw, dc) as Boolean {
        if (!(Graphics has :createBufferedBitmap)) { return false; }
        if (_sceneRef == null) {
            try {
                _sceneRef = Graphics.createBufferedBitmap({:width => raw.getWidth(),
                                                          :height => raw.getHeight()});
            } catch (e) {
                return false;
            }
            _sceneDirty = true;
        }
        var bmp = (_sceneRef as Graphics.BufferedBitmapReference).get();
        if (_sceneDirty) {
            _sceneDirty = false;
            _sceneStage = 0;
            _sceneBuilding = true;
        }
        if (_sceneBuilding) {
            var bdc = Scale.wrap(bmp.getDc());
            SceneRenderer.drawLiteBackground(bdc, eng, _sceneStage);
            _sceneStage += 1;
            if (_sceneStage >= 4) { _sceneBuilding = false; }
            raw.drawBitmap(0, 0, bmp);
            WatchUi.requestUpdate();
            return true;
        }
        raw.drawBitmap(0, 0, bmp);
        SceneRenderer.drawLiteHero(dc, eng);
        drawHud(dc);
        drawDock(dc);
        if (eng.toastT > 0 && eng.toastText != null) { drawToast(dc); }
        return true;
    }

    function drawForest(dc) as Void {
        SceneRenderer.draw(dc, eng);
        if (CollectionService.dexCount(eng) == 0) {
            UIKit.panel(dc, 95, 178, 200, 34, MushroomPalette.PANEL,
                        MushroomPalette.GOLD, 8);
            UIKit.text(dc, 195, 195, UIKit.font(0), "Find a mushroom",
                       MushroomPalette.CREAM, UIKit.CENTER);
        }
        drawHud(dc);
        drawDock(dc);
        if (eng.toastT > 0 && eng.toastText != null) { drawToast(dc); }
    }

    function drawHud(dc) as Void {
        var f0 = UIKit.font(0);
        var f1 = UIKit.font(1);
        var hasTix = eng.tickets > 0;
        UIKit.panel(dc, 104, 42, 82, 28, hasTix ? MushroomPalette.GOLD : MushroomPalette.PANEL,
                    MushroomPalette.OUTLINE, 6);
        UIKit.text(dc, 145, 56, f0, "TIX " + eng.tickets.toString(),
                   hasTix ? MushroomPalette.OUTLINE : MushroomPalette.MUTED, UIKit.CENTER);
        IconFactory.draw(dc, IconFactory.COIN, 198, 56, 1,
                         MushroomPalette.GOLD, -1);
        UIKit.text(dc, 212, 56, f1,
                   UIKit.fit(dc, eng.coins.toString(), f1, 80),
                   MushroomPalette.CREAM, UIKit.LEFT);

        IconFactory.draw(dc, IconFactory.SPORE, 42, 94, 1,
                         MushroomPalette.AQUA, -1);
        UIKit.panel(dc, 56, 80, 278, 28, MushroomPalette.PANEL2,
                    MushroomPalette.OUTLINE, 6);
        var ep = eng.ep[eng.biome];
        if (ep > 600) { ep = 600; }
        var pct = ep * 100 / 600;
        if (pct > 100) { pct = 100; }
        var fillW = (274 * pct / 100).toNumber();
        if (fillW > 0) { UIKit.rect(dc, MushroomPalette.AQUA, 58, 82, fillW, 24); }
        var epText = "EP " + ep.toString() + "/600";
        var biomeText = BiomeData.short(eng.biome).toUpper();
        if (Scale.mip) {
            // A clipped two-pass label can cut the number at the fill edge on a
            // narrow bar. Use one cream label with a dark offset shadow instead.
            var epFont = f0;
            var ept = UIKit.fit(dc, epText, epFont, 160);
            var bt = UIKit.fit(dc, biomeText, f0, 130);
            UIKit.text(dc, 65, 95, epFont, ept, MushroomPalette.OUTLINE, UIKit.LEFT);
            UIKit.text(dc, 64, 94, epFont, ept, MushroomPalette.CREAM, UIKit.LEFT);
            UIKit.text(dc, 327, 95, f0, bt, MushroomPalette.OUTLINE, UIKit.RIGHT);
            UIKit.text(dc, 326, 94, f0, bt, MushroomPalette.CREAM, UIKit.RIGHT);
        } else {
            if (fillW > 0) {
                dc.setClip(58, 82, fillW, 24);
                UIKit.text(dc, 64, 94, f1, UIKit.fit(dc, epText, f1, 150),
                           MushroomPalette.OUTLINE, UIKit.LEFT);
                UIKit.text(dc, 326, 94, f0, UIKit.fit(dc, biomeText, f0, 130),
                           MushroomPalette.OUTLINE, UIKit.RIGHT);
                dc.clearClip();
            }
            if (fillW < 274) {
                dc.setClip(58 + fillW, 82, 274 - fillW, 24);
                UIKit.text(dc, 64, 94, f1, UIKit.fit(dc, epText, f1, 150),
                           MushroomPalette.CREAM, UIKit.LEFT);
                UIKit.text(dc, 326, 94, f0, UIKit.fit(dc, biomeText, f0, 130),
                           MushroomPalette.CREAM, UIKit.RIGHT);
                dc.clearClip();
            }
        }
    }

    function drawDock(dc) as Void {
        var pressed = _pressT > 0 ? _press : -1;
        var dy0 = 306 + (pressed == 0 ? 2 : 0);
        var dy1 = 302 + (pressed == 1 ? 2 : 0);
        var dy2 = 306 + (pressed == 2 ? 2 : 0);
        UIKit.button(dc, 72, dy0, 68, 36, "DEX", MushroomPalette.PANEL,
                     MushroomPalette.CREAM, MushroomPalette.GOLD, _focus == 0, true);
        UIKit.button(dc, 148, dy1, 94, 44, "FIND", MushroomPalette.CORAL,
                     MushroomPalette.OUTLINE, MushroomPalette.OUTLINE,
                     _focus == 1, eng.tickets > 0);
        UIKit.button(dc, 250, dy2, 68, 36, "MENU", MushroomPalette.PANEL,
                     MushroomPalette.CREAM, MushroomPalette.GOLD, _focus == 2, true);
    }

    function drawToast(dc) as Void {
        var f = UIKit.font(0);
        var ls = UIKit.wrap(dc, eng.toastText as String, f, 250, 2);
        var lh = dc.getFontHeight(f);
        var h = lh * ls.size() + 12;
        UIKit.shadowPanel(dc, 55, 176, 280, h, MushroomPalette.PANEL,
                          MushroomPalette.GOLD, 8);
        UIKit.rect(dc, eng.toastCol, 64, 180, 262, 3);
        UIKit.lines(dc, 195, 184, f, ls, MushroomPalette.CREAM);
    }

    // ---- Menu overlay -------------------------------------------------------
    function drawMenu(dc) as Void {
        UIKit.background(dc);
        drawHud(dc);
        UIKit.shadowPanel(dc, 60, 112, 270, 218, MushroomPalette.PANEL,
                          MushroomPalette.GOLD, 10);
        UIKit.text(dc, 195, 130, UIKit.font(1), "MENU",
                   MushroomPalette.AQUA, UIKit.CENTER);
        var icons = [IconFactory.COMPASS, IconFactory.BAG, IconFactory.GEAR];
        for (var i = 0; i < 3; i++) {
            var y = 164 + i * 42;
            if (i == eng.menuSel) {
                UIKit.panel(dc, 72, y - 17, 246, 34, MushroomPalette.CORAL,
                            MushroomPalette.OUTLINE, 6);
                IconFactory.draw(dc, icons[i], 90, y, 1,
                                 MushroomPalette.OUTLINE, MushroomPalette.CORAL);
                UIKit.text(dc, 110, y, UIKit.font(0), MENU_ROWS[i],
                           MushroomPalette.OUTLINE, UIKit.LEFT);
                UIKit.chevron(dc, 300, y, 1, MushroomPalette.OUTLINE);
            } else {
                IconFactory.draw(dc, icons[i], 90, y, 1,
                                 MushroomPalette.GOLD, -1);
                UIKit.text(dc, 110, y, UIKit.font(0), MENU_ROWS[i],
                           MushroomPalette.CREAM, UIKit.LEFT);
                UIKit.chevron(dc, 300, y, 1, MushroomPalette.GOLD);
            }
        }
        UIKit.button(dc, 150, 292, 90, 32, "CLOSE", MushroomPalette.PANEL,
                     MushroomPalette.CREAM, MushroomPalette.GOLD, false, true);
    }

    function openMenuRow(i as Number) as Void {
        eng.closeMenu();
        Util.buzz(eng, 25);
        if (i == 0) { Nav.push(new BiomesScreen()); }
        else if (i == 1) { Nav.push(new GearScreen()); }
        else { Nav.push(new SettingsScreen()); }
    }

    // ---- Onboarding ---------------------------------------------------------
    function drawOnboard(dc) as Void {
        UIKit.background(dc);
        var i = eng.onboardScreen;
        UIKit.title(dc, "MUSHROOM TALES", MushroomPalette.AQUA);
        UIKit.subtitle(dc, "STEP " + (i + 1).toString() + " OF 3", MushroomPalette.MUTED);
        UIKit.medallion(dc, 195, 152, 60, MushroomPalette.PANEL2, MushroomPalette.CREAM);
        var sp = i == 0 ? 0 : (i == 1 ? 20 : 59);
        SpriteFactory.draw(dc, sp, 195, 152, 3, 0, false);

        UIKit.panel(dc, 50, 220, 290, 104, MushroomPalette.PANEL,
                    MushroomPalette.GOLD, 10);
        UIKit.text(dc, 195, 236, UIKit.font(1),
                   UIKit.fit(dc, TextData.ONBOARD_TITLE[i], UIKit.font(1), 270),
                   MushroomPalette.CREAM, UIKit.CENTER);
        var body = UIKit.wrap(dc, TextData.ONBOARD_BODY[i], UIKit.font(0), 258, 3);
        UIKit.linesSpaced(dc, 195, 252, UIKit.font(0), body, MushroomPalette.MUTED, 18);

        UIKit.button(dc, 125, 334, 140, 30, i == 2 ? "BEGIN" : "NEXT",
                     MushroomPalette.CORAL, MushroomPalette.OUTLINE,
                     MushroomPalette.OUTLINE, true, true);
    }

    // ---- Encounter ----------------------------------------------------------
    function drawEncounter(dc) as Void {
        UIKit.background(dc);
        var rare = eng.encRare;
        var accent = rare ? MushroomPalette.VIOLET : MushroomPalette.AQUA;
        if (eng.encType == EncounterEngine.T_QUICK) {
            UIKit.title(dc, "QUICK FIND", accent);
            UIKit.subtitle(dc, "A QUIET FIND", MushroomPalette.MUTED);
            UIKit.medallion(dc, 195, 174, 60, MushroomPalette.PANEL2,
                            rare ? MushroomPalette.VIOLET : MushroomPalette.CREAM);
            SpriteFactory.draw(dc, eng.encSpecies, 195, 174, 3, 0, false);
            if (rare) {
                UIKit.rect(dc, MushroomPalette.VIOLET, 105, 122, 4, 4);
                UIKit.rect(dc, MushroomPalette.GOLD, 282, 146, 4, 4);
                UIKit.rect(dc, MushroomPalette.AQUA, 114, 218, 3, 3);
            }
            var prompt = TextData.QUICK[eng.encSpecies % TextData.QUICK.size()];
            var ls = UIKit.wrap(dc, prompt, UIKit.font(0), 270, Scale.mip ? 1 : 2);
            UIKit.lines(dc, 195, 252, UIKit.font(0), ls, MushroomPalette.CREAM);
            UIKit.button(dc, 115, 300, 160, 40, "COLLECT", MushroomPalette.CORAL,
                         MushroomPalette.OUTLINE, MushroomPalette.OUTLINE, false, true);
        } else {
            UIKit.title(dc, rare ? "RARE GLOW" : "PICK 1 OF 3", accent);
            UIKit.subtitle(dc, rare ? "A VIOLET LIGHT" : "ONE BUSH GLOWS",
                           MushroomPalette.MUTED);
            for (var i = 0; i < 3; i++) {
                drawBush(dc, i);
            }
            for (var i = 0; i < 3; i++) {
                var bx = 67 + i * 100;
                var on = i == eng.encPick;
                UIKit.button(dc, bx, 250, 56, 40, (i + 1).toString(),
                             on ? MushroomPalette.CORAL : MushroomPalette.PANEL,
                             on ? MushroomPalette.OUTLINE : MushroomPalette.CREAM,
                             MushroomPalette.GOLD, false, true);
            }
            UIKit.text(dc, 195, 306, UIKit.font(0),
                       eng.encGlowT > 0 ? "Trust the glow" : "Trust your memory",
                       MushroomPalette.MUTED, UIKit.CENTER);
        }
    }

    function drawBush(dc, i as Number) as Void {
        if (Scale.on) { drawBushLite(dc, i); return; }
        var cx = 95 + i * 100;
        BushRenderer.draw(dc, i, cx, 200,
                          i == eng.encCorrect && eng.encGlowT > 0,
                          eng.encRare);
    }

    // Three compact bushes for scaled screens. The generated bush runs are too
    // many rectangles for a 260 px watchdog when three of them are on screen.
    function drawBushLite(dc, i as Number) as Void {
        var cx = 95 + i * 100;
        var base = 200;
        var on = i == eng.encCorrect && eng.encGlowT > 0;
        var rare = eng.encRare;
        var leaf = on ? (rare ? MushroomPalette.VIOLET : MushroomPalette.GOLD)
                      : MushroomPalette.MOSS;
        var shade = MushroomPalette.shade(leaf, 0.35);
        UIKit.rect(dc, MushroomPalette.SHADOW, cx - 24, base + 1, 48, 4);
        UIKit.rect(dc, MushroomPalette.OUTLINE, cx - 24, base - 2, 48, 3);
        UIKit.rect(dc, shade, cx - 22, base - 20, 44, 8);
        UIKit.rect(dc, shade, cx - 18, base - 28, 36, 8);
        UIKit.rect(dc, leaf, cx - 16, base - 32, 32, 5);
        UIKit.rect(dc, leaf, cx - 12, base - 36, 24, 5);
        UIKit.rect(dc, MushroomPalette.tint(leaf, 0.25), cx - 10, base - 37, 12, 2);
        if (on) {
            var glow = rare ? MushroomPalette.VIOLET : MushroomPalette.GOLD;
            UIKit.rect(dc, glow, cx - 2, base - 48, 4, 6);
            UIKit.rect(dc, glow, cx - 6, base - 44, 12, 3);
            UIKit.rect(dc, MushroomPalette.LIGHT, cx - 1, base - 46, 2, 2);
        }
    }

    // ---- Input --------------------------------------------------------------
    function activate(i as Number) as Void {
        _focus = i;
        _press = i;
        _pressT = 0.16;
        Util.buzz(eng, 25);
        if (i == 0) { Nav.pushDex(); }
        else if (i == 1) { eng.openEncounter(); }
        else { eng.openMenu(); }
    }

    function heroAt(x as Number, y as Number) as Number {
        for (var slot = 0; slot < 2; slot++) {
            var sp = SceneRenderer.gardenSpecies(eng, slot);
            if (sp < 0) { continue; }
            var hx = SceneRenderer.heroX(slot);
            var base = SceneRenderer.heroBase(slot);
            var s = SceneRenderer.heroScale(slot);
            if (x >= hx - 18 * s && x <= hx + 18 * s &&
                y >= base - 31 * s - 4 && y <= base + 6) {
                return sp;
            }
        }
        return -1;
    }

    function handleTap(x as Number, y as Number) as Void {
        poke();
        if (eng.mode == Modes.ONBOARD) {
            if (y >= 328) { onboardNext(); }
            return;
        }
        if (eng.mode == Modes.CARD) {
            if (eng.confirmPending) {
                if (x < 195) { eng.confirmYes(); } else { eng.confirmNo(); }
            } else { eng.nextCard(); }
            return;
        }
        if (eng.mode == Modes.ENCOUNTER) {
            if (eng.encType == EncounterEngine.T_QUICK) {
                if (y >= 288) { eng.encounterConfirm(0); }
                return;
            }
            if (y >= 104 && y <= 218) {
                var col = (x - 45) / 100;
                if (col >= 0 && col < 3) { eng.encounterConfirm(col); }
                return;
            }
            if (y >= 244 && y <= 296) {
                var col2 = (x - 67) / 100;
                if (col2 >= 0 && col2 < 3) { eng.encounterConfirm(col2); }
                return;
            }
            return;
        }
        if (eng.mode == Modes.MENU) {
            if (y >= 146 && y <= 266) {
                var row = (y - 164 + 21) / 42;
                if (row >= 0 && row < 3) { eng.menuSel = row; openMenuRow(row); return; }
            }
            if (y >= 284 && y <= 330) { eng.closeMenu(); }
            return;
        }
        // Forest.
        if (y >= 298) {
            if (x >= 68 && x <= 144) { activate(0); return; }
            if (x >= 144 && x <= 246) { activate(1); return; }
            if (x >= 246 && x <= 326) { activate(2); return; }
        }
        var sp = heroAt(x, y);
        if (sp >= 0) { eng.inspect(sp); return; }
    }

    function handleSelect() as Void {
        poke();
        if (eng.mode == Modes.ONBOARD) { onboardNext(); }
        else if (eng.mode == Modes.CARD) {
            if (eng.confirmPending) { eng.confirmYes(); } else { eng.nextCard(); }
        }
        else if (eng.mode == Modes.ENCOUNTER) {
            if (eng.encType == EncounterEngine.T_QUICK) { eng.encounterConfirm(0); }
            else { eng.encounterConfirm(eng.encPick); }
        }
        else if (eng.mode == Modes.MENU) { openMenuRow(eng.menuSel); }
        else { activate(_focus); }
    }

    function handleStep(d as Number) as Void {
        poke();
        if (eng.mode == Modes.ENCOUNTER && eng.encType == EncounterEngine.T_PICK) {
            eng.encPick = (eng.encPick + d + 3) % 3;
        } else if (eng.mode == Modes.MENU) {
            eng.menuSel = (eng.menuSel + d + 3) % 3;
        } else if (eng.mode == Modes.FOREST) {
            _focus = (_focus + d + 3) % 3;
        }
    }

    function handleSwipe(dir as Number) as Boolean {
        poke();
        if (eng.mode == Modes.FOREST && dir == WatchUi.SWIPE_UP) { eng.openMenu(); }
        return true;
    }

    function handleMenu() as Boolean {
        poke();
        if (eng.mode == Modes.FOREST) { eng.openMenu(); }
        else if (eng.mode == Modes.MENU) { eng.closeMenu(); }
        else { Nav.toForest(); }
        return true;
    }

    function handleBack() as Boolean {
        poke();
        if (eng.mode == Modes.ONBOARD) { return false; }
        if (eng.mode == Modes.CARD) {
            if (eng.confirmPending) { eng.confirmNo(); } else { eng.nextCard(); }
            return true;
        }
        if (eng.mode == Modes.ENCOUNTER) {
            if (eng.encActive) { ExpeditionEngine.addTickets(eng, 1); }
            eng.encActive = false;
            eng.mode = Modes.FOREST;
            eng.toast("Encounter left, ticket returned", MushroomPalette.MUTED);
            return true;
        }
        if (eng.mode == Modes.MENU) { eng.closeMenu(); return true; }
        eng.save();
        return false;
    }

    function onboardNext() as Void {
        Util.buzz(eng, 20);
        if (eng.onboardScreen < 2) { eng.onboardScreen += 1; }
        else { eng.finishOnboarding(); }
        poke();
    }
}
