import Toybox.Lang;
import Toybox.Graphics;

// MUSHROOM TALES color system: "Night Forest".
// Dark forest surfaces, cream type, coral action, gold value, aqua progress,
// violet rare finds. The 60 new sprite assets are built for this background.
module MushroomPalette {
    const BG      = 0x172722;  // deep forest background
    const PANEL   = 0x1E3329;  // raised list / card backing
    const PANEL2  = 0x243D31;  // second panel step
    const CREAM   = 0xFCF4C5;  // primary text, 13.99:1 on BG
    const MUTED   = 0xA9C39A;  // secondary text
    const LOCKED  = 0x7C9A6B;  // disabled / locked, 4.96:1 on BG
    const CORAL   = 0xFA5D52;  // action and selected row
    const GOLD    = 0xFFC83D;  // value, price, secondary action
    const AQUA    = 0x50D8C8;  // progress, headings, discovery
    const GREEN   = 0x58D753;  // success / ON
    const VIOLET  = 0xA6439E;  // rare
    const OUTLINE = 0x0B1A12;  // sprite and panel outline
    const SHADOW  = 0x0A1710;

    // Garden and biome accents.
    const MOSS    = 0x72E23E;  // bright garden grass
    const MOSS_D  = 0x3E8E2A;
    const PATH    = 0xC8E39A;
    const WATER   = 0x4FA8E8;
    const STONE   = 0x8A9A8C;
    const BARK    = 0x8A5A3A;
    const NIGHT   = 0x1A2230;
    const LIGHT   = 0xFFF8DD;

    const RARITY = [CORAL, MOSS, VIOLET, AQUA, GOLD];
    const RARITY_NAME = ["Common", "Uncommon", "Rare", "Epic", "Legendary"];

    function lerpColor(a as Number, b as Number, t as Float) as Number {
        if (t < 0.0) { t = 0.0; }
        if (t > 1.0) { t = 1.0; }
        var ar = (a >> 16) & 0xFF; var ag = (a >> 8) & 0xFF; var ab = a & 0xFF;
        var br = (b >> 16) & 0xFF; var bg = (b >> 8) & 0xFF; var bb = b & 0xFF;
        var r = (ar + (br - ar) * t).toNumber();
        var g = (ag + (bg - ag) * t).toNumber();
        var bl = (ab + (bb - ab) * t).toNumber();
        return (r << 16) | (g << 8) | bl;
    }

    function shade(c as Number, f as Float) as Number { return lerpColor(c, OUTLINE, f); }
    function tint(c as Number, f as Float) as Number { return lerpColor(c, LIGHT, f); }
    function rarity(i as Number) as Number { return RARITY[i]; }

    function isLight(c as Number) as Boolean {
        var r = (c >> 16) & 0xFF; var g = (c >> 8) & 0xFF; var b = c & 0xFF;
        return r + g + b > 360;
    }

    function bg(dc) as Void {
        dc.setColor(BG, BG);
        dc.fillRectangle(0, 0, dc.getWidth(), dc.getHeight());
    }
}
