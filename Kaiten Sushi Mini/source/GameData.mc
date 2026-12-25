import Toybox.Lang;

//! Tabel data tetap: 48 menu, 16 tamu, 6 dekorasi, dan angka ekonomi.
//! Id menu = kategori * 8 + urutan. Lihat docs/PRD.md bagian 7 dan Lampiran A-C.
module GameData {
    const SUSHI_COUNT = 48;
    const GUEST_COUNT = 16;
    const DECOR_COUNT = 6;
    const CATEGORY_COUNT = 6;
    const PER_CATEGORY = 8;
    const BELT_SLOTS = 6;

    enum { RICE = 0, FISH = 1, NORI = 2, TOPPING = 3 }
    enum { COMMON = 0, RARE = 1, SPECIAL = 2 }

    //! Dekorasi yang menambah kursi tamu kedua.
    const DECOR_HINOKI = 2;
    //! Tamu yang hadir sejak awal; sisanya diundang dua per dekorasi.
    const BASE_GUESTS = 4;
    //! Jumlah sajian sebelum tamu berganti.
    const DISHES_PER_VISIT = 3;

    // Kebutuhan bahan dasar per kategori: beras, ikan, nori, topping.
    const RECIPE_BASE = [
        [2, 2, 0, 0], [2, 1, 1, 1], [3, 0, 1, 1], [1, 1, 0, 2], [1, 0, 0, 3], [2, 2, 1, 1]
    ] as Array<Array<Number>>;
    const RARITY_COST = [1, 2, 4] as Array<Number>;
    const RARITY_COINS = [4, 10, 24] as Array<Number>;

    // Toko: isi paket dan harga per bahan, harga dekorasi.
    const SHOP_QTY = [5, 3, 3, 3] as Array<Number>;
    const SHOP_PRICE = [12, 15, 10, 15] as Array<Number>;
    const DECOR_PRICE = [60, 120, 200, 320, 480, 700] as Array<Number>;

    // Setiap menu adalah favorit tepat satu tamu.
    const FAVORITE_OF = [
        0, 1, 3, 10, 12, 10, 15, 1, 2, 12, 8, 15, 13, 8, 14, 2, 0, 11, 1, 7, 6, 5, 15, 7, 14, 6, 9, 5, 6, 7, 9, 14,
        13, 4, 3, 11, 3, 4, 2, 11, 10, 9, 5, 4, 13, 8, 0, 12
    ] as Array<Number>;

    const SUSHI_ART = [
        Rez.Drawables.s00, Rez.Drawables.s01, Rez.Drawables.s02, Rez.Drawables.s03, Rez.Drawables.s04,
        Rez.Drawables.s05, Rez.Drawables.s06, Rez.Drawables.s07, Rez.Drawables.s08, Rez.Drawables.s09,
        Rez.Drawables.s10, Rez.Drawables.s11, Rez.Drawables.s12, Rez.Drawables.s13, Rez.Drawables.s14,
        Rez.Drawables.s15, Rez.Drawables.s16, Rez.Drawables.s17, Rez.Drawables.s18, Rez.Drawables.s19,
        Rez.Drawables.s20, Rez.Drawables.s21, Rez.Drawables.s22, Rez.Drawables.s23, Rez.Drawables.s24,
        Rez.Drawables.s25, Rez.Drawables.s26, Rez.Drawables.s27, Rez.Drawables.s28, Rez.Drawables.s29,
        Rez.Drawables.s30, Rez.Drawables.s31, Rez.Drawables.s32, Rez.Drawables.s33, Rez.Drawables.s34,
        Rez.Drawables.s35, Rez.Drawables.s36, Rez.Drawables.s37, Rez.Drawables.s38, Rez.Drawables.s39,
        Rez.Drawables.s40, Rez.Drawables.s41, Rez.Drawables.s42, Rez.Drawables.s43, Rez.Drawables.s44,
        Rez.Drawables.s45, Rez.Drawables.s46, Rez.Drawables.s47
    ] as Array<ResourceId>;
    const SUSHI_NAME = [
        Rez.Strings.S00, Rez.Strings.S01, Rez.Strings.S02, Rez.Strings.S03, Rez.Strings.S04, Rez.Strings.S05,
        Rez.Strings.S06, Rez.Strings.S07, Rez.Strings.S08, Rez.Strings.S09, Rez.Strings.S10, Rez.Strings.S11,
        Rez.Strings.S12, Rez.Strings.S13, Rez.Strings.S14, Rez.Strings.S15, Rez.Strings.S16, Rez.Strings.S17,
        Rez.Strings.S18, Rez.Strings.S19, Rez.Strings.S20, Rez.Strings.S21, Rez.Strings.S22, Rez.Strings.S23,
        Rez.Strings.S24, Rez.Strings.S25, Rez.Strings.S26, Rez.Strings.S27, Rez.Strings.S28, Rez.Strings.S29,
        Rez.Strings.S30, Rez.Strings.S31, Rez.Strings.S32, Rez.Strings.S33, Rez.Strings.S34, Rez.Strings.S35,
        Rez.Strings.S36, Rez.Strings.S37, Rez.Strings.S38, Rez.Strings.S39, Rez.Strings.S40, Rez.Strings.S41,
        Rez.Strings.S42, Rez.Strings.S43, Rez.Strings.S44, Rez.Strings.S45, Rez.Strings.S46, Rez.Strings.S47
    ] as Array<ResourceId>;

