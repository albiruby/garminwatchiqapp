import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Finale: all 48 objects found.
class MasterView extends WatchUi.View {
    private var _field as StarField = new StarField(4);
    private var _crown as BitmapType or Null = null;

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        _crown = Sprites.load(Atlas.TOTAL);
    }

    function onHide() as Void {
        _crown = null;
    }

    function onUpdate(dc as Dc) as Void {
        var cx = dc.getWidth() / 2;
        Theme.clear(dc);
        _field.draw(dc, 0, 5);
        var crown = _crown;
        if (crown != null) {
            Sprites.draw(dc, crown, cx, 100, 4);
        }
        Theme.fitText(dc, cx, 194, 376, Theme.str(Rez.Strings.Master), Theme.GOLD);
        Theme.paragraph(dc, cx, 232, 300, Theme.str(Rez.Strings.MasterBody), Theme.TEXT);
        Theme.text(dc, cx, 326, Theme.medium(), Atlas.TOTAL + "/" + Atlas.TOTAL, Theme.RADAR);
    }
}
