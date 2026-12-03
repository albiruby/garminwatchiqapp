import Toybox.Graphics;
import Toybox.Lang;

module TinyReefSprites {

    // Draws a compact pixel-art matrix with optional horizontal flip
    function drawMatrix(
        dc as Dc,
        rows as Array<String>,
        palette as Dictionary<Char, Number>,
        x0 as Number,
        y0 as Number,
        px as Number,
        flipX as Boolean
    ) as Void {
        var h = rows.size();
        for (var r = 0; r < h; r += 1) {
            var chars = rows[r].toCharArray();
            var w = chars.size();
            for (var c = 0; c < w; c += 1) {
                var ch = chars[c];
                if (ch != '.') {
                    var color = palette.get(ch);
                    if (color != null) {
                        dc.setColor(color as Number, Graphics.COLOR_TRANSPARENT);
                        var drawCol = flipX ? (w - 1 - c) : c;
                        dc.fillRectangle(x0 + drawCol * px, y0 + r * px, px, px);
                    }
                }
            }
        }
    }

    // Draws one of the 6 selectable fish species (2-frame tail/tentacle animation)
    function drawFish(
        dc as Dc,
        species as Number,
        x as Number,
        y as Number,
        px as Number,
        flipX as Boolean,
        frame as Number
    ) as Void {
        if (species == TinyReefSettings.FISH_CLOWNFISH) {
            var rows = (frame == 0) ? [
                "....kkkk....",
                "..kkOOWOkk..",
                "kkOOWOOOWOk.",
                "kOOOWOOOWkOk",
                "kOOOWOOOWOOk",
                "kkOOWOOOWOk.",
                "..kkOOWOkk..",
                "....kkkk...."
            ] : [
                "....kkkk....",
                "..kkOOWOkk..",
                ".kOOWOOOWOk.",
                "kOOOWOOOWkOk",
                "kOOOWOOOWOOk",
                ".kOOWOOOWOk.",
                "..kkOOWOkk..",
                "....kkkk...."
            ];
            var pal = { 'k' => 0x0A1424, 'O' => 0xF26D21, 'W' => 0xFFFFFF };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }

        if (species == TinyReefSettings.FISH_BLUE_TANG) {
            var rows = (frame == 0) ? [
                "....kkk...",
                "..kkBBBkk.",
                "k.kBBLBBk.",
                "kkBBBLBkBk",
                "k.kBBBBBBk",
                "..kkBBBkk.",
                "....kkk..."
            ] : [
                "....kkk...",
                "..kkBBBkk.",
                ".kkBBLBBk.",
                "k.kBBLBkBk",
                ".kkBBBBBBk",
                "..kkBBBkk.",
                "....kkk..."
            ];
            var pal = { 'k' => 0x0A1424, 'B' => 0x1E90FF, 'L' => 0x64D2FF };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }

        if (species == TinyReefSettings.FISH_YELLOW_TANG) {
            var rows = (frame == 0) ? [
                "...kkkk...",
                "..kYYYYk..",
                "k.kYLYYYk.",
                "kkYYLYYkYk",
                "k.kYYYYYYk",
                "..kYYYYk..",
                "...kkkk..."
            ] : [
                "...kkkk...",
                "..kYYYYk..",
                ".kkYLYYYk.",
                "k.kYLYYkYk",
                ".kkYYYYYYk",
                "..kYYYYk..",
                "...kkkk..."
            ];
            var pal = { 'k' => 0x0A1424, 'Y' => 0xFFC83D, 'L' => 0xFFF2A6 };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }

        if (species == TinyReefSettings.FISH_GOLDFISH) {
            var rows = (frame == 0) ? [
                "k...kkk...",
                "kk.kRWRk..",
                ".kkRRWRRk.",
                "k.kRWRRkRk",
                "kk.kRRRRk.",
                "....kkk..."
            ] : [
                ".k..kkk...",
                "k..kRWRk..",
                "kk.RRWRRk.",
                ".kkRWRRkRk",
                "k..kRRRRk.",
                "....kkk..."
            ];
            var pal = { 'k' => 0x0A1424, 'R' => 0xE83F2E, 'W' => 0xFFFFFF };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }

        if (species == TinyReefSettings.FISH_JELLYFISH) {
            var rows = (frame == 0) ? [
                "..cccc..",
                ".cCLLCc.",
                "cCCLLCCc",
                "cCkCCkCc",
                ".cccccc.",
                ".c.c.c..",
                "..c.c.c.",
                ".c...c.."
            ] : [
                "..cccc..",
                ".cCLLCc.",
                "cCCLLCCc",
                "cCkCCkCc",
                ".cccccc.",
                "..c.c.c.",
                ".c.c.c..",
                "..c.c..."
            ];
            var pal = { 'k' => 0x071526, 'c' => 0x22B8CF, 'C' => 0x5CEEFF, 'L' => 0xB5FCFF };
            drawMatrix(dc, rows, pal, x, y, px, false);
            return;
        }

        if (species == TinyReefSettings.FISH_NEON_TETRA) {
            var rows = (frame == 0) ? [
                "....kkk...",
                "k.kkCCCkk.",
                "kkCCCRRkCk",
                "k.kkRRRkk.",
                "....kkk..."
            ] : [
                "....kkk...",
                ".kkkCCCkk.",
                "k.kCCRRkCk",
                ".kkkRRRkk.",
                "....kkk..."
            ];
            var pal = { 'k' => 0x071024, 'C' => 0x3DF5FF, 'R' => 0xFF3377 };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }
    }

