import Toybox.Graphics;
import Toybox.Lang;

// Night forest garden diorama. The garden owns the middle of the screen; the HUD
// and dock are drawn by GameView. All geometry is deterministic per biome.
module SceneRenderer {
    // Slot 0 is the display specimen; slot 1 is its smaller companion.
    const HERO_X = [245, 165];
    const HERO_BASE = [274, 286];
    const HERO_SCALE = [2, 2];

    function gardenSpecies(eng as GameEngine, slot as Number) as Number {
        var pool = CollectionService.poolFor(eng, eng.biome);
        var found = [] as Array<Number>;
        for (var i = 0; i < pool.size(); i++) {
            if (eng.dex[pool[i]] != 0) { found.add(pool[i]); }
        }
        if (slot < 0 || slot >= found.size()) { return -1; }
        return found[slot];
    }

    function heroX(slot as Number) as Number { return HERO_X[slot]; }
    function heroBase(slot as Number) as Number { return HERO_BASE[slot]; }
    function heroScale(slot as Number) as Number { return HERO_SCALE[slot]; }

    function absN(v as Number) as Number { return v < 0 ? -v : v; }

    function grass(dc, x as Number, baseY as Number, h as Number,
                   col as Number) as Void {
        UIKit.rect(dc, col, x, baseY - h, 2, h);
        UIKit.rect(dc, col, x + 4, baseY - h + 2, 2, h - 2);
        UIKit.rect(dc, col, x + 7, baseY - h + 4, 2, h - 4);
    }

    function tuft(dc, x as Number, y as Number, col as Number) as Void {
        UIKit.rect(dc, col, x, y - 8, 2, 8);
        UIKit.rect(dc, col, x + 3, y - 6, 2, 6);
        UIKit.rect(dc, col, x - 3, y - 5, 2, 5);
        UIKit.rect(dc, col, x + 6, y - 3, 2, 3);
    }

    function clover(dc, x as Number, y as Number, col as Number) as Void {
        UIKit.rect(dc, col, x, y - 5, 2, 5);
        UIKit.rect(dc, col, x - 3, y - 8, 4, 3);
        UIKit.rect(dc, col, x + 2, y - 8, 4, 3);
        UIKit.rect(dc, col, x - 1, y - 11, 4, 3);
    }

    function flower(dc, x as Number, y as Number, stem as Number,
                    petal as Number) as Void {
        UIKit.rect(dc, stem, x, y - 7, 2, 7);
        UIKit.rect(dc, petal, x - 3, y - 11, 8, 4);
        UIKit.rect(dc, MushroomPalette.GOLD, x, y - 10, 2, 2);
    }

    function tinyMushroom(dc, x as Number, y as Number,
                          cap as Number) as Void {
        UIKit.rect(dc, MushroomPalette.CREAM, x, y - 5, 2, 5);
        UIKit.rect(dc, MushroomPalette.OUTLINE, x - 1, y - 6, 4, 2);
        UIKit.rect(dc, cap, x - 4, y - 9, 10, 3);
        UIKit.rect(dc, MushroomPalette.tint(cap, 0.3), x - 2, y - 9, 4, 1);
    }

    function pebble(dc, x as Number, y as Number) as Void {
        UIKit.rect(dc, MushroomPalette.OUTLINE, x, y - 2, 7, 3);
        UIKit.rect(dc, MushroomPalette.STONE, x + 1, y - 3, 5, 2);
    }

    function pond(dc, x as Number, y as Number) as Void {
        UIKit.pixelEllipse(dc, x, y, 46, 17, MushroomPalette.OUTLINE);
        UIKit.pixelEllipse(dc, x, y - 1, 42, 13, MushroomPalette.WATER);
        UIKit.rect(dc, MushroomPalette.tint(MushroomPalette.WATER, 0.45),
                   x - 13, y - 5, 12, 2);
        UIKit.rect(dc, MushroomPalette.tint(MushroomPalette.WATER, 0.55),
                   x + 4, y, 6, 1);
        grass(dc, x - 25, y - 3, 9, MushroomPalette.shade(MushroomPalette.WATER, 0.45));
        grass(dc, x + 21, y - 2, 7, MushroomPalette.shade(MushroomPalette.WATER, 0.35));
    }

