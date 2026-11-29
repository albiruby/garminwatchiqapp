import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// MycoDex: six large tiles per page, two pages per biome. VIEW opens a cream
// specimen overlay without adding another navigation page.
class DexView extends WatchUi.View {
    var _biome as Number = 0;
    var _page as Number = 0;
    var _sel as Number = 0;
    var _sp as Array<Number> = [] as Array<Number>;
    var _vis as Array<Boolean> = [] as Array<Boolean>;
    var _detail as Boolean = false;
    var _note as String or Null = null;
    var _cacheRef as Graphics.BufferedBitmapReference? = null;
    var _cacheDirty as Boolean = true;
    var _cacheStage as Number = 0;
    var _cacheBuilding as Boolean = false;

    function initialize() {
        View.initialize();
        _biome = (Globals.engine as GameEngine).biome;
        refresh();
        if (Preview.ON && Preview.SCREEN == 10) { _sel = 0; _detail = true; }
        if (Preview.ON && Preview.SCREEN == 11) { _page = 1; _sel = 0; }
    }

    function refresh() as Void {
        var e = Globals.engine as GameEngine;
        _sp = SpeciesData.pool(_biome, false);
        var pool = CollectionService.poolFor(e, _biome);
        _vis = [] as Array<Boolean>;
        for (var i = 0; i < _sp.size(); i++) {
            var seen = false;
            for (var j = 0; j < pool.size(); j++) {
                if (pool[j] == _sp[i]) { seen = true; break; }
            }
            _vis.add(seen);
        }
        if (_sel < 0) { _sel = 0; }
        if (_sel > 5) { _sel = 5; }
        if (_page < 0) { _page = 0; }
        if (_page > 1) { _page = 1; }
        _cacheDirty = true;
    }

    function onShow() as Void {
        refresh();
        WatchUi.requestUpdate();
    }

    function onHide() as Void {
        _cacheRef = null;
        _cacheDirty = true;
    }

    function foundCount() as Number {
        var e = Globals.engine as GameEngine;
        var n = 0;
        for (var i = 0; i < _sp.size(); i++) {
            if (_vis[i] && e.dex[_sp[i]] != 0) { n += 1; }
        }
        return n;
    }

    function pageStart() as Number { return _page * 6; }

    function selectedSpecies() as Number {
        return _sp[pageStart() + _sel];
    }

    function tileRect(i as Number) as Array<Number> {
        var col = i % 3;
        var row = i / 3;
        return [70 + col * 86, 102 + row * 80, 78, 72];
    }

    function note(s as String) as Void {
        _note = s;
        WatchUi.requestUpdate();
    }

    function setBiome(b as Number) as Void {
        if (!ExpeditionEngine.unlocked(Globals.engine as GameEngine, b)) {
            note("Biome still locked");
            return;
        }
        _biome = b;
        _page = 0;
        _sel = 0;
        _note = null;
        refresh();
        WatchUi.requestUpdate();
    }

    function nextBiome() as Void {
        for (var i = 1; i <= BiomeData.COUNT; i++) {
            var b = (_biome + i) % BiomeData.COUNT;
            if (ExpeditionEngine.unlocked(Globals.engine as GameEngine, b)) {
                _biome = b; _page = 0; _sel = 0; _note = null;
                refresh(); WatchUi.requestUpdate(); return;
            }
        }
        note("No other biome is open");
    }

    function prevBiome() as Void {
        for (var i = 1; i <= BiomeData.COUNT; i++) {
            var b = (_biome + BiomeData.COUNT - i) % BiomeData.COUNT;
            if (ExpeditionEngine.unlocked(Globals.engine as GameEngine, b)) {
                _biome = b; _page = 1; _sel = 5; _note = null;
                refresh(); WatchUi.requestUpdate(); return;
            }
        }
        note("No other biome is open");
    }

    function nextPage() as Void {
        if (_page == 0) {
            _page = 1; _sel = 0; _note = null;
            refresh();
            Util.buzz(Globals.engine, 20);
            WatchUi.requestUpdate();
        } else { nextBiome(); }
    }

    function prevPage() as Void {
        if (_page == 1) {
            _page = 0; _sel = 5; _note = null;
            refresh();
            Util.buzz(Globals.engine, 20);
            WatchUi.requestUpdate();
        } else { prevBiome(); }
    }

    function moveSel(d as Number) as Void {
        var n = _sel + d;
        if (n < 0) { prevPage(); return; }
        if (n > 5) { nextPage(); return; }
        _sel = n;
        _note = null;
        WatchUi.requestUpdate();
    }

    function openDetail() as Void {
        if (!_vis[pageStart() + _sel]) {
            note("Finish the launch set");
            return;
        }
        _detail = true;
        _note = null;
        Util.buzz(Globals.engine, 25);
        WatchUi.requestUpdate();
    }

