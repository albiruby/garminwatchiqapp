import Toybox.Lang;

//! Keadaan game di RAM. Nama field sama dengan kunci Storage di PRD 10.2.
class GameState {
    // DR-002
    var jellyCoins as Number = 0;
    var luckyCharms as Number = 0;
    var lastStepDate as String = "";
    var lastRecordedSteps as Number = 0;
    var carryDropSteps as Number = 0;
    var carryCoinSteps as Number = 0;
    var nonShinyStreak as Number = 0;
    // DR-003: [elemen, bentuk, topping]
    var stock as Array< Array<Number> >;
    // DR-004
    var slimeBitmask as Array<Number>;
    var shinyBitmask as Array<Number>;
    var totalDiscoveredCount as Number = 0;
    // DR-005
    var buddySlimeId as Number = -1;
    var showcaseIds as Array<Number>;
    // DR-006
    var hapticEnabled as Boolean = true;
    var cauldronTheme as Number = 0;
    var streakDays as Number = 0;

    function initialize() {
        stock = [
            zeros(SlimeCodec.ELEMENTS),
            zeros(SlimeCodec.SHAPES),
            zeros(SlimeCodec.TOPPINGS)
        ] as Array< Array<Number> >;
        slimeBitmask = BitmaskStore.create(SlimeCodec.TOTAL);
        shinyBitmask = BitmaskStore.create(SlimeCodec.TOTAL);
        showcaseIds = [] as Array<Number>;
    }

    private function zeros(n as Number) as Array<Number> {
        var a = new [n] as Array<Number>;
        for (var i = 0; i < n; i++) {
            a[i] = 0;
        }
        return a;
    }

    function owns(id as Number) as Boolean {
        return BitmaskStore.isSet(slimeBitmask, id);
    }

    function ownsShiny(id as Number) as Boolean {
        return BitmaskStore.isSet(shinyBitmask, id);
    }

    function ingredientCount() as Number {
        var n = 0;
        for (var k = 0; k < stock.size(); k++) {
            for (var i = 0; i < stock[k].size(); i++) {
                n += stock[k][i];
            }
        }
        return n;
    }
}
