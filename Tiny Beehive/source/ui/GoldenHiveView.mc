import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-07: the ending, shown once when all 36 honeys and 24 bees are collected.
class GoldenHiveView extends PagerView {
    private const ANIMATION_FRAMES = 50;

    private var _grid as HexGrid?;

    function initialize(game as Game) {
        PagerView.initialize(game);
    }

    function onLayout(dc as Graphics.Dc) as Void {
        PagerView.onLayout(dc);
        _grid = new HexGrid(Ui.px(195), Ui.px(136), Ui.px(34), Ui.px(4));
    }

    function onShow() as Void {
        Haptics.sweet();
        startAnimation();
    }

    protected function onFrame() as Void {
        if (frame >= ANIMATION_FRAMES) {
            stopAnimation();
        }
    }

    function activate() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var x = Ui.px(195);
        var grid = _grid;
        if (grid != null) {
            Ui.ink(dc, 0xFFF3CC);
            for (var i = 0; i < 7; i++) {
                dc.fillPolygon(grid.walls[i]);
            }
            for (var i = 0; i < 7; i++) {
                // Light up one cell after the other.
                Ui.ink(dc, frame > i ? Ui.GOLD : Ui.EMPTY);
                dc.fillPolygon(grid.chambers[i]);
                if (i > 0 && (frame + i * 2) % 10 < 4) {
                    Ui.sparkle(dc, grid.centers[i][0], grid.centers[i][1], Ui.px(7));
                }
            }
            Ui.crown(dc, x, Ui.px(136), Ui.px(16), 0xB55A00);
        }
        Ui.large(dc, x, Ui.px(252), Ui.str(Rez.Strings.Golden), Ui.GOLD);
        Ui.small(dc, x, Ui.px(286), Ui.str(Rez.Strings.GoldenSub), Ui.TEXT);
        Ui.small(dc, x, Ui.px(314), Ui.str(Rez.Strings.GoldenDone), Ui.DIM);
    }
}
