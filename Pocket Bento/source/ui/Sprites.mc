import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! 24x24 RLE sprites. Only what is on screen gets decoded; the last few
//! results stay in the graphics pool as 3-bit bitmaps (NFR-002).
module Sprites {
    const SIZE = 24;
    const CACHE_SIZE = 8;
    const LOCKED = 1024;

    var _keys as Array<Number> = [] as Array<Number>;
    var _bitmaps as Array<BufferedBitmapReference> = [] as Array<BufferedBitmapReference>;

    function centered(dc as Dc, id as Number, cx as Number, cy as Number, scale as Number) as Void {
        render(dc, id, cx - SIZE * scale / 2, cy - SIZE * scale / 2, scale, false);
    }

    //! Flat silhouette for a dish that is not unlocked yet.
    function silhouette(dc as Dc, id as Number, cx as Number, cy as Number, scale as Number) as Void {
        render(dc, id, cx - SIZE * scale / 2, cy - SIZE * scale / 2, scale, true);
    }

    function clear() as Void {
        _keys = [] as Array<Number>;
        _bitmaps = [] as Array<BufferedBitmapReference>;
    }

    function render(dc as Dc, id as Number, x as Number, y as Number, scale as Number, locked as Boolean) as Void {
        var key = id * 8 + scale + (locked ? LOCKED : 0);
        var at = _keys.indexOf(key);
        if (at >= 0) {
            var ref = _bitmaps[at];
            var bitmap = ref.get();
            _keys.remove(key);
            _bitmaps.remove(ref);
            if (bitmap != null) {
                _keys.add(key);
                _bitmaps.add(ref);
                dc.drawBitmap(x, y, bitmap as BufferedBitmap);
                return;
            }
        }
        var data = WatchUi.loadResource(GameData.SPRITES[id]) as Array<Number>;
        var palette = colors(data, locked);
        var fresh = Graphics.createBufferedBitmap({
            :width => SIZE * scale,
            :height => SIZE * scale,
            :palette => palette
        });
        var target = fresh.get();
        if (target == null) {
            // Graphics pool full: draw straight to the screen.
            paint(dc, data, palette, x, y, scale);
            return;
        }
        var canvas = (target as BufferedBitmap).getDc();
        canvas.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_TRANSPARENT);
        canvas.clear();
        paint(canvas, data, palette, 0, 0, scale);
        dc.drawBitmap(x, y, target as BufferedBitmap);
        if (_keys.size() >= CACHE_SIZE) {
            _keys = _keys.slice(1, null);
            _bitmaps = _bitmaps.slice(1, null);
        }
        _keys.add(key);
        _bitmaps.add(fresh);
    }

    //! Index 0 is transparent; the data lists the other colours.
    function colors(data as Array<Number>, locked as Boolean) as Array<Number> {
        var out = [Graphics.COLOR_TRANSPARENT] as Array<Number>;
        for (var i = 1; i <= data[0]; i++) {
            out.add(locked ? 0x54453C : data[i]);
        }
        return out;
    }

    //! See encode() in tools/build_resources.py for the format.
    function paint(dc as Dc, data as Array<Number>, palette as Array<Number>, x0 as Number, y0 as Number, scale as Number) as Void {
        var x = 0;
        var y = 0;
        var last = 0;
        for (var i = data[0] + 1; i < data.size(); i++) {
            var packed = data[i];
            for (var shift = 16; shift >= 0; shift -= 8) {
                var run = (packed >> shift) & 0xFF;
                var length = (run & 31) + 1;
                var color = run >> 5;
                if (color != 0) {
                    if (color != last) {
                        dc.setColor(palette[color], Graphics.COLOR_TRANSPARENT);
                        last = color;
                    }
                    dc.fillRectangle(x0 + x * scale, y0 + y * scale, length * scale, scale);
                }
                x += length;
                if (x >= SIZE) {
                    x = 0;
                    y++;
                    if (y == SIZE) {
                        return;
                    }
                }
            }
        }
    }
}