    function bush(dc, x as Number, baseY as Number, w as Number,
                  foliage as Number, ground as Number) as Void {
        UIKit.pixelEllipse(dc, x, baseY + 1, w / 2 + 3, 4,
                           MushroomPalette.shade(ground, 0.32));
        var step = 4;
        var h = 22;
        for (var r = 0; r < h; r += step) {
            var inset = r / step * 2;
            UIKit.rect(dc, foliage, x - w / 2 + inset, baseY - h + r,
                       w - inset * 2, step);
        }
        UIKit.rect(dc, MushroomPalette.tint(foliage, 0.12),
                   x - w / 2 + 6, baseY - h, w / 3, 3);
        UIKit.rect(dc, MushroomPalette.shade(foliage, 0.18),
                   x + w / 4, baseY - 8, 4, 3);
    }

    function stumpLamp(dc, x as Number, baseY as Number,
                       foliage as Number) as Void {
        UIKit.pixelEllipse(dc, x, baseY + 3, 28, 7, MushroomPalette.SHADOW);
        // Stump.
        UIKit.rect(dc, MushroomPalette.BARK, x - 20, baseY - 26, 40, 26);
        UIKit.rect(dc, MushroomPalette.shade(MushroomPalette.BARK, 0.3),
                   x - 20, baseY - 8, 40, 8);
        UIKit.pixelEllipse(dc, x, baseY - 26, 20, 6,
                           MushroomPalette.tint(MushroomPalette.BARK, 0.12));
        UIKit.rect(dc, foliage, x - 18, baseY - 28, 13, 4);
        UIKit.rect(dc, MushroomPalette.tint(foliage, 0.15), x + 3, baseY - 29, 12, 4);
        // Warm lantern.
        UIKit.pixelEllipse(dc, x, baseY - 44, 20, 12,
                           MushroomPalette.shade(MushroomPalette.GOLD, 0.3));
        UIKit.rect(dc, MushroomPalette.OUTLINE, x - 9, baseY - 62, 18, 28);
        UIKit.rect(dc, MushroomPalette.STONE, x - 8, baseY - 61, 16, 26);
        UIKit.rect(dc, MushroomPalette.GOLD, x - 5, baseY - 57, 10, 16);
        UIKit.rect(dc, MushroomPalette.LIGHT, x - 3, baseY - 55, 4, 6);
        UIKit.rect(dc, MushroomPalette.OUTLINE, x - 11, baseY - 65, 22, 5);
        UIKit.rect(dc, MushroomPalette.STONE, x - 9, baseY - 64, 18, 3);
        UIKit.rect(dc, MushroomPalette.STONE, x - 2, baseY - 69, 4, 4);
        UIKit.rect(dc, MushroomPalette.tint(MushroomPalette.STONE, 0.2),
                   x - 13, baseY - 55, 3, 3);
    }

    function stoneArch(dc, x as Number, baseY as Number,
                       pathCol as Number, foliage as Number) as Void {
        // Two stone legs and a heavy lintel.
        UIKit.rect(dc, MushroomPalette.OUTLINE, x - 29, baseY - 62, 12, 62);
        UIKit.rect(dc, MushroomPalette.STONE, x - 28, baseY - 61, 10, 61);
        UIKit.rect(dc, MushroomPalette.OUTLINE, x + 17, baseY - 62, 12, 62);
        UIKit.rect(dc, MushroomPalette.STONE, x + 18, baseY - 61, 10, 61);
        UIKit.rect(dc, MushroomPalette.OUTLINE, x - 19, baseY - 61, 38, 61);
        UIKit.rect(dc, MushroomPalette.PANEL, x - 17, baseY - 59, 34, 59);
        UIKit.rect(dc, pathCol, x - 5, baseY - 59, 10, 59);
        UIKit.rect(dc, MushroomPalette.OUTLINE, x - 33, baseY - 78, 66, 17);
        UIKit.rect(dc, MushroomPalette.STONE, x - 31, baseY - 76, 62, 13);
        UIKit.rect(dc, MushroomPalette.tint(MushroomPalette.STONE, 0.22),
                   x - 27, baseY - 76, 25, 3);
        UIKit.rect(dc, foliage, x - 25, baseY - 79, 15, 3);
        UIKit.rect(dc, MushroomPalette.tint(foliage, 0.15), x + 4, baseY - 80, 13, 3);
        UIKit.rect(dc, MushroomPalette.tint(MushroomPalette.STONE, 0.2),
                   x - 26, baseY - 45, 3, 4);
        UIKit.rect(dc, MushroomPalette.tint(MushroomPalette.STONE, 0.2),
                   x + 23, baseY - 32, 3, 4);
        UIKit.rect(dc, MushroomPalette.MOSS_D, x + 22, baseY - 58, 3, 9);
    }

