import Toybox.Lang;
import Toybox.WatchUi;

//! Content tables. Honey id = garden * 9 + n, bee id = garden * 6 + n (BR-004).
module GameData {
    const HONEY_COLOR = [
        0xF2C14E, 0xF7D038, 0xFFF0B3, 0xFFB000, 0xFFE14D, 0xB48CE8, 0xF5E1A4, 0xF08A3C, 0xFFC629,
        0xF0435A, 0x5E7BEF, 0xE8407F, 0x5B2A6E, 0xC8243C, 0x7A3FA0, 0xD0203A, 0x44275E, 0xA02048,
        0xC9C6F2, 0xF4F0D0, 0xF2E68C, 0x9A5BD6, 0x6F8CFF, 0xB6F05A, 0x5A3222, 0x3E2418, 0xF08030,
        0xFFB7D0, 0xDDEBFF, 0xF0F8FF, 0xFF8FA3, 0xE6F7FF, 0x8FE8CC, 0xFF9E5E, 0x6BE8B8, 0x8FD0FF
    ] as Array<Number>;

    const BEE_BODY = [
        0xFFC629, 0xC9DE5A, 0xFFB000, 0xFFE98A, 0xC7A4F2, 0xFFE66B,
        0xFF6B81, 0x6C8CF0, 0xF0435A, 0xA56BE0, 0xFFB38A, 0xA6E04B,
        0xA9744A, 0x5866C8, 0xD9DCEB, 0x8FE07A, 0x7A4A34, 0x3F4A78,
        0xEAF6FF, 0xFFB7D0, 0xFFD166, 0x8FE8CC, 0xF4FAFF, 0xFFD23F
    ] as Array<Number>;

    const BEE_STRIPE = [
        0x4A2A0A, 0x3E5A1E, 0x7A3B00, 0x6B4E12, 0x4E3280, 0xB5831A,
        0x9C1C36, 0x26337A, 0x6E0F22, 0x43206E, 0xB5532E, 0x3B6E12,
        0x3B1E0C, 0x1E2358, 0x5A6080, 0x24402A, 0xF0D9C0, 0xA8B4F0,
        0x8FB9DC, 0xC2587F, 0xEF476F, 0x2B7C68, 0x7FA7C9, 0x8A4B00
    ] as Array<Number>;

    //! Liquid colour of partly filled cells, by garden.
    const GARDEN_COLOR = [0xF39A1E, 0xF0507A, 0x7C6CF0, 0x6CC8F0] as Array<Number>;

    const HONEY_NAME = [
        Rez.Strings.H00, Rez.Strings.H01, Rez.Strings.H02, Rez.Strings.H03, Rez.Strings.H04, Rez.Strings.H05, Rez.Strings.H06, Rez.Strings.H07, Rez.Strings.H08,
        Rez.Strings.H09, Rez.Strings.H10, Rez.Strings.H11, Rez.Strings.H12, Rez.Strings.H13, Rez.Strings.H14, Rez.Strings.H15, Rez.Strings.H16, Rez.Strings.H17,
        Rez.Strings.H18, Rez.Strings.H19, Rez.Strings.H20, Rez.Strings.H21, Rez.Strings.H22, Rez.Strings.H23, Rez.Strings.H24, Rez.Strings.H25, Rez.Strings.H26,
        Rez.Strings.H27, Rez.Strings.H28, Rez.Strings.H29, Rez.Strings.H30, Rez.Strings.H31, Rez.Strings.H32, Rez.Strings.H33, Rez.Strings.H34, Rez.Strings.H35
    ] as Array<ResourceId>;

    const BEE_NAME = [
        Rez.Strings.B00, Rez.Strings.B01, Rez.Strings.B02, Rez.Strings.B03, Rez.Strings.B04, Rez.Strings.B05,
        Rez.Strings.B06, Rez.Strings.B07, Rez.Strings.B08, Rez.Strings.B09, Rez.Strings.B10, Rez.Strings.B11,
        Rez.Strings.B12, Rez.Strings.B13, Rez.Strings.B14, Rez.Strings.B15, Rez.Strings.B16, Rez.Strings.B17,
        Rez.Strings.B18, Rez.Strings.B19, Rez.Strings.B20, Rez.Strings.B21, Rez.Strings.B22, Rez.Strings.B23
    ] as Array<ResourceId>;

    const GARDEN_NAME = [Rez.Strings.G0, Rez.Strings.G1, Rez.Strings.G2, Rez.Strings.G3] as Array<ResourceId>;

    //! Two 32 px wing frames per bee.
    const BEE_FRAME_A = [
        Rez.Drawables.Bee00A, Rez.Drawables.Bee01A, Rez.Drawables.Bee02A, Rez.Drawables.Bee03A, Rez.Drawables.Bee04A, Rez.Drawables.Bee05A,
        Rez.Drawables.Bee06A, Rez.Drawables.Bee07A, Rez.Drawables.Bee08A, Rez.Drawables.Bee09A, Rez.Drawables.Bee10A, Rez.Drawables.Bee11A,
        Rez.Drawables.Bee12A, Rez.Drawables.Bee13A, Rez.Drawables.Bee14A, Rez.Drawables.Bee15A, Rez.Drawables.Bee16A, Rez.Drawables.Bee17A,
        Rez.Drawables.Bee18A, Rez.Drawables.Bee19A, Rez.Drawables.Bee20A, Rez.Drawables.Bee21A, Rez.Drawables.Bee22A, Rez.Drawables.Bee23A
    ] as Array<ResourceId>;

    const BEE_FRAME_B = [
        Rez.Drawables.Bee00B, Rez.Drawables.Bee01B, Rez.Drawables.Bee02B, Rez.Drawables.Bee03B, Rez.Drawables.Bee04B, Rez.Drawables.Bee05B,
        Rez.Drawables.Bee06B, Rez.Drawables.Bee07B, Rez.Drawables.Bee08B, Rez.Drawables.Bee09B, Rez.Drawables.Bee10B, Rez.Drawables.Bee11B,
        Rez.Drawables.Bee12B, Rez.Drawables.Bee13B, Rez.Drawables.Bee14B, Rez.Drawables.Bee15B, Rez.Drawables.Bee16B, Rez.Drawables.Bee17B,
        Rez.Drawables.Bee18B, Rez.Drawables.Bee19B, Rez.Drawables.Bee20B, Rez.Drawables.Bee21B, Rez.Drawables.Bee22B, Rez.Drawables.Bee23B
    ] as Array<ResourceId>;

    //! One 80 px portrait per bee.
    const BEE_LARGE = [
        Rez.Drawables.Bee00L, Rez.Drawables.Bee01L, Rez.Drawables.Bee02L, Rez.Drawables.Bee03L, Rez.Drawables.Bee04L, Rez.Drawables.Bee05L,
        Rez.Drawables.Bee06L, Rez.Drawables.Bee07L, Rez.Drawables.Bee08L, Rez.Drawables.Bee09L, Rez.Drawables.Bee10L, Rez.Drawables.Bee11L,
        Rez.Drawables.Bee12L, Rez.Drawables.Bee13L, Rez.Drawables.Bee14L, Rez.Drawables.Bee15L, Rez.Drawables.Bee16L, Rez.Drawables.Bee17L,
        Rez.Drawables.Bee18L, Rez.Drawables.Bee19L, Rez.Drawables.Bee20L, Rez.Drawables.Bee21L, Rez.Drawables.Bee22L, Rez.Drawables.Bee23L
    ] as Array<ResourceId>;
}
