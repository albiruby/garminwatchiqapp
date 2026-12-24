import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Procedural round bento box (FR-001). The bezel is the wooden rim and three
//! dividers make the slots: 0 = carb (bottom), 1 = main (upper right),
//! 2 = side (upper left).
class BentoRenderer {
    //! Per theme: rim, dark edge, highlight, thin ring.
    static const THEMES = [
        [0xD69A58, 0x8A5527, 0xF6CE8C, 0xA96F32],
        [0x3A2C32, 0x140E11, 0x7A5C66, 0xC9962E],
        [0xC4302A, 0x6E1210, 0xF2776A, 0xF2C14E]
    ] as Array<Array<Number>>;
    static const DIVIDERS = [90, 210, 330] as Array<Number>;
    static const SLOT_ANGLES = [270, 30, 150] as Array<Number>;
    static const LEAF = 0x7FC84A;
    static const LEAF_LIGHT = 0xA5E06C;
    static const LEAF_DARK = 0x5DA336;

    //! Sprite scale: 4 on 360-416 px screens, 5 on larger ones.
    public var scale as Number;
    public var slotX as Array<Number> = [0, 0, 0] as Array<Number>;
    public var slotY as Array<Number> = [0, 0, 0] as Array<Number>;
    public var cx as Number;
    public var cy as Number;
    //! Radius of the food area inside the rim.
    public var inner as Number;

    private var _sectors as Array<Array<Point2D>> = [] as Array<Array<Point2D>>;
    private var _bars as Array<Array<Point2D>> = [] as Array<Array<Point2D>>;
    private var _leaf as Array<Number> = [] as Array<Number>;

    function initialize(width as Number, height as Number) {
        cx = width / 2;
        cy = height / 2;
        var radius = width < height ? cx : cy;
        inner = radius - (radius * 22 / 195);
        scale = radius >= 220 ? 5 : 4;

        // Largest circle that touches the rim and both dividers.
        var bar = 5.0;
        var d = (inner + bar) / (1.0 + Math.sin(Math.PI / 3));
        for (var i = 0; i < 3; i++) {
            var a = Math.toRadians(SLOT_ANGLES[i]);
            slotX[i] = Math.round(cx + d * Math.cos(a)).toNumber();
            slotY[i] = Math.round(cy - d * Math.sin(a)).toNumber();
            _sectors.add(sector(SLOT_ANGLES[i]));
        }
        for (var i = 0; i < 3; i++) {
            _bars.add(barShape(DIVIDERS[i], 7.0));
            _bars.add(barShape(DIVIDERS[i], bar));
        }
        scatterLeaves();
    }

