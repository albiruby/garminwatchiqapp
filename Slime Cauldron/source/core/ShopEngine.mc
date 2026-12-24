import Toybox.Lang;

//! FR-008, BR-010.
module ShopEngine {
    const CHARM = 3; // kategori 0..2 = elemen, cetakan, topping
    const PRICES = [30, 30, 30, 60];

    function itemCount(s as GameState, category as Number) as Number {
        return category == CHARM ? 1 : s.stock[category].size();
    }

    function owned(s as GameState, category as Number, index as Number) as Number {
        return category == CHARM ? s.luckyCharms : s.stock[category][index];
    }

    function buy(s as GameState, category as Number, index as Number) as Boolean {
        var price = PRICES[category];
        if (s.jellyCoins < price) {
            return false;
        }
        s.jellyCoins -= price;
        if (category == CHARM) {
            s.luckyCharms += 1;
        } else {
            s.stock[category][index] += 1;
        }
        return true;
    }
}