    function closeDetail() as Void {
        _detail = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc) as Void {
        var raw = dc;
        dc = Scale.wrap(dc);
        if (Scale.on && !_detail && drawCachedDex(raw, dc)) { return; }
        if (_detail) { drawDetail(dc); return; }
        UIKit.background(dc);
        var found = foundCount();
        var sub = _note != null ? _note as String :
            (_page == 0 ? "PAGE 1/2 - TAP A TILE" : "PAGE 2/2 - NEXT BIOME");
        UIKit.title(dc, BiomeData.short(_biome).toUpper() + "  " +
                    found.toString() + "/" + _sp.size().toString(), MushroomPalette.AQUA);
        UIKit.subtitle(dc, sub, _note != null ? MushroomPalette.GOLD : MushroomPalette.MUTED);

        for (var i = 0; i < 6; i++) { drawTile(dc, i); }
        drawMetadata(dc);
        drawButtons(dc);
    }

    // Build the static MycoDex page into a screen-sized bitmap one tile at a
    // time. The selection border, subtitle, metadata and buttons stay live.
    function drawCachedDex(raw, dc) as Boolean {
        if (!(Graphics has :createBufferedBitmap)) { return false; }
        if (_cacheRef == null) {
            try {
                _cacheRef = Graphics.createBufferedBitmap({:width => raw.getWidth(),
                                                          :height => raw.getHeight()});
            } catch (e) {
                return false;
            }
            _cacheDirty = true;
        }
        var bmp = (_cacheRef as Graphics.BufferedBitmapReference).get();
        if (_cacheDirty) {
            _cacheDirty = false;
            _cacheStage = 0;
            _cacheBuilding = true;
        }
        if (_cacheBuilding) {
            var bdc = Scale.wrap(bmp.getDc());
            if (_cacheStage == 0) {
                UIKit.background(bdc);
                UIKit.title(bdc, BiomeData.short(_biome).toUpper() + "  " +
                            foundCount().toString() + "/" + _sp.size().toString(),
                            MushroomPalette.AQUA);
            } else if (_cacheStage <= 6) {
                drawTileChrome(bdc, _cacheStage - 1, false);
            } else {
                drawTileSprite(bdc, _cacheStage - 7);
            }
            _cacheStage += 1;
            if (_cacheStage > 12) { _cacheBuilding = false; }
            raw.drawBitmap(0, 0, bmp);
            WatchUi.requestUpdate();
            return true;
        }
        raw.drawBitmap(0, 0, bmp);
        var sub = _note != null ? _note as String :
            (_page == 0 ? "PAGE 1/2 - TAP A TILE" : "PAGE 2/2 - NEXT BIOME");
        UIKit.subtitle(dc, sub, _note != null ? MushroomPalette.GOLD : MushroomPalette.MUTED);
        drawSelection(dc);
        drawMetadata(dc);
        drawButtons(dc);
        return true;
    }

    function drawSelection(dc) as Void {
        var r = tileRect(_sel);
        var tx = r[0];
        var ty = r[1];
        var tw = r[2];
        var th = r[3];
        UIKit.rect(dc, MushroomPalette.CORAL, tx - 2, ty - 2, tw + 4, 2);
        UIKit.rect(dc, MushroomPalette.CORAL, tx - 2, ty + th, tw + 4, 2);
        UIKit.rect(dc, MushroomPalette.CORAL, tx - 2, ty, 2, th);
        UIKit.rect(dc, MushroomPalette.CORAL, tx + tw, ty, 2, th);
    }

    function drawTile(dc, i as Number) as Void {
        drawTileChrome(dc, i, i == _sel && !_detail);
        drawTileSprite(dc, i);
    }

