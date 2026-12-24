import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! The ending: Hero of the Pantry!
class HeroView extends GameView {
    private var _knight as KnightSprite;
    private var _button as ButtonRow;

    function initialize() {
        GameView.initialize();
        _knight = new KnightSprite();
        _button = new ButtonRow([Ui.str(Rez.Strings.Continue)]);
    }

    function onSelectKey() as Boolean {
        return close();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var mid = w / 2;
        var px = Ui.s(dc, 4);
        Ui.clear(dc, 0x000000);
        // Falling confetti
        for (var i = 0; i < 18; i++) {
            dc.setColor(([Ui.GOLD, 0xFF8FAB, 0x5AD1E6, Ui.GREEN] as Array<Number>)[i % 4], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle((i * 67 + 23) % w, (i * 53 + _tick * (6 + i % 3 * 3)) % w, 7, 7);
        }
        Ui.text(dc, mid, Ui.s(dc, 48), Ui.medium(), Ui.str(Rez.Strings.HeroTitle1), Ui.WHITE);
        Ui.text(dc, mid, Ui.s(dc, 84), Ui.large(), Ui.str(Rez.Strings.HeroTitle2), Ui.GOLD);
        _knight.draw(dc, _tick, mid, Ui.s(dc, 218), px);
        Ui.text(dc, mid, Ui.s(dc, 240), Ui.small(), Ui.str(Rez.Strings.HeroBody), Ui.WHITE);
        Ui.text(dc, mid, Ui.s(dc, 270), Ui.small(), Ui.fmt(Rez.Strings.HeroGear, [Game.state().ownedCount()]), Ui.SOFT);
        _button.draw(dc, Ui.s(dc, 296));
    }
}
