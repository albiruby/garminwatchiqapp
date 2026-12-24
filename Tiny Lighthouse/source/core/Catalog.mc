import Toybox.Lang;

//! Harbor Log layout: ids 0-19 creatures, 20-35 ships, 36-47 bottles.
//! The id is also the bit index in the save file, so never reorder entries.
(:glance)
module Catalog {
    const ENTRY_COUNT = 48;
    const FIRST_SHIP = 20;
    const FIRST_BOTTLE = 36;
    const LAMP_COUNT = 4;
    const BITS_PER_WORD = 30;
    const MAX_VISITORS = 3;
    const EMPTY = -1;

    //! BR-004: 4 lamps x 12 entries (5 creatures + 4 ships + 3 bottles each).
    function lampOf(id as Number) as Number {
        if (id < FIRST_SHIP) { return id / 5; }
        if (id < FIRST_BOTTLE) { return (id - FIRST_SHIP) / 4; }
        return (id - FIRST_BOTTLE) / 3;
    }

    function isBottle(id as Number) as Boolean {
        return id >= FIRST_BOTTLE;
    }

    //! First entry of a Harbor Log tab. Tab 3 is the end marker.
    function tabStart(tab as Number) as Number {
        if (tab <= 0) { return 0; }
        if (tab == 1) { return FIRST_SHIP; }
        return tab == 2 ? FIRST_BOTTLE : ENTRY_COUNT;
    }

    function isLogged(log as Array<Number>, id as Number) as Boolean {
        return (log[id / BITS_PER_WORD] & (1 << (id % BITS_PER_WORD))) != 0;
    }

    function setLogged(log as Array<Number>, id as Number) as Void {
        log[id / BITS_PER_WORD] = log[id / BITS_PER_WORD] | (1 << (id % BITS_PER_WORD));
    }

    //! Logged entries in [from, to).
    function countLogged(log as Array<Number>, from as Number, to as Number) as Number {
        var n = 0;
        for (var id = from; id < to; id++) {
            if (isLogged(log, id)) { n++; }
        }
        return n;
    }
}
