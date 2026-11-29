import Toybox.Graphics;
import Toybox.Lang;

// Small garden decorations. Each owned piece is auto-placed by ItemData.DECOR_X/Y.
// The motifs are simple pixel shapes so the garden stays readable at watch size.
module DecorRenderer {
    function glow(dc, x as Number, y as Number, col as Number) as Void {
        UIKit.pixelEllipse(dc, x, y, 10, 5, MushroomPalette.shade(col, 0.35));
        UIKit.pixelEllipse(dc, x, y, 6, 3, col);
    }

    function shroom(dc, x as Number, y as Number, cap as Number) as Void {
        UIKit.rect(dc, MushroomPalette.CREAM, x, y - 4, 2, 5);
        UIKit.rect(dc, MushroomPalette.OUTLINE, x - 1, y - 5, 4, 2);
        UIKit.rect(dc, cap, x - 4, y - 8, 10, 3);
        UIKit.rect(dc, MushroomPalette.tint(cap, 0.3), x - 2, y - 8, 4, 1);
    }

    function stone(dc, x as Number, y as Number, w as Number) as Void {
        UIKit.rect(dc, MushroomPalette.OUTLINE, x, y - 3, w, 4);
        UIKit.rect(dc, MushroomPalette.STONE, x + 1, y - 4, w - 2, 4);
        UIKit.rect(dc, MushroomPalette.tint(MushroomPalette.STONE, 0.25), x + 2, y - 4, w / 2, 1);
    }

