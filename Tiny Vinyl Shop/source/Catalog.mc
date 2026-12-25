import Toybox.Graphics;
import Toybox.Lang;

//! Konstanta koleksi (BR-004) yang juga dipakai Glance.
(:glance)
module Catalog {
    const GENRES = 6;
    const PER_GENRE = 8;
    const VINYLS = 48;

    function genreColor(genre as Number) as Number {
        return ([0x4F8CFF, 0x6BCB77, 0xFF5FA2, 0x9B6CFF, 0xFF7A45, 0xD29A5B] as Array<Number>)[genre];
    }

    //! Colored Vinyl: merah, biru, atau emas transparan. [dasar, groove, kilau]
    function discColors(id as Number, colored as Boolean) as Array<Number> {
        if (!colored) {
            return [0x0B0B0E, 0x1F222A, 0x6E7686];
        }
        switch (id % 3) {
            case 0: return [0x3A0A14, 0x6B1A2A, 0xFF8A9A];
            case 1: return [0x0A1A40, 0x1C3A78, 0x8FC0FF];
            default: return [0x3A2A06, 0x6E5212, 0xFFE08A];
        }
    }

    function titleId(id as Number) as ResourceId {
        return ([
            Rez.Strings.V00, Rez.Strings.V01, Rez.Strings.V02, Rez.Strings.V03, Rez.Strings.V04, Rez.Strings.V05, Rez.Strings.V06, Rez.Strings.V07,
            Rez.Strings.V08, Rez.Strings.V09, Rez.Strings.V10, Rez.Strings.V11, Rez.Strings.V12, Rez.Strings.V13, Rez.Strings.V14, Rez.Strings.V15,
            Rez.Strings.V16, Rez.Strings.V17, Rez.Strings.V18, Rez.Strings.V19, Rez.Strings.V20, Rez.Strings.V21, Rez.Strings.V22, Rez.Strings.V23,
            Rez.Strings.V24, Rez.Strings.V25, Rez.Strings.V26, Rez.Strings.V27, Rez.Strings.V28, Rez.Strings.V29, Rez.Strings.V30, Rez.Strings.V31,
            Rez.Strings.V32, Rez.Strings.V33, Rez.Strings.V34, Rez.Strings.V35, Rez.Strings.V36, Rez.Strings.V37, Rez.Strings.V38, Rez.Strings.V39,
            Rez.Strings.V40, Rez.Strings.V41, Rez.Strings.V42, Rez.Strings.V43, Rez.Strings.V44, Rez.Strings.V45, Rez.Strings.V46, Rez.Strings.V47
        ] as Array<ResourceId>)[id];
    }

    function djId(dj as Number) as ResourceId {
        return ([Rez.Drawables.D0, Rez.Drawables.D1, Rez.Drawables.D2, Rez.Drawables.D3, Rez.Drawables.D4, Rez.Drawables.D5] as Array<ResourceId>)[dj];
    }
}

//! Bagian katalog yang hanya dibutuhkan aplikasi penuh.
module CatalogApp {
    function labelId(id as Number) as ResourceId {
        return ([
            Rez.Drawables.L00, Rez.Drawables.L01, Rez.Drawables.L02, Rez.Drawables.L03, Rez.Drawables.L04, Rez.Drawables.L05, Rez.Drawables.L06, Rez.Drawables.L07,
            Rez.Drawables.L08, Rez.Drawables.L09, Rez.Drawables.L10, Rez.Drawables.L11, Rez.Drawables.L12, Rez.Drawables.L13, Rez.Drawables.L14, Rez.Drawables.L15,
            Rez.Drawables.L16, Rez.Drawables.L17, Rez.Drawables.L18, Rez.Drawables.L19, Rez.Drawables.L20, Rez.Drawables.L21, Rez.Drawables.L22, Rez.Drawables.L23,
            Rez.Drawables.L24, Rez.Drawables.L25, Rez.Drawables.L26, Rez.Drawables.L27, Rez.Drawables.L28, Rez.Drawables.L29, Rez.Drawables.L30, Rez.Drawables.L31,
            Rez.Drawables.L32, Rez.Drawables.L33, Rez.Drawables.L34, Rez.Drawables.L35, Rez.Drawables.L36, Rez.Drawables.L37, Rez.Drawables.L38, Rez.Drawables.L39,
            Rez.Drawables.L40, Rez.Drawables.L41, Rez.Drawables.L42, Rez.Drawables.L43, Rez.Drawables.L44, Rez.Drawables.L45, Rez.Drawables.L46, Rez.Drawables.L47
        ] as Array<ResourceId>)[id];
    }

    function genreNameId(genre as Number) as ResourceId {
        return ([Rez.Strings.Genre0, Rez.Strings.Genre1, Rez.Strings.Genre2, Rez.Strings.Genre3, Rez.Strings.Genre4, Rez.Strings.Genre5] as Array<ResourceId>)[genre];
    }

    function djNameId(dj as Number) as ResourceId {
        return ([Rez.Strings.Dj0, Rez.Strings.Dj1, Rez.Strings.Dj2, Rez.Strings.Dj3, Rez.Strings.Dj4, Rez.Strings.Dj5] as Array<ResourceId>)[dj];
    }
}
