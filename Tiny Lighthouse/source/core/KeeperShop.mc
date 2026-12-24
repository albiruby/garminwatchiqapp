import Toybox.Lang;

//! Shop items: 0-3 lamps, 4-7 beach decor, 8-10 tower looks. All prices live here.
module KeeperShop {
    const FIRST_DECOR = 4;
    const FIRST_TOWER = 8;
    const ITEM_COUNT = 11;
    const PRICES = [0, 300, 600, 900, 120, 160, 200, 240, 0, 400, 700] as Array<Number>;

    enum Result { TOO_POOR, BOUGHT, SWITCHED }

    function isOwned(state as HarborState, item as Number) as Boolean {
        if (item < FIRST_DECOR) { return (state.lamps & (1 << item)) != 0; }
        if (item < FIRST_TOWER) { return (state.decorOwned & (1 << (item - FIRST_DECOR))) != 0; }
        return (state.towers & (1 << (item - FIRST_TOWER))) != 0;
    }

    function isActive(state as HarborState, item as Number) as Boolean {
        if (item < FIRST_DECOR) { return state.lamp == item; }
        if (item < FIRST_TOWER) { return (state.decorPlaced & (1 << (item - FIRST_DECOR))) != 0; }
        return state.tower == item - FIRST_TOWER;
    }

    //! Buy the item if needed, then put it to use. Owned decor toggles on and off.
    function choose(state as HarborState, item as Number) as Result {
        var result = SWITCHED;
        if (!isOwned(state, item)) {
            if (state.shells < PRICES[item]) { return TOO_POOR; }
            state.shells -= PRICES[item];
            result = BOUGHT;
        }
        if (item < FIRST_DECOR) {
            state.lamps |= 1 << item;
            state.lamp = item;
        } else if (item < FIRST_TOWER) {
            var bit = 1 << (item - FIRST_DECOR);
            state.decorOwned |= bit;
            state.decorPlaced ^= bit;
        } else {
            state.towers |= 1 << (item - FIRST_TOWER);
            state.tower = item - FIRST_TOWER;
        }
        return result;
    }

    //! Where the shop opens: the first item not owned yet, or 0.
    function firstUnowned(state as HarborState) as Number {
        for (var i = 0; i < ITEM_COUNT; i++) {
            if (!isOwned(state, i)) { return i; }
        }
        return 0;
    }
}
