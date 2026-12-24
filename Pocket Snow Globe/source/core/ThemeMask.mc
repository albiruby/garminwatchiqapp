import Toybox.Lang;

(:glance)
const THEME_COUNT = 36;

// Bitmask tema: 2 integer x 30 bit = 60 slot (DR-003).
(:glance)
module ThemeMask {
    const BITS = 30;

    function contains(mask as Array<Number>, id as Number) as Boolean {
        return (mask[id / BITS] & (1 << (id % BITS))) != 0;
    }

    function set(mask as Array<Number>, id as Number, on as Boolean) as Void {
        var bit = 1 << (id % BITS);
        var word = mask[id / BITS];
        mask[id / BITS] = on ? (word | bit) : (word & ~bit);
    }

    function count(mask as Array<Number>) as Number {
        var total = 0;
        for (var w = 0; w < mask.size(); w++) {
            for (var bits = mask[w]; bits != 0; bits &= bits - 1) {
                total++;
            }
        }
        return total;
    }
}
