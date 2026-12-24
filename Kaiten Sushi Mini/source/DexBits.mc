import Toybox.Application;
import Toybox.Lang;

//! Bitmask 30 bit per Number. Dipakai juga oleh Glance, jadi harus tetap kecil.
(:glance)
module DexBits {
    const BITS = 30;
    const SAVE_KEY = "save";
    const DEX_KEY = "discoveredSushiBitmask";

    function isSet(masks as Array<Number>, index as Number) as Boolean {
        return ((masks[index / BITS] >> (index % BITS)) & 1) == 1;
    }

    function mark(masks as Array<Number>, index as Number) as Void {
        masks[index / BITS] = masks[index / BITS] | (1 << (index % BITS));
    }

    function count(masks as Array<Number>) as Number {
        var total = 0;
        for (var i = 0; i < masks.size(); i++) {
            var m = masks[i];
            while (m != 0) {
                total += m & 1;
                m = m >> 1;
            }
        }
        return total;
    }

    //! Baca jumlah menu terbuka langsung dari Storage tanpa memuat GameState.
    function savedCount() as Number {
        var save = Application.Storage.getValue(SAVE_KEY);
        if (save instanceof Dictionary) {
            var masks = (save as Dictionary)[DEX_KEY];
            if (masks instanceof Array) {
                return count(masks as Array<Number>);
            }
        }
        return 0;
    }
}