    const GUEST_ART = [
        Rez.Drawables.g00, Rez.Drawables.g01, Rez.Drawables.g02, Rez.Drawables.g03, Rez.Drawables.g04,
        Rez.Drawables.g05, Rez.Drawables.g06, Rez.Drawables.g07, Rez.Drawables.g08, Rez.Drawables.g09,
        Rez.Drawables.g10, Rez.Drawables.g11, Rez.Drawables.g12, Rez.Drawables.g13, Rez.Drawables.g14,
        Rez.Drawables.g15
    ] as Array<ResourceId>;
    const GUEST_HAPPY = [
        Rez.Drawables.h00, Rez.Drawables.h01, Rez.Drawables.h02, Rez.Drawables.h03, Rez.Drawables.h04,
        Rez.Drawables.h05, Rez.Drawables.h06, Rez.Drawables.h07, Rez.Drawables.h08, Rez.Drawables.h09,
        Rez.Drawables.h10, Rez.Drawables.h11, Rez.Drawables.h12, Rez.Drawables.h13, Rez.Drawables.h14,
        Rez.Drawables.h15
    ] as Array<ResourceId>;
    const GUEST_NAME = [
        Rez.Strings.G00, Rez.Strings.G01, Rez.Strings.G02, Rez.Strings.G03, Rez.Strings.G04, Rez.Strings.G05,
        Rez.Strings.G06, Rez.Strings.G07, Rez.Strings.G08, Rez.Strings.G09, Rez.Strings.G10, Rez.Strings.G11,
        Rez.Strings.G12, Rez.Strings.G13, Rez.Strings.G14, Rez.Strings.G15
    ] as Array<ResourceId>;

    const DECOR_ART = [
        Rez.Drawables.d0, Rez.Drawables.d1, Rez.Drawables.d2, Rez.Drawables.d3, Rez.Drawables.d4, Rez.Drawables.d5
    ] as Array<ResourceId>;
    const DECOR_NAME = [
        Rez.Strings.D0, Rez.Strings.D1, Rez.Strings.D2, Rez.Strings.D3, Rez.Strings.D4, Rez.Strings.D5
    ] as Array<ResourceId>;
    const CATEGORY_NAME = [
        Rez.Strings.C0, Rez.Strings.C1, Rez.Strings.C2, Rez.Strings.C3, Rez.Strings.C4, Rez.Strings.C5
    ] as Array<ResourceId>;
    const ITEM_ART = [
        Rez.Drawables.ic_rice, Rez.Drawables.ic_fish, Rez.Drawables.ic_nori, Rez.Drawables.ic_top
    ] as Array<ResourceId>;
    const ITEM_NAME = [
        Rez.Strings.I0, Rez.Strings.I1, Rez.Strings.I2, Rez.Strings.I3
    ] as Array<ResourceId>;
    const PLATE_ART = [
        Rez.Drawables.plate_c, Rez.Drawables.plate_r, Rez.Drawables.plate_s
    ] as Array<ResourceId>;

    //! Kategori 0-4: 4 umum, 3 langka, 1 spesial. Kategori Special: 4 langka, 4 spesial.
    function rarity(dish as Number) as Number {
        var n = dish % PER_CATEGORY;
        if (dish / PER_CATEGORY == 5) {
            return n < 4 ? RARE : SPECIAL;
        }
        if (n < 4) {
            return COMMON;
        }
        return n < 7 ? RARE : SPECIAL;
    }

    function recipe(dish as Number) as Array<Number> {
        var base = RECIPE_BASE[dish / PER_CATEGORY];
        var mul = RARITY_COST[rarity(dish)];
        return [base[0] * mul, base[1] * mul, base[2] * mul, base[3] * mul] as Array<Number>;
    }

    function basePrice(dish as Number) as Number {
        return RARITY_COINS[rarity(dish)];
    }

    //! Tiga menu favorit seorang tamu.
    function favorites(guest as Number) as Array<Number> {
        var out = [] as Array<Number>;
        for (var i = 0; i < SUSHI_COUNT; i++) {
            if (FAVORITE_OF[i] == guest) {
                out.add(i);
            }
        }
        return out;
    }

    //! Dekorasi yang mengundang tamu ini, atau -1 untuk tamu awal.
    function decorForGuest(guest as Number) as Number {
        return guest < BASE_GUESTS ? -1 : (guest - BASE_GUESTS) / 2;
    }
}
