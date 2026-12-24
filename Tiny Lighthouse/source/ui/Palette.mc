import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

module Palette {
    const NIGHT = 0x060B14;
    const DUSK = 0x150B1D;
    const DAWN = 0x0A1822;
    const TEXT = 0xFFF7E6;
    const MUTED = 0x7E8BA3;
    const FOAM = 0x5BC8FF;

    // Beam colours per lamp: outer edge, middle, core.
    const LAMPS = [
        [0xFFB020, 0xFFD23F, 0xFFF3B0],
        [0x1FB5C8, 0x4FF0E0, 0xD0FFF8],
        [0xE0609E, 0xFF9EC7, 0xFFE3EF],
        [0x7A55E0, 0x4FF0A0, 0xD8FFE8]
    ] as Array<Array<Number>>;

    //! Dusk 16-19, dawn 4-7, starry night otherwise.
    function sea(hour as Number) as Number {
        if (hour >= 16 && hour < 19) { return DUSK; }
        if (hour >= 4 && hour < 7) { return DAWN; }
        return NIGHT;
    }

    function currentSea() as Number {
        return sea(System.getClockTime().hour);
    }

    //! Mix `percent` of `over` into `under`. The beam is pre-blended this way, so it looks
    //! translucent without needing alpha support (RISK-001).
    function blend(under as Number, over as Number, percent as Number) as Number {
        var c = 0;
        for (var shift = 16; shift >= 0; shift -= 8) {
            var a = (under >> shift) & 0xFF;
            var b = (over >> shift) & 0xFF;
            c |= (a + (b - a) * percent / 100) << shift;
        }
        return c;
    }
}
