import Toybox.Graphics;
import Toybox.Lang;

// Pixel icons on a 12x12 grid, drawn at integer scale. One ink color plus
// cut-outs in the tile color keeps every icon crisp and readable on AMOLED.
module IconFactory {
    const LEAF = 0;
    const COMPASS = 1;
    const BOOK = 2;
    const HOME = 3;
    const SCROLL = 4;
    const FLASK = 5;
    const SHOP = 6;
    const BAG = 7;
    const PERSON = 8;
    const GEAR = 9;
    const COIN = 10;
    const SPORE = 11;
    const TICKET = 12;
    const FLOWER = 13;
    const POTION = 14;
    const EYE = 15;
    const CHECK = 16;
    const CROSS = 17;
    const LOCK = 18;
    const ARROW = 19;
    const MUSH = 20;
    const STAR = 21;
    const DROP = 22;
    const ROOT = 23;
    const STONE = 24;
    const WATER = 25;
    const BADGE = 26;
    const SPOTS = 27;
    const RINGS = 28;
    const STREAKS = 29;
    const CHEST = 30;
    const HEART = 31;
    const TREE = 32;
    const LANTERN = 33;
    const LENS = 34;
    const MOON = 35;

    var _shape as Dictionary = {} as Dictionary;
    var _hole as Dictionary = {} as Dictionary;

