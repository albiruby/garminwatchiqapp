import Toybox.Lang;

//! Twelve upgrades in three groups. Choice 0 of every group is free and always owned;
//! the paid ones are bits 0..11 of ownedSkinsBitmask in the order rockets, flames, helmets.
module HangarLogic {
    enum {
        GROUP_ROCKET,
        GROUP_FLAME,
        GROUP_HELMET
    }

    //! Paid choices per group.
    const GROUP_SIZES = [5, 4, 3] as Array<Number>;
    //! All twelve cost 1,660 coins; collecting 24/24 souvenirs pays about 1,730.
    const PRICES = [
        100, 130, 160, 200, 250,
        80, 100, 130, 170,
        80, 110, 150
    ] as Array<Number>;

    //! Bit index of a paid choice (choice 1 and up).
    function upgradeIndex(group as Number, choice as Number) as Number {
        var index = choice - 1;
        for (var i = 0; i < group; i++) {
            index += GROUP_SIZES[i];
        }
        return index;
    }

    function price(group as Number, choice as Number) as Number {
        return choice == 0 ? 0 : PRICES[upgradeIndex(group, choice)];
    }

    function isOwned(state as GameState, group as Number, choice as Number) as Boolean {
        return choice == 0 || MissionLogic.hasBit(state.ownedSkinsBitmask, upgradeIndex(group, choice));
    }

    function activeChoice(state as GameState, group as Number) as Number {
        if (group == GROUP_ROCKET) {
            return state.activeRocketSkinId;
        }
        return group == GROUP_FLAME ? state.activeFlameId : state.activeHelmetId;
    }

    //! Equips a choice, buying it first when needed.
    //! @return false when there are not enough Star Coins; nothing changes then
    function select(state as GameState, group as Number, choice as Number) as Boolean {
        if (!isOwned(state, group, choice)) {
            var cost = price(group, choice);
            if (state.starCoins < cost) {
                return false;
            }
            state.starCoins -= cost;
            state.ownedSkinsBitmask |= 1 << upgradeIndex(group, choice);
        }
        if (group == GROUP_ROCKET) {
            state.activeRocketSkinId = choice;
        } else if (group == GROUP_FLAME) {
            state.activeFlameId = choice;
        } else {
            state.activeHelmetId = choice;
        }
        return true;
    }
}
