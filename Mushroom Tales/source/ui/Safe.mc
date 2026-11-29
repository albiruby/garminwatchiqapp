import Toybox.Lang;
import Toybox.Math;

// Round-screen geometry. Every fixed layout below is checked against this circle
// so the 390 x 390 canvas is never treated as a full rectangle.
module Safe {
    const W = 390;
    const H = 390;
    const CX = 195;
    const CY = 195;
    const R = 195;

    function halfWidth(y as Number) as Number {
        var dy = y - CY;
        var rem = R * R - dy * dy;
        if (rem < 0) { return 0; }
        return Math.sqrt(rem.toFloat()).toNumber();
    }

    function width(y as Number) as Number { return halfWidth(y) * 2; }

    function inCircle(x as Number, y as Number) as Boolean {
        var dx = x - CX;
        var dy = y - CY;
        return dx * dx + dy * dy <= R * R;
    }

    // A rectangle fits when its four corners fit: a circle is convex.
    function fits(x as Number, y as Number, w as Number, h as Number) as Boolean {
        return inCircle(x, y) && inCircle(x + w, y) &&
               inCircle(x, y + h) && inCircle(x + w, y + h);
    }
}
