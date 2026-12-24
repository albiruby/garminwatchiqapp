import Toybox.Lang;
import Toybox.WatchUi;

const PARTICLE_KINDS = 5;
const BASE_KINDS = 2;

// Adegan satu tema, dimuat dari satu resource JSON. Hanya satu objek ini
// yang boleh hidup pada satu waktu (NFR-002).
class ThemeScene {
    public var palette as Array<Number>;
    public var runs as Array<Number>;
    public var particle as Number;
    public var base as Number;
    public var backdrop as Number;
    public var autoSky as Boolean;
    private var _colors as Array<Number>;

    function initialize(id as Number) {
        var data = WatchUi.loadResource(ThemeCatalog.SCENES[id]) as Array<Array<Number>>;
        palette = data[0];
        runs = data[1];
        _colors = data[2];
        particle = _colors[0];
        base = _colors[1];
        backdrop = _colors[2];
        autoSky = _colors[3] == 1;
    }

    function skyTop(night as Boolean) as Number {
        return _colors[night ? 6 : 4];
    }

    function skyBottom(night as Boolean) as Number {
        return _colors[night ? 7 : 5];
    }

    function backdropColor(night as Boolean) as Number {
        return _colors[night ? 9 : 8];
    }

    function ground() as Number {
        return _colors[10];
    }

    function groundShade() as Number {
        return _colors[11];
    }
}

// 36 tema dalam 4 kategori x 9 (FR-003).
module ThemeCatalog {
    const PER_CATEGORY = 9;
    const STARTER = 0;

    // BR-004: harga per tier dan tier tiap posisi di dalam kategori.
    const TIER_PRICE = [50, 100, 150, 220] as Array<Number>;
    const TIER_OF_SLOT = [0, 0, 0, 1, 1, 2, 2, 3, 3] as Array<Number>;
    const PARTICLE_PRICE = [0, 50, 100, 50, 100] as Array<Number>;
    const BASE_PRICE = [0, 150] as Array<Number>;

    const CATEGORIES = [Rez.Strings.Category0, Rez.Strings.Category1,
        Rez.Strings.Category2, Rez.Strings.Category3] as Array<ResourceId>;

    const PARTICLES = [Rez.Strings.Particle0, Rez.Strings.Particle1, Rez.Strings.Particle2,
        Rez.Strings.Particle3, Rez.Strings.Particle4] as Array<ResourceId>;

    const BASES = [Rez.Strings.Base0, Rez.Strings.Base1] as Array<ResourceId>;

    const NAMES = [
        Rez.Strings.Name00, Rez.Strings.Name01, Rez.Strings.Name02,
        Rez.Strings.Name03, Rez.Strings.Name04, Rez.Strings.Name05,
        Rez.Strings.Name06, Rez.Strings.Name07, Rez.Strings.Name08,
        Rez.Strings.Name09, Rez.Strings.Name10, Rez.Strings.Name11,
        Rez.Strings.Name12, Rez.Strings.Name13, Rez.Strings.Name14,
        Rez.Strings.Name15, Rez.Strings.Name16, Rez.Strings.Name17,
        Rez.Strings.Name18, Rez.Strings.Name19, Rez.Strings.Name20,
        Rez.Strings.Name21, Rez.Strings.Name22, Rez.Strings.Name23,
        Rez.Strings.Name24, Rez.Strings.Name25, Rez.Strings.Name26,
        Rez.Strings.Name27, Rez.Strings.Name28, Rez.Strings.Name29,
        Rez.Strings.Name30, Rez.Strings.Name31, Rez.Strings.Name32,
        Rez.Strings.Name33, Rez.Strings.Name34, Rez.Strings.Name35
    ] as Array<ResourceId>;

    const SCENES = [
        Rez.JsonData.Theme00, Rez.JsonData.Theme01, Rez.JsonData.Theme02,
        Rez.JsonData.Theme03, Rez.JsonData.Theme04, Rez.JsonData.Theme05,
        Rez.JsonData.Theme06, Rez.JsonData.Theme07, Rez.JsonData.Theme08,
        Rez.JsonData.Theme09, Rez.JsonData.Theme10, Rez.JsonData.Theme11,
        Rez.JsonData.Theme12, Rez.JsonData.Theme13, Rez.JsonData.Theme14,
        Rez.JsonData.Theme15, Rez.JsonData.Theme16, Rez.JsonData.Theme17,
        Rez.JsonData.Theme18, Rez.JsonData.Theme19, Rez.JsonData.Theme20,
        Rez.JsonData.Theme21, Rez.JsonData.Theme22, Rez.JsonData.Theme23,
        Rez.JsonData.Theme24, Rez.JsonData.Theme25, Rez.JsonData.Theme26,
        Rez.JsonData.Theme27, Rez.JsonData.Theme28, Rez.JsonData.Theme29,
        Rez.JsonData.Theme30, Rez.JsonData.Theme31, Rez.JsonData.Theme32,
        Rez.JsonData.Theme33, Rez.JsonData.Theme34, Rez.JsonData.Theme35
    ] as Array<ResourceId>;

    function price(id as Number) as Number {
        return id == STARTER ? 0 : TIER_PRICE[TIER_OF_SLOT[id % PER_CATEGORY]];
    }

    function name(id as Number) as String {
        return WatchUi.loadResource(NAMES[id]) as String;
    }

    function categoryName(id as Number) as String {
        return WatchUi.loadResource(CATEGORIES[id / PER_CATEGORY]) as String;
    }
}