    // Reduced Night Forest for 218-280 px MIP watches. The static part is built in
    // four stages, one per frame, and cached by GameView; the hero and the tiny
    // animated spores are drawn on top every frame.
    function drawLite(dc, eng as GameEngine) as Void {
        drawLiteBackground(dc, eng, 0);
        drawLiteBackground(dc, eng, 1);
        drawLiteBackground(dc, eng, 2);
        drawLiteBackground(dc, eng, 3);
        drawLiteHero(dc, eng);
    }

    function drawLiteBackground(dc, eng as GameEngine, stage as Number) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var b = eng.biome;
        var ground = BiomeData.ground(b);
        var foliage = BiomeData.foliage(b);
        var glow = BiomeData.glow(b);
        var night = eng.nightMode || TimeUtil.isNight();
        var sky = BiomeData.sky(b);
        if (night) {
            sky = MushroomPalette.lerpColor(sky, MushroomPalette.NIGHT, 0.55);
            ground = MushroomPalette.lerpColor(ground, MushroomPalette.NIGHT, 0.42);
            foliage = MushroomPalette.lerpColor(foliage, MushroomPalette.NIGHT, 0.32);
        }
        var dark = MushroomPalette.shade(ground, 0.32);
        var light = MushroomPalette.tint(ground, 0.22);
        var pathCol = MushroomPalette.lerpColor(ground, MushroomPalette.CREAM, 0.30);

