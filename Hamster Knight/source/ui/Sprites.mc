import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Draws RLE sprites: each Number packs colour(5) h-1(5) w-1(5) y(5) x(5).
module SpriteRenderer {
    function load(id as ResourceId) as Array<Number> {
        return WatchUi.loadResource(id) as Array<Number>;
    }

    function draw(dc as Dc, rects as Array<Number>, x as Number, y as Number, px as Number) as Void {
        var palette = GameData.PALETTE;
        var last = -1;
        for (var i = 0; i < rects.size(); i++) {
            var r = rects[i];
            var c = r >> 20;
            if (c != last) {
                dc.setColor(palette[c], Graphics.COLOR_TRANSPARENT);
                last = c;
            }
            dc.fillRectangle(x + (r & 31) * px, y + ((r >> 5) & 31) * px, (((r >> 10) & 31) + 1) * px, (((r >> 15) & 31) + 1) * px);
        }
    }

    //! One-colour version for silhouettes.
    function drawFlat(dc as Dc, rects as Array<Number>, x as Number, y as Number, px as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < rects.size(); i++) {
            var r = rects[i];
            dc.fillRectangle(x + (r & 31) * px, y + ((r >> 5) & 31) * px, (((r >> 10) & 31) + 1) * px, (((r >> 15) & 31) + 1) * px);
        }
    }
}

//! FR-001: hamster body plus the three worn gear, pinned to per-frame anchors.
class KnightSprite {
    private var _body as Array<Array<Number> >;
    private var _gear as Array<Array<Number>?> = [null, null, null] as Array<Array<Number>?>;
    private var _gearIds as Array<Number> = [-1, -1, -1];

    function initialize() {
        _body = [] as Array<Array<Number> >;
        for (var i = 0; i < 4; i++) {
            _body.add(SpriteRenderer.load(GameData.hamsterSprite(i)));
        }
        refresh();
    }

    //! Loads only the gear that changed, so at most three gear sprites stay in memory.
    function refresh() as Void {
        var state = Game.state();
        for (var slot = 0; slot < 3; slot++) {
            var id = state.equippedId(slot);
            if (id != _gearIds[slot]) {
                _gearIds[slot] = id;
                _gear[slot] = id < 0 ? null : SpriteRenderer.load(GameData.gearSprite(id));
            }
        }
    }

    //! x is the middle of the hamster, groundY the line under its feet.
    function draw(dc as Dc, tick as Number, x as Number, groundY as Number, px as Number) as Void {
        var frame = tick % 4;
        var left = x - 12 * px;
        var top = groundY - 23 * px;
        SpriteRenderer.draw(dc, _body[frame], left, top, px);
        drawGear(dc, Slot.HELM, frame, left, top, px);
        drawGear(dc, Slot.WEAPON, frame, left, top, px);
        drawGear(dc, Slot.SHIELD, frame, left, top, px);
    }

    private function drawGear(dc as Dc, slot as Number, frame as Number, left as Number, top as Number, px as Number) as Void {
        var rects = _gear[slot];
        if (rects != null) {
            var a = frame * 6 + slot * 2;
            SpriteRenderer.draw(dc, rects,
                left + (GameData.ANCHORS[a] - GameData.PIVOTS[slot * 2]) * px,
                top + (GameData.ANCHORS[a + 1] - GameData.PIVOTS[slot * 2 + 1]) * px, px);
        }
    }
}

//! Procedural side-scrolling biome: two parallax rows of props over a tiled floor.
class BiomeScene {
    private var _colors as Array<Number>; // sky, far tint, floor light, floor dark
    private var _far as Array<Number>;
    private var _near as Array<Number>;

    function initialize(biome as Number) {
        var art = WatchUi.loadResource(GameData.biomeArt(biome)) as Array<Array<Number> >;
        _colors = art[0];
        _far = art[1];
        _near = art[2];
    }

    function sky() as Number {
        return _colors[0];
    }

    function draw(dc as Dc, tick as Number, groundY as Number, px as Number) as Void {
        var w = dc.getWidth();
        var farStep = 38 * px;
        for (var x = -((tick * px / 2) % farStep); x < w; x += farStep) {
            SpriteRenderer.drawFlat(dc, _far, x, groundY - 32 * px, px, _colors[1]);
        }
        var nearStep = 66 * px;
        for (var x = nearStep / 2 - ((tick * px * 2) % nearStep); x < w; x += nearStep) {
            SpriteRenderer.draw(dc, _near, x, groundY - 32 * px, px);
        }
        floor(dc, tick, groundY, px, w);
    }

    private function floor(dc as Dc, tick as Number, groundY as Number, px as Number, w as Number) as Void {
        var h = 5 * px;
        var tile = 12 * px;
        dc.setColor(_colors[2], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, groundY, w, h);
        dc.setColor(_colors[3], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, groundY + 2 * px, w, px);
        dc.fillRectangle(0, groundY + h - px, w, px);
        for (var x = -((tick * px * 2) % tile); x < w; x += tile) {
            dc.fillRectangle(x, groundY, px, 2 * px);
            dc.fillRectangle(x + tile / 2, groundY + 3 * px, px, 2 * px);
        }
        dc.setColor(0x000000, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, groundY + h, w, dc.getHeight() - groundY - h);
    }
}
