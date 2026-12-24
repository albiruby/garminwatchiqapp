import Toybox.Lang;

//! Bitmask koleksi (DR-004): tiap Number menyimpan 30 slot.
(:glance)
module BitMask {
    const BITS = 30;

    function contains(mask as Array<Number>, id as Number) as Boolean {
        return (mask[id / BITS] & (1 << (id % BITS))) != 0;
    }

    function set(mask as Array<Number>, id as Number) as Void {
        mask[id / BITS] = mask[id / BITS] | (1 << (id % BITS));
    }

    function count(mask as Array<Number>) as Number {
        var n = 0;
        for (var i = 0; i < mask.size(); i++) {
            var v = mask[i];
            while (v != 0) {
                v = v & (v - 1);
                n++;
            }
        }
        return n;
    }

    //! Jumlah id yang aktif pada rentang [from, from + len).
    function countRange(mask as Array<Number>, from as Number, len as Number) as Number {
        var n = 0;
        for (var id = from; id < from + len; id++) {
            if (contains(mask, id)) {
                n++;
            }
        }
        return n;
    }
}
