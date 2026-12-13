import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Minimal line icons drawn with primitives (no bitmaps). Each fits a box of
//! size s centred on (x, y). Module ids 0..13 match Models.CAT_*; other icons
//! use ids from 20 up so they never collide with a module id.
module Icons {

    const PLAY = 40;
    const HISTORY = 41;
    const SETTINGS = 42;
    const LUNGS = 20;
    const CLOCK = 21;
    const HEART = 22;
    const CHECK = 23;
    const CHEVRON = 24;
    const UP = 25;
    const DOWN = 26;
    const SPARK = 27;     // today's pick
    const TARGET = 28;    // sore spot
    const LIST = 29;      // my routines
    const TROPHY = 30;    // progress
    const DUMBBELL = 31;  // custom workouts
    const PLUS = 32;      // add

    function draw(dc as Graphics.Dc, id as Number, x as Number, y as Number, s as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        var h = s / 2.0;
        if (id == Models.CAT_BREATHE) {
            // Wind lines ending in curls.
            for (var i = 0; i < 3; i++) {
                var ly = y - h / 2 + i * h / 2;
                var len = (i == 1) ? h : h * 2 / 3;
                line(dc, x - h, ly, x - h + len + h / 3, ly);
                dc.drawArc(n(x - h + len + h / 3), n(ly - h / 6), n(h / 6), Graphics.ARC_COUNTER_CLOCKWISE, 270, 180);
            }
        } else if (id == Models.CAT_MIND) {
            dc.drawCircle(x, y, n(h));
            dc.drawCircle(x, y, n(h * 3 / 5));
            dc.fillCircle(x, y, n(h / 4));
        } else if (id == Models.CAT_CIRCULATE) {
            // Three flowing waves.
            for (var k = 0; k < 3; k++) {
                var oy = y - h / 2 + k * h / 2;
                var px = x - h;
                var py = oy;
                for (var j = 1; j <= 12; j++) {
                    var nx = x - h + j * s / 12.0;
                    var ny = oy + Math.sin(j * Math.PI / 6) * h / 5;
                    line(dc, px, py, nx, ny);
                    px = nx;
                    py = ny;
                }
            }
        } else if (id == Models.CAT_MOBILITY) {
            // Running figure.
            dc.fillCircle(n(x + h * 0.3), n(y - h * 0.72), n(h * 0.2));
            line(dc, x + h * 0.15, y - h * 0.42, x - h * 0.1, y + h * 0.1);
            poly(dc, [[x - h * 0.55, y - h * 0.15], [x, y - h * 0.38], [x + h * 0.55, y - h * 0.1]]);
            poly(dc, [[x - h * 0.1, y + h * 0.1], [x + h * 0.35, y + h * 0.42], [x + h * 0.3, y + h * 0.95]]);
            poly(dc, [[x - h * 0.1, y + h * 0.1], [x - h * 0.35, y + h * 0.5], [x - h * 0.85, y + h * 0.55]]);
        } else if (id == Models.CAT_SLEEP) {
            dc.fillCircle(x, y, n(h * 4 / 5));
            dc.setColor(Theme.BG, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(n(x + h * 2 / 5), n(y - h / 4), n(h * 2 / 3));
        } else if (id == Models.CAT_RECOVER) {
            // Leaf: lens between two circles on the other diagonal, plus midrib.
            var a = h * 3 / 4;
            var c = h * 2 / 5;
            var r = Math.sqrt(2 * a * a + 2 * c * c);
            var t = Math.toDegrees(Math.atan2(a + c, a - c)).toNumber();
            dc.drawArc(n(x + c), n(y + c), n(r), Graphics.ARC_COUNTER_CLOCKWISE, t, 270 - t);
            dc.drawArc(n(x - c), n(y - c), n(r), Graphics.ARC_COUNTER_CLOCKWISE, t + 180, (450 - t) % 360);
            line(dc, x - a, y + a, x + a, y - a);
        } else if (id == Models.CAT_WARMUP) {
            // Flame: outer tongue plus a small inner flame.
            rel(dc, x, y, h, 0, [[0.0, -1.0], [0.28, -0.55], [0.58, -0.1], [0.62, 0.32], [0.42, 0.74], [0.0, 0.95],
                [-0.42, 0.74], [-0.62, 0.32], [-0.5, -0.04], [-0.3, 0.14], [-0.24, -0.32], [0.0, -1.0]]);
            rel(dc, x, y, h, 0, [[0.0, 0.08], [0.2, 0.44], [0.16, 0.7], [0.0, 0.8], [-0.16, 0.7], [-0.2, 0.44], [0.0, 0.08]]);
        } else if (id == Models.CAT_PREHAB) {
            // Dumbbell: bar, two inner plates, two outer plates.
            line(dc, x - h * 0.55, y, x + h * 0.55, y);
            dc.fillRoundedRectangle(n(x - h * 0.78), n(y - h * 0.55), n(h * 0.24), n(h * 1.1), 2);
            dc.fillRoundedRectangle(n(x + h * 0.54), n(y - h * 0.55), n(h * 0.24), n(h * 1.1), 2);
            dc.fillRoundedRectangle(n(x - h * 0.98), n(y - h * 0.32), n(h * 0.16), n(h * 0.64), 2);
            dc.fillRoundedRectangle(n(x + h * 0.82), n(y - h * 0.32), n(h * 0.16), n(h * 0.64), 2);
        } else if (id == Models.CAT_TRAVEL) {
            // Plane seen from above, nose to the upper right.
            rel(dc, x, y, h, 45, [[0.0, -1.0], [0.12, -0.8], [0.12, -0.25], [0.9, 0.15], [0.9, 0.28], [0.12, 0.12],
                [0.12, 0.6], [0.35, 0.8], [0.35, 0.92], [0.0, 0.82], [-0.35, 0.92], [-0.35, 0.8], [-0.12, 0.6],
                [-0.12, 0.12], [-0.9, 0.28], [-0.9, 0.15], [-0.12, -0.25], [-0.12, -0.8], [0.0, -1.0]]);
        } else if (id == Models.CAT_DRILLS) {
            // Agility ladder in perspective: rails narrow toward the top, four rungs.
            line(dc, x - h * 0.75, y + h * 0.95, x - h * 0.35, y - h * 0.95);
            line(dc, x + h * 0.75, y + h * 0.95, x + h * 0.35, y - h * 0.95);
            for (var r2 = 0; r2 < 4; r2++) {
                var f = 0.95 - r2 * 0.6;
                var w = 0.75 - (0.95 - f) * 0.4 / 1.9;
                line(dc, x - h * w, y + h * f, x + h * w, y + h * f);
            }
        } else if (id == Models.CAT_CORE) {
            // Trunk with abdominal segments.
            dc.drawRoundedRectangle(n(x - h * 0.55), n(y - h * 0.9), n(h * 1.1), n(h * 1.8), n(h * 0.35));
            line(dc, x, y - h * 0.55, x, y + h * 0.65);
            line(dc, x - h * 0.4, y - h * 0.2, x + h * 0.4, y - h * 0.2);
            line(dc, x - h * 0.4, y + h * 0.2, x + h * 0.4, y + h * 0.2);
        } else if (id == Models.CAT_DESK) {
            // Laptop: screen and base.
            dc.drawRoundedRectangle(n(x - h * 0.7), n(y - h * 0.75), n(h * 1.4), n(h * 1.05), 2);
            poly(dc, [[x - h * 0.7, y + h * 0.3], [x - h, y + h * 0.7], [x + h, y + h * 0.7], [x + h * 0.7, y + h * 0.3]]);
        } else if (id == Models.CAT_HIPS) {
            // Hip joint opening: two legs from one point and the arc between them.
            dc.fillCircle(x, n(y - h * 0.6), n(h * 0.2));
            line(dc, x, y - h * 0.6, x - h * 0.85, y + h * 0.75);
            line(dc, x, y - h * 0.6, x + h * 0.85, y + h * 0.75);
            dc.drawArc(x, n(y - h * 0.6), n(h * 0.9), Graphics.ARC_COUNTER_CLOCKWISE, 238, 302);
        } else if (id == Models.CAT_MORNING) {
            // Sunrise: half sun on the horizon with three rays.
            line(dc, x - h, y + h * 0.45, x + h, y + h * 0.45);
            dc.drawArc(x, n(y + h * 0.45), n(h * 0.5), Graphics.ARC_COUNTER_CLOCKWISE, 0, 180);
            line(dc, x, y - h * 0.3, x, y - h * 0.75);
            line(dc, x - h * 0.55, y - h * 0.05, x - h * 0.85, y - h * 0.35);
            line(dc, x + h * 0.55, y - h * 0.05, x + h * 0.85, y - h * 0.35);
        } else if (id == PLAY) {
            dc.fillPolygon([[n(x - h / 2), n(y - h * 2 / 3)], [n(x + h * 2 / 3), y], [n(x - h / 2), n(y + h * 2 / 3)]]);
        } else if (id == HISTORY) {
            var bw = n(s / 6.0);
            var hs = [h / 2, h, h * 3 / 4, h * 3 / 2];
            for (var b = 0; b < 4; b++) {
                dc.fillRectangle(n(x - h + b * (bw + 2)), n(y + h * 3 / 4 - hs[b]), bw, n(hs[b]));
            }
        } else if (id == SETTINGS) {
            dc.drawCircle(x, y, n(h * 2 / 3));
            dc.fillCircle(x, y, n(h / 4));
            line(dc, x - h, y, x - h * 2 / 3, y);
            line(dc, x + h * 2 / 3, y, x + h, y);
            line(dc, x, y - h, x, y - h * 2 / 3);
            line(dc, x, y + h * 2 / 3, x, y + h);
        } else if (id == LUNGS) {
            line(dc, x, y - h, x, y - h * 0.25);
            poly(dc, [[x - h * 0.35, y], [x, y - h * 0.3], [x + h * 0.35, y]]);
            dc.drawEllipse(n(x - h * 0.55), n(y + h * 0.2), n(h * 0.4), n(h * 0.72));
            dc.drawEllipse(n(x + h * 0.55), n(y + h * 0.2), n(h * 0.4), n(h * 0.72));
        } else if (id == CLOCK) {
            dc.drawCircle(x, y, n(h));
            poly(dc, [[x, y - h * 0.6], [x, y], [x + h * 0.45, y + h * 0.3]]);
        } else if (id == HEART) {
            // Parametric heart outline.
            var pts = [];
            for (var j = 0; j <= 24; j++) {
                var t2 = j * Math.PI * 2 / 24;
                var st = Math.sin(t2);
                pts.add([x + h * st * st * st,
                    y - h * 0.06 * (13 * Math.cos(t2) - 5 * Math.cos(2 * t2) - 2 * Math.cos(3 * t2) - Math.cos(4 * t2)) - h * 0.1]);
            }
            poly(dc, pts);
        } else if (id == CHECK) {
            dc.setPenWidth(3);
            dc.drawCircle(x, y, n(h));
            poly(dc, [[x - h * 0.42, y + h * 0.02], [x - h * 0.1, y + h * 0.34], [x + h * 0.45, y - h * 0.3]]);
        } else if (id == CHEVRON) {
            poly(dc, [[x - h * 0.3, y - h], [x + h * 0.3, y], [x - h * 0.3, y + h]]);
        } else if (id == UP) {
            dc.fillPolygon([[x, n(y - h)], [n(x + h), n(y + h * 0.8)], [n(x - h), n(y + h * 0.8)]]);
        } else if (id == DOWN) {
            dc.fillPolygon([[x, n(y + h)], [n(x + h), n(y - h * 0.8)], [n(x - h), n(y - h * 0.8)]]);
        } else if (id == SPARK) {
            // Four-point star with a small one at the top right.
            dc.fillPolygon([[n(x - h * 0.15), n(y - h * 0.05)], [n(x - h * 0.15 + h * 0.16), n(y - h * 0.21)],
                [n(x - h * 0.15), n(y - h * 0.95)], [n(x - h * 0.15 - h * 0.16), n(y - h * 0.21)],
                [n(x - h * 0.95), n(y - h * 0.05)], [n(x - h * 0.15 - h * 0.16), n(y + h * 0.11)],
                [n(x - h * 0.15), n(y + h * 0.85)], [n(x - h * 0.15 + h * 0.16), n(y + h * 0.11)],
                [n(x + h * 0.65), n(y - h * 0.05)]]);
            line(dc, x + h * 0.62, y - h * 0.95, x + h * 0.62, y - h * 0.45);
            line(dc, x + h * 0.37, y - h * 0.7, x + h * 0.87, y - h * 0.7);
        } else if (id == TARGET) {
            dc.drawCircle(x, y, n(h * 0.9));
            dc.drawCircle(x, y, n(h * 0.5));
            dc.fillCircle(x, y, n(h * 0.18));
            line(dc, x, y - h, x, y - h * 0.65);
            line(dc, x, y + h * 0.65, x, y + h);
            line(dc, x - h, y, x - h * 0.65, y);
            line(dc, x + h * 0.65, y, x + h, y);
        } else if (id == LIST) {
            for (var r = 0; r < 3; r++) {
                var ry = y - h * 0.6 + r * h * 0.6;
                dc.fillCircle(n(x - h * 0.75), n(ry), n(h * 0.13 + 1));
                line(dc, x - h * 0.4, ry, x + h * 0.9, ry);
            }
        } else if (id == TROPHY) {
            // Cup, handles, stem and base.
            poly(dc, [[x - h * 0.55, y - h * 0.85], [x + h * 0.55, y - h * 0.85], [x + h * 0.45, y - h * 0.15],
                [x, y + h * 0.15], [x - h * 0.45, y - h * 0.15], [x - h * 0.55, y - h * 0.85]]);
            poly(dc, [[x - h * 0.55, y - h * 0.7], [x - h * 0.9, y - h * 0.7], [x - h * 0.8, y - h * 0.3], [x - h * 0.47, y - h * 0.25]]);
            poly(dc, [[x + h * 0.55, y - h * 0.7], [x + h * 0.9, y - h * 0.7], [x + h * 0.8, y - h * 0.3], [x + h * 0.47, y - h * 0.25]]);
            line(dc, x, y + h * 0.15, x, y + h * 0.6);
            line(dc, x - h * 0.45, y + h * 0.85, x + h * 0.45, y + h * 0.85);
            line(dc, x - h * 0.3, y + h * 0.6, x + h * 0.3, y + h * 0.6);
        } else if (id == DUMBBELL) {
            // Bar with two plates each side, seen from the front.
            line(dc, x - h * 0.6, y, x + h * 0.6, y);
            for (var sd = -1; sd <= 1; sd += 2) {
                dc.fillRoundedRectangle(n(x + sd * h * 0.62 - h * 0.12), n(y - h * 0.55), n(h * 0.24), n(h * 1.1), 2);
                dc.fillRoundedRectangle(n(x + sd * h * 0.88 - h * 0.1), n(y - h * 0.35), n(h * 0.2), n(h * 0.7), 2);
            }
        } else if (id == PLUS) {
            line(dc, x - h * 0.7, y, x + h * 0.7, y);
            line(dc, x, y - h * 0.7, x, y + h * 0.7);
        }
        dc.setPenWidth(1);
    }

    function n(v) as Number {
        return Math.round(v).toNumber();
    }

    function line(dc as Graphics.Dc, x0, y0, x1, y1) as Void {
        dc.drawLine(n(x0), n(y0), n(x1), n(y1));
    }

    //! Polyline from points in units of h around (x, y), rotated by deg (clockwise on screen).
    function rel(dc as Graphics.Dc, x, y, h, deg as Number, pts as Array) as Void {
        var a = Math.toRadians(deg);
        var c = Math.cos(a);
        var sn = Math.sin(a);
        var px = null;
        var py = null;
        for (var i = 0; i < pts.size(); i++) {
            var u = pts[i][0] * h;
            var v = pts[i][1] * h;
            var qx = x + u * c - v * sn;
            var qy = y + u * sn + v * c;
            if (px != null) {
                line(dc, px, py, qx, qy);
            }
            px = qx;
            py = qy;
        }
    }

    function poly(dc as Graphics.Dc, pts as Array) as Void {
        for (var i = 1; i < pts.size(); i++) {
            line(dc, pts[i - 1][0], pts[i - 1][1], pts[i][0], pts[i][1]);
        }
    }
}
