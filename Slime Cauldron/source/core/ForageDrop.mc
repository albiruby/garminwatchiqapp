import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

//! Hitungan langkah yang juga dipakai Glance; modul tersendiri agar memori Glance tetap kecil.
(:glance)
module ForageDrop {
    const STEPS = 200; // BR-001: langkah per drop

    //! Drop yang siap diklaim, dihitung tanpa mengubah data.
    function ready(steps as Number?, today as String, lastDate, lastSteps as Number, carry as Number) as Number {
        if (steps == null) {
            return 0;
        }
        var from = today.equals(lastDate) ? lastSteps : 0;
        return ((steps > from ? steps - from : 0) + carry) / STEPS;
    }

    //! Tanggal lokal YYYY-MM-DD (DR-002).
    function dateText(moment as Moment) as String {
        var d = Gregorian.info(moment, Time.FORMAT_SHORT);
        return Lang.format("$1$-$2$-$3$", [
            d.year.format("%04d"),
            (d.month as Number).format("%02d"),
            d.day.format("%02d")
        ]);
    }
}
