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

    // Draws one of the 12 selectable fish species (varied silhouettes, 2-frame swim animation)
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
                ".....OOO......",
                "O...OWWOO.....",
                "OO.OOWWOOWO...",
                "OOOOOWWOOWEO..",
                "OOOOOWWOOWOO..",
                "OO.OOWWOOWO...",
                "O...OWWOO.....",
                ".....DDD......"
            ] : [
                ".....OOO......",
                ".O..OWWOO.....",
                "OO.OOWWOOWO...",
                "OOOOOWWOOWEO..",
                "OOOOOWWOOWOO..",
                "OO.OOWWOOWO...",
                ".O..OWWOO.....",
                ".....DDD......"
            ];
            var pal = { 'k' => 0x0A1424, 'O' => 0xFF6B2B, 'D' => 0xD94814, 'W' => 0xFFFFFF, 'E' => 0x101820 };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }
        if (species == TinyReefSettings.FISH_BLUE_TANG) {
            var rows = (frame == 0) ? [
                ".....BBBB.....",
                "Y...BKKKKBB...",
                "YY.BBKKBBBLB..",
                "YYBBBKKBBBKEB.",
                "YY.BBBBBBBBBB.",
                "Y...BBBBBBB...",
                ".....BBBB....."
            ] : [
                ".....BBBB.....",
                ".Y..BKKKKBB...",
                "YY.BBKKBBBLB..",
                "YYBBBKKBBBKEB.",
                "YY.BBBBBBBBBB.",
                ".Y..BBBBBBB...",
                ".....BBBB....."
            ];
            var pal = { 'B' => 0x1E90FF, 'L' => 0x5CE1FF, 'K' => 0x101828, 'Y' => 0xFFD93D, 'E' => 0xFFFFFF };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }
        if (species == TinyReefSettings.FISH_YELLOW_TANG) {
            var rows = (frame == 0) ? [
                "......YY......",
                ".....YYYY.....",
                "Y...YYLLYY....",
                "YY.YYLLYYEY...",
                "YYYYYYYYYYYY..",
                "YY.YYYYYYYY...",
                "Y...YYDDYY....",
                ".....YYYY.....",
                "......DD......"
            ] : [
                "......YY......",
                ".....YYYY.....",
                ".Y..YYLLYY....",
                "YY.YYLLYYEY...",
                "YYYYYYYYYYYY..",
                "YY.YYYYYYYY...",
                ".Y..YYDDYY....",
                ".....YYYY.....",
                "......DD......"
            ];
            var pal = { 'Y' => 0xFFD233, 'L' => 0xFFF3A1, 'D' => 0xD99B16, 'E' => 0x101820 };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }
        if (species == TinyReefSettings.FISH_GOLDFISH) {
            var rows = (frame == 0) ? [
                "W.....RRR.....",
                "WW...RWWRO....",
                ".WW.RRWWROO...",
                "..WRRRWWROEO..",
                ".WW.RRWWROOO..",
                "WW...RWWRO....",
                "W.....OOO....."
            ] : [
                ".W....RRR.....",
                "WW...RWWRO....",
                ".WW.RRWWROO...",
                "..WRRRWWROEO..",
                ".WW.RRWWROOO..",
                "WW...RWWRO....",
                ".W....OOO....."
            ];
            var pal = { 'R' => 0xFF4B3A, 'O' => 0xFF8C42, 'W' => 0xFFFFFF, 'E' => 0x101820 };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }
        if (species == TinyReefSettings.FISH_JELLYFISH) {
            var rows = (frame == 0) ? [
                "..CCCC..",
                ".CCLLCC.",
                "CCCLLCCC",
                "CCECCECC",
                ".cccccc.",
                ".c.c..c.",
                "..c.c.c.",
                ".c...c.."
            ] : [
                "..CCCC..",
                ".CCLLCC.",
                "CCCLLCCC",
                "CCECCECC",
                ".cccccc.",
                "..c.c.c.",
                ".c.c..c.",
                "..c.c..."
            ];
            var pal = { 'c' => 0x22B8CF, 'C' => 0x5CEEFF, 'L' => 0xC8FCFF, 'E' => 0x0A1C30 };
            drawMatrix(dc, rows, pal, x, y, px, false);
            return;
        }
        if (species == TinyReefSettings.FISH_NEON_TETRA) {
            var rows = (frame == 0) ? [
                "R....CCCCC....",
                "RR..CCCCCCCW..",
                "RRRRRRRBBCCEC.",
                "RR..RRRRRWWW..",
                "R............."
            ] : [
                ".R...CCCCC....",
                "RR..CCCCCCCW..",
                "RRRRRRRBBCCEC.",
                "RR..RRRRRWWW..",
                ".R............"
            ];
            var pal = { 'C' => 0x3DF5FF, 'B' => 0x2979FF, 'R' => 0xFF2E63, 'W' => 0xE6F7FF, 'E' => 0x101820 };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }
        if (species == TinyReefSettings.FISH_ANGELFISH) {
            var rows = (frame == 0) ? [
                ".....GG.......",
                "....GWK.......",
                "...GWWKW......",
                "W..WWKWWG.....",
                "WW.WWKWWGEW...",
                "W..WWKWWG.....",
                "...GWWKW......",
                "....GWK.......",
                ".....GG......."
            ] : [
                "......GG......",
                "....GWK.......",
                "...GWWKW......",
                ".W.WWKWWG.....",
                "WW.WWKWWGEW...",
                ".W.WWKWWG.....",
                "...GWWKW......",
                "....GWK.......",
                "......GG......"
            ];
            var pal = { 'W' => 0xF0F4F8, 'K' => 0x1C2538, 'G' => 0xFFD166, 'E' => 0x101820 };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }
        if (species == TinyReefSettings.FISH_PUFFERFISH) {
            var rows = (frame == 0) ? [
                "...D..D..D....",
                "..YYYYYYYY....",
                ".YYDYYYYYEY...",
                "DYYYYYYYYYYY..",
                ".YYCCCCCCYYD..",
                "..CCCCCCCC....",
                "...D..D..D...."
            ] : [
                "..D...D...D...",
                "..YYYYYYYY....",
                ".YYDYYYYYEY...",
                "DYYYYYYYYYYY..",
                ".YYCCCCCCYYD..",
                "..CCCCCCCC....",
                "..D...D...D..."
            ];
            var pal = { 'Y' => 0xF4C46B, 'D' => 0xC48B3B, 'C' => 0xFFF3D1, 'E' => 0x101820 };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }
        if (species == TinyReefSettings.FISH_BETTA) {
            var rows = (frame == 0) ? [
                "MM....PPPP....",
                "MMM..PPPMMM...",
                "PMMM.PPMMMC...",
                ".PMMMPPMMMEM..",
                "PMMM.PPMMMM...",
                "MMM..PPPMM....",
                "MM....PPP....."
            ] : [
                ".MM...PPPP....",
                "MMM..PPPMMM...",
                "PMMM.PPMMMC...",
                ".PMMMPPMMMEM..",
                "PMMM.PPMMMM...",
                "MMM..PPPMM....",
                ".MM...PPP....."
            ];
            var pal = { 'M' => 0xFF3D9A, 'P' => 0x9B30FF, 'C' => 0x45E6FF, 'E' => 0x101820 };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }
        if (species == TinyReefSettings.FISH_SEAHORSE) {
            var rows = (frame == 0) ? [
                "...GGG...",
                "..GGGEGG.",
                "..GGLGGG.",
                "D..GG....",
                "DDGGLG...",
                "..GGLG...",
                "...GGG...",
                "....GG...",
                "..G.GG...",
                "...GG...."
            ] : [
                "...GGG...",
                "..GGGEGG.",
                "..GGLGGG.",
                ".D.GG....",
                "DDGGLG...",
                "..GGLG...",
                "...GGG...",
                "....GG...",
                "..G.GG...",
                "...GG...."
            ];
            var pal = { 'G' => 0xFF9F43, 'L' => 0xFFD97D, 'D' => 0xD96B16, 'E' => 0x101820 };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }
        if (species == TinyReefSettings.FISH_SHARK) {
            var rows = (frame == 0) ? [
                ".......DD.......",
                "S.....DDS.......",
                "SS...SSSSSS.....",
                ".SSSSSSSSSSES...",
                "SS..SWWWWWWWWW..",
                "S.....WWWW......"
            ] : [
                ".......DD.......",
                ".S....DDS.......",
                "SS...SSSSSS.....",
                ".SSSSSSSSSSES...",
                "SS..SWWWWWWWWW..",
                ".S....WWWW......"
            ];
            var pal = { 'S' => 0x8FA3B8, 'D' => 0x5C7085, 'W' => 0xE6EEF5, 'E' => 0x101820 };
            drawMatrix(dc, rows, pal, x, y, px, flipX);
            return;
        }
        if (species == TinyReefSettings.FISH_KOI) {
            var rows = (frame == 0) ? [
                "W.....RRR.....",
                "WW..WWWRRRW...",
                ".WWWWWKRWWRWE.",
                "WW..WWWWWWWWW.",
                "W.....OOO....."
            ] : [
                ".W....RRR.....",
                "WW..WWWRRRW...",
                ".WWWWWKRWWRWE.",
                "WW..WWWWWWWWW.",
                ".W....OOO....."
            ];
            var pal = { 'W' => 0xFFFFFF, 'R' => 0xFF3B30, 'K' => 0x1C2538, 'O' => 0xFF9500, 'E' => 0x101820 };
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

    // Uniform 8-row metric icons (8 * 2px = 16px tall, matching 16px FontMetric 1:1!)
    function getMetricIconWidth(metricType as Number, px as Number) as Number {
        if (metricType == TinyReefSettings.METRIC_BATTERY) {
            return 6 * px;
        }
        if (metricType == TinyReefSettings.METRIC_CALORIES || metricType == TinyReefSettings.METRIC_DISTANCE) {
            return 7 * px;
        }
        return 8 * px;
    }

    function drawMetricIcon(dc as Dc, metricType as Number, x as Number, y as Number, px as Number, batPct as Number, goldSteps as Boolean) as Void {
        if (metricType == TinyReefSettings.METRIC_HR) {
            var rows = [
                ".RR..RR.",
                "RRRRRRRR",
                "RRRRRRRR",
                "RRRRRRRR",
                ".RRRRRR.",
                "..RRRR..",
                "...RR...",
                "........"
            ];
            drawMatrix(dc, rows, { 'R' => 0xF0544F }, x, y, px, false);
            return;
        }

        if (metricType == TinyReefSettings.METRIC_STEPS) {
            var col = goldSteps ? 0xFFC83D : 0x4DC8F0;
            var rows = [
                ".CC.....",
                "CCC.....",
                "CCC.....",
                ".CC..CC.",
                "....CCC.",
                "....CCC.",
                ".....CC.",
                "........"
            ];
            drawMatrix(dc, rows, { 'C' => col }, x, y, px, false);
            return;
        }

        if (metricType == TinyReefSettings.METRIC_BATTERY) {
            var fillCol = (batPct <= 20) ? 0xFF5A5F : 0x62E39E;
            // 6x8 battery icon (12x16 px at px=2)
            dc.setColor(0xD5E6EC, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x + 2 * px, y, 2 * px, px);
            dc.fillRectangle(x, y + px, 6 * px, px);
            dc.fillRectangle(x, y + 7 * px, 6 * px, px);
            dc.fillRectangle(x, y + px, px, 6 * px);
            dc.fillRectangle(x + 5 * px, y + px, px, 6 * px);
            var fillRows = (batPct * 5) / 100;
            if (fillRows < 1 && batPct > 0) { fillRows = 1; }
            if (fillRows > 5) { fillRows = 5; }
            if (fillRows > 0) {
                dc.setColor(fillCol, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x + px, y + (7 - fillRows) * px, 4 * px, fillRows * px);
            }
            return;
        }

        if (metricType == TinyReefSettings.METRIC_CALORIES) {
            var rows = [
                "...O...",
                "..OO...",
                ".OOYO..",
                "OOYYOO.",
                "OYYYYO.",
                "OYYYYO.",
                ".OOOO..",
                "......."
            ];
            drawMatrix(dc, rows, { 'O' => 0xFF7B3B, 'Y' => 0xFFD166 }, x, y, px, false);
            return;
        }

        if (metricType == TinyReefSettings.METRIC_DISTANCE) {
            var rows = [
                "..CCC..",
                ".CWWWC.",
                "CWCCCWC",
                "CWCCCWC",
                ".CCCCC.",
                "..CCC..",
                "...C...",
                "......."
            ];
            drawMatrix(dc, rows, { 'C' => 0x5CE1E6, 'W' => 0xFFFFFF }, x, y, px, false);
            return;
        }

        if (metricType == TinyReefSettings.METRIC_FLOORS) {
            var rows = [
                ".....GGG",
                ".....G..",
                "...GGG..",
                "...G....",
                ".GGG....",
                ".G......",
                "GG......",
                "........"
            ];
            drawMatrix(dc, rows, { 'G' => 0x7AE582 }, x, y, px, false);
            return;
        }

        if (metricType == TinyReefSettings.METRIC_ACTIVE_MIN) {
            var rows = [
                "....YY..",
                "...YY...",
                "..YYYY..",
                ".YYYYYY.",
                "....YY..",
                "...YY...",
                "..YY....",
                "........"
            ];
            drawMatrix(dc, rows, { 'Y' => 0xFFD166 }, x, y, px, false);
            return;
        }

        if (metricType == TinyReefSettings.METRIC_NOTIF) {
            var rows = [
                "...BB...",
                "..BBBB..",
                "..BBBB..",
                ".BBBBBB.",
                ".BBBBBB.",
                "BBBBBBBB",
                "...BB...",
                "........"
            ];
            drawMatrix(dc, rows, { 'B' => 0xA29BFE }, x, y, px, false);
            return;
        }

        if (metricType == TinyReefSettings.METRIC_STRESS) {
            var rows = [
                "........",
                "...AA...",
                "..A..A..",
                ".A....A.",
                "A..AA..A",
                "..A..A..",
                "........",
                "........"
            ];
            drawMatrix(dc, rows, { 'A' => 0xFF9F43 }, x, y, px, false);
            return;
        }
    }
}
