import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

//! Warna, font, dan bentuk dasar semua layar. Ukuran ditulis untuk layar 390 px lalu diskalakan.
module Ui {
    const WHITE = 0xFFFFFF;
    const MUTED = 0x9DA3BC;
    const GOLD = 0xFFC83D;
    const GREEN = 0x7CF06A;
    const RED = 0xFF6B78;
    const INSIDE = 0x07060C;
    const PANEL = 0x1C1A2A;
    const PANEL_ON = 0x4A3FA0;
    const SHADOW = 0x2B2840;

    var w as Number = 390;
    var cx as Number = 195;
    var micro as FontResource?;
    var body as FontResource?;
    var title as FontResource?;
    var painter as CauldronPainter?;

    function setup(dc as Dc) as Void {
        if (painter != null) {
            return;
        }
        w = dc.getWidth();
        cx = w / 2;
        micro = WatchUi.loadResource(Rez.Fonts.Micro) as FontResource;
        body = WatchUi.loadResource(Rez.Fonts.Body) as FontResource;
        title = WatchUi.loadResource(Rez.Fonts.Title) as FontResource;
        painter = new CauldronPainter(w);
        SlimeRenderer.load();
    }

    function px(n as Number) as Number {
        return n * w / 390;
    }

    //! Skala bulat sprite 32 px yang paling dekat dengan ukuran size di layar 390 px.
    function scale(size as Number) as Number {
        var k = (px(size) + SlimeRenderer.SIZE / 2) / SlimeRenderer.SIZE;
        return k < 1 ? 1 : k;
    }

    //! Latar layar tanpa animasi: bibir kuali dengan isi gelap.
    function backdrop(dc as Dc) as Void {
        (painter as CauldronPainter).drawRim(dc, StorageManager.state().cauldronTheme, INSIDE);
    }

    //! Lebar aman di dalam lingkaran untuk isi setinggi 2*half yang berpusat di y.
    function room(y as Number, half as Number) as Number {
        var r = (painter as CauldronPainter).innerRadius() - px(4);
        var a = (y - half - cx).abs();
        var b = (y + half - cx).abs();
        var d = a > b ? a : b;
        return d >= r ? 0 : 2 * Math.sqrt((r * r - d * d).toFloat()).toNumber();
    }

    function text(dc as Dc, x as Number, y as Number, font as FontResource?, color as Number, str as String) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font as FontResource, str, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Teks tengah dengan font terbesar yang muat di lengkungan layar (big = boleh ukuran judul).
    function fit(dc as Dc, y as Number, color as Number, str as String, big as Boolean) as Void {
        fitIn(dc, cx, y, room(y, px(11)), color, str, big);
    }

    function fitIn(dc as Dc, x as Number, y as Number, max as Number, color as Number, str as String, big as Boolean) as Void {
        var font = micro as FontResource;
        if (big && dc.getTextWidthInPixels(str, title as FontResource) <= max) {
            font = title as FontResource;
        } else if (dc.getTextWidthInPixels(str, body as FontResource) <= max) {
            font = body as FontResource;
        }
        text(dc, x, y, font, color, str);
    }

    //! Ikon + angka yang berpusat di x (0 koin, 1 stok bahan).
    function tally(dc as Dc, x as Number, y as Number, icon as Number, value as Number) as Void {
        var str = value < 10000 ? value.toString() : (value / 1000) + "k";
        var width = dc.getTextWidthInPixels(str, body as FontResource);
        SlimeRenderer.drawIcon(dc, icon, x - width / 2 - px(3), y, 2);
        text(dc, x + px(12), y, body, WHITE, str);
    }

    //! Nama slime dan satu baris keterangan di bawah gambarnya.
    function caption(dc as Dc, id as Number, detail as String) as Void {
        text(dc, cx, px(236), micro, WHITE, Names.slime(SlimeCodec.elementOf(id), SlimeCodec.shapeOf(id)));
        text(dc, cx, px(256), micro, MUTED, detail);
    }

