import Toybox.Lang;

//! BR-002: pemetaan 1-ke-1 antara 4 komponen dan slimeId 0..3455.
(:glance)
module SlimeCodec {
    const ELEMENTS = 12;
    const SHAPES = 6;
    const TOPPINGS = 12;
    const EXPRESSIONS = 4;
    const PER_ALBUM = 288; // 6 bentuk * 12 topping * 4 ekspresi
    const TOTAL = 3456;    // 12 album

    function encode(element as Number, shape as Number, topping as Number, expression as Number) as Number {
        return ((element * SHAPES + shape) * TOPPINGS + topping) * EXPRESSIONS + expression;
    }

    function elementOf(id as Number) as Number {
        return id / PER_ALBUM;
    }

    function shapeOf(id as Number) as Number {
        return (id / (TOPPINGS * EXPRESSIONS)) % SHAPES;
    }

    function toppingOf(id as Number) as Number {
        return (id / EXPRESSIONS) % TOPPINGS;
    }

    function expressionOf(id as Number) as Number {
        return id % EXPRESSIONS;
    }
}
