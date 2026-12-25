import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Draws the RLE art made by tools/make-art.py.
// Run = x | y<<5 | length<<10 | colour<<15. Bird data: p palette, i idle, h hop, b blink patch.
module BirdArt {
    const SIZE = 24;
    const BLOCK = 2;          // window scale: 24x24 art at 2 px per block

    var _ui = null;

    // Loads one bird; callers keep only the birds on screen (NFR-002).
    function load(id) {
        var ids = [
            Rez.JsonData.Bird00, Rez.JsonData.Bird01, Rez.JsonData.Bird02, Rez.JsonData.Bird03, Rez.JsonData.Bird04,
            Rez.JsonData.Bird05, Rez.JsonData.Bird06, Rez.JsonData.Bird07, Rez.JsonData.Bird08, Rez.JsonData.Bird09,
            Rez.JsonData.Bird10, Rez.JsonData.Bird11, Rez.JsonData.Bird12, Rez.JsonData.Bird13, Rez.JsonData.Bird14,
            Rez.JsonData.Bird15, Rez.JsonData.Bird16, Rez.JsonData.Bird17, Rez.JsonData.Bird18, Rez.JsonData.Bird19,
            Rez.JsonData.Bird20, Rez.JsonData.Bird21, Rez.JsonData.Bird22, Rez.JsonData.Bird23, Rez.JsonData.Bird24,
            Rez.JsonData.Bird25, Rez.JsonData.Bird26, Rez.JsonData.Bird27, Rez.JsonData.Bird28, Rez.JsonData.Bird29,
            Rez.JsonData.Bird30, Rez.JsonData.Bird31, Rez.JsonData.Bird32, Rez.JsonData.Bird33, Rez.JsonData.Bird34,
            Rez.JsonData.Bird35, Rez.JsonData.Bird36, Rez.JsonData.Bird37, Rez.JsonData.Bird38, Rez.JsonData.Bird39
        ];
        return WatchUi.loadResource(ids[id]);
    }

    // solid: null for real colours, or one colour for a silhouette
    function runs(dc, r, p, w, x, y, s, flip, solid) {
        var last = -1;
        if (solid != null) { dc.setColor(solid, Graphics.COLOR_TRANSPARENT); }
        for (var i = 0; i < r.size(); i++) {
            var v = r[i];
            var rx = v & 31;
            var n = (v >> 10) & 31;
            var c = v >> 15;
            if (solid == null && c != last) {
                dc.setColor(p[c], Graphics.COLOR_TRANSPARENT);
                last = c;
            }
            if (flip) { rx = w - rx - n; }
            dc.fillRectangle(x + rx * s, y + ((v >> 5) & 31) * s, n * s, s);
        }
    }

    // x is the centre, y the feet line.
    function bird(dc, b, x, y, s, hop, blink, flip, solid) {
        var left = x - SIZE * s / 2;
        var top = y - SIZE * s;
        runs(dc, hop ? b["h"] : b["i"], b["p"], SIZE, left, top, s, flip, solid);
        if (blink && !hop && solid == null) {
            runs(dc, b["b"], b["p"], SIZE, left, top, s, flip, null);
        }
    }

    // UI icon or decor, x is the centre, y the top.
    function icon(dc, key, x, y, s) {
        if (_ui == null) { _ui = WatchUi.loadResource(Rez.JsonData.Ui); }
        var k = _ui[key];
        runs(dc, k["r"], k["p"], k["w"], x - k["w"] * s / 2, y, s, false, null);
    }
}
