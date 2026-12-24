import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-03. One entry per page, three tabs. Only the sprite on screen is loaded.
class LogView extends WatchUi.View {
    private var _tab as Number = 0;
    private var _index as Number = 0;
    private var _sprite as SpriteBank.Sprite;

    function initialize() {
        View.initialize();
        _sprite = SpriteBank.entry(0);
    }

    function scroll(by as Number) as Void {
        var size = Catalog.tabStart(_tab + 1) - Catalog.tabStart(_tab);
        _index = (_index + by + size) % size;
        refresh();
    }

    function changeTab(by as Number) as Void {
        _tab = (_tab + by + 3) % 3;
        _index = 0;
        refresh();
    }

    private function refresh() as Void {
        _sprite = SpriteBank.entry(Catalog.tabStart(_tab) + _index);
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc);
        var w = dc.getWidth();
        var cx = w / 2;
        var s = harbor();
        var from = Catalog.tabStart(_tab);
        var to = Catalog.tabStart(_tab + 1);
        var id = from + _index;
        var known = Catalog.isLogged(s.log, id);
        var lamp = Catalog.lampOf(id);
        var glow = Palette.LAMPS[lamp][1];

        var titles = [Rez.Strings.TabCreatures, Rez.Strings.TabShips, Rez.Strings.TabBottles] as Array<ResourceId>;
        Ui.text(dc, w * 12 / 100, Ui.medium(), Ui.str(titles[_tab]), Palette.TEXT);
        for (var i = 0; i < 3; i++) {
            dc.setColor(i == _tab ? Palette.TEXT : Palette.blend(Palette.currentSea(), Palette.MUTED, 50), Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 27 + i * 20, w * 18 / 100, 14, 4);
        }

        if (known && Catalog.isBottle(id)) {
            SpriteBank.drawCentred(dc, _sprite, cx, w * 30 / 100, 3);
            Ui.text(dc, w * 44 / 100, Ui.small(), Ui.entryName(id) + " " + Ui.entryNumber(id), glow);
            Ui.paragraph(dc, w * 65 / 100, Ui.medium(), Ui.bottleMessage(id), Palette.TEXT, 3);
        } else {
            if (known) {
                SpriteBank.drawCentred(dc, _sprite, cx, w * 38 / 100, 4);
            } else {
                SpriteBank.drawSilhouette(dc, _sprite, cx, w * 38 / 100, 4, 0x24324A);
            }
            Ui.paragraph(dc, w * 60 / 100, Ui.medium(), known ? Ui.entryName(id) : "???", known ? Palette.TEXT : Palette.MUTED, 1);
            Ui.text(dc, w * 69 / 100, Ui.small(), Ui.entryNumber(id), Palette.MUTED);
            Ui.text(dc, w * 76 / 100, Ui.small(), Ui.lampName(lamp), glow);
        }
        Ui.text(dc, w * 87 / 100, Ui.small(), Catalog.countLogged(s.log, from, to) + "/" + (to - from) + " - " + s.logged() + "/" + Catalog.ENTRY_COUNT, Palette.MUTED);
        Ui.scrollMarks(dc);
    }
}

class LogDelegate extends WatchUi.BehaviorDelegate {
    private var _view as LogView;

    function initialize(view as LogView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.scroll(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.scroll(-1);
        return true;
    }

    function onSelect() as Boolean {
        _view.changeTab(1);
        return true;
    }

    function onSwipe(event as SwipeEvent) as Boolean {
        if (event.getDirection() != WatchUi.SWIPE_LEFT) { return false; }
        _view.changeTab(1);
        return true;
    }
}