    // Dim mini clownfish for AMOLED AOD (<10% active pixel budget)
    function drawAodMiniFish(dc as Dc, x as Number, y as Number, px as Number) as Void {
        var rows = [
            "..OOOO..",
            ".OWOOWO.",
            "OOWOOOWO",
            ".OWOOWO.",
            "..OOOO.."
        ];
        var pal = { 'O' => 0x7A3815, 'W' => 0x6E7D85 };
        drawMatrix(dc, rows, pal, x, y, px, false);
    }

    // Bonus Stage 3+ Red Pixel Crab on gravel
    function drawCrab(dc as Dc, x as Number, y as Number, px as Number, frame as Number) as Void {
        var rows = (frame == 0) ? [
            "k.k....k.k",
            "kRk.kk.kRk",
            ".kRkRRkRk.",
            "..kRkRk...",
            ".kRRRRRRk.",
            "k.k.kk.k.k"
        ] : [
            ".kk....kk.",
            "kRk.kk.kRk",
            ".kRkRRkRk.",
            "..kRkRk...",
            ".kRRRRRRk.",
            ".k.k..k.k."
        ];
        var pal = { 'k' => 0x1A0B0E, 'R' => 0xE6482E };
        drawMatrix(dc, rows, pal, x, y, px, false);
    }

    // Bonus Stage 5 (100%+ Step Goal) Green Sea Turtle
    function drawTurtle(dc as Dc, x as Number, y as Number, px as Number, flipX as Boolean, frame as Number) as Void {
        var rows = (frame == 0) ? [
            "....kkkkk.....",
            "..kkGDGDDkk...",
            "kkGGDDDDDDGk..",
            "kGkGDDDDDDGkk.",
            ".kkGGGGGGGGk..",
            "...kGG..kGG..."
        ] : [
            "....kkkkk.....",
            "..kkGDGDDkk...",
            "kkGGDDDDDDGk..",
            "kGkGDDDDDDGkk.",
            ".kkGGGGGGGGk..",
            "..kGG....kGG.."
        ];
        var pal = { 'k' => 0x0A1C12, 'G' => 0x52C462, 'D' => 0x2F8540 };
        drawMatrix(dc, rows, pal, x, y, px, flipX);
    }

