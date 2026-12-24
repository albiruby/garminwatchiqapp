import Toybox.Lang;

// Snacks, decor and pool themes. Prices are in Config, art is in SpriteData.
module SnackData {
    const COUNT = 4;   // Yuzu, Dango, Matcha, Sakura Petals

    function nameRes(id) {
        var r = [Rez.Strings.Snack0, Rez.Strings.Snack1, Rez.Strings.Snack2, Rez.Strings.Snack3];
        return r[id];
    }
}

module DecorData {
    const COUNT = 10;

    function nameRes(id) {
        var r = [Rez.Strings.Decor0, Rez.Strings.Decor1, Rez.Strings.Decor2, Rez.Strings.Decor3, Rez.Strings.Decor4,
                Rez.Strings.Decor5, Rez.Strings.Decor6, Rez.Strings.Decor7, Rez.Strings.Decor8, Rez.Strings.Decor9];
        return r[id];
    }
}

module ThemeData {
    const COUNT = 3;   // Mountain Rock, Hinoki Wood, Winter Snow
    const ROCK = 0;
    const HINOKI = 1;
    const SNOW = 2;

    function nameRes(id) {
        var r = [Rez.Strings.Theme0, Rez.Strings.Theme1, Rez.Strings.Theme2];
        return r[id];
    }
}
