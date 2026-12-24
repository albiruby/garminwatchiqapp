import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! FR-001: merakit slime dari komponen modular langsung saat digambar.
//! Data kotak dikemas 24 bit: x5 | y5 | (w-1)5 | (h-1)5 | warna4 (lihat tools/build_sprites.py).
module SlimeRenderer {
    const SIZE = 32;           // kanvas logis 32x32
    const STEPS = 4;           // langkah animasi bounce
    const SHINY_OUTLINE = 0xFFC93C;
    const SHINY_LIGHT = 0xFFF6C8;

    // langkah -> frame badan (0 normal, 1 squash) dan tinggi lompatan
    const STEP_FRAME = [0, 1, 0, 0];
    const STEP_HOP = [0, 0, 0, 2];
    // kilau Shiny: x,y titik tengah tanda plus, tiga per langkah
    const SPARKS = [
        [3, 8, 27, 13, 5, 25],
        [26, 6, 2, 17, 28, 24],
        [4, 11, 28, 18, 7, 4],
        [25, 9, 3, 21, 29, 27]
    ];

    var _bodies as Array = [];
    var _anchors as Array = [];
    var _slots as Array = [];
    var _stamps as Array = [];
    var _palettes as Array = [];
    var _toppings as Array = [];
    var _icons as Array = [];
    var _faces as Array = [];
    var _faceColors as Array = [];

    //! Muat data komponen sekali saja (sekitar 1.100 angka untuk seluruh 3.456 slime).
    function load() as Void {
        if (_bodies.size() > 0) {
            return;
        }
        _anchors = WatchUi.loadResource(Rez.JsonData.Anchors) as Array;
        _slots = WatchUi.loadResource(Rez.JsonData.Slots) as Array;
        _stamps = WatchUi.loadResource(Rez.JsonData.Stamps) as Array;
        _palettes = WatchUi.loadResource(Rez.JsonData.Palettes) as Array;
        _toppings = WatchUi.loadResource(Rez.JsonData.Toppings) as Array;
        _icons = WatchUi.loadResource(Rez.JsonData.Icons) as Array;
        _faces = WatchUi.loadResource(Rez.JsonData.Faces) as Array;
        _faceColors = WatchUi.loadResource(Rez.JsonData.FaceColors) as Array;
        _bodies = WatchUi.loadResource(Rez.JsonData.Bodies) as Array;
    }

    //! Gambar slime lengkap. (x, y) = pojok kiri atas kanvas, k = piksel layar per piksel sprite.
    function draw(dc as Dc, id as Number, shiny as Boolean, step as Number, x as Number, y as Number, k as Number) as Void {
        var element = SlimeCodec.elementOf(id);
        var shape = SlimeCodec.shapeOf(id);
        var frame = STEP_FRAME[step] as Number;
        var top = y - (STEP_HOP[step] as Number) * k;
        var pal = palette(element, shiny);
        body(dc, element, shape, frame, pal, x, top, k);

        var at = _anchors[shape][frame] as Array<Number>;
        var ink = [pal[5], pal[6], pal[7], _faceColors[0], _faceColors[1]] as Array<Number>;
        rects(dc, _faces[SlimeCodec.expressionOf(id)] as Array<Number>, x + at[2] * k, top + at[3] * k, k, ink, 0, 0);
        topping(dc, SlimeCodec.toppingOf(id), at, x, top, k, null);
        if (shiny) {
            sparkle(dc, step, x, y, k);
        }
    }

    //! Badan + pola elemen tanpa wajah (ikon Mixer, Shop, album).
    function drawBody(dc as Dc, element as Number, shape as Number, x as Number, y as Number, k as Number) as Void {
        body(dc, element, shape, 0, palette(element, false), x, y, k);
    }

    //! Siluet slime yang belum ditemukan.
    function drawSilhouette(dc as Dc, id as Number, x as Number, y as Number, k as Number, color as Number) as Void {
        var shape = SlimeCodec.shapeOf(id);
        var flat = new [16] as Array<Number>; // indeks warna 4 bit
        for (var i = 0; i < flat.size(); i++) {
            flat[i] = color;
        }
        rects(dc, _bodies[shape][0] as Array<Number>, x, y, k, flat, 0, 0);
        topping(dc, SlimeCodec.toppingOf(id), _anchors[shape][0] as Array<Number>, x, y, k, flat);
    }

