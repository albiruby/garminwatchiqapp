import Toybox.Lang;

//! Star Atlas bitmask (DR-004): 2 integers x 30 bits, object ids 1..48.
(:glance)
module Atlas {
    const TOTAL = 48;
    const PER_LAYER = 12;
    const BITS = 30;

    function contains(mask as Array<Number>, id as Number) as Boolean {
        var bit = id - 1;
        return (mask[bit / BITS] & (1 << (bit % BITS))) != 0;
    }

    function add(mask as Array<Number>, id as Number) as Void {
        var bit = id - 1;
        mask[bit / BITS] = mask[bit / BITS] | (1 << (bit % BITS));
    }

    function count(mask as Array<Number>) as Number {
        var n = 0;
        for (var id = 1; id <= TOTAL; id++) {
            if (contains(mask, id)) {
                n++;
            }
        }
        return n;
    }

    //! Lens layer (1..4) an object belongs to.
    function layerOf(id as Number) as Number {
        return (id - 1) / PER_LAYER + 1;
    }

    //! The last three objects of each layer are rare.
    function isRare(id as Number) as Boolean {
        return (id - 1) % PER_LAYER >= 9;
    }
}