        if (stage == 0) {
            UIKit.rect(dc, sky, 0, 0, w, h);
            var rng = new Rng(b * 19 + 5);
            for (var i = 0; i < 2; i++) {
                var sx = 18 + rng.next(354);
                var sy = 110 + rng.next(170);
                if (sx > 40 && sx < 350 && sy > 116 && sy < 292) { continue; }
                UIKit.rect(dc, i == 0 ? MushroomPalette.GOLD : glow, sx, sy, 2, 2);
            }
            UIKit.shape(dc, 44, 118, 302, 174, ground, 3);
            UIKit.shape(dc, 50, 120, 290, 4, light, 0);
            UIKit.shape(dc, 44, 254, 302, 38, MushroomPalette.shade(ground, 0.2), 3);
            UIKit.pixelEllipse(dc, 110, 150, 45, 14, MushroomPalette.tint(ground, 0.13));
            UIKit.pixelEllipse(dc, 270, 250, 50, 14, MushroomPalette.shade(ground, 0.11));
            UIKit.shape(dc, 178, 238, 36, 58, MushroomPalette.shade(ground, 0.22), 3);
            UIKit.shape(dc, 242, 214, 60, 28, MushroomPalette.shade(ground, 0.22), 3);
            UIKit.shape(dc, 176, 236, 36, 58, pathCol, 3);
            UIKit.shape(dc, 240, 212, 60, 28, pathCol, 3);
            return;
        }
        if (stage == 1) {
            UIKit.pixelEllipse(dc, 112, 271, 44, 16, MushroomPalette.OUTLINE);
            UIKit.pixelEllipse(dc, 112, 270, 40, 12, MushroomPalette.WATER);
            bush(dc, 66, 142, 38, foliage, ground);
            bush(dc, 292, 140, 44, foliage, ground);
            stumpLamp(dc, 76, 248, foliage);
            if (!Scale.mip) {
                bush(dc, 188, 260, 48, foliage, ground);
                stoneArch(dc, 306, 238, pathCol, foliage);
            }
            return;
        }
        if (stage == 2) {
            tuft(dc, 92, 286, dark);
            tuft(dc, 136, 291, dark);
            tuft(dc, 200, 292, light);
            tuft(dc, 300, 292, dark);
            flower(dc, 88, 272, dark, MushroomPalette.CORAL);
            flower(dc, 276, 276, dark, MushroomPalette.VIOLET);
            tinyMushroom(dc, 184, 286, MushroomPalette.GOLD);
            if (!Scale.mip) {
                tuft(dc, 72, 290, dark);
                tuft(dc, 222, 286, light);
                flower(dc, 170, 280, dark, MushroomPalette.GOLD);
                tinyMushroom(dc, 292, 276, MushroomPalette.AQUA);
            }
            return;
        }
        var placed = 0;
        for (var i = 0; i < ItemData.DECOR_COUNT && placed < 4; i++) {
            if (eng.decor[i] != 1) { continue; }
            DecorRenderer.draw(dc, i, ItemData.DECOR_X[i], ItemData.DECOR_Y[i]);
            placed += 1;
        }
    }

    function drawLiteHero(dc, eng as GameEngine) as Void {
        var b = eng.biome;
        var ground = BiomeData.ground(b);
        var glow = BiomeData.glow(b);
        var night = eng.nightMode || TimeUtil.isNight();
        if (night) {
            ground = MushroomPalette.lerpColor(ground, MushroomPalette.NIGHT, 0.42);
        }
        var dark = MushroomPalette.shade(ground, 0.32);
        var light = MushroomPalette.tint(ground, 0.22);
        var sp = gardenSpecies(eng, 0);
        if (sp >= 0) {
            UIKit.pixelEllipse(dc, HERO_X[0], HERO_BASE[0] + 1, 34, 8,
                               MushroomPalette.shade(ground, 0.34));
            SpriteFactory.drawBase(dc, sp, HERO_X[0], HERO_BASE[0], 2,
                                   CollectionService.variantCode(eng, sp), false);
        } else {
            tinyMushroom(dc, 232, 270, MushroomPalette.CORAL);
            tinyMushroom(dc, 248, 276, MushroomPalette.GOLD);
        }
        UIKit.rect(dc, dark, 206, 286, 2, 8);
        UIKit.rect(dc, light, 158, 291, 2, 5);
        var rng = new Rng(b * 19 + 5);
        var phase = (eng.t * 8).toNumber() % 120;
        for (var k = 0; k < 2; k++) {
            var sx2 = 54 + rng.next(280);
            var sy2 = 140 + ((rng.next(120) + phase) % 120);
            UIKit.rect(dc, k == 0 ? glow : MushroomPalette.LIGHT, sx2, sy2, 2, 2);
        }
    }

    function draw(dc, eng as GameEngine) as Void {
        // MIP watches under 300 px get a reduced scene. The full diorama is too
        // many draw calls for their watchdog budget once it is scaled; the forest
        // still keeps its island, path, pond, two bushes, lamp, decorations and
        // the main specimen.
        if (Scale.on) { drawLite(dc, eng); return; }
        var w = dc.getWidth();
        var h = dc.getHeight();
        var b = eng.biome;
        var ground = BiomeData.ground(b);
        var foliage = BiomeData.foliage(b);
        var glow = BiomeData.glow(b);
        var night = eng.nightMode || TimeUtil.isNight();
        var sky = BiomeData.sky(b);
        if (night) {
            sky = MushroomPalette.lerpColor(sky, MushroomPalette.NIGHT, 0.55);
            ground = MushroomPalette.lerpColor(ground, MushroomPalette.NIGHT, 0.42);
            foliage = MushroomPalette.lerpColor(foliage, MushroomPalette.NIGHT, 0.32);
        }
        var dark = MushroomPalette.shade(ground, 0.32);
        var light = MushroomPalette.tint(ground, 0.22);
        var pathCol = MushroomPalette.lerpColor(ground, MushroomPalette.CREAM, 0.55);
        UIKit.rect(dc, sky, 0, 0, w, h);

        // A few fireflies/stars in the dark margin, never over the HUD or dock.
        var rng = new Rng(b * 19 + 5);
        var fireflies = 7 + (eng.blessT > 0 ? 6 : 0);
        for (var i = 0; i < fireflies; i++) {
            var sx = 18 + rng.next(354);
            var sy = 110 + rng.next(170);
            if (sx > 40 && sx < 350 && sy > 116 && sy < 292) { continue; }
            UIKit.rect(dc, i % 3 == 0 ? MushroomPalette.GOLD : glow, sx, sy, 2, 2);
        }

        // Island shadow, ground, sunlit rim and soil lip.
        UIKit.shape(dc, 48, 126, 302, 174, MushroomPalette.SHADOW, 3);
        UIKit.shape(dc, 44, 118, 302, 174, ground, 3);
        UIKit.shape(dc, 50, 120, 290, 4, light, 0);
        UIKit.shape(dc, 44, 254, 302, 38, MushroomPalette.shade(ground, 0.2), 3);
        UIKit.frame(dc, 44, 118, 302, 174, MushroomPalette.OUTLINE, 3, 3);

        // Soft moss patches, kept away from the rim.
        UIKit.pixelEllipse(dc, 96, 150, 48, 16, MushroomPalette.tint(ground, 0.13));
        UIKit.pixelEllipse(dc, 268, 146, 50, 14, MushroomPalette.tint(ground, 0.13));
        UIKit.pixelEllipse(dc, 215, 274, 66, 17, MushroomPalette.shade(ground, 0.11));
        UIKit.pixelEllipse(dc, 122, 228, 34, 12, MushroomPalette.shade(ground, 0.11));
        UIKit.pixelEllipse(dc, 280, 244, 44, 14, MushroomPalette.shade(ground, 0.11));
        UIKit.pixelEllipse(dc, 150, 196, 38, 12, MushroomPalette.shade(ground, 0.11));

        // Winding path to the arch, with a soft shadow so it reads on bright moss.
        UIKit.shape(dc, 176, 239, 38, 58, MushroomPalette.shade(ground, 0.22), 3);
        UIKit.shape(dc, 198, 223, 56, 34, MushroomPalette.shade(ground, 0.22), 3);
        UIKit.shape(dc, 242, 213, 60, 28, MushroomPalette.shade(ground, 0.22), 3);
        UIKit.shape(dc, 286, 223, 32, 26, MushroomPalette.shade(ground, 0.22), 3);
        UIKit.shape(dc, 176, 236, 36, 58, pathCol, 3);
        UIKit.shape(dc, 198, 220, 54, 32, pathCol, 3);
        UIKit.shape(dc, 242, 210, 58, 26, pathCol, 3);
        UIKit.shape(dc, 286, 220, 30, 24, pathCol, 3);
        UIKit.rect(dc, MushroomPalette.shade(pathCol, 0.18), 188, 250, 9, 2);
        UIKit.rect(dc, MushroomPalette.shade(pathCol, 0.18), 202, 268, 12, 2);
        UIKit.rect(dc, MushroomPalette.shade(pathCol, 0.18), 216, 236, 10, 2);
        UIKit.rect(dc, MushroomPalette.shade(pathCol, 0.18), 258, 222, 12, 2);
        pebble(dc, 214, 282);
        pebble(dc, 246, 258);
        pebble(dc, 280, 238);

        // Base garden set pieces.
        pond(dc, 112, 271);
        bush(dc, 66, 142, 38, foliage, ground);
        bush(dc, 292, 140, 44, foliage, ground);
        bush(dc, 188, 260, 48, foliage, ground);
        bush(dc, 300, 270, 38, foliage, ground);
        stumpLamp(dc, 76, 248, foliage);
        stoneArch(dc, 306, 238, pathCol, foliage);

        // Ground cover: deterministic, small, and clear of the hero feet.
        var tufts = [[58, 280], [72, 290], [92, 286], [136, 291], [164, 284],
                     [200, 292], [222, 286], [262, 290], [292, 284], [330, 288],
                     [338, 270], [60, 256], [128, 246], [220, 252], [276, 258],
                     [300, 248]];
        for (var i = 0; i < tufts.size(); i++) {
            tuft(dc, tufts[i][0], tufts[i][1], i % 2 == 0 ? dark : light);
        }
        clover(dc, 148, 272, dark);
        clover(dc, 250, 282, foliage);
        clover(dc, 326, 250, dark);
        flower(dc, 88, 272, dark, MushroomPalette.CORAL);
        flower(dc, 170, 280, dark, MushroomPalette.GOLD);
        flower(dc, 276, 276, dark, MushroomPalette.VIOLET);
        flower(dc, 336, 260, dark, MushroomPalette.AQUA);
        flower(dc, 204, 270, dark, MushroomPalette.GOLD);
        pebble(dc, 116, 290);
        pebble(dc, 300, 292);
        pebble(dc, 68, 268);
        tinyMushroom(dc, 132, 284, MushroomPalette.CORAL);
        tinyMushroom(dc, 184, 286, MushroomPalette.GOLD);
        tinyMushroom(dc, 292, 276, MushroomPalette.AQUA);
        tinyMushroom(dc, 214, 288, MushroomPalette.CORAL);

        // Owned decorations, auto-placed. Small deterministic shifts keep the
        // two hero mushrooms readable even when all twenty pieces are owned.
        var placedX = [] as Array<Number>;
        var placedY = [] as Array<Number>;
        for (var i = 0; i < ItemData.DECOR_COUNT; i++) {
            if (eng.decor[i] != 1) { continue; }
            var dx = ItemData.DECOR_X[i];
            var dy = ItemData.DECOR_Y[i];
            for (var pass = 0; pass < 5; pass++) {
                var moved = false;
                for (var hi = 0; hi < 2; hi++) {
                    if (absN(dx - HERO_X[hi]) < 38 &&
                        absN(dy - HERO_BASE[hi]) < 30) {
                        dx += dx < HERO_X[hi] ? -14 : 14;
                        dy += dy < HERO_BASE[hi] ? -10 : 10;
                        moved = true;
                    }
                }
                for (var p = 0; p < placedX.size(); p++) {
                    if (absN(dx - placedX[p]) < 24 &&
                        absN(dy - placedY[p]) < 20) {
                        dx += 12;
                        dy += 6;
                        moved = true;
                    }
                }
                if (!moved) { break; }
            }
            if (dx < 54) { dx = 54; }
            if (dx > 336) { dx = 336; }
            if (dy < 132) { dy = 132; }
            if (dy > 288) { dy = 288; }
            DecorRenderer.draw(dc, i, dx, dy);
            placedX.add(dx);
            placedY.add(dy);
        }

        // Discovered mushrooms from the active biome. Slot 0 is large, slot 1 small.
        var shown = 0;
        for (var slot = 0; slot < 2; slot++) {
            var sp = gardenSpecies(eng, slot);
            if (sp < 0) { continue; }
            var x = HERO_X[slot];
            var base = HERO_BASE[slot];
            var s = HERO_SCALE[slot];
            UIKit.pixelEllipse(dc, x, base + 1, 17 * s, 4 * s,
                               MushroomPalette.shade(ground, 0.34));
            SpriteFactory.drawBase(dc, sp, x, base, s,
                                   CollectionService.variantCode(eng, sp), false);
            shown += 1;
        }
        if (shown == 0) {
            tinyMushroom(dc, 232, 270, MushroomPalette.CORAL);
            tinyMushroom(dc, 248, 276, MushroomPalette.GOLD);
            tinyMushroom(dc, 216, 282, MushroomPalette.AQUA);
        }

        // Foreground blades, in front of the mushroom bases.
        UIKit.rect(dc, dark, 206, 286, 2, 8);
        UIKit.rect(dc, dark, 213, 290, 2, 5);
        UIKit.rect(dc, dark, 302, 290, 2, 6);
        UIKit.rect(dc, light, 158, 291, 2, 5);

        // Slow spores.
        var phase = (eng.t * 8).toNumber() % 120;
        for (var k = 0; k < 6; k++) {
            var sx2 = 54 + rng.next(280);
            var sy2 = 140 + ((rng.next(120) + phase) % 120);
            UIKit.rect(dc, k % 2 == 0 ? glow : MushroomPalette.LIGHT, sx2, sy2, 2, 2);
        }
    }
}
