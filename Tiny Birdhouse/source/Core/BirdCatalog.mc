import Toybox.Lang;
import Toybox.WatchUi;

// 40 birds: ids 0-13 morning, 14-27 afternoon, 28-39 night.
module BirdCatalog {
    const COUNT = 40;
    const SEEDS = 4;     // 0 sunflower, 1 berries, 2 nuts, 3 nectar
    const DECORS = 6;    // 0 sakura, 1 wind chime, 2 lantern, 3 moss nest, 4 wreath, 5 bird bath

    const SEED_OF = [
        0, 1, 0, 2, 0, 1, 2, 3, 0, 1, 3, 3, 2, 1,
        0, 0, 0, 1, 2, 2, 2, 3, 3, 1, 2, 3, 1, 3,
        0, 2, 3, 1, 2, 0, 2, 1, 0, 3, 1, 3
    ];
    // Decor a rare bird needs, -1 for common birds.
    const DECOR_OF = [
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 3, 4,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 5, 1,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 2, 2
    ];

    const SEED_PRICE = [2, 10, 12, 15];
    const DECOR_PRICE = [120, 100, 150, 80, 80, 120];

    function periodOf(id) {
        if (id < 14) { return 0; }
        if (id < 28) { return 1; }
        return 2;
    }

    // 0 morning 05:00-11:59, 1 afternoon 12:00-18:59, 2 night 19:00-04:59
    function periodAt(hour) {
        if (hour >= 5 && hour < 12) { return 0; }
        if (hour >= 12 && hour < 19) { return 1; }
        return 2;
    }

    function isRare(id) {
        return DECOR_OF[id] >= 0;
    }

    function str(res) {
        return WatchUi.loadResource(res) as String;
    }

    function name(id) {
        var ids = [
            Rez.Strings.B00, Rez.Strings.B01, Rez.Strings.B02, Rez.Strings.B03, Rez.Strings.B04,
            Rez.Strings.B05, Rez.Strings.B06, Rez.Strings.B07, Rez.Strings.B08, Rez.Strings.B09,
            Rez.Strings.B10, Rez.Strings.B11, Rez.Strings.B12, Rez.Strings.B13, Rez.Strings.B14,
            Rez.Strings.B15, Rez.Strings.B16, Rez.Strings.B17, Rez.Strings.B18, Rez.Strings.B19,
            Rez.Strings.B20, Rez.Strings.B21, Rez.Strings.B22, Rez.Strings.B23, Rez.Strings.B24,
            Rez.Strings.B25, Rez.Strings.B26, Rez.Strings.B27, Rez.Strings.B28, Rez.Strings.B29,
            Rez.Strings.B30, Rez.Strings.B31, Rez.Strings.B32, Rez.Strings.B33, Rez.Strings.B34,
            Rez.Strings.B35, Rez.Strings.B36, Rez.Strings.B37, Rez.Strings.B38, Rez.Strings.B39
        ];
        return str(ids[id]);
    }

    function seedName(i) {
        return str([Rez.Strings.Seed0, Rez.Strings.Seed1, Rez.Strings.Seed2, Rez.Strings.Seed3][i]);
    }

    function decorName(i) {
        return str([Rez.Strings.Decor0, Rez.Strings.Decor1, Rez.Strings.Decor2,
                    Rez.Strings.Decor3, Rez.Strings.Decor4, Rez.Strings.Decor5][i]);
    }

    function periodName(i) {
        return str([Rez.Strings.Period0, Rez.Strings.Period1, Rez.Strings.Period2][i]);
    }
}
