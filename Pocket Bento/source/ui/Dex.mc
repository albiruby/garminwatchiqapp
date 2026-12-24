import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-04: BentoDex. Tabs 0-2 are the dish categories, tab 3 is the 12 sets.
class DexView extends WatchUi.View {
    static const TABS = 4;
    static const SET_TAB = 3;
    static const ICONS = [0, 16, 34, GameData.ICON_ARRANGE] as Array<Number>;

    public var tab as Number;

    function initialize(start as Number) {
        View.initialize();
        tab = start;
    }

    function move(step as Number) as Void {
        tab = (tab + step + TABS) % TABS;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        Ui.clear(dc);
        dc.setColor(Ui.PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, 0, w, h * 25 / 100);
        Ui.write(dc, cx, h * 10 / 100, Ui.small(), Ui.MUTED, Ui.text(Rez.Strings.BentoDex), Ui.CENTER);
        Ui.write(dc, cx, h * 18 / 100, Ui.medium(), Ui.GOLD,
            Store.countDishes() + "/48  " + Store.countSets() + "/12", Ui.CENTER);

        dc.setColor(0x5DA336, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, h * 45 / 100, w * 15 / 100);
        Sprites.centered(dc, ICONS[tab], cx, h * 45 / 100, 4);

        var isSets = tab == SET_TAB;
        var have = isSets ? Store.countSets() : Store.countCategory(tab);
        var all = isSets ? GameData.SET_COUNT : GameData.PER_CATEGORY;
        var name = Ui.text(isSets ? Rez.Strings.Sets : GameData.CATEGORY_NAMES[tab]);
        Ui.write(dc, cx, h * 68 / 100, Ui.medium(), Ui.TEXT, name, Ui.CENTER);
        Ui.write(dc, cx, h * 78 / 100, Ui.medium(), have == all ? Ui.GOOD : Ui.GOLD, have + "/" + all, Ui.CENTER);
        var bar = w * 40 / 100;
        dc.setColor(0x4A3022, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - bar / 2, h * 85 / 100, bar, 10);
        dc.setColor(have == all ? Ui.GOOD : Ui.GOLD, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - bar / 2, h * 85 / 100, bar * have / all, 10);

        for (var i = 0; i < TABS; i++) {
            dc.setColor(i == tab ? Ui.TEXT : 0x54453C, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(w * 7 / 100, h / 2 + (i * 2 - TABS + 1) * 12, i == tab ? 7 : 5);
        }
    }
}

class DexDelegate extends WatchUi.BehaviorDelegate {
    private var _view as DexView;

    function initialize(view as DexView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.move(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.move(-1);
        return true;
    }

    function onSelect() as Boolean {
        Flow.openDexList(_view.tab, 0);
        return true;
    }

    function onBack() as Boolean {
        Flow.home();
        return true;
    }
}

class DexMenu extends PixelMenu {
    function initialize(tab as Number, focus as Number) {
        var isSets = tab == DexView.SET_TAB;
        PixelMenu.initialize(Ui.text(isSets ? Rez.Strings.Sets : GameData.CATEGORY_NAMES[tab]), false, focus);
        var count = isSets ? GameData.SET_COUNT : GameData.PER_CATEGORY;
        for (var i = 0; i < count; i++) {
            var id = isSets ? i : tab * 16 + i;
            var have = isSets ? Store.hasSet(i) : Store.hasDish(id);
            var title = "???";
            if (have) {
                title = isSets ? Ui.text(GameData.SET_NAMES[i]) : Ui.dishName(id);
            }
            var sprite = isSets ? GameData.SETS[i * 3] : id;
            addItem(new RowItem(i, sprite, !have, title, "#" + (i + 1), Ui.MUTED));
        }
    }
}

class DexMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _tab as Number;

    function initialize(tab as Number) {
        Menu2InputDelegate.initialize();
        _tab = tab;
    }

    function onSelect(item as MenuItem) as Void {
        Flow.openDetail(_tab, item.getId() as Number);
    }

    function onBack() as Void {
        Flow.openDex(_tab, false);
    }
}

//! One dish, or one set with its hint.
class DetailView extends WatchUi.View {
    private var _tab as Number;
    private var _index as Number;

    function initialize(tab as Number, index as Number) {
        View.initialize();
        _tab = tab;
        _index = index;
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        Ui.clear(dc);
        if (_tab == DexView.SET_TAB) {
            drawSet(dc, w, h, cx);
            return;
        }
        var id = _tab * 16 + _index;
        var have = Store.hasDish(id);
        Ui.write(dc, cx, h * 14 / 100, Ui.small(), Ui.MUTED, Ui.text(GameData.CATEGORY_NAMES[_tab]), Ui.CENTER);
        dc.setColor(have ? 0x5DA336 : 0x2B1C14, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, h * 44 / 100, w * 24 / 100);
        if (have) {
            Sprites.centered(dc, id, cx, h * 44 / 100, 5);
        } else {
            Sprites.silhouette(dc, id, cx, h * 44 / 100, 5);
        }
        var name = have ? Ui.dishName(id) : "???";
        Ui.write(dc, cx, h * 76 / 100, Ui.fit(dc, name, w * 80 / 100), Ui.TEXT, name, Ui.CENTER);
        Ui.write(dc, cx, h * 87 / 100, Ui.small(), have ? Ui.GOOD : Ui.MUTED,
            Ui.text(have ? Rez.Strings.Owned : Rez.Strings.Locked), Ui.CENTER);
    }

    private function drawSet(dc as Dc, w as Number, h as Number, cx as Number) as Void {
        var have = Store.hasSet(_index);
        var name = have ? Ui.text(GameData.SET_NAMES[_index]) : "???";
        Ui.write(dc, cx, h * 14 / 100, Ui.small(), Ui.MUTED, Ui.text(Rez.Strings.Sets) + " #" + (_index + 1), Ui.CENTER);
        Ui.write(dc, cx, h * 25 / 100, Ui.fit(dc, name, w * 76 / 100), Ui.GOLD, name, Ui.CENTER);
        SetRow.draw(dc, _index, cx, h * 46 / 100, 3, !have);
        Ui.write(dc, cx, h * 65 / 100, Ui.small(), have ? Ui.GOOD : Ui.MUTED,
            Ui.text(have ? Rez.Strings.Found : Rez.Strings.Hint), Ui.CENTER);
        Ui.wrapped(dc, cx, h * 77 / 100, Ui.small(), Ui.TEXT, Ui.text(GameData.SET_HINTS[_index]), w * 70 / 100);
    }
}

class DetailDelegate extends OkBackDelegate {
    private var _tab as Number;
    private var _index as Number;

    function initialize(tab as Number, index as Number) {
        _tab = tab;
        _index = index;
        OkBackDelegate.initialize(method(:close), method(:close));
    }

    function close() as Void {
        Flow.openDexList(_tab, _index);
    }
}