    function rects(k as Number) as Array<Array<Number>> {
        if (k == LEAF) { return [[3,9,2,2],[4,8,2,2],[5,7,2,2],[6,6,2,2],[5,3,4,1],[4,4,6,1],[4,5,5,1],[5,6,3,1]]; }
        if (k == COMPASS) { return [[4,1,4,1],[3,2,6,1],[2,3,2,6],[8,3,2,6],[3,9,6,1],[4,10,4,1],[7,3,2,2],[6,4,2,2],[5,5,2,2],[4,6,2,2]]; }
        if (k == BOOK) { return [[2,2,8,1],[2,3,8,8],[2,10,8,1]]; }
        if (k == HOME) { return [[4,1,4,1],[3,2,6,1],[2,3,8,1],[1,4,10,1],[2,5,8,6]]; }
        if (k == SCROLL) { return [[3,1,6,1],[2,1,2,2],[8,1,2,2],[2,2,1,8],[9,2,1,8],[3,10,6,1],[2,9,2,2],[8,9,2,2]]; }
        if (k == FLASK) { return [[5,1,2,2],[4,3,4,1],[4,4,1,2],[7,4,1,2],[3,6,2,4],[7,6,2,4],[4,8,4,2],[5,10,2,1]]; }
        if (k == SHOP) { return [[2,1,8,1],[3,2,6,1],[2,4,8,1],[3,5,6,5],[2,9,8,1]]; }
        if (k == BAG) { return [[4,1,1,2],[7,1,1,2],[5,1,2,1],[2,3,8,7],[2,3,8,2]]; }
        if (k == PERSON) { return [[4,1,4,1],[3,2,6,1],[3,3,6,2],[3,5,6,1],[4,6,4,1],[2,7,8,4]]; }
        if (k == GEAR) { return [[5,1,2,1],[5,10,2,1],[1,5,1,2],[10,5,1,2],[2,2,2,2],[8,2,2,2],[2,8,2,2],[8,8,2,2],[4,4,4,4]]; }
        if (k == COIN) { return [[3,1,6,1],[2,2,8,1],[1,3,10,1],[1,4,1,4],[10,4,1,4],[1,8,10,1],[2,9,8,1],[3,10,6,1]]; }
        if (k == SPORE) { return [[2,5,3,3],[6,2,3,3],[7,7,3,3],[4,8,2,2],[5,5,1,1]]; }
        if (k == TICKET) { return [[2,3,8,6]]; }
        if (k == FLOWER) { return [[4,1,3,3],[1,4,3,3],[7,4,3,3],[4,7,3,3],[5,8,1,3],[6,9,2,1]]; }
        if (k == POTION) { return [[4,1,3,1],[5,2,2,2],[3,4,6,7],[3,8,6,2]]; }
        if (k == EYE) { return [[3,3,6,1],[2,4,8,1],[2,5,8,2],[2,7,8,1],[3,8,6,1],[5,5,2,2]]; }
        if (k == CHECK) { return [[1,6,2,2],[2,7,2,2],[3,8,2,2],[5,6,2,2],[6,5,2,2],[7,4,2,2],[8,3,2,2]]; }
        if (k == CROSS) { return [[2,2,2,2],[4,4,2,2],[6,6,2,2],[8,8,2,2],[8,2,2,2],[6,4,2,2],[4,6,2,2],[2,8,2,2]]; }
        if (k == LOCK) { return [[4,1,4,1],[3,2,1,3],[8,2,1,3],[2,5,8,6]]; }
        if (k == ARROW) { return [[3,2,2,2],[4,3,2,2],[5,4,2,2],[6,5,2,2],[5,6,2,2],[4,7,2,2],[3,8,2,2]]; }
        if (k == MUSH) { return [[4,1,4,1],[2,2,8,1],[1,3,10,2],[1,5,10,1],[5,6,2,4],[4,10,4,1]]; }
        if (k == STAR) { return [[5,1,2,1],[5,2,2,1],[3,3,6,1],[1,4,10,1],[2,5,8,1],[4,6,4,1],[3,7,2,2],[7,7,2,2],[2,9,2,2],[8,9,2,2]]; }
        if (k == DROP) { return [[5,1,2,1],[4,2,4,1],[4,3,4,2],[3,5,6,3],[4,8,4,2],[5,10,2,1]]; }
        if (k == ROOT) { return [[5,1,2,5],[3,6,2,1],[2,7,2,1],[2,8,1,2],[7,6,2,1],[8,7,2,1],[9,8,1,2],[5,8,2,3]]; }
        if (k == STONE) { return [[4,2,4,1],[3,3,6,1],[2,4,8,5],[3,9,6,1],[4,10,4,1]]; }
        if (k == WATER) { return [[1,3,3,1],[4,2,4,1],[8,3,3,1],[1,6,3,1],[4,5,4,1],[8,6,3,1],[1,9,3,1],[4,8,4,1],[8,9,3,1]]; }
        if (k == BADGE) { return [[4,1,4,1],[3,2,6,1],[2,3,8,2],[2,5,8,2],[3,7,6,1],[4,8,4,1],[4,9,2,2],[6,9,2,2]]; }
        if (k == SPOTS) { return [[2,3,2,2],[7,2,2,2],[4,7,2,2],[9,8,1,1]]; }
        if (k == RINGS) { return [[1,1,10,1],[1,10,10,1],[1,1,1,10],[10,1,1,10],[3,3,6,1],[3,8,6,1],[3,3,1,6],[8,3,1,6],[5,5,2,2]]; }
        if (k == STREAKS) { return [[1,8,3,1],[4,7,3,1],[7,6,3,1],[1,5,3,1],[4,4,3,1],[7,3,3,1],[1,2,3,1],[4,1,3,1]]; }
        if (k == CHEST) { return [[2,2,8,3],[2,5,8,5],[5,4,2,3],[2,10,2,1],[8,10,2,1]]; }
        if (k == HEART) { return [[2,2,2,2],[8,2,2,2],[1,4,10,1],[2,5,8,1],[3,6,6,1],[4,7,4,1],[5,8,2,1],[5,9,2,1]]; }
        if (k == TREE) { return [[5,6,2,5],[4,1,4,1],[2,2,8,1],[1,3,10,3],[2,6,8,1]]; }
        if (k == LANTERN) { return [[5,1,2,1],[4,2,1,1],[7,2,1,1],[3,3,6,1],[3,4,6,5],[3,9,6,1],[4,10,4,1]]; }
        if (k == LENS) { return [[4,1,4,1],[3,2,6,1],[2,3,2,6],[8,3,2,4],[3,9,6,1],[4,10,4,1],[9,7,2,2],[10,8,2,2]]; }
        if (k == MOON) { return [[5,1,4,1],[3,2,2,2],[2,4,2,5],[3,9,2,2],[5,10,4,1]]; }
        return [[3,9,2,2],[4,8,2,2],[5,7,2,2],[6,6,2,2],[5,3,4,1],[4,4,6,1],[4,5,5,1],[5,6,3,1]];
    }

