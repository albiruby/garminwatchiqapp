import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-02: polaroid of one object. After a snap it shows the reward,
//! from the Star Atlas it offers to pin the object to the Glance.
class ObjectView extends WatchUi.View {
    private var _game as Game;
    private var _id as Number;
    private var _shot as SnapResult or Null;
    private var _sprite as BitmapType or Null = null;

    function initialize(game as Game, id as Number, shot as SnapResult or Null) {
        View.initialize();
        _game = game;
        _id = id;
        _shot = shot;
    }

    function onShow() as Void {
        _sprite = Sprites.load(_id);
    }

    function onHide() as Void {
        _sprite = null;
    }

    function isAlbum() as Boolean {
        return _shot == null;
    }

    function togglePin() as Void {
        _game.togglePin(_id);
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var cx = dc.getWidth() / 2;
        var shot = _shot;
        Theme.clear(dc);

        dc.setColor(Theme.TEXT, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(cx - 76, 26, 152, 172, 5);
        dc.setColor(0x0B1024, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - 67, 35, 134, 132);
        var sprite = _sprite;
        if (sprite != null) {
            Sprites.draw(dc, sprite, cx, 101, 4);
        }
        Theme.text(dc, cx, 183, Theme.small(), "#" + _id.format("%02d"), Theme.RIM);

        Theme.fitText(dc, cx, 222, 340, Catalog.name(_id), Theme.GOLD);
        Theme.paragraph(dc, cx, 256, 290, Catalog.note(_id), Theme.TEXT);

        if (shot == null) {
            var pinned = _game.data.pinnedObjectId == _id;
            Theme.text(dc, cx, 328, Theme.small(), Theme.str(pinned ? Rez.Strings.Pinned : Rez.Strings.Pin), pinned ? Theme.RADAR : Theme.MUTED);
            return;
        }
        if (shot.isNew) {
            dc.setColor(Theme.GOLD, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(cx + 36, 44, 72, 30, 8);
            Theme.text(dc, cx + 72, 59, Theme.small(), Theme.str(Rez.Strings.New), Theme.BG);
        }
        var bottom = shot.reward > 0
            ? Lang.format(Theme.str(Rez.Strings.Reward), [shot.reward])
            : Theme.str(Rez.Strings.BonusDone);
        if (!shot.isNew) {
            Theme.text(dc, cx, 312, Theme.small(), Theme.str(Rez.Strings.Seen), Theme.MUTED);
        }
        Theme.text(dc, cx, shot.isNew ? 328 : 338, Theme.small(), bottom, shot.reward > 0 ? Theme.GOLD : Theme.MUTED);
    }
}

class ObjectDelegate extends InputBase {
    private var _game as Game;
    private var _view as ObjectView;

    function initialize(game as Game, view as ObjectView) {
        InputBase.initialize();
        _game = game;
        _view = view;
    }

    function onPick() as Boolean {
        if (_view.isAlbum()) {
            _view.togglePin();
            return true;
        }
        return close();
    }

    function onBack() as Boolean {
        return close();
    }

    private function close() as Boolean {
        if (_game.takeMasterMoment()) {
            WatchUi.switchToView(new MasterView(), new WatchUi.BehaviorDelegate(), WatchUi.SLIDE_UP);
        } else {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
        return true;
    }
}