    //! @param active slot being edited, or -1 to draw all three normally
    function draw(dc as Dc, slots as Array<Number>, theme as Number, active as Number) as Void {
        var c = THEMES[theme];
        var outer = cx < cy ? cx : cy;
        Ui.clear(dc);
        dc.setColor(c[1], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, outer);
        dc.setColor(c[0], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, outer - 3);
        dc.setPenWidth(3);
        dc.setColor(c[2], Graphics.COLOR_TRANSPARENT);
        dc.drawArc(cx, cy, outer - 6, Graphics.ARC_COUNTER_CLOCKWISE, 95, 175);
        dc.setPenWidth(2);
        dc.setColor(c[3], Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, outer - 12);
        dc.setColor(c[1], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, inner + 3);

        for (var i = 0; i < 3; i++) {
            var color = LEAF;
            if (active >= 0) {
                color = i == active ? LEAF_LIGHT : LEAF_DARK;
            }
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(_sectors[i]);
        }
        drawLeaves(dc, active);

        for (var i = 0; i < _bars.size(); i++) {
            dc.setColor(i % 2 == 0 ? c[1] : c[0], Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(_bars[i]);
        }
        dc.setColor(c[1], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, 13);
        dc.setColor(c[0], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, 10);
        dc.setColor(c[2], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - 3, cy - 3, 3);

        for (var i = 0; i < 3; i++) {
            dc.setColor(0x4C8A2C, Graphics.COLOR_TRANSPARENT);
            dc.fillEllipse(slotX[i], slotY[i] + 11 * scale, 10 * scale, 2 * scale);
            Sprites.centered(dc, slots[i], slotX[i], slotY[i], scale);
        }
    }

    //! Thin rising steam made of single pixels (FR-001 / NFR-001).
    function drawSteam(dc as Dc, phase as Number) as Void {
        var sway = [0, 1, 2, 1, 0, -1, -2, -1] as Array<Number>;
        for (var slot = 0; slot < 2; slot++) {
            var baseY = slotY[slot] - 9 * scale;
            for (var wisp = -1; wisp <= 1; wisp += 2) {
                for (var k = 0; k < 5; k++) {
                    if ((k + phase / 2 + wisp) % 4 == 0) {
                        continue;
                    }
                    var x = slotX[slot] + wisp * 4 * scale + sway[(phase + k * 2 + wisp + 8) % 8] * scale / 2;
                    dc.setColor(k < 2 ? 0xFFFFFF : (k < 4 ? 0xE4F7D2 : 0xBFE79A), Graphics.COLOR_TRANSPARENT);
                    dc.fillRectangle(x, baseY - k * (scale + 3), scale, scale);
                }
            }
        }
    }

    //! Slot under a touch, or -1 for the rim.
    function slotAt(x as Number, y as Number) as Number {
        var dx = x - cx;
        var dy = cy - y;
        if (dx * dx + dy * dy > inner * inner) {
            return -1;
        }
        var deg = Math.toDegrees(Math.atan2(dy, dx));
        if (deg < 0) {
            deg += 360;
        }
        if (deg >= 210 && deg < 330) {
            return 0;
        }
        return deg >= 90 && deg < 210 ? 2 : 1;
    }

    private function sector(middle as Number) as Array<Point2D> {
        var points = [[cx, cy]] as Array<Point2D>;
        for (var a = middle - 60; a <= middle + 60; a += 6) {
            var r = Math.toRadians(a);
            points.add([Math.round(cx + inner * Math.cos(r)).toNumber(), Math.round(cy - inner * Math.sin(r)).toNumber()] as Point2D);
        }
        return points;
    }

    private function barShape(angle as Number, half as Float) as Array<Point2D> {
        var r = Math.toRadians(angle);
        var ux = Math.cos(r);
        var uy = -Math.sin(r);
        var end = inner + 4;
        return [
            [cx - uy * half, cy + ux * half],
            [cx - uy * half + ux * end, cy + ux * half + uy * end],
            [cx + uy * half + ux * end, cy - ux * half + uy * end],
            [cx + uy * half, cy - ux * half]
        ] as Array<Point2D>;
    }

    //! Fixed pseudo-random lettuce ruffles, stored as x, y pairs.
    private function scatterLeaves() as Void {
        var seed = 7;
        for (var i = 0; i < 44; i++) {
            seed = (seed * 73 + 41) % 1009;
            var a = Math.toRadians(i * 360 / 44 + seed % 7);
            var r = i % 2 == 0 ? inner - 8 - seed % 9 : 30 + seed % (inner - 56);
            _leaf.add(Math.round(cx + r * Math.cos(a)).toNumber());
            _leaf.add(Math.round(cy - r * Math.sin(a)).toNumber());
        }
    }

    private function drawLeaves(dc as Dc, active as Number) as Void {
        for (var i = 0; i < _leaf.size(); i += 2) {
            var lit = active < 0 || slotAt(_leaf[i], _leaf[i + 1]) == active;
            dc.setColor(lit ? (i % 4 == 0 ? 0xC6F29A : LEAF_DARK) : 0x4C8A2C, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(_leaf[i] - scale, _leaf[i + 1], scale * 3, scale);
            dc.fillRectangle(_leaf[i], _leaf[i + 1] - scale, scale, scale);
        }
    }
}
