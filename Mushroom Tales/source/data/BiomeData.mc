import Toybox.Lang;

module BiomeData {
    const COUNT = 5;
    const NAME = ["Mosswood Forest", "Glowcap Grotto", "Rainroot Marsh", "Emberbark Grove", "Moonveil Forest"];
    const SHORT = ["Mosswood", "Glowcap", "Rainroot", "Emberbark", "Moonveil"];
    const DESC = ["Where the tale begins", "Violet light under stone", "Quiet water and reeds", "Warm ash and ember caps", "Silver dusk, rare finds"];
    const LORE = [
        "Old moss keeps every footstep and gives a bell to anyone who listens.",
        "The cave answers in colors, never in words.",
        "Every rain that ever fell is remembered by the roots here.",
        "Autumn never quite leaves this grove.",
        "The last forest is the one you meet in a dream."
    ];

    // [sky, ground, foliage, accent, glow]
    const PAL = [
        [0x172722, 0x72E23E, 0x3E8E2A, 0xFA5D52, 0x50D8C8],
        [0x1A2230, 0x3E8A7A, 0x2A5E58, 0xA6439E, 0x50D8C8],
        [0x142A2A, 0x4FA88A, 0x2F7A5E, 0x50D8C8, 0x7FE8D0],
        [0x2A1714, 0xB86A2E, 0x7A3A22, 0xFFC83D, 0xFF9A3C],
        [0x191B2E, 0x6A5A9A, 0x3A365E, 0xA6439E, 0xC0B0FF]
    ];

    function name(i as Number) as String { return NAME[i]; }
    function short(i as Number) as String { return SHORT[i]; }
    function desc(i as Number) as String { return DESC[i]; }
    function sky(i as Number) as Number { return PAL[i][0]; }
    function ground(i as Number) as Number { return PAL[i][1]; }
    function foliage(i as Number) as Number { return PAL[i][2]; }
    function accent(i as Number) as Number { return PAL[i][3]; }
    function glow(i as Number) as Number { return PAL[i][4]; }
}
