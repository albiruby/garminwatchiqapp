import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

class Layout {
    var w as Number;
    var h as Number;
    var cx as Number;
    var cy as Number;
    var r as Number;
    var headerY as Number;
    var subHeaderY as Number;
    var contentTop as Number;
    var contentBottom as Number;
    var dockY as Number;
    var dockH as Number;

    function initialize(dc as Dc) {
        w = dc.getWidth();
        h = dc.getHeight();
        cx = w / 2;
        cy = h / 2;
        r = (w < h ? w : h) / 2;

        headerY = (h * 11) / 100;
        subHeaderY = (h * 19) / 100;
        contentTop = (h * 25) / 100;
        contentBottom = (h * 77) / 100;
        dockY = (h * 79) / 100;
        dockH = (h * 12) / 100;
    }

    // Safe horizontal chord width inside the circular bezel at vertical coordinate y
    function safeWidthAt(y as Number, pad as Number) as Number {
        var dy = y - cy;
        var rad = r - pad;
        var sq = (rad * rad) - (dy * dy);
        if (sq <= 0) {
            return (w * 30) / 100;
        }
        return (2.0 * Math.sqrt(sq.toFloat())).toNumber();
    }

    static function hitRect(tx as Number, ty as Number, rect as Array<Number>) as Boolean {
        return (tx >= rect[0] && tx <= (rect[0] + rect[2]) && ty >= rect[1] && ty <= (rect[1] + rect[3]));
    }
}