    //! Kartu slime milik pemain (Detail dan Showcase): nomor (emas bila Shiny), ekspresi, gambar, nama, topping.
    function card(dc as Dc, id as Number) as Void {
        var shiny = StorageManager.state().ownsShiny(id);
        text(dc, cx, px(60), micro, shiny ? GOLD : MUTED, Names.number(id));
        text(dc, cx, px(84), micro, WHITE, Names.expression(id));
        var k = scale(128);
        var size = SlimeRenderer.SIZE * k;
        SlimeRenderer.draw(dc, id, shiny, 0, cx - size / 2, px(226) - size, k);
        caption(dc, id, Names.topping(id));
    }

    //! Panel bersudut piksel, berpusat di (x, y).
    function panel(dc as Dc, x as Number, y as Number, width as Number, height as Number, color as Number) as Void {
        var c = height < px(16) ? height / 4 : px(4);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - width / 2 + c, y - height / 2, width - 2 * c, height);
        dc.fillRectangle(x - width / 2, y - height / 2 + c, width, height - 2 * c);
    }

    //! Panah piksel: arah 0 atas, 1 bawah, 2 kiri, 3 kanan.
    function arrow(dc as Dc, x as Number, y as Number, dir as Number, color as Number) as Void {
        var b = px(4);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 3; i++) {
            var o = dir % 2 == 0 ? i - 1 : 1 - i;
            var span = (2 * i + 1) * b;
            if (dir < 2) {
                dc.fillRectangle(x - span / 2, y + o * b - b / 2, span, b);
            } else {
                dc.fillRectangle(x + o * b - b / 2, y - span / 2, b, span);
            }
        }
    }

    //! Tombol aksi. arrows menampilkan panah kiri-kanan untuk memilih aksi lain.
    function button(dc as Dc, y as Number, label as String, color as Number, arrows as Boolean) as Void {
        var half = px(20);
        var width = room(y, half);
        var gap = arrows ? px(20) : 0;
        var max = px(230);
        if (width > max) {
            width = max;
        }
        panel(dc, cx, y, width - 2 * gap, half * 2, color);
        fitIn(dc, cx, y, width - 2 * gap - px(16), WHITE, label, false);
        if (arrows) {
            arrow(dc, cx - width / 2 + px(9), y, 2, MUTED);
            arrow(dc, cx + width / 2 - px(9), y, 3, MUTED);
        }
    }

    //! Arti ketukan pada tombol berpanah: -1 kiri, 1 kanan, 0 tombolnya, null di luar tombol.
    function hit(x as Number, y as Number, buttonY as Number) as Number? {
        if ((y - buttonY).abs() > px(30)) {
            return null;
        }
        if (x < cx - px(82)) {
            return -1;
        }
        return x > cx + px(82) ? 1 : 0;
    }

    function wrap(i as Number, n as Number) as Number {
        return (i % n + n) % n;
    }

    //! Baris daftar bergulir; offset 0 = baris terpilih.
    function row(dc as Dc, offset as Number, label as String, value as String) as Void {
        var y = cx + offset * px(80);
        if (offset == 0) {
            panel(dc, cx, y, room(y, px(36)), px(72), PANEL_ON);
            fitIn(dc, cx, y - px(16), room(y, px(36)) - px(20), WHITE, label, false);
            fitIn(dc, cx, y + px(16), room(y, px(36)) - px(20), GOLD, value, false);
        } else {
            fitIn(dc, cx, y - px(14), room(y, px(24)), MUTED, label, false);
            text(dc, cx, y + px(13), micro, MUTED, value);
        }
    }
}

//! Getaran; diam bila dimatikan di Setelan atau jam tidak mendukung.
module Haptics {
    function play(strength as Number, ms as Number) as Void {
        if (StorageManager.state().hapticEnabled && Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(strength, ms)] as Array<Attention.VibeProfile>);
        }
    }
}
