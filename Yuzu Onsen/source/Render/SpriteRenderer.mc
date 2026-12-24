import Toybox.Graphics;
import Toybox.Lang;

// Decodes the RLE art in SpriteData and draws it. Characters in the pool are baked into
// small bitmaps (one blit per frame); only the capybara and the two current guests are kept.
module SpriteRenderer {
    // Decoded icon and decor spans
    var _spans = {};
    // guest id (or MAIN_KEY) => BufferedBitmapReference, or false when it could not be made
    var _bitmaps = {};
    const MAIN_KEY = 100;

    // RLE string to a flat list: x, y, length, colour index
    function decode(rle) {
        var chars = rle.toCharArray();
        var out = [];
        var x = 0;
        var y = 0;
        var color = -1;
        for (var i = 0; i < chars.size(); i++) {
            var c = chars[i].toNumber();
            if (c == 59) {
                y++;
                x = 0;
            } else if (c < 97) {
                color = c - 49;
            } else {
                var n = c - 96;
                if (color >= 0) {
                    out.add(x);
                    out.add(y);
                    out.add(n);
                    out.add(color);
                    color = -1;
                }
                x += n;
            }
        }
        return out;
    }

    // solid: a single colour for silhouettes, or -1 for the palette
    function draw(dc, spans, pal, x, y, b, solid) {
        var last = -1;
        if (solid >= 0) { dc.setColor(solid, Graphics.COLOR_TRANSPARENT); }
        for (var i = 0; i < spans.size(); i += 4) {
            if (solid < 0 && spans[i + 3] != last) {
                last = spans[i + 3];
                dc.setColor(pal[last], Graphics.COLOR_TRANSPARENT);
            }
            dc.fillRectangle(x + spans[i] * b, y + spans[i + 1] * b, spans[i + 2] * b, b);
        }
    }

    // art: [rle, width, height, palette], centred on cx with its foot on y
    function drawArt(dc, art, cx, bottom, b) {
        var key = art[0];
        var spans = _spans.get(key);
        if (spans == null) {
            spans = decode(key);
            _spans.put(key, spans);
        }
        draw(dc, spans, art[3], cx - (art[1] * b) / 2, bottom - art[2] * b, b, -1);
    }

    function drawIcon(dc, id, cx, cy, b) {
        var art = SpriteData.ICON[id];
        drawArt(dc, art, cx, cy + (art[2] * b) / 2, b);
    }

    // Whole guest drawn directly. x, y: top left of the 24x24 cell; costumes may rise above it.
    function drawGuest(dc, id, x, y, b, solid) {
        var sp = GuestData.species(id);
        draw(dc, decode(SpriteData.CHARS[sp]), SpriteData.GUEST_PAL[id], x, y, b, solid);
        var n = SpriteData.GUEST_NECK[id];
        if (n >= 0) {
            var neck = SpriteData.NECK[n];
            draw(dc, decode(neck[0]), neck[3], x + ((SpriteData.CELL - neck[1]) / 2) * b,
                 y + SpriteData.NECK_ROW * b, b, solid);
        }
        var o = SpriteData.GUEST_OVER[id];
        if (o >= 0) {
            var over = SpriteData.OVER[o];
            draw(dc, decode(over[0]), over[4], x + ((SpriteData.CELL - over[1]) / 2) * b,
                 y + (SpriteData.HEAD_TOP[sp] - over[2] + over[3]) * b, b, solid);
        }
    }

    // Up to 16 colours, the first one transparent
    function palette(id) {
        var out = [Graphics.COLOR_TRANSPARENT];
        if (id == MAIN_KEY) { return merge(out, SpriteData.MAIN_PAL); }
        merge(out, SpriteData.GUEST_PAL[id]);
        if (SpriteData.GUEST_NECK[id] >= 0) { merge(out, SpriteData.NECK[SpriteData.GUEST_NECK[id]][3]); }
        if (SpriteData.GUEST_OVER[id] >= 0) { merge(out, SpriteData.OVER[SpriteData.GUEST_OVER[id]][4]); }
        return out;
    }

    function merge(out, colors) {
        for (var i = 0; i < colors.size(); i++) {
            if (out.indexOf(colors[i]) < 0) { out.add(colors[i]); }
        }
        return out;
    }

    function bake(id, b) {
        var main = (id == MAIN_KEY);
        var w = (main ? SpriteData.MAIN_W : SpriteData.CELL) * b;
        var h = (main ? SpriteData.MAIN_H : SpriteData.CELL + SpriteData.OVER_UP) * b;
        try {
            var ref = Graphics.createBufferedBitmap({:width => w, :height => h, :palette => palette(id)});
            var bmp = ref.get();
            if (bmp == null) { return false; }
            var bdc = bmp.getDc();
            bdc.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_TRANSPARENT);
            bdc.clear();
            if (main) {
                draw(bdc, decode(SpriteData.MAIN), SpriteData.MAIN_PAL, 0, 0, b, -1);
            } else {
                drawGuest(bdc, id, 0, SpriteData.OVER_UP * b, b, -1);
            }
            return ref;
        } catch (e) {
            return false;
        }
    }

    // Pool character with its feet at bottom. Falls back to direct drawing without a bitmap.
    function drawBather(dc, id, cx, bottom, b, blink) {
        var main = (id == MAIN_KEY);
        var ref = _bitmaps.get(id);
        var bmp = (ref == null || ref instanceof Boolean) ? null : ref.get();
        if (bmp == null && !(ref instanceof Boolean)) {
            // First time, or the system dropped the cached bitmap
            ref = bake(id, b);
            _bitmaps.put(id, ref);
            bmp = (ref instanceof Boolean) ? null : ref.get();
        }
        var w = main ? SpriteData.MAIN_W : SpriteData.CELL;
        var x = cx - (w * b) / 2;
        var y = bottom - (main ? SpriteData.MAIN_H : SpriteData.CELL) * b;
        if (bmp != null) {
            dc.drawBitmap(x, main ? y : y - SpriteData.OVER_UP * b, bmp);
        } else if (main) {
            draw(dc, decode(SpriteData.MAIN), SpriteData.MAIN_PAL, x, y, b, -1);
        } else {
            drawGuest(dc, id, x, y, b, -1);
        }
        if (blink) {
            if (main) {
                lid(dc, SpriteData.MAIN_EYE, SpriteData.MAIN_PAL, x, y, b);
            } else {
                var eye = SpriteData.EYES[GuestData.species(id)];
                var pal = SpriteData.GUEST_PAL[id];
                lid(dc, eye, pal, x, y, b);
                lid(dc, eye, pal, x + (SpriteData.CELL - 2 * eye[0] - eye[2]) * b, y, b);
            }
        }
    }

    // Closed eye: the lid colour with one dark line
    function lid(dc, eye, pal, x, y, b) {
        var ex = x + eye[0] * b;
        var ey = y + eye[1] * b;
        dc.setColor(pal[eye[4] - 1], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ex, ey, eye[2] * b, eye[3] * b);
        dc.setColor(pal[eye[5] - 1], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(ex, ey + (eye[3] / 2) * b, eye[2] * b, b);
    }

    // Drops bitmaps of guests that left the pool.
    function keepOnly(ids) {
        var keys = _bitmaps.keys();
        for (var i = 0; i < keys.size(); i++) {
            if (keys[i] != MAIN_KEY && ids.indexOf(keys[i]) < 0) { _bitmaps.remove(keys[i]); }
        }
    }
}
