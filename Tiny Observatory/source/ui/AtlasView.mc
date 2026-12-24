import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

//! SCR-03: 4 tabs of 12 objects laid out like the hours on a dial.
class AtlasView extends WatchUi.View {
    private const RING = 160;

    private var _game as Game;
    private var _layer as Number;
    private var _slot as Number = 0;
    private var _loadedLayer as Number = 0;
    private var _bitmaps as Array<BitmapType> = [] as Array<BitmapType>;

    function initialize(game as Game) {
        View.initialize();
        _game = game;
        _layer = game.data.activeLensLevel;
    }

    function onHide() as Void {
        _bitmaps = [] as Array<BitmapType>;
        _loadedLayer = 0;
    }

    function selected() as Number {
        return idOf(_slot);
    }

    //! Next or previous object; runs over into the neighbouring tab.
    function moveSlot(step as Number) as Void {
        _slot += step;
        if (_slot < 0 || _slot >= Atlas.PER_LAYER) {
            _slot = SkySectorEngine.wrap(_slot);
            moveLayer(step);
        }
        WatchUi.requestUpdate();
    }

    function moveLayer(step as Number) as Void {
        _layer = (_layer - 1 + step + 4) % 4 + 1;
        WatchUi.requestUpdate();
    }

    //! Selects the object under the finger. True when it was already selected.
    function touch(x as Number, y as Number, cx as Number, cy as Number) as Boolean {
        var dx = x - cx;
        var dy = y - cy;
        if (dx * dx + dy * dy < 110 * 110) {
            return true;
        }
        var turn = Math.toDegrees(Math.atan2(dx, -dy)) + 375.0;
        var slot = SkySectorEngine.wrap((turn / 30.0).toNumber());
        var same = slot == _slot;
        _slot = slot;
        WatchUi.requestUpdate();
        return same;
    }

    function onUpdate(dc as Dc) as Void {
        var cx = dc.getWidth() / 2;
        var cy = dc.getHeight() / 2;
        var accent = Theme.layer(_layer)[3];
        if (_loadedLayer != _layer) {
            loadLayer();
        }
        Theme.clear(dc);

        for (var i = 0; i < Atlas.PER_LAYER; i++) {
            var a = Math.toRadians(i * 30);
            var x = (cx + RING * Math.sin(a)).toNumber();
            var y = (cy - RING * Math.cos(a)).toNumber();
            if (i == _slot) {
                dc.setColor(Theme.TUBE, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, 34);
                dc.setPenWidth(3);
                dc.setColor(Theme.GOLD, Graphics.COLOR_TRANSPARENT);
                dc.drawCircle(x, y, 33);
                dc.setPenWidth(1);
            }
            Sprites.draw(dc, _bitmaps[i], x, y, 2);
        }

        for (var t = 1; t <= 4; t++) {
            dc.setColor(t == _layer ? accent : Theme.RIM, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx - 40 + t * 16, 106, t == _layer ? 5 : 3);
        }
        Theme.text(dc, cx, 128, Theme.small(), Catalog.layerName(_layer), accent);
        Sprites.draw(dc, _bitmaps[_slot], cx, 186, 3);

        var id = selected();
        var label;
        if (_game.isFound(id)) {
            label = Catalog.name(id);
        } else if (_layer > _game.data.maxLensLevel) {
            label = Lang.format(Theme.str(Rez.Strings.LockedLens), [_layer]);
        } else {
            label = Theme.str(Rez.Strings.Unknown);
        }
        Theme.paragraph(dc, cx, 246, 212, label, _game.isFound(id) ? Theme.TEXT : Theme.MUTED);
        Theme.text(dc, cx, 297, Theme.medium(), _game.foundCount() + "/" + Atlas.TOTAL, Theme.GOLD);
    }

    private function idOf(slot as Number) as Number {
        return (_layer - 1) * Atlas.PER_LAYER + slot + 1;
    }

    //! One tab at a time: the previous tab's bitmaps are released first.
    private function loadLayer() as Void {
        _bitmaps = [] as Array<BitmapType>;
        for (var i = 0; i < Atlas.PER_LAYER; i++) {
            var id = idOf(i);
            _bitmaps.add(_game.isFound(id) ? Sprites.load(id) : Catalog.silhouette(id));
        }
        _loadedLayer = _layer;
    }
}

class AtlasDelegate extends InputBase {
    private var _game as Game;
    private var _view as AtlasView;

    function initialize(game as Game, view as AtlasView) {
        InputBase.initialize();
        _game = game;
        _view = view;
    }

    function onStep(step as Number) as Boolean {
        _view.moveSlot(step);
        return true;
    }

    //! Swiping flips tabs; the buttons walk through the objects.
    function onSwipe(event as SwipeEvent) as Boolean {
        var direction = event.getDirection();
        if (direction == WatchUi.SWIPE_RIGHT) {
            return false;
        }
        _view.moveLayer(direction == WatchUi.SWIPE_DOWN ? -1 : 1);
        return true;
    }

    function onPick() as Boolean {
        var id = _view.selected();
        if (_game.isFound(id)) {
            var detail = new ObjectView(_game, id, null);
            WatchUi.pushView(detail, new ObjectDelegate(_game, detail), WatchUi.SLIDE_UP);
        }
        return true;
    }

    function onTouch(x as Number, y as Number) as Boolean {
        var settings = System.getDeviceSettings();
        return _view.touch(x, y, settings.screenWidth / 2, settings.screenHeight / 2) ? onPick() : true;
    }
}
