import Toybox.Lang;

//! The 24 gear items: ids 0-7 jackets, 8-15 hats, 16-23 poles.
//! Ids are stored in the save file: never reorder them.
(:glance)
module GearCatalog {
    const COUNT = 24;
    const SLOT_COUNT = 3;
    const ITEMS_PER_SLOT = 8;

    enum {
        SLOT_JACKET = 0,
        SLOT_HAT = 1,
        SLOT_POLE = 2
    }

    //! Same price ladder in every slot. 3 x 640 = 1920 coins, exactly what
    //! the 12 peaks pay out.
    const SLOT_PRICES as Array<Number> = [20, 40, 50, 70, 80, 100, 120, 160];

    function isValid(gearId as Number) as Boolean {
        return gearId >= 0 && gearId < COUNT;
    }

    function slotOf(gearId as Number) as Number {
        return gearId / ITEMS_PER_SLOT;
    }

    function price(gearId as Number) as Number {
        return SLOT_PRICES[gearId % ITEMS_PER_SLOT];
    }
}
