import Toybox.Lang;

//! 12 special sets (BR-003).
module ComboEngine {
    const BONUS = 30;

    //! @return set index 0..11, or -1 when the three dishes are not a set
    function find(carb as Number, main as Number, side as Number) as Number {
        for (var i = 0; i < GameData.SET_COUNT; i++) {
            if (GameData.SETS[i * 3] == carb && GameData.SETS[i * 3 + 1] == main
                    && GameData.SETS[i * 3 + 2] == side) {
                return i;
            }
        }
        return -1;
    }

    //! Checks the current box. The first discovery is saved and pays the bonus.
    //! @return set index if it was discovered just now, otherwise -1
    function discover() as Number {
        var set = find(Store.slots[0], Store.slots[1], Store.slots[2]);
        if (set < 0 || Store.hasSet(set)) {
            return -1;
        }
        Store.addSet(set);
        Store.addCoins(BONUS);
        return set;
    }
}
