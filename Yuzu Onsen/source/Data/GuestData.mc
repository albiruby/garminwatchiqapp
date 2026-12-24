import Toybox.Lang;

// When each guest visits. Three guests per species, in the order of GUESTS in
// tools/sprite_art.py. A guest needs every condition it lists; -1 or 0 means "any".
module GuestData {
    const COUNT = 36;

    // Time bits: 1 morning, 2 day, 4 evening, 8 night
    const TIME = [
        15, 15, 15,   // Towel Capy, Blossom Capy, Scarf Capy
        3, 7, 15,     // Pond Frog, Straw Frog, Golden Frog
        9, 12, 15,    // Snow Monkey, Towel Monkey, Elder Monkey
        6, 15, 12,    // River Otter, Yuzu Otter, Festival Otter
        12, 15, 15,   // Tanuki, Leaf Tanuki, Tea Tanuki
        7, 15, 15,    // Rubber Duck, Captain Duck, Royal Duck
        9, 15, 8,     // Towel Cat, Lucky Cat, Midnight Cat
        9, 8, 15,     // Snow Rabbit, Moon Rabbit, Petal Rabbit
        6, 15, 8,     // Red Panda, Maple Panda, Sleepy Panda
        3, 15, 1,     // Scarf Penguin, Sunny Penguin, Petal Penguin
        3, 12, 12,    // Bear Cub, Yuzu Bear, Festival Bear
        12, 8, 15     // Shrine Fox, White Fox, New Year Fox
    ];

    // DecorData id
    const DECOR = [
        -1, 2, -1,
        -1, 4, 9,
        -1, -1, 5,
        -1, -1, 8,
        -1, -1, 7,
        -1, 1, -1,
        -1, 9, 0,
        -1, -1, -1,
        3, -1, 5,
        -1, 8, -1,
        -1, -1, -1,
        6, 6, -1
    ];

    // SnackData id
    const SNACK = [
        -1, -1, -1,
        -1, -1, 0,
        -1, 1, -1,
        -1, 0, -1,
        -1, -1, 2,
        -1, -1, -1,
        -1, -1, -1,
        -1, 1, 3,
        -1, 2, -1,
        -1, -1, -1,
        1, 0, -1,
        -1, 3, -1
    ];

    // DayClock season: 0 spring, 1 summer, 2 autumn, 3 winter
    const SEASON = [
        -1, -1, 3,
        -1, -1, -1,
        -1, -1, 3,
        -1, -1, -1,
        -1, 2, -1,
        -1, -1, -1,
        -1, -1, -1,
        -1, -1, 0,
        -1, 2, -1,
        3, 1, 0,
        -1, -1, 1,
        -1, -1, -1
    ];

    // DayClock special bits: 1 weekend, 2 New Year
    const SPECIAL = [
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2
    ];

    // Everyday guests 10; the more a guest asks for, the likelier it comes once it is all there
    const WEIGHT = [
        10, 16, 14,
        10, 16, 24,
        10, 18, 22,
        10, 18, 16,
        10, 14, 24,
        10, 16, 20,
        10, 16, 18,
        10, 20, 24,
        16, 22, 18,
        14, 22, 16,
        18, 18, 14,
        16, 24, 40
    ];

    function species(id) {
        return id / 3;
    }

    function nameRes(id) {
        var r = [
            Rez.Strings.G00, Rez.Strings.G01, Rez.Strings.G02, Rez.Strings.G03, Rez.Strings.G04, Rez.Strings.G05,
            Rez.Strings.G06, Rez.Strings.G07, Rez.Strings.G08, Rez.Strings.G09, Rez.Strings.G10, Rez.Strings.G11,
            Rez.Strings.G12, Rez.Strings.G13, Rez.Strings.G14, Rez.Strings.G15, Rez.Strings.G16, Rez.Strings.G17,
            Rez.Strings.G18, Rez.Strings.G19, Rez.Strings.G20, Rez.Strings.G21, Rez.Strings.G22, Rez.Strings.G23,
            Rez.Strings.G24, Rez.Strings.G25, Rez.Strings.G26, Rez.Strings.G27, Rez.Strings.G28, Rez.Strings.G29,
            Rez.Strings.G30, Rez.Strings.G31, Rez.Strings.G32, Rez.Strings.G33, Rez.Strings.G34, Rez.Strings.G35
        ];
        return r[id];
    }

    function noteRes(id) {
        var r = [
            Rez.Strings.N00, Rez.Strings.N01, Rez.Strings.N02, Rez.Strings.N03, Rez.Strings.N04, Rez.Strings.N05,
            Rez.Strings.N06, Rez.Strings.N07, Rez.Strings.N08, Rez.Strings.N09, Rez.Strings.N10, Rez.Strings.N11,
            Rez.Strings.N12, Rez.Strings.N13, Rez.Strings.N14, Rez.Strings.N15, Rez.Strings.N16, Rez.Strings.N17,
            Rez.Strings.N18, Rez.Strings.N19, Rez.Strings.N20, Rez.Strings.N21, Rez.Strings.N22, Rez.Strings.N23,
            Rez.Strings.N24, Rez.Strings.N25, Rez.Strings.N26, Rez.Strings.N27, Rez.Strings.N28, Rez.Strings.N29,
            Rez.Strings.N30, Rez.Strings.N31, Rez.Strings.N32, Rez.Strings.N33, Rez.Strings.N34, Rez.Strings.N35
        ];
        return r[id];
    }

    function visitText(n) {
        return (n == 1) ? Ui.str(Rez.Strings.Visit) : Lang.format(Ui.str(Rez.Strings.Visits), [n]);
    }

    // "Night + Bamboo Lantern". The short form leaves the time out when there is more to say.
    function hint(id, full) {
        var parts = [];
        if (SPECIAL[id] != 0) {
            parts.add(Ui.str(SPECIAL[id] == DayClock.WEEKEND ? Rez.Strings.Weekend : Rez.Strings.NewYear));
        }
        if (SEASON[id] >= 0) { parts.add(Ui.str(seasonRes(SEASON[id]))); }
        if (DECOR[id] >= 0) { parts.add(Ui.str(DecorData.nameRes(DECOR[id]))); }
        if (SNACK[id] >= 0) { parts.add(Ui.str(SnackData.nameRes(SNACK[id]))); }
        var s = "";
        if (TIME[id] != 15 && (full || parts.size() == 0)) { s = timeText(TIME[id]); }
        for (var i = 0; i < parts.size(); i++) {
            s = (s.length() == 0) ? parts[i] : s + " + " + parts[i];
        }
        return (s.length() == 0) ? Ui.str(Rez.Strings.AnyTime) : s;
    }

    function timeText(mask) {
        var res = [Rez.Strings.Morning, Rez.Strings.Day, Rez.Strings.Evening, Rez.Strings.Night];
        var s = "";
        for (var i = 0; i < 4; i++) {
            if ((mask & (1 << i)) != 0) {
                s = (s.length() == 0) ? Ui.str(res[i]) : s + "/" + Ui.str(res[i]);
            }
        }
        return s;
    }

    function seasonRes(season) {
        var r = [Rez.Strings.Spring, Rez.Strings.Summer, Rez.Strings.Autumn, Rez.Strings.Winter];
        return r[season];
    }
}
