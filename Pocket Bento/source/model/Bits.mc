import Toybox.Lang;

//! Flag set stored as Numbers of 30 bits each (DR-004).
module Bits {
    const PER_WORD = 30;

    function test(mask as Array<Number>, index as Number) as Boolean {
        return (mask[index / PER_WORD] & (1 << (index % PER_WORD))) != 0;
    }

    function add(mask as Array<Number>, index as Number) as Void {
        mask[index / PER_WORD] = mask[index / PER_WORD] | (1 << (index % PER_WORD));
    }

    //! Flags set in [from, to).
    function count(mask as Array<Number>, from as Number, to as Number) as Number {
        var n = 0;
        for (var i = from; i < to; i++) {
            if (test(mask, i)) {
                n++;
            }
        }
        return n;
    }
}
