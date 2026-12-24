import Toybox.Lang;

//! BR-003: koleksi disimpan sebagai array Number, 30 bit per kata agar tidak menyentuh sign bit.
module BitmaskStore {
    const BITS = 30;
    const FULL = 0x3FFFFFFF;

    function create(total as Number) as Array<Number> {
        var words = new [(total + BITS - 1) / BITS] as Array<Number>;
        for (var i = 0; i < words.size(); i++) {
            words[i] = 0;
        }
        return words;
    }

    function isSet(words as Array<Number>, id as Number) as Boolean {
        return (words[id / BITS] & (1 << (id % BITS))) != 0;
    }

    function set(words as Array<Number>, id as Number) as Void {
        var w = id / BITS;
        words[w] = words[w] | (1 << (id % BITS));
    }

    //! Banyak bit menyala dalam satu kata 30 bit.
    function popcount(word as Number) as Number {
        var x = word - ((word >> 1) & 0x55555555);
        x = (x & 0x33333333) + ((x >> 2) & 0x33333333);
        x = (x + (x >> 4)) & 0x0F0F0F0F;
        x = x + (x >> 8);
        x = x + (x >> 16);
        return x & 0x3F;
    }

    //! Banyak bit menyala pada rentang id [from, to).
    function countRange(words as Array<Number>, from as Number, to as Number) as Number {
        var total = 0;
        var id = from;
        while (id < to) {
            var w = id / BITS;
            var end = (w + 1) * BITS;
            if (end > to) {
                end = to;
            }
            var width = end - id;
            var mask = width == BITS ? FULL : (1 << width) - 1;
            total += popcount((words[w] >> (id % BITS)) & mask);
            id = end;
        }
        return total;
    }

    //! Pulihkan data Storage per kata: kata rusak menjadi 0, kata lain dipertahankan (PRD 10.3).
    function sanitize(raw as Object?, total as Number) as Array<Number> {
        var words = create(total);
        if (raw instanceof Lang.Array) {
            for (var i = 0; i < words.size() && i < raw.size(); i++) {
                var v = raw[i];
                if (v instanceof Lang.Number && v >= 0 && v <= FULL) {
                    words[i] = v;
                }
            }
        }
        var last = words.size() - 1;
        var used = total - last * BITS;
        if (used < BITS) {
            words[last] = words[last] & ((1 << used) - 1);
        }
        return words;
    }
}