    function holes(k as Number) as Array<Array<Number>> {
        if (k == BOOK) { return [[5,3,2,7],[3,4,1,1],[3,6,1,1],[3,8,1,1],[7,4,1,1],[7,6,1,1],[7,8,1,1]]; }
        if (k == HOME) { return [[5,7,2,4],[3,6,2,2],[7,6,2,2]]; }
        if (k == SCROLL) { return [[4,4,4,1],[4,6,4,1],[4,8,3,1]]; }
        if (k == FLASK) { return [[4,4,4,3],[4,7,4,2]]; }
        if (k == SHOP) { return [[4,1,1,2],[6,1,1,2],[8,1,1,2],[5,7,2,3],[3,5,2,2],[7,5,2,2]]; }
        if (k == BAG) { return [[5,1,1,1],[4,3,4,2],[6,5,1,1]]; }
        if (k == PERSON) { return [[5,7,2,1]]; }
        if (k == GEAR) { return [[5,5,2,2]]; }
        if (k == COIN) { return [[5,3,2,6]]; }
        if (k == SPORE) { return [[3,6,1,1],[7,3,1,1],[8,8,1,1]]; }
        if (k == TICKET) { return [[2,4,1,4],[9,4,1,4],[5,3,1,6]]; }
        if (k == FLOWER) { return [[5,4,2,2]]; }
        if (k == POTION) { return [[4,5,4,3],[6,2,1,1]]; }
        if (k == EYE) { return [[3,5,6,2],[5,5,2,2]]; }
        if (k == LOCK) { return [[5,7,2,2]]; }
        if (k == MUSH) { return [[3,3,2,1],[7,3,2,1],[5,2,1,1]]; }
        if (k == STONE) { return [[4,5,2,2],[7,6,2,1]]; }
        if (k == BADGE) { return [[5,4,2,2]]; }
        if (k == CHEST) { return [[2,5,8,1],[6,5,1,1]]; }
        return [] as Array<Array<Number>>;
    }

    // Decode every icon's rectangle list before the first screen update. On slow
    // MIP watches the first MycoDex frame can otherwise exceed the watchdog.
    function warm() as Void {
        for (var k = 0; k <= MOON; k++) {
            if (!_shape.hasKey(k)) { _shape.put(k, rects(k)); }
            if (!_hole.hasKey(k)) { _hole.put(k, holes(k)); }
        }
    }

    function draw(dc, k as Number, cx as Number, cy as Number,
                  s as Number, col as Number, bg as Number) as Void {
        if (!_shape.hasKey(k)) { _shape.put(k, rects(k)); _hole.put(k, holes(k)); }
        var rs = _shape[k] as Array<Array<Number>>;
        var hs = _hole[k] as Array<Array<Number>>;
        var ox = cx - 6 * s;
        var oy = cy - 6 * s;
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < rs.size(); i++) {
            var r = rs[i];
            dc.fillRectangle(ox + r[0] * s, oy + r[1] * s, r[2] * s, r[3] * s);
        }
        if (bg >= 0) {
            dc.setColor(bg, Graphics.COLOR_TRANSPARENT);
            for (var i = 0; i < hs.size(); i++) {
                var r = hs[i];
                dc.fillRectangle(ox + r[0] * s, oy + r[1] * s, r[2] * s, r[3] * s);
            }
        }
    }
}
