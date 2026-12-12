import Toybox.Lang;

module DinoSprites {
    const GRID_SIZE = 24;
    const PAL_STRIDE = 7;

    const PALETTES as Array<Number> = [
        /* #1 */ 0xE3A371, 0xD57851, 0xDC6E41, 0xD15836, 0xBA4236, 0x7F5054, 0x7C2B33,
        /* #2 */ 0xE8A45B, 0xD48259, 0xCB6244, 0x805758, 0xD04138, 0xB3363C, 0x7D2D3D,
        /* #3 */ 0xE8AB3A, 0xBE7C59, 0xA25A47, 0x8A3239, 0x7B2134, 0x4E2D3C, 0x4B1C2D,
        /* #4 */ 0xA4DFF3, 0x70CAF6, 0x75BFE9, 0x60B7ED, 0x5AA3DA, 0x548BBF, 0x4C6693,
        /* #5 */ 0x99DED1, 0x5AC1B8, 0x6EB2BA, 0x3BB5A8, 0x5B94A0, 0x2F939B, 0x406D7F,
        /* #6 */ 0xAADADC, 0x75C3CF, 0x7DA2B8, 0x5A9EBF, 0x5A86AC, 0x4F72AA, 0x425BA5,
        /* #7 */ 0x8DE6AF, 0x95D8A8, 0x71C88E, 0x839B7C, 0x509A71, 0x557866, 0x37564E,
        /* #8 */ 0x67B97A, 0x56B37E, 0x869276, 0x458F63, 0xAA717D, 0x646D59, 0x386952,
        /* #9 */ 0xBF9A83, 0x9E8069, 0x579761, 0x557A58, 0xA16262, 0x606249, 0x3F5A43,
        /* #10 */ 0xF2DC61, 0xDCBF5F, 0xC0A55F, 0x92845E, 0x776550, 0x5B5961, 0x393A55,
        /* #11 */ 0xF0DC50, 0xB5C985, 0xB9A563, 0x968755, 0x73664D, 0x4F5465, 0x34364F,
        /* #12 */ 0xD5D692, 0x9FDED4, 0xCBB460, 0xA3A780, 0x9E894D, 0x68716D, 0x474956,
        /* #13 */ 0xE0B57A, 0xBC926E, 0xAA8163, 0x966D55, 0x7F6661, 0x77574E, 0x5E403F,
        /* #14 */ 0xC98F63, 0xAD775B, 0xB86243, 0x87635B, 0x98503F, 0x72514E, 0x6D3A3A,
        /* #15 */ 0xE3C06C, 0xC29962, 0xAD7D50, 0x807872, 0x916148, 0x705E5B, 0x6B4641,
        /* #16 */ 0xFAC556, 0xF2A342, 0xF08C31, 0xC5824D, 0xCF652C, 0x985F48, 0x833D2E,
        /* #17 */ 0xF4C047, 0xE19C4C, 0xDE7D3D, 0xAE7A62, 0xC04834, 0xB1332E, 0x7F393B,
        /* #18 */ 0xF8C82E, 0xE39F4B, 0xEC8020, 0xCA815E, 0xDD6528, 0xA26149, 0x993A2D,
        /* #19 */ 0xC0F6FC, 0xA4E8F8, 0x8ED9F7, 0x7CC0E6, 0x6C9FC3, 0x5C799B, 0x3F567C,
        /* #20 */ 0xAAE5F2, 0x89D7F6, 0x8AC5DE, 0x71BCE3, 0x809FB6, 0x599AC7, 0x476E95,
        /* #21 */ 0xB9E6E8, 0x96E0E8, 0x91CBDC, 0x7AC3E0, 0x7DA5BC, 0x5EA0CA, 0x737687,
        /* #22 */ 0xC7EF6C, 0xA9E54E, 0xA5D852, 0x8CC949, 0x78A84C, 0x608947, 0x506648,
        /* #23 */ 0xB9D887, 0x8FB988, 0x82A576, 0x669369, 0x5C7D5F, 0x497958, 0x4B5C50,
        /* #24 */ 0x9EBD7C, 0x7AA26B, 0x758E64, 0x578A57, 0x62795D, 0x635448, 0x345D46,
        /* #25 */ 0x9F83A2, 0x8B6EC2, 0x8064AE, 0x6B4F94, 0x603E8F, 0x493171, 0x351C5E,
        /* #26 */ 0xAA8FA0, 0x836AAA, 0x785FA2, 0x62478B, 0x503E77, 0x422F6B, 0x322159,
        /* #27 */ 0xB394B8, 0x8D6CAA, 0x7E56AF, 0x684D86, 0x604190, 0x50387A, 0x3F2B69,
        /* #28 */ 0xBCC2BA, 0x73ACAE, 0x918B7C, 0x518589, 0x726A62, 0x3D656C, 0x374448,
        /* #29 */ 0xAEC4BD, 0x7AB9B5, 0x8B958A, 0x4D9192, 0x6D7472, 0x3B7072, 0x374E56,
        /* #30 */ 0xB5D4C7, 0x5DDBD7, 0x9E9B7D, 0x6B9B97, 0x7B7663, 0x59696E, 0x414748,
        /* #31 */ 0xE0936B, 0xA9665D, 0xD14C3D, 0x9E4948, 0xAE393C, 0x92313E, 0x6A2A3B,
        /* #32 */ 0xD98858, 0xAF6955, 0xC74A37, 0x964E48, 0xAE3C36, 0x8E3137, 0x6D2C39,
        /* #33 */ 0xE1AD52, 0xCF885C, 0xBA583F, 0x765656, 0xA23836, 0x832F36, 0x572837,
        /* #34 */ 0xA8E5F5, 0x6EC4F1, 0x6ABBEA, 0x63A3D1, 0x618DB4, 0x57779F, 0x455E89,
        /* #35 */ 0x8DDDDE, 0x51D5D0, 0x63ACB9, 0x36AAAE, 0x4A91A1, 0x2C929F, 0x3A768C,
        /* #36 */ 0xA2D1D0, 0xA7A9AF, 0x6BBCCD, 0x62A4BC, 0x7D8CA4, 0x4983B7, 0x4567A7,
        /* #37 */ 0x73C984, 0x4AB978, 0x62A366, 0x3A9F68, 0x5A7D61, 0x317D58, 0x345D4D,
        /* #38 */ 0x75C37B, 0x47B176, 0x599764, 0x359762, 0x5D7C69, 0x377B52, 0x2C6249,
        /* #39 */ 0x91B37B, 0x7D8A6D, 0x49A46C, 0x438959, 0x696750, 0x614937, 0x325D44,
        /* #40 */ 0xEDD252, 0xC6AE53, 0x988854, 0x776E5B, 0x665F54, 0x484F67, 0x323651,
        /* #41 */ 0xE6D55D, 0xC8B342, 0x9A8D4F, 0x76725F, 0x655F4E, 0x4F5464, 0x333951,
        /* #42 */ 0xD8D37F, 0x9ED6A1, 0x9AA679, 0x5A9FA3, 0x7E7D59, 0x4F7679, 0x414A55,
        /* #43 */ 0xC0896F, 0xBB6C52, 0xA6614E, 0x9C5141, 0x79504A, 0x7C3E36, 0x5E3635,
        /* #44 */ 0xBB8C70, 0x9A705F, 0xB8644B, 0x8A6156, 0x975241, 0x70504A, 0x6A3D36,
        /* #45 */ 0xB48A66, 0x976C59, 0xA05F43, 0x835D4C, 0x905137, 0x754B3B, 0x614139,
        /* #46 */ 0xF7C243, 0xF6A132, 0xF39230, 0xD1833E, 0xD76529, 0x996248, 0x83402E,
        /* #47 */ 0xF5B82E, 0xDA8D37, 0xE66925, 0x9C654B, 0xD8452B, 0xB2412F, 0x7F3832,
        /* #48 */ 0xEAAE32, 0xD78D46, 0xDF6D25, 0xA66943, 0xCA4629, 0xA4422C, 0x7A352E,
        /* #49 */ 0xA8E9F8, 0x99DEF4, 0x8ACEE8, 0x7DB8D5, 0x6A9BBA, 0x5F809E, 0x506887,
        /* #50 */ 0xA1E2F4, 0x95D3EB, 0x86C0DA, 0x7AAFCD, 0x7A9DB5, 0x5E95BD, 0x54779A,
        /* #51 */ 0xA2E3EE, 0x91D0E1, 0x91BBCD, 0x75BAD5, 0x7EA5BB, 0x67A3C4, 0x5C83A4,
        /* #52 */ 0x84C57E, 0x4AB278, 0x68A068, 0x3E9E69, 0x648063, 0x377C58, 0x385D4A,
        /* #53 */ 0x7A9D69, 0x6C806E, 0x449360, 0x457C57, 0x5D6652, 0x395C45, 0x2A5D4A,
        /* #54 */ 0x6FB471, 0x62905B, 0x637D5C, 0x3F7847, 0x6A5F54, 0x42614C, 0x2A5646,
        /* #55 */ 0xA680AE, 0x7C5D90, 0x6B4D88, 0x58487E, 0x563B74, 0x45356F, 0x37235D,
        /* #56 */ 0x9F7CAB, 0x7C5C91, 0x6A4888, 0x534679, 0x4D3875, 0x3F336B, 0x2F215A,
        /* #57 */ 0xC7AF8E, 0x856B85, 0x6A4F89, 0x533B78, 0x433572, 0x392A65, 0x2D215B,
        /* #58 */ 0xACC6CB, 0x75A0A5, 0x668990, 0x5A6975, 0x34666C, 0x354E59, 0x263644,
        /* #59 */ 0xA8BDC2, 0x6BA7A7, 0x718A90, 0x458687, 0x596E78, 0x386B70, 0x344E5A,
        /* #60 */ 0xB5D3BF, 0xADA579, 0x5DC9CA, 0x66999F, 0x8D805D, 0x5B7A7E, 0x565550,
    ];

