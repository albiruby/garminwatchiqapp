import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-03: kartu selebrasi menu baru, tamu baru, atau Grand Sushi Master.
class RevealView extends WatchUi.View {
    private var _kind as Number;
    private var _id as Number;

    function initialize(kind as Number, id as Number) {
        View.initialize();
        _kind = kind;
        _id = id;
    }

    function onShow() as Void {
        Ui.buzz(80, 180);
    }

    function onHide() as Void {
        Ui.freeSprites();
    }

    function onUpdate(dc as Dc) as Void {
        var c = dc.getWidth() / 2;
        Ui.clear(dc);
        drawRays(dc, c, 186);
        if (_kind == Game.REVEAL_DISH) {
            Ui.label(dc, 66, Ui.text(Rez.Strings.NewDish), Ui.GOLD, true, 240);
            Ui.drawDish(dc, _id, c, 186, 4);
            Ui.label(dc, 304, Ui.text(GameData.SUSHI_NAME[_id]), Ui.INK, true, 290);
            Ui.label(dc, 338, $.game().state.sushiFound() + "/" + GameData.SUSHI_COUNT, Ui.MUTED, false, 200);
        } else if (_kind == Game.REVEAL_GUEST) {
            Ui.label(dc, 66, Ui.text(Rez.Strings.NewGuest), Ui.GOLD, true, 240);
            Ui.draw(dc, GameData.GUEST_HAPPY[_id], c, 186, 2);
            Ui.label(dc, 304, Ui.text(GameData.GUEST_NAME[_id]), Ui.INK, true, 290);
        } else {
            Ui.label(dc, 76, Ui.text(Rez.Strings.Master), Ui.GOLD, true, 270);
            Ui.drawDish(dc, GameData.SUSHI_COUNT - 1, c, 186, 4);
            Ui.label(dc, 304, Ui.text(Rez.Strings.MasterSub), Ui.INK, true, 290);
        }
    }

    //! Sinar lembut di belakang gambar utama.
    private function drawRays(dc as Dc, cx as Number, cy as Number) as Void {
        var edge = ConveyorMath.buildTable(cx, cy, 116);
        dc.setColor(Ui.WOOD_DARK, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < ConveyorMath.STEPS; i += 20) {
            var a = i * 2;
            var b = (i + 10) % ConveyorMath.STEPS * 2;
            dc.fillPolygon([[cx, cy], [edge[a], edge[a + 1]], [edge[b], edge[b + 1]]] as Array<Point2D>);
        }
    }
}

class RevealDelegate extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    private function close() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        return true;
    }

    function onSelect() as Boolean {
        return close();
    }

    function onBack() as Boolean {
        return close();
    }

    function onNextPage() as Boolean {
        return close();
    }

    function onPreviousPage() as Boolean {
        return close();
    }
}
