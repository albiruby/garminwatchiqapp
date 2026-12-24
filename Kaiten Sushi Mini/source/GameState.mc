import Toybox.Lang;

//! Seluruh data yang disimpan (DR-001 s.d. DR-005).
class GameState {
    var sushiCoins as Number = 0;
    var lastStepDate as Number = 0;
    var lastRecordedSteps as Number = 0;
    var carrySteps as Number = 0;
    var carryCoinSteps as Number = 0;
    //! Posisi dalam putaran bahan kedua setiap paket.
    var packCursor as Number = 0;

    var ingredientStock as Array<Number> = [0, 0, 0, 0] as Array<Number>;
    //! Id menu per slot rel, -1 = kosong.
    var activeBeltPlates as Array<Number> = [-1, -1, -1, -1, -1, -1] as Array<Number>;
    //! Id tamu per kursi, -1 = kursi belum terbuka.
    var activeGuestIds as Array<Number> = [0, -1] as Array<Number>;
    var visitDishes as Array<Number> = [0, 0] as Array<Number>;

    var discoveredSushi as Array<Number> = [0, 0] as Array<Number>;
    var servedCount as Array<Number>;
    var discoveredGuests as Array<Number> = [1] as Array<Number>;
    var ownedDecor as Array<Number> = [0] as Array<Number>;
    var shownDecor as Array<Number> = [0] as Array<Number>;

    var hapticEnabled as Boolean = true;
    var masterSeen as Boolean = false;

    function initialize() {
        servedCount = new [GameData.SUSHI_COUNT] as Array<Number>;
        for (var i = 0; i < GameData.SUSHI_COUNT; i++) {
            servedCount[i] = 0;
        }
    }

    function sushiFound() as Number {
        return DexBits.count(discoveredSushi);
    }

    function hasStockFor(dish as Number) as Boolean {
        var need = GameData.recipe(dish);
        for (var i = 0; i < need.size(); i++) {
            if (ingredientStock[i] < need[i]) {
                return false;
            }
        }
        return true;
    }

    function platesOnBelt() as Number {
        var n = 0;
        for (var i = 0; i < activeBeltPlates.size(); i++) {
            if (activeBeltPlates[i] >= 0) {
                n++;
            }
        }
        return n;
    }

    function seatCount() as Number {
        return DexBits.isSet(ownedDecor, GameData.DECOR_HINOKI) ? 2 : 1;
    }

    function guestInvited(guest as Number) as Boolean {
        var decor = GameData.decorForGuest(guest);
        return decor < 0 || DexBits.isSet(ownedDecor, decor);
    }
}
