import Toybox.Lang;
import Toybox.WatchUi;

//! Nama komponen sesuai bahasa jam.
module Names {
    const CATEGORIES = [
        [Rez.Strings.El0, Rez.Strings.El1, Rez.Strings.El2, Rez.Strings.El3, Rez.Strings.El4, Rez.Strings.El5,
         Rez.Strings.El6, Rez.Strings.El7, Rez.Strings.El8, Rez.Strings.El9, Rez.Strings.El10, Rez.Strings.El11],
        [Rez.Strings.Sh0, Rez.Strings.Sh1, Rez.Strings.Sh2, Rez.Strings.Sh3, Rez.Strings.Sh4, Rez.Strings.Sh5],
        [Rez.Strings.Tp0, Rez.Strings.Tp1, Rez.Strings.Tp2, Rez.Strings.Tp3, Rez.Strings.Tp4, Rez.Strings.Tp5,
         Rez.Strings.Tp6, Rez.Strings.Tp7, Rez.Strings.Tp8, Rez.Strings.Tp9, Rez.Strings.Tp10, Rez.Strings.Tp11],
        [Rez.Strings.LuckyCharm]
    ];
    const EXPRESSIONS = [Rez.Strings.Ex0, Rez.Strings.Ex1, Rez.Strings.Ex2, Rez.Strings.Ex3];
    const RANKS = [Rez.Strings.Rk0, Rez.Strings.Rk1, Rez.Strings.Rk2, Rez.Strings.Rk3, Rez.Strings.Rk4, Rez.Strings.Rk5];
    const THEMES = [Rez.Strings.Th0, Rez.Strings.Th1, Rez.Strings.Th2];
    const ACTIONS = [Rez.Strings.Ac0, Rez.Strings.Ac1, Rez.Strings.Ac2, Rez.Strings.Ac3, Rez.Strings.Ac4];

    function get(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function fill(id as ResourceId, value) as String {
        return Lang.format(get(id), [value]);
    }

    //! Nama bahan: kategori 0 elemen, 1 bentuk, 2 topping, 3 Lucky Charm.
    function item(category as Number, index as Number) as String {
        return get(CATEGORIES[category][index] as ResourceId);
    }

    //! "Galaxy Cat-Eared" / "Telinga Kucing Galaksi"
    function slime(element as Number, shape as Number) as String {
        return Lang.format(get(Rez.Strings.SlimeName), [item(0, element), item(1, shape)]);
    }

    function topping(id as Number) as String {
        return item(2, SlimeCodec.toppingOf(id));
    }

    function expression(id as Number) as String {
        return get(EXPRESSIONS[SlimeCodec.expressionOf(id)] as ResourceId);
    }

    function number(id as Number) as String {
        return "#" + id.format("%04d");
    }
}