    function drawTileChrome(dc, i as Number, on as Boolean) as Void {
        var e = Globals.engine as GameEngine;
        var r = tileRect(i);
        var tx = r[0];
        var ty = r[1];
        var tw = r[2];
        var th = r[3];
        var sp = _sp[pageStart() + i];
        var vis = _vis[pageStart() + i];
        var known = vis && e.dex[sp] != 0;
        if (known) {
            if (on) {
                UIKit.shadowPanel(dc, tx, ty, tw, th, MushroomPalette.CREAM,
                                  MushroomPalette.CORAL, 8);
            } else {
                UIKit.panel(dc, tx, ty, tw, th, MushroomPalette.CREAM,
                            MushroomPalette.OUTLINE, 8);
            }
            UIKit.panel(dc, tx + 4, ty + 4, tw - 8, th - 8,
                        MushroomPalette.PANEL2, MushroomPalette.PANEL2, 6);
        } else if (vis) {
            if (on) {
                UIKit.shadowPanel(dc, tx, ty, tw, th, MushroomPalette.PANEL,
                                  MushroomPalette.CORAL, 8);
            } else {
                UIKit.panel(dc, tx, ty, tw, th, MushroomPalette.PANEL,
                            MushroomPalette.MUTED, 8);
            }
            UIKit.text(dc, tx + tw / 2, ty + 36, UIKit.font(2), "?",
                       MushroomPalette.MUTED, UIKit.CENTER);
        } else {
            if (on) {
                UIKit.shadowPanel(dc, tx, ty, tw, th, MushroomPalette.PANEL2,
                                  MushroomPalette.CORAL, 8);
            } else {
                UIKit.panel(dc, tx, ty, tw, th, MushroomPalette.PANEL2,
                            MushroomPalette.PANEL2, 8);
            }
            IconFactory.draw(dc, IconFactory.LOCK, tx + tw / 2, ty + 30, 2,
                             MushroomPalette.LOCKED, -1);
        }
    }

    function drawTileSprite(dc, i as Number) as Void {
        var e = Globals.engine as GameEngine;
        var r = tileRect(i);
        var sp = _sp[pageStart() + i];
        var vis = _vis[pageStart() + i];
        if (!vis || e.dex[sp] == 0) { return; }
        SpriteFactory.draw(dc, sp, r[0] + r[2] / 2, r[1] + 36, 2,
                           CollectionService.variantCode(e, sp), false);
    }

    function drawMetadata(dc) as Void {
        if (_sp.size() == 0) { return; }
        var e = Globals.engine as GameEngine;
        var sp = selectedSpecies();
        var vis = _vis[pageStart() + _sel];
        var known = vis && e.dex[sp] != 0;
        var name = "Sealed";
        var sub = "Finish the launch set";
        if (vis) {
            name = known ? SpeciesData.NAME[sp] : "Undiscovered";
            sub = known
                ? MushroomPalette.RARITY_NAME[SpeciesData.RARITY[sp]] + "  -  " +
                  TextData.HABITAT[SpeciesData.HAB[sp]]
                : "Keep exploring this biome";
        }
        UIKit.text(dc, 195, 268, UIKit.font(1),
                   UIKit.fit(dc, name, UIKit.font(1), 280),
                   MushroomPalette.CREAM, UIKit.CENTER);
        UIKit.text(dc, 195, 292, UIKit.font(0),
                   UIKit.fit(dc, sub, UIKit.font(0), 280),
                   MushroomPalette.MUTED, UIKit.CENTER);
    }

    function drawButtons(dc) as Void {
        UIKit.button(dc, 68, 308, 40, 32, "", MushroomPalette.PANEL,
                     MushroomPalette.GOLD, MushroomPalette.GOLD, false, true);
        UIKit.chevron(dc, 83, 324, -1, MushroomPalette.GOLD);
        var can = _vis[pageStart() + _sel];
        UIKit.button(dc, 116, 308, 158, 32, can ? "VIEW" : "SEALED",
                     can ? MushroomPalette.CORAL : MushroomPalette.PANEL2,
                     can ? MushroomPalette.OUTLINE : MushroomPalette.LOCKED,
                     can ? MushroomPalette.OUTLINE : MushroomPalette.PANEL2,
                     false, can);
        UIKit.button(dc, 282, 308, 40, 32, "", MushroomPalette.PANEL,
                     MushroomPalette.GOLD, MushroomPalette.GOLD, false, true);
        UIKit.chevron(dc, 297, 324, 1, MushroomPalette.GOLD);
    }

