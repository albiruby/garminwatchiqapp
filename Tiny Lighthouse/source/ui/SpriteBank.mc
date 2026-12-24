import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! RLE sprites: [width, height, [palette], [runs]], run = y<<16 | x<<10 | length<<4 | colour.
//! They are JSON resources, so only the sprites on screen are ever in memory (NFR-002).
module SpriteBank {
    typedef Sprite as Array;

    function entry(id as Number) as Sprite {
        var ids = [
            Rez.JsonData.e00, Rez.JsonData.e01, Rez.JsonData.e02, Rez.JsonData.e03, Rez.JsonData.e04, Rez.JsonData.e05,
            Rez.JsonData.e06, Rez.JsonData.e07, Rez.JsonData.e08, Rez.JsonData.e09, Rez.JsonData.e10, Rez.JsonData.e11,
            Rez.JsonData.e12, Rez.JsonData.e13, Rez.JsonData.e14, Rez.JsonData.e15, Rez.JsonData.e16, Rez.JsonData.e17,
            Rez.JsonData.e18, Rez.JsonData.e19, Rez.JsonData.e20, Rez.JsonData.e21, Rez.JsonData.e22, Rez.JsonData.e23,
            Rez.JsonData.e24, Rez.JsonData.e25, Rez.JsonData.e26, Rez.JsonData.e27, Rez.JsonData.e28, Rez.JsonData.e29,
            Rez.JsonData.e30, Rez.JsonData.e31, Rez.JsonData.e32, Rez.JsonData.e33, Rez.JsonData.e34, Rez.JsonData.e35,
            Rez.JsonData.e36, Rez.JsonData.e37, Rez.JsonData.e38, Rez.JsonData.e39, Rez.JsonData.e40, Rez.JsonData.e41,
            Rez.JsonData.e42, Rez.JsonData.e43, Rez.JsonData.e44, Rez.JsonData.e45, Rez.JsonData.e46, Rez.JsonData.e47
        ] as Array<ResourceId>;
        return load(ids[id]);
    }

    function decor(index as Number) as Sprite {
        var ids = [Rez.JsonData.palm, Rez.JsonData.umbrella, Rez.JsonData.campfire, Rez.JsonData.castle] as Array<ResourceId>;
        return load(ids[index]);
    }

    function tower(index as Number) as Sprite {
        var ids = [Rez.JsonData.tower0, Rez.JsonData.tower1, Rez.JsonData.tower2] as Array<ResourceId>;
        return load(ids[index]);
    }

    function load(id as ResourceId) as Sprite {
        return WatchUi.loadResource(id) as Sprite;
    }

    function width(s as Sprite) as Number { return s[0] as Number; }
    function height(s as Sprite) as Number { return s[1] as Number; }

    //! Draw centred on (cx, cy).
    function drawCentred(dc as Dc, s as Sprite, cx as Number, cy as Number, scale as Number) as Void {
        draw(dc, s, cx - width(s) * scale / 2, cy - height(s) * scale / 2, scale, null, 0);
    }

    //! One flat colour, for entries that are still a mystery.
    function drawSilhouette(dc as Dc, s as Sprite, cx as Number, cy as Number, scale as Number, color as Number) as Void {
        draw(dc, s, cx - width(s) * scale / 2, cy - height(s) * scale / 2, scale, color, 100);
    }

    //! Draw with every colour mixed `percent` towards `tint` (null = original colours).
    function draw(dc as Dc, s as Sprite, x as Number, y as Number, scale as Number, tint as Number?, percent as Number) as Void {
        var palette = s[2] as Array<Number>;
        var runs = s[3] as Array<Number>;
        var current = -1;
        for (var i = 0; i < runs.size(); i++) {
            var run = runs[i];
            var c = run & 0xF;
            if (c != current) {
                current = c;
                dc.setColor(tint == null ? palette[c] : Palette.blend(palette[c], tint, percent), Graphics.COLOR_TRANSPARENT);
            }
            dc.fillRectangle(x + ((run >> 10) & 0x3F) * scale, y + (run >> 16) * scale, ((run >> 4) & 0x3F) * scale, scale);
        }
    }

    //! Pre-render to an off-screen bitmap so each animation frame is a single blit.
    function render(s as Sprite, scale as Number, tint as Number?, percent as Number) as BufferedBitmap {
        var bitmap = canvas(width(s) * scale, height(s) * scale);
        draw(bitmap.getDc(), s, 0, 0, scale, tint, percent);
        return bitmap;
    }

    //! Transparent off-screen bitmap. Holding the bitmap itself (not its reference) keeps it
    //! from being purged from the graphics pool.
    function canvas(w as Number, h as Number) as BufferedBitmap {
        var bitmap = Graphics.createBufferedBitmap({:width => w, :height => h, :alphaBlending => Graphics.ALPHA_BLENDING_FULL}).get() as BufferedBitmap;
        var dc = bitmap.getDc();
        dc.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_TRANSPARENT);
        dc.clear();
        return bitmap;
    }
}
