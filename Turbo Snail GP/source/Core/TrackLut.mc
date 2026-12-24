import Toybox.Lang;

// Integer geometry of the circular track. Degrees run clockwise from 12 o'clock.
(:glance)
module TrackLut {
    // The start and finish lines are kept apart: on a full circle a car at
    // 100% would sit exactly where a car at 0% does.
    const START_DEG = 8;
    const SPAN_DEG = 344;

    // sin(0..90 degrees) x 1000
    const SIN_1000 = [
        0, 17, 35, 52, 70, 87, 105, 122, 139, 156, 174, 191, 208,
        225, 242, 259, 276, 292, 309, 326, 342, 358, 375, 391, 407, 423,
        438, 454, 469, 485, 500, 515, 530, 545, 559, 574, 588, 602, 616,
        629, 643, 656, 669, 682, 695, 707, 719, 731, 743, 755, 766, 777,
        788, 799, 809, 819, 829, 839, 848, 857, 866, 875, 883, 891, 899,
        906, 914, 921, 927, 934, 940, 946, 951, 956, 961, 966, 970, 974,
        978, 982, 985, 988, 990, 993, 995, 996, 998, 999, 999, 1000, 1000
    ] as Array<Number>;

    function sin1000(deg as Number) as Number {
        var d = deg % 360;
        if (d < 0) {
            d += 360;
        }
        if (d <= 90) {
            return SIN_1000[d];
        } else if (d <= 180) {
            return SIN_1000[180 - d];
        } else if (d <= 270) {
            return -SIN_1000[d - 180];
        }
        return -SIN_1000[360 - d];
    }

    function x(deg as Number, radius as Number, centerX as Number) as Number {
        return centerX + (radius * sin1000(deg)) / 1000;
    }

    function y(deg as Number, radius as Number, centerY as Number) as Number {
        return centerY - (radius * sin1000(deg + 90)) / 1000;
    }

    // Cars stop at the finish line; minutes above the target are shown as text.
    function degreeFor(minutes as Number, target as Number) as Number {
        var m = minutes;
        if (m < 0) {
            m = 0;
        } else if (m > target) {
            m = target;
        }
        return START_DEG + (SPAN_DEG * m) / target;
    }
}
