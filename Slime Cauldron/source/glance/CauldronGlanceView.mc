import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

//! SCR-00: kuali ngebul + mini Buddy, digambar prosedural tanpa bitmap (FR-009).
//! Berdiri sendiri dari renderer utama supaya memori Glance tetap kecil.
(:glance)
class CauldronGlanceView extends WatchUi.GlanceView {
    // per elemen: badan, tepi, mata (sama dengan resources/jsonData/palettes.json)
    private const TONES = [
        [0x3DB8F5, 0x154A8C, 0x0F2440], [0xFF7D1C, 0x8A240A, 0x4A0F04], [0x98C64E, 0x35591A, 0x1F330D],
        [0xEE4E97, 0x6B1242, 0x3D0824], [0x4D38AE, 0x3A2C94, 0xFFFFFF], [0xF9BD2C, 0x85500A, 0x4A2A04],
        [0xC5F2FC, 0x4A93B3, 0x1C4456], [0x8C5C38, 0x4F2F1A, 0xFFF1DC], [0xFFBFD5, 0xB34F74, 0x5C1F36],
        [0xEFF1FB, 0x8087AD, 0x343954], [0x4B2A2F, 0xB32A17, 0xFFE08A], [0xDCCBFF, 0x6A58A0, 0x33245C]
    ];
    // per bentuk: x,y,lebar,tinggi di kisi 20x24, lalu baris mata di akhir
    private const FORMS = [
        [6, 3, 8, 1, 4, 4, 12, 2, 3, 6, 14, 8, 7],
        [5, 7, 10, 1, 2, 8, 16, 6, 9],
        [4, 2, 2, 2, 14, 2, 2, 2, 4, 4, 12, 2, 3, 6, 14, 8, 7],
        [7, 0, 6, 1, 5, 1, 10, 6, 4, 7, 12, 7, 4],
        [7, 2, 6, 1, 6, 3, 8, 4, 1, 7, 18, 3, 3, 10, 14, 4, 5],
        [4, 3, 12, 11, 6]
    ];

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var h = dc.getHeight();
        var name = WatchUi.loadResource(Rez.Strings.AppName) as String;
        var k = h * 9 / 10 / 24;
        while (k > 2 && 24 * k + dc.getTextWidthInPixels(name, Graphics.FONT_XTINY) > dc.getWidth()) {
            k -= 1; // kuali mengecil agar nama app muat di sampingnya
        }
        if (k < 1) {
            k = 1;
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.clear();
        drawCauldron(dc, h / 2 - 12 * k, k);

        var x = 24 * k;
        var found = number("totalDiscoveredCount", 0);
        var drops = ForageDrop.ready(ActivityMonitor.getInfo().steps, ForageDrop.dateText(Time.now()),
            Application.Storage.getValue("lastStepDate"), number("lastRecordedSteps", 0), number("carryDropSteps", 0));
        var badge = drops > 0 ? " +" + drops * 3 : ""; // bahan siap diklaim
        var progress = found + "/" + SlimeCodec.TOTAL;
        if (dc.getTextWidthInPixels(progress + badge, Graphics.FONT_XTINY) > dc.getWidth() - x) {
            progress = found.toString(); // area sempit: jumlah koleksi saja
        }
        line(dc, x, h * 3 / 10, name, Graphics.COLOR_WHITE, "");
        line(dc, x, h * 7 / 10, progress, 0xFFC83D, badge);
    }

    //! Satu baris teks rata kiri dengan font yang muat; badge ditulis hijau di belakangnya.
    private function line(dc as Dc, x as Number, y as Number, str as String, color as Number, badge as String) as Void {
        var left = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        var font = Graphics.FONT_GLANCE;
        if (dc.getTextWidthInPixels(str + badge, font) > dc.getWidth() - x || dc.getFontHeight(font) > dc.getHeight() * 45 / 100) {
            font = Graphics.FONT_XTINY;
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, str, left);
        dc.setColor(0x7CF06A, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + dc.getTextWidthInPixels(str, font), y, font, badge, left);
    }

    private function number(key as String, fallback as Number) as Number {
        var v = Application.Storage.getValue(key);
        return v instanceof Lang.Number ? v : fallback;
    }

    private function drawCauldron(dc as Dc, top as Number, k as Number) as Void {
        var id = number("buddySlimeId", -1);
        if (id >= 0 && id < SlimeCodec.TOTAL) {
            var tone = TONES[SlimeCodec.elementOf(id)] as Array<Number>;
            var form = FORMS[SlimeCodec.shapeOf(id)] as Array<Number>;
            for (var pass = 0; pass < 2; pass++) { // tepi dulu, lalu isi yang menyusut 1 piksel
                dc.setColor(tone[1 - pass], Graphics.COLOR_TRANSPARENT);
                for (var i = 0; i + 3 < form.size(); i += 4) {
                    var o = pass == 0 ? k : 0;
                    dc.fillRectangle(form[i] * k - o, top + form[i + 1] * k - o + k, form[i + 2] * k + 2 * o, form[i + 3] * k + 2 * o);
                }
            }
            var eye = top + (form[form.size() - 1] + 1) * k;
            dc.setColor(tone[2], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(7 * k, eye, k, 2 * k);
            dc.fillRectangle(12 * k, eye, k, 2 * k);
            dc.fillRectangle(9 * k, eye + 3 * k, 2 * k, k);
        } else { // belum ada Buddy: uap kuali
            dc.setColor(0x64932F, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(5 * k, top + 8 * k, 3 * k, 3 * k);
            dc.fillRectangle(11 * k, top + 5 * k, 2 * k, 2 * k);
            dc.fillRectangle(14 * k, top + 9 * k, 2 * k, 2 * k);
            dc.fillRectangle(8 * k, top + 2 * k, k, k);
        }
        dc.setColor(0x8C95B8, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, top + 13 * k, 20 * k, 2 * k);
        dc.setColor(0x434860, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(k, top + 15 * k, 18 * k, 5 * k);
        dc.fillRectangle(2 * k, top + 20 * k, 16 * k, 2 * k);
        dc.setColor(0x6E7694, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(3 * k, top + 16 * k, k, 3 * k);
        dc.setColor(0x2A2D3B, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(3 * k, top + 22 * k, 3 * k, 2 * k);
        dc.fillRectangle(14 * k, top + 22 * k, 3 * k, 2 * k);
    }
}