    const RLE_DATA as Array<String> = [
        "g6a7c6a;e6a5a3a4a3b5a6a;d6a4a3c5a7a4a5a;c6a3d4a6b5a3a6af1a;b6a3e4a7a6a2a3a7ad1c;b6a3a4a3d5a2a3b7ad1a3a1a;b6a3e4b3c7ad1a3b1a;b6a7a5a4b5a4a3c5a6ad2a1b2a;c6a4a3f5a4a6ad1a4a2a1a;d6c7a5a2a3a4a3a7ae6a5a1a;g6a2a1b3b4a7ad7a5a;f6a7a1b2a3a4c5ab6a3a5a;e6a5a2a1a2a4b5a3b5c3b5a;d6d1a6a2a7a5a3f4a6a;e6c1b2a1a4a3c4a3a4a5a6a;f6a5a1d4a3c5a4a2a6a;f6a5b1b2a4a3c7b6a;f6a7a5a6a2b5b4a5a7a;g7d6a7a5c7a;f6b5a7a6aa6a7a4b7a;f6db6b2b7a;n6a;;",
        "g2a;e1b3a2a3a2a;e2a1c3a1a;d3a1c2b3a2a;c4a6a1a3a6c5ag1a;c7a6d7a6a7ah2a;b4a3a5b7a4a2a6bf1a2a1b;a4a5d6a7a2a5b4ad1a2a3a1a2a;a7a5a6a5c6a3a2a5a4ae3a1a5a2a;a7a6b5b7a3a1b7a4ae3a1b3a2a;b4a2c1c6a7ae2a1d3a;b4a3d6d4ad1a2a4a1b2a;e4a7a3a2a5b6a4ad1a7b2a;f7a1b5c6a7ad7b;e7a4a1a2a7a5a7a5a6a7a4aa7a5a7a;c4b7a4a2a6b7b5c6b5b7a;d4b7a2a4a6c5c6a5b6a;e4a7a2a1b3a6a5c7a6a3a4a;e4a7b3a2a6b5b6a7a3a4a;f7c6a3a7a6b7b4a;g7c4b7d;f4a7b4ac7a6a7a;e4b7bc4b6a4b;l4b7a4b",
        "h2a;e2c3a2dg2a;d2a1f2ah2b;c3a1b2b1c3a2ae2aa2a1a2a;b4b3a5c3a1d3ad2b1b2a;a3a4b5b2a5a4a1c2cb2a1d2a;4e5a3a4a5a3a1b2bc1e2a;6a4d5b4c1b3a2ac1b4a1b2a;6a4b5b4a3a1a3a4a3a1b3ac2a3b1a2a;a2b4a3a4a2b4a5b6b7ad5a3a;b3b2c4a3a7a6dd4a5a;b2c5a4a2a3a7a6dd3a4b;b3c7a6a3a6a7b6b7b3ab6a4a5a;e6d7b5a7c6c7a4a5a;d6a7b6b5c7a5b7b6a5a4a5a;d6a3a7b6a3a7b6b5a7c5a4b;e6b3b4a2a6c7a5b4a3b;e7c2b4a6b7c4a3a4a2a;e6a7b5a3a4a7a6a7a4a7a4b;f3a5b7a2a3a7a4a5a6a;g6a5a7ac6a5a7a;e3a6a4a5a6a2aa2a5a4a5a2a;e6b3a6ac3a7a2a3b;n2b3a",
        "d7e;c7a3a1a2b4a6a;b7a5a2c5a3a2a7a;b7a6a2b6a7b2a6a;a6b3a2b7b6a2a6a;a7a3a2a4a2a4a6a3a2a6a;b6a5d1a2b7a;b7b3b1b4b7a3a1a;d7c1a2a5a7aa3a;b1aa3a6a3a1a2a6a3a5a;c3a1a5a1b4a1a4a5a6b7b;c5a3a2a1b3a5c4a5a3b7ab7a6a;d5a3a5b4a6a4a5a4a5b4a5a6a7a4a6a;e5c4f5a2a4a2b4a7a;e1d2h4a5a6b;e3a1c2h4a7b;e7a1d4a2b4c6a5b6a7a;d7a6b1c5a3a2b6c7a5c7a;d7a5a6a7a6a3a6b2c7a6aa7d;d7cb7c3a1a2a5a7a;l7a6b5a7a;n7b;;",
        "g1a3c;f3a1e3a;e3f1a;c5a4a2a4b6a3bb1a;c7a4b6a7a4a6a3a;c6a4b7b6b3a1a;b7a4c7a5a4a6a3a1a;b7a6c1b4a6a3b;c5d3a2a6a5a;f7a3a2a7a5ac3b;f7a1a2a7ab1c3a;f3a1a2a7aa3a1a3a1b3a;e5a1b4a7a3b7a5b3a1a3a;e5a1b4a6a7b6c7a3a1a;e5a1b4a6e4a6a7b3aa5a7a;e5a1b4e6b4a6b7b6a7a;e7a1b2a4j6a7a;e7a1c6b4f6b5b;e7b3a1a3a6a4b6d4a6a7a;e7b5b3a5b4b6a5a7a6a4b7a;d7a2a6a7aa7c2a4a2a7aa5a7a6b7a;d7a4a7ae7a2a4a7ac5c;e7ag7a4b7a;n7c",
        "c1b;b1c;a1fb3b;a3a1e3a1b3a;a3b1a5a7b6a4a3a;a6a4a6a7a6a7b4a2a;6a5a6b7a5a6a7a4a2a3ah3b;7d5a2a6a7a5bh1c2a;a6a3b2a4b7a6a3ac2a3ac1a2a3b;d7a4b7ba3b1b3ab3a1a4a;d7a2b7aa3a2b1a4ab1b2b6a2a;d3a1a4a6aa3a2b4a2a3ab5a2a4a7a2a3a;d2a1a6a7a5c4a6a2a4a5aa1a2a6b2a5a;c5a1b6b7b5a4a6a7a4a3aa3a2a7b4a3a;c5a1b6a1a6a4c2b7ba5a6a7a5b;b5a2a1a2b4a6a4a6b4d7d4b3a;b3a5a1a2a7a4a7a6g5a7b4a2a5a3a;c5b4a2a7b6f7b6b5b;c6b4a2b7g6a7a5a3a;c7b6a5a4b5a6a4a5a6a7b6a4a2a3a;b6a4a7a5aa7c2a4a2a7ab6d5a;b6a5be3a2a4a5a;c6ag5a2b5a;l5a6b",
        "g6b;f5a3a2a5a;c4a7a5a1a3a1b5a6c;c5b3c1a3b1b6a;a4a6a5b3a4b2a3a1c6a;a4a2a5a3b6a2a4a3a1b3a5a6a;a6a4a3a1b4a2b5a3a5d6a;a7a4a1d4c3a5d7a;a7a1e2a3a1a3a5c6a7a;4b3a1c5b1c6a5b7a3a5a6a;4a2a4a3a1a3a6a7a3a1a3a5b3a7a3c6a;6a4b1b3a7a6a2a1a5c6b1a3b5a4aa6a;6a1a3a2a1e2a7c5a2a1d5a6a3a6a;6a2a1a5b6a3a1a3a5a6a3a1i3a7a;a6b5a3c5a6a5a3a1g3b2a6a;c7d5b3a1d2a1c5a4a6a;c6a7a6a4b3a1d3a5a1b3a5a7a;d7a6b4a6a1c5a4a6a3c6a;d7a5b7b1c5a7b6a3b7a;d6a4b7b3a1a3a7b6b3a4a7a;d4a7b6a7a4a5a4a6ab6a7b4a;;;",
        ";;h5b;d5ba5d;c5c6c3a5e;a6aa5b7a4a6a3a1a7b5c;a5a6b4b1a6b4a7a1a6a5b;a5b6a4a7a4a6a5a7a4b1a6a5a;a3a5a3a7b4a6a5a6a4a1a4a7a6a5a;a3a6b1b2a4a5b6a4a7b5c;3b7a4a1b2a4a6a5a7b4b5c;6b7a2f4b7a4c6a7a;6a5a6a4a2b4a6a4a1a4a7a4b7a4a2a4a3a;3a5b6a2b7a3a4a2b4a7b5a6a4a2a4a;a7a5a6a2b4a3a1a3a2a7a4a7a5a3a4a2b7a;a7a6a4a2b4a2a1b7d3a2e4a6a4a7a;a4a1a2a7b4a2b7b4a2f1a2c4a6a;a3a7b4a7d4b2d4a2c4b2a7a;d7d4b2d4a7a2c7a3a7a;d6a7a6a3b7a2c7a4a7a2b4a7a3a;d6a4a7b3a6a2c7a6a7a4c6a;d6a4b7a6a7a2c7d4b6a;d3a6b7aa7a1b4a7ab6b7a;i6a7c",
        ";;;i1a;f1g;d1c5a1c5b2a1a;d5a1a5b1c5a1c;6ac5a1a5a2c5a1e;2ba2a5b6a1a6b5a1d2a;a7a2a6c4a6d5a1b5a1a;a6b7a2a4a3a4a6a4a6a7a5b1c;a3a4a2a6a3b4a7a6a2a7a6a1c5a;b4a1a7a3c4a6a7a4a6a5c6a3a;a5a2a6c3a4c3a4a6a5b6b3b;a2a1b6b4a7a2a3b7a5a1b7a3b7a;b4a2a6a7a3e7a6a5a6b7b6a7a;b4a3c4b3a7a3a7a3a4a7b6b4a3a4ab4a;c3a7g6a4a6b3a7a4a3a7a3a7a4b;c2b7d6a4a3a7b6a4a3b7a4a3a7a4a;e4a7b6b3b4a7c3b7a4a6a;e7a6a7c4b6a7b4a7a4b;e7c4aa7a6a7ca7a3a4a;e4b7a2a4a3b7bb4a3a4a;j4c",
        "j2b;g3a2b1a2c;e4a7a6a3a1e;d4b6a4a3b2a1b3a;d5a6a4a3a5a6a5a2a1a2a;c5a2b3a6a5a4a7a4a2a3ae3a1a3a;b6a1c3a5a6c7a3ad2b1b3a;b6a2a1b4a3a1b6a7ad3a1a3a1b3a;c7a5b2a1b3a7ae3a4a7a2a1a3a;d6b7a3a2a5a7ae4a7a5a1a3a;f6a3a1a6b7cb7b5a3a;e3a7a1b4a6a7a4a6a7c5a;d3a6a5a1b3a7b3a1a5a7a4a5a;d7c2a5a6b5a1b4a5b;d5a7a6a5a7b6a2a1a2a5a7a;d3ba7b5a3a5a4a5a7a4a;h7g4a;h4a7a5aa7b5b;g6a7a5bb6a3a5a;f6a7a6a5a6aa7b2a4a6a;f7b5a4ac7a5a4a6a;m6aa6a;;",
        "j3c;g3b1b3c;b2ab4b3a1e3a;d4a6b5a4a3a1b3a;c6a3a6a4a3a4c1a3ba2bd3a4a;c4a5a3a4a6a3a7a6a1b2aa2ad3a1a3a;b4a1b3a7a4a3a7a6a4a3ae3b1b3a;a6a1d4a5b6b5ae3a1c3a;a6a1c4b1b4a7af3b4a1a3b;b6a5b3a1c5a7ae2a4a7a5a1a3a;c5d3a4a6a7ae4a7b3b;f5a1a4a6a7c6ab7a6a7a3a;a2ac6a4a1b6e7a6b5a4a;2cb7a1c5a6b1a3a6b5a6a;a2ab7b1b4a7c1b6b5a;c6a7b5b6b7a6a1b5a4a5ab2a;c6a7a6b7c5a3b5a7a6a;d4aa6a7b5a4a6a5a6a7ab2c;g6a7d6b7ab2b;h7a5a7aa7b5b;g7b4a7ab7a1a7a;f7c5ba7b1a5a;e7c5a4ab6a5b4a6a;m7a5a7a",
        "l3a4a;g5ab3a1a3a;c2ab3d1a3ag2a;b2b4a3a1a5a1b5a4ab2e;b2aa5a1a3a5a3d5aa2c4a;b2a5a3a5a6a3a1b3a5ab2a6a4a1a;c6c3a5c3a5a4a7b3bc3a4a;c6b3a6b5a7a5b6a7a5a3a4b1a3a1a;b5a3b5a6c7b6a7a5a3c1a3a1b;b5a3b5b3a5a7a4a6a7a5a3c4a6a1a3a;b6c5a3b6a7a2a6a7a5a3a1a5a7a5a1b;c6a7b5b7b6a7a5a3b4a7b3a2a;b2c4a5a3a6a7c5a1a4a7a6a7a2c;a2d7a3b5a6a7e6a4b2c;b2c6a3c7b3b2c4a2c;b2a4a7b5b7c5a3a4a6a7a4a2b;c6a7g3b4a6b2c;c2a7aa7c5c6c2d;g7d6a2a7a2e;e2aa6a7b6a7c6a2b;g7b5ab6a5a6a2b;f7da7b5a4a2a;e7dc7a5a6a;l7a6a7a",
        ";;;;;;;h3a2a5c;e5a6a4a2a3b2a3a7a3ae4a2a6a;d6b3a2a3a2b3b2a6a7a5ab5a2a3a1a5a;a4a5b6a4a6c3a1a3fb5a6a5a2a5a;a6a4a1a2a3b1b7a4a2e6a5b6a4a7a5a;a6a2b3b4a2a4a7a2b3a2b3b6b4a6a;a4a2a3a2a3a7a2a3a7a4a2a4b5a4a6a7a6a3a6a;6a4a3b4a7a6a1b6a4a6a4c6a4a3a2a6a;6a3a2b1c2b5a2a3a4b3a1b4a6a;a5a2a3a2a1b4a6a3a1g6a;b7d6a4a3a1b2b3a2a1a2a6a;d6b7c1b2a7b4a2b7a;c6a4b5aa6a1b4a7aa6a3a2a7a;d5a6ab4a1b5ac5a6a;i5a;;",
        ";;;;;;;;i2a;h1b3a;e1a2aa1b3ab1a2ae4a2a;e2a3a6a3a1a3a5b1a3ac2a4a2a4a6a;e7a4a5c7a3b1a6ac4a2a4a6a2a4a;a6a2aa6b3b5a4a1a6a2a1a7a6a4ab7b6b4a;a6a4a5a3b7a1a2a6b5a3a5a3b7a4a6a5a7a6a4a;a4a5a3c5a4a6a5a3b5a3a4a5b7a5b6a;a6a3c5a7a5a7a5a3a2b7a2a7c5a6a;a7a5c7a5a3a7b5a7a6a7d5b;4a7a4a6a3a1a3a2b7e5a3b7a;a4b6a7a3a5a7b3a1c3a1b5a;b4a6a7d5a1b3a5a7a3b5a4a;c4a5b6aa6a1b5a7a4a6a3b6a;c4a5b4aa4a1b7a6ab2b6a;h4a6b",
        ";;;;;i2a;h1a2ai4a2a;g1c2aa2ae4a1b5a;e2aa2a1b2cd4a1b2a5a4a;d2a1a2a1b2a3a1a3a2a1a2aa4c6b1a4a;d2a1a3a1b2a3a2b1a2ba4a1a4a6a4b6a;c2b1a3b1a3a5b1b3a2b4a5a6a7a5a6a;c1a5a1a2a5b7a1a3a1a3a7a2ba6b7a4a;a4aa5a4a2a3a6b2a3a5a3a7a3a5ab6b7a;a2a6a7a6b4a1a6a4a5a6b2a6a7a6b4a7b;a6a4c6a1a3a6a4a2a5a6a7a6b7a6a7b;a4d6a7b6a4a6b7a5a7a5d6a;a4c7a4a5a7c5a1a5a1a2a7a5a7a6a;7a6c7a3b1a7c3a7b2a7b6a;4b5a7a5a3a7c4a5a7a5c4a7a;b7f5a4a5a6a7a6a5c4a;c7c4aa6a5b6a7ab5b6a;b6a5b6ab6a2b7a6ab3b4a;h6c",
        ";;l6b;k6a2a6a;i4a6a2b7a;h6a5a2b3a7a;f6a5a2c3a5a6a;1bc6a2a1a2c3a7aj4a;3a4ab4a5a2e3a7ai4a5a;7a5a6aa7a3a2b6a7a5a2a3a6aa7a4ac4a5a3a6a;6a7d3a2a3a7b5a2b6a7a5a7a6a5a6a5b6a;4a5b7a6a1a2a3a7a3a5a3a5a6aa5h;a4a3a7a1a3a2b3a2b5a7aa7a5c3a2a1b4a;b7a5a1a2a5c3b5a6b5c3a1c4a;b4b5a7d3a2a3a7a5b3a2a3a2a1a4a;c7d5a2a1b2a5c1c2a3a;e6a7a1d3a5c1a4c5a;f7a4a1a3a2a5a3a5a7b;g4a3a1c3b5a6a;g4a1d3c7a6a;g7a4a1b3d7a5a7a;h7a6a3a5b3a5a7b;h6a7f6a;h7b6aa6a7a5a6a",
        ";;;;k3a;4bf2aa3bk5a;5a7ae2a3b1a6aj5b;4a6a4ac2a1a3a1a5a7ah7b5a4a;a6a7ac3a1b2a6ah7a6b3a;a3a6a7a4a2a1b3a5a7ac7e6a5a2a3a;a4a3a6a7a2a1a2a6b7ac5b6c3a1b4a;a4a1a3a7a2a3a5a4a6a7ac7a6a5a3b1b3a;b3b5a1a2a7a3a5a7ac6b3a2a1b2a;a4a3a7a1d2a6a7ab7a6b5a3a1b4a;b4b1b2a3a7a6a7aa7a5a6a3b5a3a1a4a;b7a1a2a5a7c5a6a7a6b3a1b2a3b5a;b7a2a7b3a6b5c7a3a1b3a4b;c4aa4b6a3a1a5b7a3a1a4a;g4b1a2a5c4ae2b;h4a1b3a5b7a4ac4a1b3a;h7a3a1a5c6b7d6a3a;h7b5a7a5a6a7e;h4a7b4a7b4a;g4a7bb4a6a7a",
        ";a4a;a5a;4a5a4as5a4a;4b5a4aq4a5a3a;4a5a3a6af4ai6a3c;4a5a3a5a6ae4bg7a5a3b5a;4a5a3a1a7a6a4ac3a4a6ab4aa6a7a5a1b3a5a;a5a3a1a3a7a6aa4a5a3a5bb6b7a3a1b3a5a3a;a5a3a1b7b6a5a3a5a3a5ab6a7a3a1c3b5a;a4a3a1b3a7a6a1a2a5a7b4aa7a5a3a1c3a5a4a;a5a3b1a2a7a4a2a7b6bb7a5a1c3d;b3a1c7a2a5a6b7ab6a7a3a1e5a4a;b4a3a1b6a1a3a2a7a6ab7b3a1c3a5b4a;b4a2a3a2c6a7bb6a7a5a1d3b5a4a;c4a5a7a2a7b5a7a6b7b3a1c3a4a;d4a6a5a3a7a3a5a7c3a1b3a5c;e4a5b6a1b5a7a5a3d4a;g4a6a2a3a5a7b5b4ac4b;i6a2b5a7a6a4ac4d;i7a6a2a7d6b5a6ac4a;i6a7h6a4a7a5a4a;j7a6aa7a6b7a6a7ab4a3a4a;h7a6a7ab6bg4a5a",
        ";;;;;e7c;c6a4a1b2a5a6a;b6a2a1b2a1b2a7a;b6a1b2a3a5a2a1a5ac5a4b;a6a3a1c7b3a1a5a6a5b2a1b4a5a;6a4a1d7b2a1a4a6a5a1a2a1a2a1a2a;7a3a2a3a1b2a1b2a6b4a3a2a1a3b4a;5b2a1a2a5a3a1b4a7a5a3a6a7b5a3a2a5a;b7a5b1b2a4b7a6b2a1a2a5a6a2a5a;c7b6a3a4b3a5a4a1a2b3a2a4a6b;e6a3a2a3f2a3c4a6aa7a5a7a;e6a1b3k4b2a3a7a;e6a1c3m6a;e6a1c3i4d7a;e6a2a1b4a3b4b3a4b2a3a6a5a6a;e6a7a3a2a5a3a2a4a5a4b5a3b5a7a;e6c5a6a4a2a3a5a4a3a7a4a3a4a7a;e6b5a7c3b5a7b5a7a5a4a6a;f6a7ba6b4b7ac6a7b",
        ";;;e5a;d5a1a5a;d5a1a4b5a;d3a4a6b7af5a;c5a6b3a6a4a7ad5a1a5a;b5a4a2a4a6a5a3a5ab1a6a1b5a;a5b2b6a7a3a2a3a7aa3a2a1a2a3b5a;5a3a1a2d3a2a6a7a5a1a4a2a4a1b5a;7a2a4a2a4b6a1a2a6a7a1a4b3a4a2a3a;5a7a5a6a3c2a4a6a7a4a6d3a6a5a;a5a7e2c6a7b6e5a;f5a1b2c1a2a1b7a6a5ab5c;f7a1b2d1a2b3a7a6aa5a3a6a;f7a1c6a1a4a2c1a2a7b3a4a7a;f7a5a1b7a1a7a2b4a2d4a7a;e5a7b3a2a6a4a7a4a6a2b4a6a4b7a;d5a1a4a7b6a2a4a7a4a6a2b4a6a7b;d5a3a5a7aa5a3a7a4b7a4b6a7a;e3a1ab5a7f6b7a;i5a7da7b6a7a;i7a6b7ac6a4a7a",
        ";a7a;7b;7a;7a;7bn1b;7bk2a1aa2b;7be3bc1a2b1b3a1b;7ae3a2a4a3ab1a2a4a1b3a1a2a;f2a4c5aa3a1a2a1a2b1a2a;7ad7a4b5a7a4a5a4a1a2e1a;7ac7a5a4a6b2a3a7a1a2a4a2a3a2a3b;b1a7a2a4a2a3a4c7a2a4a6a2a6a2b3a1a;b1a5a4b6a1c4a7a2a6b4b3a2a3a1a;b1b5a3a2a1b4b6b1a7a6c2a3a;c1a3c1a5a2b6a2a4a5a3a5a6a4a3aa5a6a7a;f1aa7a4a5a3a6b4e5d;h5a3a2a6a4a6f7a5a6a;a7af7a4a6a7a4a6b4c6a3a4a7a;7bf6a7a6d7a6a4b6c;7af7a6a7b4b7a6b4b7b;g5c7a5a7a6a7b6b7a;7bi5a7ca7a6a7a;7aj7a6a7ab7a6b",
        "f6b;f6a5a6a5a6a;g6c;g6a7a;e6a3a4b6b;d7a3a1a3b2a6a;d7a2b6a7a3a4a7a;c6a2c7b2b7a;c7a3b2a5a4a1a3a7a;c6d4a2b5a6a;d6a7a6a5a4b6a;f7a5a3a2a7a;f7a3a1a2a7a;f4a1b3a7a;e7a1c2a7e5ac7a5a;e6a1b2b5a4d5a7ab6a7a;e5a1b2d4b3a4a5a7a6a3a7a;e5a1b2i5a2a4a7a;e5a1c2h5b6a;e6a1c4a2e3b4a6b;e7a4a1b5a2c4a3a5a4a3a7a;e7b5a3a5a3a2b6a3a6a4b7a;e6b7d3a4a7b6a5b7a;f7a5a6b7a5b7a6a5b6a7a",
        "d2a5a6a5a;c5a3a2a4a3a4a;c5a2a3a7a3b5a;b4a3a2a4a7a2b6a;b7a3b2a3a2a3a6a7a;b5a6a4b3b6a5b6a3a;d5a7a5a3a6a4a7a;e5a2a3a5a7a5a;e5a1b6a7a;e5a1b5a4a;d6a4a1a2a4a;c5a7a1b2a5a7a5a6a4bd6a3a6a;c7b1b2a6a7a4a6a5cb6a7a6a3a;c7a5a1b2a6a7d5a7a5aa7a5a7a;d3a1b2b7b5a6a5a6a7ab7a5a;d2a1b2b3a6a7a6a7cb6a4a;d3a1b2d5a6a7a5a6a5b4a6a;d3a1b2d3a4c5a6a3a4a5a;d3a1c2h6b5a7a;d7a1c2f3a2a7a4a5a;d7a5a1b4a3a2b4a3a6a2a6a7a;d5a6a5a3c2a3a6a4a6a4a7a;e7a6a7b5a2a4a7b6b7a;e6a4a7aa7a6a5a7b4b7a",
        "h2a4a2aa3b4a2a;d1a4b3a2a1b4b1a2a4b2a;d3a4a2a3a7a4c2a3a2b4b2a5a;d7c6a3a2a4b2b1b4a2a1a4a5a;c4a7a2a1a2a4a7a4a5a3a4a3b4a7a4a7a;b3a1a7a1a2a7a2a7b5a3a7a4a7b4a5a4b;a5a3a5a3a2a3a5a1a7a4a7a4a7b6a4b3b4a7a;a3a7b3a2d7f6a4b3a4a7a5a;b7c4b3b4a7k5a;c7d2b4a7b6c7f;e3b1b5b6e7d;d2aa5a1b5a1a6d5a1a3a1a3a;d5aa2a1a2a5b6c3b1c3a;d3aa1b2a7a6a3a6b1b5a1b5a;e3a1b2a7a6d5a1a5a7aa2a;e5a1b3a7a4a6b7a6a1b7a;e2a1b2a7c3a4a5a7a1a5b;d3a4a1b4c7a3a4a3a4a7a4a7a;e7a4b3a4a2a4a7a4e7a;e5a2a3a1a4a2c4a2a3a4b3a;e5a4a1b2a1a2d4a5a3a;e5a4a2b4a1a2a4b3a4a;f7b5b1a4a7b4a7a;f5a4a5a7a4b5a7a3a7a",
        ";;;;;;;l3a6a4a;i3a6a4a6a4a7a3a;h4a6a7a5a1a4a6b;g4a6a7b5a1a4a6a7a5a6b;f4a5a4a6a7b4a1a6a7a5a6a7a;e6a7a5a1b7a6c7b1b7a;e7c6a7a5a2b1b4a7d4a;b6b5a6b7b5a1b2a1b2a3a6a7a6a4a;a6b4b3b2a3a2b1b2c1a2a6a7a4a6b;a6a5a4a3a5b2d1a2a3a1a2c4a7e;4a5a3a2a4b7a3a2j3a5c6a7a;7a2c4a7a4a2k4a5c7a;7a3a2a3a2b1a2a4a3a2e3a2b4b5a7a;a6a5b3a2a3a5c2c5a3a5a2b6b;b5a7a6a7c4c2a3a7a3a5a4b7a;f7a6a7a6b3a5a7a6a7a5b7a;e1a6a5a7a1a7a5a6a7aa6a4b7a",
        ";;;;;;;;i4ab1a4a;h6ba3a1a3a;g5a6b4a1b3ab2a6a;g3a4a7a2a1b2a4b2a5a;d4a6a4a1a2a4a3a1b2a5a2a1a5a;d6c1b4a7a4a3a6a5a1b3a;d3a6a7a3b5a3a2a1b6a7d;e5a7b4a2a1a2a1b2a4a7a6a7a3a7a2a3b;b5a6d4a2b1a2e4a7a4a6b5a3a7a;a5a4c5a4a2j4a6a7b1a7a;2a4b3a6a4a5a2i3a5a3a4b6a4a;5a2a3b4a2c3a2g3a5a4b6a;3a4b5a2b3a4b2c3c2a5a6a4a;a3a5b4a6a7a4a3a4a2a3a6a3a4a3a6a3a;e5a7b6a7a3a5a7c5a6a;e5b7a3a7a5a6ba5a4a7a",
        ";;;;;;;k1c;f1d2a3d2aa1c;e1a3a1b3a5b2a5a6a5a3ab2b;e1a3aa3a5a7b5b2a6a2a3ab3a1a;g3b7a6a7a5a1a2a6a5a6a5aa3b;f1a3b6a7a6a1c6a7a2a4a3a5a3a;d1b6a7a6a1a3a6a1b2a5a1b4a6a5a3a1a;c1a2a3a7a5a6a1a2a7a3a2a6a4a1b7a5b2a;c1a3a5a6c2a4a6a4a2a4a7a4a7a4a6a3b4a;c1a5a3a5a7c5a1a2a1b3a7b5a6a7a4c;d3a4b7b5a3a1b3a2b3a7b6c4a2a;d6a4a6a5b7a5a3a2a3a4a5a7a6a7d4a;d6a5b6d4a6c7a6a7a6a4a6a5a;c7a5a3a6a4a3a4b3a4a7c3a7a5a6a5a1a;c4a5a6a4a5a6a5b3a5a7a5a7a6a7a6a2a1a;d2a7g6a7a6a7a6a7a3a1a;g4a6a7a4a7a6a7aa4a6a7a",
        ";i3a5c7a3a;f5b3c5d;e5a3a1a3a7f5a;d5a1a3a5a7a6a5ab5b;c3a1a3a5a7a6a7a;b7a1b3a7a6a4a7a5a;a5b3b5a4a1b2a7a3a;a5a3b5b1a5a2a1a4a5a;a7a5b7a2a5b6a1a3a5a;5b3a5a6a1a7b4a1a3a7aa5b;7a2a4a2a6a1b2a1a2a7b6a4b7b;6a4c6a4a1b2a6a7a2b4a1b2a6b;a6a7b6a2b4a7b6a4a2a4a2b6a2a7ac3a4a;b5b7c6a4a2a5a4f6a4a7aa3a1a7a;e7c1b2a5a4b6a4b6b4a7a2a1a7a;e6a2a1c2a4a3a4a7a6c3a6a1a4a6a5a;e4a2a1e3a5a2c3a5a6a2a6a7a;e5a6a2b1b2a1a2a6b5a6a2a6b7a;e5a7a4b2b1a3a1a4a1b4b7b;f7b6b2a1b6b2b1a7b;f7c6b2b7b2b3a7a3a;f7a4a6a7a4a2a7d4a6a7a;f4b7a5a4a1a7ab5a7a2a7a",
        "i1a2d1a;f1a2b3e5a1a;e2a4a1b3a5a7b5a3a5a;d2b1a3a5a7b4b7b4a;c2a1b3a5a6b2ab2b;b2a1b3a5a7a6b;a1a5a1a3b7a4a3a6a7a;a2a5a1a3a5a2a1a2a3a6a5a;a5a3b5b1a7b1a3a5a;a7a5b7a1a7a5a2a1a3a7a;6a3a1a5a6a1a7a6a1b3a7d5a;7a4a6a4a6a1d3a7b6a4b6a7a;5a6a4a6b3a1a3a5a7b4a2a4a2b4b7a;a5a7b6a3a5a6a7b5a6a4f6ac3a6a;b5c7c6a3a5b4e6a4a7a5b1a7a;e7a6b1b2a6a4b6a4b6b5a7a2a1a7a;e6a1d2a3a5a4a6d5a7a3a4a7a5a;e5a3a1b2a1b3a5a3d5b3a6a7a;e5a6a4b2a1a3a1a2a6a7a5b3a6b7a;f7a6a4a3b1a3a2a5a1b3a5a7b;f7b6b3a1a2a7b3b2a7b;f7c6b2b7b2b3a7a;f7a5a7b4a2a7d5a6a7a;f5b7a3a5a1a7ab5a7a3a7a",
        "i1a2b1b;f1a2h;d1a2d1a4c1a2a1a;d2b1b3a4d3a4a1a;c2b1b3a2c1a2c;b2b1b3a4c;a1a2a1a2a3b4b7a;a2b1a2a3a4c1a6a;a4a2b3a5a6a2a4a1a6a;3a5a4a3a5a1a4d7a;7a3c5a4a1a4a6a7b5b6a;5e6b7a6a7a5a1b4a7a;a5a7d6b3a5a4a1b3a7a5a;d6a7a4b3a5a6a4a3a5a7a3cc4a6a;d7a5a6a3c6a7b4a6a3b7ab4a1a6a;c6a7a3a5a3a1b6a7a6b4a7a3a7a4a6a3b7a;a5a6c4b1b4a7a6a1b7c5a1a4a1a7a5a;a7b6a7a6a4a1a4a7a1b6a4a7a1a4a7a4a6a4a7a;a6b7c6a4a6a4b1a6a7a6a1a4a6a7c;b7bb7b5a7a4a6a7b4a1a6b7a6a;f7f6a7a6a5a4a7a;f5a7b6a3b7a6a5a3a6b;f4a5a7aa7ca3a7a5b;f6b7aa7a3a7ab7a5c",
        "j1a;d1bd1b;d1ba2c1a2a;d2a5a7a6a7a1a3a7a;d7a5a3b6b7a6a7a;c2a3c5a6a7a6a3a6a2a;c7a3d7b1a3a5a7a;c7a3a5a3b6b1a3b7a;c7a3e5a3c7a;c7b6a5b6a1b3a6a;d2a1f5a6a7a;e7a4a7a2a1a6a3a5a6a4ad4a7a;g7a1b3c5a7a2ab7a5a7a;f7b1b5a3c5a6a7b6a5a7a;e4a6b1a4a3a5b3b5a3a5a3a5a2a;e7b6a1a6b7a5a3c5a3b6a;g7a1d5a3c6a5a2b;g7a6a1b2a5a3c7a4a;g7b4a3b6a3b6a7a2a;h7e6a5a6a;h2a7a6a7aa7a6b7a;g2a7a6b2aa4a5a3a7a;g4b6a7aa2a6a2b7a;l7d2a",
        "h1a;b1ae3a1a;b1ba2a4a1b3a;b2a3a7b5a1b2a;b4a5c6a3a5a7a2a;b3b5a6a7c6a7a1a;a6a3c6a4a2a4a5a7a1a;a7a5b3a5a6a3b5a7a2a;a7a3d5a2a1a5a7a1a;a4b5b2a1c6a7aa2a;b2a4a2b1b3a5a6a7a4a1a3a;e7a6a3a1a3a5a6b7a5aa2aa1a2a6a7a;f4a1b3d6b7a2a1a6c;e4a2a1b5c3a5b6a7b6a5a7a;d2a7a2a1a2a5a6a3c5a3a6a3a5a6a;d7c1a6b4a5a3c5d4a;f7a2a1a2a1a6a3c6a4c;f7b2a1b7a3c7a6a;f2a6a7b5a7a5a3a5a7a;g4a7ca7a6b7a;h7a6a7ab2a6b7a;g4a6b2ac6a5a7a;f4a7a6a7ac7a4c;l7e",
        "i2a;c3ae2a;b2a1ae2a1a;a2a1a2af1b;a2a1a4ae4a3a1a2a;a2a3a6a7b4a7b6a3b4ad2a;b3a7b6a5a6a7a6cc2a;c4a3b5a7c6a7aa2aa2a;c4a5c6c5a7a2ba1a2aa2a;c4a5b3a5d6a1b2a1a2b;c4a5d2a1a5a7a1a4b1a3a2aa2a;d4a2b1a2a3a6a7c4a1c2a1b;e4b7a6a3a6a7d4a1a2b1a6a7a;f4a7a2b7f1b2a6b4a;f4a7a1b7e6a7b6a5a6a;f4a7a1a2a5a6a5h2a;f7b3b6a5a6a3c5b6a4a;h7a2c6a3b5a6a3a4a;h7b3b6a3a5b4a;h4a6a7b4a6a5a6a4a;i4a6a7ab4a6a7a;i6b4ab4a5a6a;g4a7a6a7ab2a6a5a6a;m4b7a4a",
        ";;;;;e6a7a6a7a5a;c5b3a2b3a4a6af5b;b6a4a1a2a3a6a7a3b7ae6a4ac5b;5a4a2e7b3a2a5ae5a2a5aa6a3a6a;7a3a4a2c3a4a3a2b4ae5a2a3a4a1a2a6a;6a5a4a5c4a1b3a2a4af3a2b3a6a;a6b4a1e4a2a3a7ae7a2a3a6a;c5a7a5a2c4a2a4b6ad6a2a7a;d5b3a2a1a2b3b5a6a7b6a2b7a;e5a1c2c4b3c1a2a4a7a;e4a1c2e3a2c3a6a;e5a1d2g3a4a7a;e6a1d3a2b3a2b3a4a7a;e7a6a1c4a3a2a4a5a4b2a4a6a;d6a4a6b3a1a5a4a2b5b6a4a3b7a;d7a3a4a7a5a7b5a2b3a7aa6a7b6a;d5a4a6ad7a2c7a;e6a7ae6a2b4a5a;m6a7b",
        ";;;;q3d;p3a1e3a;p3b5a6a5a3a1a;e3a5cj3a7a6a3b;c5a4a2b4b7ag3ab7a6b5a;a5b2b4a7c4a7ae5a2a5aa7a6b5a;5a2b4a6a4a6a7a6b4a5ad5a4a2a7b6a5b;7a3a7d3a1a3a6b7a5cb7a6d5a;a5a3b1d3a6d7ad7a4b7a;d5b1b3a6a4b6a7aa5ab7a4a7b;e7a3a1b6a4c6a7c5a4a6a7a;e7a1c4b6b4f6a7a;f3a1b3a6c4a6e5a;f7a1c6a4a6e7c;e5a6a7a1b5a2a6a7a6c4c;e4a2a7b5a7a2a4a2a3b7a4a2a1a2a1a;e2b6ab7a2a4a2a6a5ab3b2a;e2b3ac4a2c;e2be2a1b2a;m1a2b",
        ";r2a5a;h1b2ad4a5aa2a1b2a;f3a1a3a1a4af2a7b3a1a4a;e1a3a5a6a1a4a3ad7a6d3a1a5a;d3a4b6a4a3b4ac4b7c6a4a3a5a;e6a7a4a3a6a3a5a3ab4ad7b3a4a;d4a3a4a1a3a4a7a5a4ad4a5ab7b4a;c6a3a4a3a6b3b4ae3a6ab7b4a;a7a6a4a6b7a6b7be5a3a4a5a7a6b4a;7a6e7a6c3a5aa2ca6b7a6b4a5a;7a4a6a7a6b3a1a3a7a4a7a2a1a2ba5a7b6a7a6a;a5a7a6a3a1c4a7a4a6a2ea5a4a6a7a;e7a4a3b6a4a3a7a2e6a4a7a5a;e5a4a1a3a6a4b3a6a7b5a7a3a6a7a5a3a1a;c2a4a5a4a1a3a7a6a7a6a3e6b7a1b4a;c1a2aa6a1a3a6a7a6d3a6b7a6a2a1a4a1a;b1a3ab7a4b1a7a6a7b6c7c2a3a;c4aa6b7a4a1a7a3a7e4a2c;c1aa2b5a7c3a6a2a5a4a7a5a2a1b2a;e2a1a5ab5a4a3a2b5ac2b;e2ba3a1aa5a1a2a1a2aa1a3b;f2ab4a3aa2b1a2ab3b;n2b",
        "f5a3a;f5a3a5a3a5a;g5a6a5a;g5a7a;e7a6a4b7a;d5a2e7a;c5a4a2b6a7a4b3a;b5a1b2b7b2b5a;b7a1b2d1a4a5a;b5a1b4a2d6a;b5a7b6a2c6a7a;c5a7d3a4b7a6c7a;f7a1b2c6a4b6bc5a7a;f5a1b2a1a2d4b7a5b4a7a;e5b1b3a1a2a4a2d4c2a7a;c5a3a7a5a1b6a1a6b4a2f4a5a;c3a6b7a3a4a2b7a6a4a2c6a2a3a5a;d7a6a7a5a6a2a7a5a6a1a2c7a3a5a;d5a7aa7a5a7a1b6a2c4a7b;h7a5a3a1a5a6a4b6a5a;i7e6a4a6a;h7a6b7ab7a4a6a;g5c6a5aa7a2b6a;m7d",
        ";j1a3a;h3a6a1a6a;h3a6a3a6a3a;i6a7b3a;g5a6c7a;f5a2c1a2a6a;f4a2a1a6a7a4b;e3a1a2b7b4b5a;d5a1b2c4a1a4a5a;d5a1b3a2d7a;e7b6a4c6a7a5d;f5b7a6a3a4a2a7a4a6b7a;h5a1b2c4d7ac6b;h5a1b2a1a2d4b7c4a7a;e5aa5a7a1b3a1a4a6a2d4d5a;e6a7c3a1a6c7a2c4a2b3a6a;f7d3a7a6a7a6b2b7a3a1a3a;f7b5b6a2a6a7b2c3a5b;f5ba5a6a2a7a5a7a4a2a4a7a;j5a7ca5a6a4a5a;k7a6a7ab6a4a7a;i5a6a3a6a5aa5a4a2a7a;o7a6c",
        ";;g1ab1a;f1a2b1a2b1a;f5a1e5c;f5a2a1a2a1a2a7a4a2a5a;e2a4d7a4b7a4a;f4a3b4a7b4b2aa1a2a4a2a;e3a1a3b7b3a4a5a6b2a5a6a2a;d4a1b3d1a4a2a6a2a5a6a5a;b1a2b1b3e7a6b5a6a5a6a5a;b2a3a2a7c3a4a3a4a7a6a5a6b5a6a;b2a3a1b2a4a1a4a2a3a6a5a6d5a;c3a4a1b7a1a4a1a3a6hb4b;c4c1a2b4a2a3a4a7b6b7a6a7b4a3a4a;d4a7a2a1a7a4c3a7d3b7a3b4a2a;d2a7b6a7a4a7c6a5a6b3e4a;e6a7b4a7a6f3b7a3a2b;e2a7c6a7a3a6c3c4a5a2a;g6a5a2a7a4a7c4a3a4a7a;j2a7a6a7aa4d;k7cb4b7a;i2a4c2aa2a3b7a;o7c4a",
        "a1ab7a5aa4a5a;a1a2a7a3a2a7a1b3ac7a4a;b3a7a2a4a1c2a4a3a6a4a7a2a;1aa7a3b2a1a3a4a5a4a6a2a1a5a4a1a;a3a7a5a7a4b2a3b7a4a1b2a6a;a6a3a5a6a3b5a3a7b2a1b4a6a;b5a1a2b7a3a4a7a6a3a1c6a2ac7c;a6a2a1b2a3a5b6b2a1b3a6ac7b6a;a6a1c2a3a1b3a7a3a1b5a4ab6b4a;b5c3a2a1b5a6a4a2b7ab4a7a5a;c5c3a2a3a7a4a2a4a6aa1aa7a4a5a;b1a6a5a4a5a2a3a6b4a7b2aa6b3a6a;e4b1a2a5a6c7b6b4a5a;e7a1c4a6b2a3a6c4a5a;d6a7a2a1a3a5a6a7a2a1a4a6a3a4a;c6a7b5a4a7a6b5a1b2a4a3a;c4a7a4b5a7b5b1a2a6a7a4a;d4ab7b5a2a7a4a3a6b;g7e6b7a6a;h6a7ba7b3a5a;g7b4a5ab4a3b;f7c3a7ab6a3a2a6a;e6a7b5bb5a6a3a2a7a;l6a7a6a7a5a",
        "d1a;d3ah1a;b1a3a7a5a4db6aa1a;c4a5a2a5a1a2a1a4aa6b;a1aa7a3a5a1a2c6a4a2b4a1a;c7a3a7a2a3c6a4a1a2a6a1a;b6a5a4a7a3b5a7a6a2a1a2a6a;c5a2b3a5a4a5a6a2a1b3b1ab4a7a6a;b6a2c3a5b6a4a2a1a2a6a1ab4a7b4a;b6a2c3a2c5a1b3a7ab4a7a6a;c5c2c5b2a1b6ab7a4b;b1a4a5c2a3a7b5a3a6ab4a6b;d4c2b6c7aa1aa7a4a5a;f5a2b4a6b4a6a7a6b3a4a;f5a1a2a3a7b2a3a6b4a5a;e7b2a3a7a6a7a2b4b3a4a;d7c5a7b5b1a2a6a5a;d7ba7c3a7a2a3a7a6a;e4aa6a7b5a7a6b7a;h6a7b4a7b5a4a;h6a7a5ab4a3a5a;g6a7a3a7ab7a2a5a;f7b5bb6a5a3b;l6a7a4a7a",
        "h4b;g2a4ac2a4a;g4a2ab4b;c1a4ab4bb4a2aa6a1ab1a;c1a4a6b7a6a4d6a4ab1a;b4b1a6b7a4d7a1a2a4b;c4a2a6a7a4b5a3a6a5a1a2a4a;c6a1a7b4a5b7b1b2a4ad1a;b4b5a3a5a3a7a6b7a3a1b2a6aa1aa6b;c6a5a1b3a6c5a3a1b2a4ab4a6a3a;b1a6a5a1b5b1a3a5a1b2a4a1aa4a6aa1a;c6b7a5a1b3a7a5a1b2a4a1a6b5a;c2a6a5a7b5b7b1a2a4a2a1a4a5a3a1a;d6bb5a1a4a6c3a2a4b5aa1a;g3a1b5a6a4a7a2a4b5a6aa1a;e1a2a6a1b5a7a6a4b6a3a7a;e3a7b5a7c6a4c3a;e6a7a3a7c5a7a4b7a3aa1a;f7aa7c5a7a4a6a7a1b;h1a7g;i4a7b1a6a5b6a;i7a5a7a2aa7a3a6a;g7c5ab7a5b7a;m7b6a7a",
        ";b3a5ab1b3a;b5b6a7a3a1a5b;b7a4a3a1a3a5a6a2a6a;b6a2a4a5a4a6a4b3a5a;a3a1a2a4b5a7a6a4a2a5a;7a2a3a2c7b4a2b6a;7a2a4a2c3a4a2c6a;7a3a4a3a4a3a4a2a1b4a5a;a6a1a2a1a2a1c4b7a5c;b5d4a3a4b3b4a2a6a7a5bd5b;f5a1b2b3b4a2a4b7a5b7a5a4a7a;f5a1c2e3a4b6a7a4a2a3a7a;f5a1c6a3b2i5a;e7a6a1c4c3a2g3b;d5a3a7a5a1a3a2a6b2d4b3c;e5b7a5a6a7a1a6a1a2c4a3a7a5a;g7b5a3a2a6a2c3a7b;g7a6b7a6a7a3a2b6a3a;h5a7a6a7c6a4a6a1a;i7a4a7ab3a6a4a7a;g5a7a6b5ab5a4a2a7a;g5a7a6a7ab5a4a2b5a;m7c5a1a",
        ";;c4ac6a;b6a4a6b2a6a;b6a7a5a4b7d;a2a5a3a7a6a7b5a4a6a;2a3a1a3a5b4a7a5a2a6a2a;7a3a5a3c7a5a3a5a7a2a;7a3f1a3a5a7a;7a4a3a2a3a1a3a1b3a7a2a6a7a2a6a;a1g4a5b7b4b7a4ad1aa4a;a2a4d7a6a2a3b2b7a6cc1a3a5a7a;f6a1b3b5a7a4a2a6a7b1a3a4a5b2a;f4a1c5a3c5a6a4a7a5b3b6a;e2a7a1c7a3a5a3c5a3d5a2a;e6a7a6a1a5a3a7b3d5d2a;e7a6a7a2a5b4a6a3d7a2a5a2a;g7b6a7a2a6a3d7a6a;g6a7c6a7a5a3b7a2a;h6a7c2a7a5b7a;i7a5a7ab4a7a5a4a;g4a7b5a6ab4a5b4a;f2a6b7bb2a6a5a2a4a;m7c6a4a",
        ";c1ad1a5a;c1a3aa1c3a;b1a5b3b1a3a4a2a;b5a4a3a1a5a3a5a1c;a4a2a1a5b6a7a5a3a4a;4a1a2a6a5a6c5b6a4a2ab5a;7a6a5a3c5a3b5a7a1a5a6a3b;7a3d2a3a1b3a7a5b3b7a2a;4a1a2a1a2a1c2a3a6a5b3a6a7a5a4a;a6a4e6a4a3a2a7a4a7b3a7bb6a5a6a7a;f6a2a1a3b4b6a4a7a4a6a4a6b5a3a2a;f4a1b4a3c4a7c6a5a6a5a4a6a;e3a7a1c5a3a6a4a2b4a3a7a4a3a2a4a;d4a6a7a2a1a2a7c3a4a2a4a3d4a;c2a6a7b6a5a4a2a4a3a5a2a6a4a7a2a3a4a;c3a6a7a4a7a6a7a6a7c4a2b7a4b;c3a6a4aa7a5b6a7b1a7a2a6a7a;f2a4a7b6a7b6a7c;g2a7da4a7c1a;g4b7a6a7ab2a7a4a2a;f2a5a6a7b2ab7a3a6b;f6c7a2ab4a5a3a7a5a;m2b6a7a4a",
        ";;;m6a7a6a;l6a5c6a;k7a5a2a5a3a5a6a;j6a5a3a2a5a2a5a6a;j7a3a2a1a3a2a5b6a;i6a5a3a1b2a1a5a3a6a;c7ea6a2a3a1d2a3a6a;b7a2a1b2a4a7a5a1a2a1e3a5a;a7a1a2b5a7b3a7a1g3a5a;a6a2c7c2a5a7d6a1b2a5a;7a2d5a7a5a2a3a7a5d7a5a3a5a;7a2a5a2c5a2b3a5b3a5a3a5b7b;7a3b5a4a6a1b3a2a3a5a3b5a3b5a7a;a7a6a4a6a1c5a3a2a3b2b3c6a;b4a6b4b6a5a2f3b2a4a7b;d6a7a5a4b2e3b2b5a4b6a7b;e7a6a1a4b1a3a5a3a7a2b3a7a5a4b7a6a;e7c4a6a2b7a4a6a5a3a4a6a7c;e7a5a7a6a7a2a3a7e5a6a;d7a6b7a6a4a3a6bc6c;d6ca7ce6b",
        ";;;l4a6a4a;k6a5a3a5a4b;j7a3d5a7a;i7a5a3a1a3a1a3a6a;i5a3a1b3a1a3b4a;h4a3b1d2a3a7a;h4a3a1a2a1b2a1a3a6a;h6a3a1f3b4a;b4b7a6a7b3a2a1g3a4a;a7a2a3b7c6a1f2a1a5a4a;4a3b5a7a4b2a7a1a6a7b2a1b3a7a;7a5c6b3b7b6a2a3a7a6a2b4a;7a5a6a5b7a3a5b6a2a5a1a5a2a6a4a;7a6a7a6b1b5a6a5a3e2a6a;a4a2c1a2a7a5c3b5b3b4b;b7c6a4a6a5g3a5a6a3a7a4a;d4a7a2b7a3a5a7a5a6a2a5a6a7a5b6a7b;e7b2a4b5a7a6a7a5b6a7d4a;e7e5a7a4a7c6a7a;d7a6a7a4a7a5a6a4ab7a4b7a;d4ba7b4bd4b",
        "n2a;l2a1a2a;j2b1b2aa2a;j1b3b4a2a3a;i2a3a5b3a5b4a;h2a5b3d5a7aa2a;h2a6a3b1a3a1a3a6a2b;h4a5a3a1b3a1a3b5a2a;h4a3c1c3b6a2a;f2b6a3a1a3a1b3a1a3a6a2a;b2ab2c5a3a1f3b4a;b6b7a3a6a7a3b1a4a1b4a1b3a4a;a7a2a3b6a7a6b1a6a7a1a6a7a1b5a2a;4a3b6a7a2a4a3a7a2a6a7a4a7b1a6a4a5a;4a5d3c7d6a7b6b7a2a;7a5d7a3a5a7b6a4a3a7a4a7b6a;7a6d1b5a7a2a7a6a7a6b7a6a7a4a2a;a4a2b1b2a6a5c4a7b6e4a2a3a;b7c6a4a6a5d1a5b3a5b3a6b3a6a;d4a6a2b7a3a5a6a5a6a3b6a7a5b6a7b;e7b2a4b5a6a4a7a5a3a6a7a6b7a4a;e7e5a7a4a7c6a7a;d7a6a7a4a7a5a6a4ab7a6a4a7a;d4ba7b6a4a",
        ";;;;;f7c;d6a4a2b3a5a6a;d4a2b5b2a6a;c5a2a4a6a7a6a2a3a7a;a6a5a1a3b5a7a4a3a2a7a;6a3a2a3b2b3a4a3b7a;6a2a4a3a4b5a2a1a4a5a;a6b5b4a1a3a4a3a5aa6a7c;b6a7b6a7a6a4a3b6a4a1b2a6af6a;g7a1b2a1c2c4a5ab6a4a6a;g7a1b2f1b2a3b2a5a;g7a1b4a3a4a2a3b2d4a5a6a;g7a6a1a4a3a6a3a5a1a2a3a4b6b;f7a5a7a6a5a3a6a4a6a1a2a4a7b;f6a5a6a7a1a7a6a4a7a3b7a;f4a5ab3a7e5a6a5a;k7a6a7ab7a4a7a;j6a5a6a7aa6a5a3a7a;j7b6ab7a6b",
        ";;;;h3a5a;f3b1a6a;e3a2a6b3a4a;d7a6a5a1a3a6b;c5a2a3a4a7a6a4a7a;a5b2b4a7a4a3a2a7a;5a1b3b2b6a3a2a7ad4a5a;7a2a4a3a6a3a5a1b3a7ab5a4a2a5a;a5a3a4a5a3a4b6a2a6aa5a4b3a5a4a;b7bb7a6a3a2b7a2a1a2a5b3aa3ac7a;g7a1a2b1e2a4a5a3a7a6a4a7a;g7a1b2f1b4a5a3a2a6a;g7a1b4a1a6a2a4a1a2b1a2a4a7a;g7b2a7a2a6a4a6a1a2a6a4b6a;f5a6a7b5a1a7a6a4a1a2a7c;f4a6aa7a1a7d3a4a7a;f4a5aa5a4a7ca7a6a7a;j5a7a6a7ab6b;i7b6a7ab5a4a3a7a;i5a7bb7a6a5a7a5a",
        ";;;;h3a5a;f3b1a5a;e3a1a2a6a3b;d7a6b2a3a6a5a;c5a2b3a7a6a4a6a;a7a5a1a2a6a7a3a4b6a;5a1b2a4a2b6a3a4a7ad3a5a;7a4c6a4a6a1a2a4a7ab5a3a2a5a;5a6a5a6a5a3a4b6a2a5aa5b3b5b;a7a4a6ab7a6a4a2b7a1a2a1a6a5a3aa3aa5aa7a;a5a1a6ac5a1a2a4a1a2a1c2a6a5a3a7a6a5a7a;b2a4ac5a1c2b4a2b1b4a5a2b7a;b3a1a5ab7a1b4a1a6b4a1a2a4a1a2a4a7a;c2a5ab7b2a7a4a7a3a4a1a2a6a4a6a7a;f5a4a7b6a4a5a7a4a1a2a7c;f3a7c2a6b7b4a6a7a;f2a7a3a5a1b7a3b7a6a7a;f2a4aa5b2a1a5a3a5a7b;g4aa7b6a5a6a5b4b7a;i7cb7b5a7a5a",
        "f1a6a3a;f1a3c6a5a;g3a6b3a5a;h5a6a;f5a7a6a7a5a;e4b2c4a5a;d7a2c6a7a4a6a;c5a4a2c5a7a2a4a6a;b5a3a1a2b4a7b3a2a7a;b7a3a4a2e1a2a7a;b7a2a1a2a6a2d6a7a;c7c4a2c4b6a7a3a;d3a7c6a3a4a2a4a6a7b5a;f7a1c2c4d6a;e7b1c3a2b4a2b4a7ab6b;d7a6a5a1c5a2b6a2b4b7a6a2a7a;c5a7b5a1b7a4a2a7b4a2c4a2a4a7a;c5b7a5a1a5b7a6c4a2d4a5a;d7c1b5b7a3a4a2c6a5a1a5a;f3a6a1b5a7a6a2c4a7b5a;g7a6a3a1b5a4c6a7a;g7g6c5a;f5c7bb5a1a2a6a5a;m7a6b7a",
        "h2a4b;g4a3a1a3b2a;g4b3c4a;f1c6a4a3a4a;f1d2a3a7a;f2c1a3a4a6a;g2a7b3a4a5a2a;g1a7a3a4a5a6a5a;f2a6a4a1a6c7a2a;f2a4a6a5a6b4b7a;f4a3e4a7b;f2a4a3c7d2a;g7f3b7a;f6b2c4a7b3a4a6a;e6b5a1c2a7a6b7a2a4b;d1a7b5a1c2a6c7b4a7a;d1a7a6a2a1c4b6c7b2a;d5a6a2a7a4a2a4a5a6a7d4a2a;d5b2a7b6a5a6a4a6a3a7a6a2a;d1aa2b7c1a6a4a3a6a;h2a7a6a2aa7b6a;h2a6a7ab2a4a7a;h5b2ab5c;m2c",
        "i3ac1a;h5a2b3b1a3a;g2a3a2b4a5b;h5a1a3a5a6a3a;h1b6a7a4b;g1b3b4b3a;h6b5a7b;i6a4a3a6a3a;h5a6a1a4a7a5b;g3a6a3a2a6a3a5b3a;g3b4c3c6a;g3a6a4b6a7a4a2a4a3a;g3a6a4a6b7d4a;e3a6a7a2a1b2a6a4c7a3a;d4a7c1b2a4b2a4c7a;c1a2a7b6a1c4a7a4d7aa3b;c1a4b7b1c4b7a4a2a4a7c6a;c1b2aa6a3a1b3a1a4a7b4a7c3a;c1cb7a4b3a1a7a4a7d6a;d1ac6a7c4a7a4a7a6c;i3a7b1aa7c;i5cb5a6a5a;h7a5bc5c;n5a6a5a",
        "b7a6a5a;b5a2b5a;c5a1a3a6a;c5a1a3a6b7a4a;a7a6a1a2a5a3a2b4a5a;b6b5a2a1a2a1b7ah3a2a;b4a3b1a3a6a7a2a3a6ag5a3a;b5a1c7b3a1a3a6ae4a7a4a3a;b2a1b2c1b6af7a6b4a;b5b7a5a1c3a6ae6b4a6a7b;d6a5a3b2a6a4ae6a7a5a6a4a6a;e2a7a5a1a4a6ad2a6a5a7a3a5a;f6a1b3a4a7b5aa3a4a5c;c3a2b4a1b2a3c4a7a4a3a7a2a;b3a1d3a1a6a3a4a6a3c6b;a5a3a1c6a7a6a3b4a7a3b4a6a2a;a6a7a1b6b3c4b3a6a3a4a7a;a7b3a1a7b6a4a6a4a3a7a3b6a;a2a7a4b6a7a6b4b7b5a6a4a;c5a7b5a6a7a6a7a6a7a6b4a;h4a7bb7a5b;h7a5a6ab2b4a;f5a7a5bb5a2a5a;g2bb7d",
        "b4a3a2a;b2a1b3a;c2a1b3a2a7a;c2a1b7a6a7a6b;a5a2a1b3a4a3a4a5a7a;a2b3a5a3a1c5a6a5ag6a7a2a;b4b3a2a3a7a6a2a5a6af4a6a4a;b4a1a2a1a7b5a2a5a2ad7a6a2a5a4a;b2a1c3a2a1a2a6ad2a7b6a7aa7a;b3a5a6a3a2a1b4bd6a5a7a6a7c;c3a6a5a2b3a7ae6a7a6b7a1a7a;f7a3b7ae6a5b7a5a6a;f6a1a2a4a6ad6a4a6b5a2a;d3b2a1a2a3a4a6c4a5a3a6a7a;c1c3a2a1a6a3a6a4a3a5a4a6a4a;b3a1c3a6a5a6a3a5a7a4a3a6a7a;a7a3a1b3a7b6a4a5d4a7a4a;a6a7a2b7a6b4a5b3a7a4a6b;b6a5a2a6a7c6a5a7b5a7a;c2a6a7aa2a7c4a6a7b;i7bb6a2a4a;h7a4bb4b;f6a7a4bb6a3b;f2cb7b6a4a",
        ";w2a;a4at3a2a;a3ab1cn3a2b;2a3bb1ei4b2a3a2a;3a4a3a4aa1c2a1a2a5a3ad3a6a3b4b6a;2a3a7a2b1f4ac2a6a5a7a5a6a4a2b;a4b6a1c2d6a5ab5a6a7a5a6a3c;a5a4b7a3d6a1a4a5aa2a5a7a6a3b5a3a;a4a5b6a2d4a1a4a3aa4a6a7a4c3b2a;b6b4a2b3b2b6ab3a6a7a5b3c2a;b3a6b7a6a3b2a4bb5a7a3a6c4a;c5a4a6a7a6b3a5a2aa4a7b6a3d;d5a3a6a5a3a2b4a6c5b6a7a3a2a;e4a7a4a1b2a4a6a5a3b5b7a2a;c1aa2a1a2c3a4a5a7b6a5a7a;d3a1a2a3a5b7a4a5a6a4b6a3a;c3a2a1a3a6a5c4a3a5a4a5a7a;c2a7a1b5a6a5b4b6a4a7a2a;e4a2a5a6a7b6a7b6a7a;j7ba2a6a4a;j4a6ab4b;h4a6a4ab6a3a2a;h3bb6c",
        ";;;d4b6c3a;c3a2a1b3b6a4a;b4a1c2a1b3a7a;a4a1c3a1a3a2a1a2a6a2aa2a;a6a5b3a2a3a4a5a1a2a6a3c;3a2a1b4a1a6a7a5a1a2a6b1a4aa2a3a;7a2b3a5a1a2a3a1a2a4a7b1a4a6a2a3b;6a3b5b2a1b2a4a7a3a5a6a5a2a5b2a3a;a6a5c2a3b5a7a5b2a3a2b3a2a5ba2aa2a;b7e6a4b6a3f5a3a6a2a4a3a6a;e7a6a5a3a1a2a4a5a3a5a3b5c6b1a6a;d6b3b1b3a6a3a5b3b5a3a4a3a2a3a7a;c4a3a4a1f6a2a5c4b6a2a3a7a;d6a7a3a1b2a4a1a2a7a4d3a4a3a5a6a;e7a6a5b1a2a6a7a4a2b1a2a4a6c;f6a5c2a1a2a3a4a1b2a4a7a6a;f7b5b2a1b6b4a2b6b;f6b7a6a5a3b6a7a2b4a7a;f6a3a4b3a1a7d6a4a6a;e4b6b3b2a4ab3c4a;f3ba7a4a6ac7a4b",
        ";;;;;d3a5a6a5a;c2a1b2a4a7a3a;b3a1b2a1b2a6a;a6a1b2a1a3a6a2a5a3a5a3a1a5a;a4a2a4b2a6a7a2a6a5a6a1a2a5a3c;7a1b4a5a1a7a4a2a7a6a5a1a3a6a1a2a3a;7a4c6a5b3a5a7a6b5a7a6a3a6a2a3ab3aa3a;7a6c4a3b6a7b4a2a4a2a1a4b5b7a2a3b5a;a7g4a5b4a2a4e5a1a7b2a3a;d5a7b4a1b7a3a4d6a4a6a5a3a1a6a;d7a2a1c2a5b4a6b4a6a3a6a1a4b5a;c5a6a5a1c5a1a3a5a3a5a3b5a6a3a6a7a;d7b3a2b1a5a3a7a5a7a5b3a6b7a;e7a6a4a2c6b3b1a3a5a7b;f7a6c1b6b3a2a1a7b;f7d3a2a7b3a2a3a7a;f7a5c1a7d5b7a;e5c3a7a2a5ac6a3a7a;f3aa5b7ac7a5b",
        "j1a;j4be1a3a1a;i1a4b1ac3b4a1a;i1a4b1ab3c6a1a;i4a1a3ba3e;d6c4aa4a1a3a4a3d4a;c2a1b4a5c1a3a4a1b3b4a;b2a1b5a2b5a7a1a3a4a1a3b4a1a3a6a;a7a1b5a2a5a7a5a7a6a4a1a3c4b3a4a;a5c2a5a3a7a4a7a5a4a3c6a4a1a3a4a;5a1a2a5a7b6a4b7a5a6a3b4a1a3b4ad1a;7a2a5a4e6a7a5a6a3a4a6a3b4ba6a1a4a6a;7a6b7a6a4a6a7b5b2a7b6a4a3a6a4b6a4b6a;a7f5b7a2a5a7a5a2a5b6a4a1a7a3a6b;d7c5a2a5a7a1b6b7a5b6b1a6b;d7a2b1a2a5a7a4a1d2a6b4b7a;c6a7a1a2c4a1a7a4a1c4a7a6a4a7a6a;d7a5a2c4b6a7e6d;e7a5b2a4a6a7a5a7a2b5a7b6a;f7a2a5a6a1a4a7b2a5b7a6a;f7b5a7a4b7b4a6a7b;f7c2b7d6a4a7a;e7a6a7a6a7a5a7ab7a6a4a6a;e6ab7a6a7ac7b6a"
    ];

    function getPalette(dexId as Number) as Array<Number> {
        var base = (dexId - 1) * PAL_STRIDE;
        var p = new [PAL_STRIDE] as Array<Number>;
        for (var i = 0; i < PAL_STRIDE; i++) {
            p[i] = PALETTES[base + i];
        }
        return p;
    }

    function decodeSpans(dexId as Number) as Array<Number> {
        var chars = RLE_DATA[dexId - 1].toCharArray();
        var n = chars.size();
        var spans = [] as Array<Number>;
        var x = 0;
        var y = 0;
        var i = 0;
        while (i < n) {
            var ch = chars[i].toNumber();
            if (ch == 59) {
                y++;
                x = 0;
                i++;
            } else if (ch >= 97 && ch <= 122) {
                x += (ch - 96);
                i++;
            } else if (ch >= 49 && ch <= 55) {
                var colIdx = ch - 49;
                var runLen = 1;
                if (i + 1 < n) {
                    runLen = chars[i + 1].toNumber() - 96;
                    i += 2;
                } else {
                    i++;
                }
                spans.add(x);
                spans.add(y);
                spans.add(runLen);
                spans.add(colIdx);
                x += runLen;
            } else {
                i++;
            }
        }
        return spans;
    }
}