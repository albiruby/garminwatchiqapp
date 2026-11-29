import Toybox.Lang;

// Coins buy passive gear and garden decorations. No levels, no equip slots.
module EconomyService {
    function buyEquip(eng as GameEngine, i as Number) as String or Null {
        if (eng.equip[i] == 1) { return "Already owned"; }
        if (eng.coins < ItemData.EQUIP_PRICE[i]) {
            return "Need " + (ItemData.EQUIP_PRICE[i] - eng.coins).toString() + " more coins";
        }
        eng.coins -= ItemData.EQUIP_PRICE[i];
        eng.equip[i] = 1;
        return null;
    }

    function buyDecor(eng as GameEngine, id as Number) as String or Null {
        if (eng.decor[id] == 1) { return "Already placed"; }
        if (eng.coins < ItemData.DECOR_PRICE[id]) {
            return "Need " + (ItemData.DECOR_PRICE[id] - eng.coins).toString() + " more coins";
        }
        eng.coins -= ItemData.DECOR_PRICE[id];
        eng.decor[id] = 1;
        return null;
    }

    function randomDecor(eng as GameEngine) as Number {
        var opts = [] as Array<Number>;
        for (var i = 0; i < ItemData.DECOR_COUNT; i++) {
            if (eng.decor[i] == 0) { opts.add(i); }
        }
        if (opts.size() == 0) { return -1; }
        return opts[Util.rnd(opts.size())];
    }
}