    //! Topping saja, dipusatkan di (cx, cy).
    function drawTopping(dc as Dc, index as Number, cx as Number, cy as Number, k as Number) as Void {
        var t = _toppings[index] as Array;
        var w = t[3] as Number;
        var h = t[6] as Number;
        var colors = t[4] as Array<Number>;
        var parts = t[5] as Array<Number>;
        var y = cy - h * k / 2;
        if (t[0] == 2) { // sayap: sepasang
            rects(dc, parts, cx - (w + 1) * k, y, k, colors, 0, 0);
            rects(dc, parts, cx + k, y, k, colors, 0, w);
        } else {
            rects(dc, parts, cx - w * k / 2, y, k, colors, 0, 0);
        }
    }

    //! 0 koin, 1 botol bahan, 2 charm, 3 bintang, 4 centang; dipusatkan di (cx, cy).
    function drawIcon(dc as Dc, index as Number, cx as Number, cy as Number, k as Number) as Void {
        var i = _icons[index] as Array;
        rects(dc, i[3] as Array<Number>, cx - (i[0] as Number) * k / 2, cy - (i[1] as Number) * k / 2, k, i[2] as Array<Number>, 0, 0);
    }

    //! Warna utama elemen: 0 outline, 1 shade, 2 main, 3 light, 4 specular.
    function color(element as Number, tone as Number) as Number {
        return _palettes[element][tone] as Number;
    }

    function palette(element as Number, shiny as Boolean) as Array<Number> {
        var pal = _palettes[element] as Array<Number>;
        if (shiny) {
            pal = pal.slice(0, null) as Array<Number>;
            pal[0] = SHINY_OUTLINE;
            pal[3] = SHINY_LIGHT;
        }
        return pal;
    }

    function body(dc as Dc, element as Number, shape as Number, frame as Number, pal as Array<Number>,
                  x as Number, y as Number, k as Number) as Void {
        rects(dc, _bodies[shape][frame] as Array<Number>, x, y, k, pal, 0, 0);
        var slots = _slots[shape][frame] as Array<Number>;
        for (var i = 0; i < slots.size(); i++) {
            var s = slots[i];
            var stamp = _stamps[element][s >> 10] as Array<Number>;
            rects(dc, stamp, x + (s & 31) * k, y + ((s >> 5) & 31) * k, k, pal, 8, 0);
        }
    }

    function topping(dc as Dc, index as Number, at as Array<Number>, x as Number, y as Number, k as Number,
                     flat as Array<Number>?) as Void {
        var t = _toppings[index] as Array;
        var kind = t[0] as Number;
        var w = t[3] as Number;
        var colors = flat == null ? (t[4] as Array<Number>) : flat;
        var parts = t[5] as Array<Number>;
        var ax = at[kind * 2];
        var ty = y + (at[kind * 2 + 1] + (t[2] as Number)) * k;
        rects(dc, parts, x + (ax + (t[1] as Number)) * k, ty, k, colors, 0, 0);
        if (kind == 2) {
            rects(dc, parts, x + (SIZE - ax - w) * k, ty, k, colors, 0, w);
        }
    }

    function sparkle(dc as Dc, step as Number, x as Number, y as Number, k as Number) as Void {
        var p = SPARKS[step] as Array<Number>;
        for (var i = 0; i < 3; i++) {
            var sx = x + p[i * 2] * k;
            var sy = y + p[i * 2 + 1] * k;
            dc.setColor(i == 1 ? 0xFFFFFF : 0xFFE982, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(sx - k, sy, k * 3, k);
            dc.fillRectangle(sx, sy - k, k, k * 3);
        }
    }

    //! Gambar daftar kotak. base = geser indeks warna, mirror = lebar sprite bila dicerminkan.
    function rects(dc as Dc, list as Array<Number>, ox as Number, oy as Number, k as Number,
                   colors as Array<Number>, base as Number, mirror as Number) as Void {
        var last = -1;
        for (var i = 0; i < list.size(); i++) {
            var r = list[i];
            var c = colors[base + (r >> 20)];
            if (c != last) {
                dc.setColor(c, Graphics.COLOR_TRANSPARENT);
                last = c;
            }
            var w = ((r >> 10) & 31) + 1;
            var x = r & 31;
            if (mirror > 0) {
                x = mirror - x - w;
            }
            dc.fillRectangle(ox + x * k, oy + ((r >> 5) & 31) * k, w * k, (((r >> 15) & 31) + 1) * k);
        }
    }
}
