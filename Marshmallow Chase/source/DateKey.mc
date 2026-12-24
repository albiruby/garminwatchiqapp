import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Kunci tanggal lokal "YYYY-MM-DD" (DR-002).
module DateKey {

    function fromMoment(moment as Time.Moment) as String {
        var info = Gregorian.info(moment, Time.FORMAT_SHORT);
        return format(info.year as Number, info.month as Number, info.day as Number);
    }

    function format(year as Number, month as Number, day as Number) as String {
        return year.format("%04d") + "-" + month.format("%02d") + "-" + day.format("%02d");
    }

    // Nomor hari berurutan, agar selisih antartanggal bisa dihitung.
    // Mengembalikan null bila formatnya rusak.
    function toDayNumber(key as String?) as Number? {
        if (key == null || key.length() != 10) {
            return null;
        }
        var year = (key.substring(0, 4) as String).toNumber();
        var month = (key.substring(5, 7) as String).toNumber();
        var day = (key.substring(8, 10) as String).toNumber();
        if (year == null || month == null || day == null || month < 1 || month > 12 || day < 1 || day > 31) {
            return null;
        }
        // Tahun dihitung mulai Maret supaya 29 Februari jatuh di akhir tahun.
        var y = month > 2 ? year : year - 1;
        var m = month > 2 ? month - 3 : month + 9;
        return 365 * y + y / 4 - y / 100 + y / 400 + (153 * m + 2) / 5 + day;
    }
}