    function drawDetail(dc) as Void {
        UIKit.background(dc);
        var e = Globals.engine as GameEngine;
        var sp = selectedSpecies();
        var vis = _vis[pageStart() + _sel];
        var known = vis && e.dex[sp] != 0;
        var y0 = 48;
        var cx = 195;
        var cw = 246;
        var ch = 294;
        var x0 = cx - cw / 2;
        var tag = "SEALED";
        var accent = MushroomPalette.LOCKED;
        var name = "???";
        var lines = [] as Array<String>;

        if (known) {
            tag = "SPECIMEN";
            accent = MushroomPalette.rarity(SpeciesData.RARITY[sp]);
            name = SpeciesData.NAME[sp];
            if (e.vars[sp] != 0) {
                var vn = TextData.VARIANT[SpeciesData.VAR[sp]];
                tag = Scale.mip ? vn : vn + " VARIANT";
                accent = SpeciesData.VAR[sp] == 1 ? MushroomPalette.VIOLET
                                                   : MushroomPalette.GOLD;
            }
            lines.add(MushroomPalette.RARITY_NAME[SpeciesData.RARITY[sp]] +
                      " - " + TextData.HABITAT[SpeciesData.HAB[sp]]);
            var lore = UIKit.wrap(dc, SpeciesData.LORE[sp], UIKit.font(0), 210, 3);
            for (var i = 0; i < lore.size(); i++) { lines.add(lore[i]); }
        } else if (vis) {
            tag = "UNDISCOVERED";
            accent = MushroomPalette.MUTED;
            name = "???";
            lines.add("Keep exploring this biome");
            var hint = UIKit.wrap(dc, CollectionService.discoveryHint(sp),
                                  UIKit.font(0), 210, 2);
            for (var i = 0; i < hint.size(); i++) { lines.add(hint[i]); }
        } else {
            lines.add("Finish the launch set");
        }

        UIKit.shadowPanel(dc, x0, y0, cw, ch, MushroomPalette.CREAM,
                          MushroomPalette.OUTLINE, 14);
        var tf = UIKit.font(0);
        var tagText = UIKit.fit(dc, tag, tf, 200);
        var tw = dc.getTextWidthInPixels(tagText, tf) + 18;
        var tagH = Scale.mip ? 24 : 22;
        var tagY = y0 + 4;
        UIKit.shape(dc, cx - tw / 2, tagY, tw, tagH, accent, 2);
        UIKit.text(dc, cx, tagY + tagH / 2, tf, tagText, UIKit.textOn(accent), UIKit.CENTER);
        UIKit.text(dc, cx, y0 + 48, UIKit.font(1),
                   UIKit.fit(dc, name, UIKit.font(1), 214),
                   MushroomPalette.OUTLINE, UIKit.CENTER);

        UIKit.panel(dc, cx - 52, y0 + 60, 104, 100, MushroomPalette.PANEL2,
                    MushroomPalette.OUTLINE, 10);
        if (known) {
            SpriteFactory.draw(dc, sp, cx, y0 + 112, 3,
                               CollectionService.variantCode(e, sp), false);
        } else if (vis) {
            UIKit.text(dc, cx, y0 + 112, UIKit.font(2), "?",
                       MushroomPalette.MUTED, UIKit.CENTER);
        } else {
            IconFactory.draw(dc, IconFactory.LOCK, cx, y0 + 112, 4,
                             MushroomPalette.LOCKED, -1);
        }

        for (var i = 0; i < lines.size() && i < 4; i++) {
            UIKit.text(dc, cx, y0 + 168 + i * 20, UIKit.font(0), lines[i],
                       MushroomPalette.OUTLINE, UIKit.CENTER);
        }
        UIKit.button(dc, cx - 45, y0 + 244, 90, 30, "CLOSE",
                     MushroomPalette.CORAL, MushroomPalette.OUTLINE,
                     MushroomPalette.OUTLINE, false, true);
    }
}

class DexDelegate extends WatchUi.BehaviorDelegate {
    var _v as DexView;
    function initialize(v as DexView) {
        BehaviorDelegate.initialize();
        _v = v;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        var p = Scale.canvas(evt.getCoordinates()) as Array<Number>;
        var x = p[0];
        var y = p[1];
        if (_v._detail) { _v.closeDetail(); return true; }
        if (y >= 102 && y <= 254) {
            var col = (x - 70) / 86;
            var row = (y - 102) / 80;
            if (col >= 0 && col < 3 && row >= 0 && row < 2) {
                var i = row * 3 + col;
                if (i == _v._sel) { _v.openDetail(); }
                else { _v._sel = i; _v._note = null; WatchUi.requestUpdate(); }
            }
            return true;
        }
        if (y >= 300) {
            if (x < 116) { _v.prevPage(); }
            else if (x > 274) { _v.nextPage(); }
            else { _v.openDetail(); }
            return true;
        }
        return true;
    }

    function onSwipe(evt as WatchUi.SwipeEvent) as Boolean {
        var d = evt.getDirection();
        if (_v._detail) { _v.closeDetail(); return true; }
        if (d == WatchUi.SWIPE_RIGHT) { Nav.pop(); return true; }
        if (d == WatchUi.SWIPE_LEFT) { _v.nextPage(); return true; }
        return false;
    }

    function onSelect() as Boolean {
        if (_v._detail) { _v.closeDetail(); } else { _v.openDetail(); }
        return true;
    }
    function onNextPage() as Boolean { _v.moveSel(1); return true; }
    function onPreviousPage() as Boolean { _v.moveSel(-1); return true; }
    function onMenu() as Boolean { Nav.toForest(); return true; }
    function onBack() as Boolean {
        if (_v._detail) { _v.closeDetail(); } else { Nav.pop(); }
        return true;
    }
}