    function draw(dc, id as Number, x as Number, y as Number) as Void {
        if (id == 0) {
            UIKit.pixelEllipse(dc, x, y, 16, 4, MushroomPalette.MOSS_D);
            UIKit.rect(dc, MushroomPalette.MOSS, x - 10, y - 2, 5, 2);
            UIKit.rect(dc, MushroomPalette.MOSS, x + 3, y - 1, 6, 2);
        } else if (id == 1) {
            UIKit.rect(dc, MushroomPalette.OUTLINE, x - 5, y - 4, 10, 3);
            UIKit.rect(dc, MushroomPalette.STONE, x - 3, y - 18, 6, 15);
            UIKit.rect(dc, MushroomPalette.OUTLINE, x - 5, y - 22, 10, 4);
            UIKit.rect(dc, MushroomPalette.GOLD, x - 3, y - 20, 6, 5);
            UIKit.rect(dc, MushroomPalette.LIGHT, x - 1, y - 19, 2, 2);
        } else if (id == 2) {
            UIKit.rect(dc, MushroomPalette.BARK, x - 10, y - 3, 8, 3);
            UIKit.rect(dc, MushroomPalette.BARK, x - 2, y - 3, 10, 3);
            UIKit.rect(dc, MushroomPalette.BARK, x - 8, y - 7, 3, 5);
            UIKit.rect(dc, MushroomPalette.BARK, x + 6, y - 7, 3, 5);
            UIKit.rect(dc, MushroomPalette.MOSS_D, x - 7, y - 4, 3, 2);
        } else if (id == 3) {
            UIKit.rect(dc, MushroomPalette.MOSS_D, x - 1, y - 11, 2, 11);
            UIKit.rect(dc, MushroomPalette.MOSS, x - 8, y - 10, 7, 2);
            UIKit.rect(dc, MushroomPalette.MOSS, x + 1, y - 8, 7, 2);
            UIKit.rect(dc, MushroomPalette.AQUA, x - 8, y - 11, 3, 1);
            UIKit.rect(dc, MushroomPalette.AQUA, x + 5, y - 9, 3, 1);
        } else if (id == 4) {
            shroom(dc, x - 8, y, MushroomPalette.CORAL);
            shroom(dc, x, y - 2, MushroomPalette.GOLD);
            shroom(dc, x + 8, y, MushroomPalette.CORAL);
        } else if (id == 5) {
            UIKit.rect(dc, MushroomPalette.OUTLINE, x - 13, y - 7, 26, 8);
            UIKit.rect(dc, MushroomPalette.BARK, x - 12, y - 7, 24, 6);
            UIKit.rect(dc, MushroomPalette.tint(MushroomPalette.BARK, 0.25), x - 10, y - 7, 16, 2);
            UIKit.rect(dc, MushroomPalette.MOSS_D, x - 8, y - 8, 8, 2);
        } else if (id == 6) {
            UIKit.rect(dc, MushroomPalette.VIOLET, x - 7, y - 8, 5, 8);
            UIKit.rect(dc, MushroomPalette.AQUA, x - 1, y - 13, 5, 13);
            UIKit.rect(dc, MushroomPalette.VIOLET, x + 5, y - 6, 4, 6);
            UIKit.rect(dc, MushroomPalette.LIGHT, x, y - 13, 2, 3);
        } else if (id == 7) {
            UIKit.rect(dc, MushroomPalette.OUTLINE, x - 10, y - 5, 20, 5);
            UIKit.rect(dc, MushroomPalette.STONE, x - 9, y - 5, 18, 4);
            UIKit.rect(dc, MushroomPalette.AQUA, x - 5, y - 9, 10, 3);
            UIKit.rect(dc, MushroomPalette.LIGHT, x - 2, y - 10, 3, 1);
        } else if (id == 8) {
            UIKit.rect(dc, MushroomPalette.BARK, x - 11, y - 18, 4, 18);
            UIKit.rect(dc, MushroomPalette.BARK, x + 7, y - 18, 4, 18);
            UIKit.rect(dc, MushroomPalette.BARK, x - 11, y - 20, 22, 4);
            UIKit.rect(dc, MushroomPalette.MOSS_D, x - 10, y - 20, 8, 2);
        } else if (id == 9) {
            stone(dc, x - 6, y, 14);
            glow(dc, x, y - 5, MushroomPalette.AQUA);
        } else if (id == 10) {
            UIKit.rect(dc, MushroomPalette.STONE, x - 7, y - 4, 14, 4);
            UIKit.rect(dc, MushroomPalette.OUTLINE, x - 6, y - 6, 12, 3);
            UIKit.rect(dc, MushroomPalette.GOLD, x - 3, y - 12, 6, 6);
            UIKit.rect(dc, MushroomPalette.CORAL, x - 1, y - 14, 2, 4);
        } else if (id == 11) {
            UIKit.pixelEllipse(dc, x, y, 20, 7, MushroomPalette.OUTLINE);
            UIKit.pixelEllipse(dc, x, y - 1, 18, 6, MushroomPalette.WATER);
            UIKit.rect(dc, MushroomPalette.tint(MushroomPalette.WATER, 0.4), x - 8, y - 4, 7, 2);
            UIKit.rect(dc, MushroomPalette.MUTED, x + 1, y - 8, 10, 2);
        } else if (id == 12) {
            UIKit.rect(dc, MushroomPalette.BARK, x - 8, y - 8, 16, 9);
            UIKit.rect(dc, MushroomPalette.shade(MushroomPalette.BARK, 0.25), x - 8, y - 2, 16, 3);
            UIKit.rect(dc, MushroomPalette.MOSS_D, x - 6, y - 9, 12, 2);
        } else if (id == 13) {
            UIKit.rect(dc, MushroomPalette.BARK, x - 2, y - 18, 4, 18);
            UIKit.rect(dc, MushroomPalette.MOSS_D, x - 10, y - 28, 20, 12);
            UIKit.rect(dc, MushroomPalette.MOSS, x - 7, y - 30, 12, 5);
            UIKit.rect(dc, MushroomPalette.GOLD, x - 6, y - 24, 3, 3);
            UIKit.rect(dc, MushroomPalette.GOLD, x + 4, y - 21, 3, 3);
        } else if (id == 14) {
            UIKit.rect(dc, MushroomPalette.MOSS_D, x - 7, y - 14, 2, 14);
            UIKit.rect(dc, MushroomPalette.MOSS_D, x - 1, y - 18, 2, 18);
            UIKit.rect(dc, MushroomPalette.MOSS_D, x + 5, y - 12, 2, 12);
            UIKit.rect(dc, MushroomPalette.MOSS, x - 1, y - 19, 3, 2);
        } else if (id == 15) {
            stone(dc, x - 7, y, 12);
            stone(dc, x, y - 4, 9);
            stone(dc, x - 2, y - 8, 6);
        } else if (id == 16) {
            UIKit.rect(dc, MushroomPalette.MUTED, x - 10, y - 12, 2, 12);
            UIKit.rect(dc, MushroomPalette.MUTED, x + 8, y - 12, 2, 12);
            UIKit.rect(dc, MushroomPalette.MUTED, x - 10, y - 12, 20, 2);
            UIKit.rect(dc, MushroomPalette.MUTED, x - 4, y - 8, 8, 1);
        } else if (id == 17) {
            shroom(dc, x - 8, y, MushroomPalette.AQUA);
            shroom(dc, x + 1, y - 3, MushroomPalette.AQUA);
            shroom(dc, x + 8, y, MushroomPalette.AQUA);
        } else if (id == 18) {
            UIKit.rect(dc, MushroomPalette.BARK, x - 5, y - 15, 10, 16);
            UIKit.rect(dc, MushroomPalette.BARK, x - 8, y - 12, 16, 4);
            UIKit.rect(dc, MushroomPalette.GOLD, x - 2, y - 11, 4, 4);
            UIKit.rect(dc, MushroomPalette.CORAL, x - 1, y - 10, 2, 2);
        } else {
            UIKit.rect(dc, MushroomPalette.VIOLET, x - 4, y - 17, 8, 17);
            UIKit.rect(dc, MushroomPalette.AQUA, x - 1, y - 15, 2, 8);
            UIKit.rect(dc, MushroomPalette.LIGHT, x - 3, y - 16, 1, 4);
        }
    }
}