    // Left Ornaments
    function drawLeftOrnament(dc as Dc, ornId as Number, x as Number, yBase as Number, px as Number, lush as Boolean, sway as Number) as Void {
        if (ornId == TinyReefSettings.ORN_LEFT_NONE) {
            return;
        }
        if (ornId == TinyReefSettings.ORN_LEFT_TREASURE) {
            var rows = [
                "..kkkkkkkk..",
                ".kBBBBBBBBk.",
                "kBYYYYYYYYBk",
                "kBBBBYYBBBBk",
                "kBDDDDDDDDBk",
                "kBBBBBBBBBBk",
                ".kkkkkkkkkk."
            ];
            var pal = { 'k' => 0x1F120A, 'B' => 0x8F562B, 'D' => 0x5C3518, 'Y' => 0xFFC83D };
            drawMatrix(dc, rows, pal, x, yBase - 7 * px, px, false);
            return;
        }

        // Seaweed or Glowing Seagrass
        var isGlow = (ornId == TinyReefSettings.ORN_LEFT_GLOW_GRASS);
        var colMain = isGlow ? 0x2AE8E8 : (lush ? 0x4ED452 : 0x3A9E42);
        var colDark = isGlow ? 0x168A9E : 0x226629;
        var s = sway;
        var stalks = lush ? 4 : 3;
        for (var i = 0; i < stalks; i += 1) {
            var sx = x + i * 3 * px;
            var h = (i % 2 == 0) ? 12 : 9;
            for (var seg = 0; seg < h; seg += 1) {
                var off = ((seg / 3) % 2 == 0) ? s : -s;
                dc.setColor((seg % 2 == 0) ? colMain : colDark, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(sx + off, yBase - (seg + 1) * px, px, px);
                dc.fillRectangle(sx + off + px, yBase - (seg + 1) * px, px, px);
            }
        }
    }

    // Right Ornaments
    function drawRightOrnament(dc as Dc, ornId as Number, x as Number, yBase as Number, px as Number, blooming as Boolean) as Void {
        if (ornId == TinyReefSettings.ORN_RIGHT_NONE) {
            return;
        }
        var cMain = 0xA84FD1;
        var cTip = blooming ? 0xFF70F0 : 0xC468D9;
        var cRock = 0x7A848E;
        var cRockDark = 0x4E555E;

        if (ornId == TinyReefSettings.ORN_RIGHT_KELP_ORANGE) {
            cMain = 0xE66445;
            cTip = blooming ? 0xFFA26B : 0xF27D57;
            cRock = 0x4AB848;
            cRockDark = 0x2C7830;
        } else if (ornId == TinyReefSettings.ORN_RIGHT_GLOW_CORAL) {
            cMain = 0xE645C8;
            cTip = 0xFF99F0;
            cRock = 0x64B5FF;
            cRockDark = 0x3564B8;
        }

        var coralRows = [
            "T..T..T.",
            "C..C.C..",
            ".C.CC...",
            "..CCC.T.",
            "...C.C..",
            "...CC...",
            "...CC..."
        ];
        var pal = { 'C' => cMain, 'T' => cTip };
        drawMatrix(dc, coralRows, pal, x, yBase - 7 * px, px, false);

        // Small rock / crystal beside coral
        var rockRows = [
            ".RRR.",
            "RRDDR",
            "DDDDD"
        ];
        var rpal = { 'R' => cRock, 'D' => cRockDark };
        drawMatrix(dc, rockRows, rpal, x + 7 * px, yBase - 3 * px, px, false);
    }

    // Compact bottom metric icons
    function drawHeartIcon(dc as Dc, x as Number, y as Number, px as Number) as Void {
        var rows = [
            ".RR.RR.",
            "RRRRRRR",
            "RRRRRRR",
            ".RRRRR.",
            "..RRR..",
            "...R..."
        ];
        drawMatrix(dc, rows, { 'R' => 0xF0544F }, x, y, px, false);
    }

    function drawStepsIcon(dc as Dc, x as Number, y as Number, px as Number, gold as Boolean) as Void {
        var col = gold ? 0xFFC83D : 0x4DC8F0;
        var rows = [
            ".CC....",
            "CCC....",
            ".CC.CC.",
            "....CCC",
            "....CC.",
            ".....C."
        ];
        drawMatrix(dc, rows, { 'C' => col }, x, y, px, false);
    }

    function drawBatteryIcon(dc as Dc, x as Number, y as Number, px as Number, pct as Number) as Void {
        var fillCol = (pct <= 20) ? 0xFF5A5F : 0x62E39E;
        dc.setColor(0xD5E6EC, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + px, y, 2 * px, px);
        dc.drawRectangle(x, y + px, 4 * px, 5 * px);
        var fillH = ((pct * 4) / 100);
        if (fillH < 1 && pct > 0) { fillH = 1; }
        dc.setColor(fillCol, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + 1, y + px + (4 - fillH) * px + 1, 4 * px - 2, fillH * px - 1);
    }

    function drawCalIcon(dc as Dc, x as Number, y as Number, px as Number) as Void {
        var rows = [
            "..O..",
            ".OYO.",
            "OOYOO",
            "OYYYO",
            ".OOO."
        ];
        drawMatrix(dc, rows, { 'O' => 0xFF7B3B, 'Y' => 0xFFD166 }, x, y, px, false);
    }
}
