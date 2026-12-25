import Toybox.Graphics;
import Toybox.Lang;

//! Geometry of the 7-cell cluster. All corners are computed once (RISK-001);
//! a liquid polygon is rebuilt only when its level changes.
class HexGrid {
    //! Index 0 is the queen cell, 1..6 the honey cells, clockwise from the upper right.
    var centers as Array<Array<Number> >;
    var walls as Array<Array<Graphics.Point2D> >;
    var chambers as Array<Array<Graphics.Point2D> >;
    private var _inner as Number;
    private var _levels as Array<Number>;
    private var _liquid as Array<Array<Graphics.Point2D> >;

    function initialize(cx as Number, cy as Number, r as Number, wall as Number) {
        var hw = halfWidth(r);
        var dy = r * 3 / 2;
        _inner = r - wall;
        centers = [
            [cx, cy], [cx + hw, cy - dy], [cx + 2 * hw, cy], [cx + hw, cy + dy],
            [cx - hw, cy + dy], [cx - 2 * hw, cy], [cx - hw, cy - dy]
        ] as Array<Array<Number> >;
        walls = [] as Array<Array<Graphics.Point2D> >;
        chambers = [] as Array<Array<Graphics.Point2D> >;
        _liquid = [] as Array<Array<Graphics.Point2D> >;
        _levels = [] as Array<Number>;
        for (var i = 0; i < centers.size(); i++) {
            walls.add(corners(centers[i][0], centers[i][1], r));
            chambers.add(corners(centers[i][0], centers[i][1], _inner));
            _liquid.add([] as Array<Graphics.Point2D>);
            _levels.add(-1);
        }
    }

    static function halfWidth(r as Number) as Number {
        return (r * 866 + 500) / 1000;
    }

    //! Pointy-top hexagon, clockwise from the top corner.
    static function corners(x as Number, y as Number, r as Number) as Array<Graphics.Point2D> {
        var hw = halfWidth(r);
        var h = r / 2;
        return [[x, y - r], [x + hw, y - h], [x + hw, y + h], [x, y + r], [x - hw, y + h], [x - hw, y - h]] as Array<Graphics.Point2D>;
    }

    //! Y of the liquid surface in a cell for a level of 0..100.
    function surface(cell as Number, level as Number) as Number {
        return centers[cell][1] + _inner - 2 * _inner * level / 100;
    }

    //! Half the chamber width at a given distance from the cell centre.
    function halfWidthAt(dy as Number) as Number {
        var d = dy < 0 ? -dy : dy;
        var hw = halfWidth(_inner);
        var h = _inner / 2;
        return d <= h ? hw : hw * (_inner - d) / (_inner - h);
    }

    //! The part of a chamber below the liquid surface.
    function liquid(cell as Number, level as Number) as Array<Graphics.Point2D> {
        if (_levels[cell] != level) {
            _levels[cell] = level;
            _liquid[cell] = buildLiquid(cell, level);
        }
        return _liquid[cell];
    }

    private function buildLiquid(cell as Number, level as Number) as Array<Graphics.Point2D> {
        if (level >= 100) {
            return chambers[cell];
        }
        var x = centers[cell][0];
        var y = centers[cell][1];
        var hw = halfWidth(_inner);
        var h = _inner / 2;
        var top = surface(cell, level);
        var w = halfWidthAt(top - y);
        var right = [] as Array<Array<Number> >;
        if (top < y - h) {
            right.add([hw, y - h] as Array<Number>);
        }
        if (top < y + h) {
            right.add([hw, y + h] as Array<Number>);
        }
        var points = [[x - w, top], [x + w, top]] as Array<Graphics.Point2D>;
        for (var i = 0; i < right.size(); i++) {
            points.add([x + right[i][0], right[i][1]]);
        }
        points.add([x, y + _inner]);
        for (var i = right.size() - 1; i >= 0; i--) {
            points.add([x - right[i][0], right[i][1]]);
        }
        return points;
    }
}
