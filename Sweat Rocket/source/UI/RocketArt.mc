import Toybox.Graphics;
import Toybox.Lang;

//! The player's rocket: body skin, crew in the visor and a procedural flame.
class RocketArt {
    private var _body as Sprite;
    private var _crew as Sprite;
    private var _colors as Array<Number>;
    private var _flame as Array<Number>;

    function initialize(state as GameState) {
        _body = new Sprite(SpriteData.ROCKET, SpriteData.ROCKET_W);
        _crew = new Sprite(SpriteData.CREW[state.activeCrewId % 2], SpriteData.CREW_W);
        // order: body, body shade, accent, accent shade, helmet ring, glass, nozzle
        _colors = [] as Array<Number>;
        _colors.addAll(bodyColors(state.activeRocketSkinId));
        _colors.addAll(helmetColors(state.activeHelmetId));
        _colors.add(0x6B7585);
        _flame = flameColors(state.activeFlameId);
    }

    //! body, body shade, accent, accent shade
    static function bodyColors(choice as Number) as Array<Number> {
        var skins = [
            [0xFFFFFF, 0xC0C8D4, 0xE5383B, 0xA4262C],
            [0x7CC6FE, 0x4A90D9, 0x1D4ED8, 0x1E3A8A],
            [0xD8F8E4, 0x9ADBB5, 0x10B981, 0x047857],
            [0xFFD23F, 0xE0A800, 0x4A4A5A, 0x30303C],
            [0x5B5F97, 0x3F4273, 0xB8B8FF, 0x8484D6],
            [0xFFD700, 0xC99700, 0x9D4EDD, 0x6A2FA0]
        ] as Array<Array<Number> >;
        return skins[choice % skins.size()];
    }

    //! outer, middle, core
    static function flameColors(choice as Number) as Array<Number> {
        var skins = [
            [0xE5383B, 0xFF9F1C, 0xFFE66D],
            [0x2563EB, 0x38BDF8, 0xE0F7FF],
            [0x15803D, 0x4ADE80, 0xE9FFD9],
            [0xC026D3, 0xFF70A6, 0xFFE4F1],
            [0x94A3B8, 0xE2E8F0, 0xFFFFFF]
        ] as Array<Array<Number> >;
        return skins[choice % skins.size()];
    }

    //! ring, glass
    static function helmetColors(choice as Number) as Array<Number> {
        var skins = [
            [0x4CC9F0, 0x24427A],
            [0xFFC300, 0x4A3B00],
            [0xFF70A6, 0x5A1F3A],
            [0xB26BFF, 0x35155C]
        ] as Array<Array<Number> >;
        return skins[choice % skins.size()];
    }

    //! Centred on cx with its nose at `top`.
    //! @param flameRows flame length in sprite pixels, 0 = engine off
    function draw(dc as Dc, cx as Number, top as Number, scale as Number, flameRows as Number, tick as Number) as Void {
        var x = cx - SpriteData.ROCKET_W * scale / 2;
        drawFlame(dc, cx, top + SpriteData.ROCKET_H * scale, scale, flameRows, tick, _flame);
        _body.draw(dc, x, top, scale, _colors);
        _crew.draw(dc, x + 8 * scale, top + 9 * scale, scale, Sprite.COLORS);
    }

    static function drawFlame(dc as Dc, cx as Number, y as Number, scale as Number, rows as Number, tick as Number, colors as Array<Number>) as Void {
        for (var row = 0; row < rows; row++) {
            // tapers to a point; the edge flickers by one pixel from frame to frame
            var half = 3 * (rows - row) / rows + 1 + (row + tick) % 2;
            for (var layer = 0; layer < 3 && half > layer && row <= rows - layer * rows / 4; layer++) {
                var w = (half - layer) * scale;
                dc.setColor(colors[layer], Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(cx - w, y + row * scale, 2 * w, scale);
            }
        }
    }
}
