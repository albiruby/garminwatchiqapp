import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-04. One item per page: lamps, beach decor, then tower looks.
class ShopView extends WatchUi.View {
    private var _item as Number;
    private var _note as String?;
    private var _shell as SpriteBank.Sprite;
    private var _sprite as SpriteBank.Sprite;

    function initialize(item as Number) {
        View.initialize();
        _item = item;
        _shell = SpriteBank.load(Rez.JsonData.shell);
        _sprite = spriteFor(item);
    }

    function scroll(by as Number) as Void {
        _item = (_item + by + KeeperShop.ITEM_COUNT) % KeeperShop.ITEM_COUNT;
        _note = null;
        _sprite = spriteFor(_item);
        WatchUi.requestUpdate();
    }

    function choose() as Void {
        var s = harbor();
        var result = KeeperShop.choose(s, _item);
        if (result == KeeperShop.TOO_POOR) {
            _note = Ui.format(Rez.Strings.NeedMore, KeeperShop.PRICES[_item] - s.shells);
        } else {
            _note = null;
            StorageManager.save(s);
            Ui.buzz(s, 40, result == KeeperShop.BOUGHT ? 120 : 40);
        }
        WatchUi.requestUpdate();
    }

    private function spriteFor(item as Number) as SpriteBank.Sprite {
        if (item < KeeperShop.FIRST_DECOR) { return SpriteBank.load(Rez.JsonData.icLamp); }
        if (item < KeeperShop.FIRST_TOWER) { return SpriteBank.decor(item - KeeperShop.FIRST_DECOR); }
        return SpriteBank.tower(item - KeeperShop.FIRST_TOWER);
    }

    private function nameOf(item as Number) as String {
        var ids = [
            Rez.Strings.Lamp0, Rez.Strings.Lamp1, Rez.Strings.Lamp2, Rez.Strings.Lamp3,
            Rez.Strings.Decor0, Rez.Strings.Decor1, Rez.Strings.Decor2, Rez.Strings.Decor3,
            Rez.Strings.Tower0, Rez.Strings.Tower1, Rez.Strings.Tower2
        ] as Array<ResourceId>;
        return Ui.str(ids[item]);
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc);
        var w = dc.getWidth();
        var cx = w / 2;
        var cy = w * 37 / 100;
        var sea = Palette.currentSea();
        var s = harbor();

        if (_item < KeeperShop.FIRST_DECOR) {
            var c = Palette.LAMPS[_item];
            for (var i = 0; i < 3; i++) {
                var reach = w * (34 - i * 6) / 100;
                var spread = w * (11 - i * 4) / 100;
                dc.setColor(Palette.blend(sea, c[i], 35 + i * 25), Graphics.COLOR_TRANSPARENT);
                dc.fillPolygon([[cx, cy], [cx - reach, cy - spread], [cx - reach, cy + spread]] as Array<Graphics.Point2D>);
                dc.fillPolygon([[cx, cy], [cx + reach, cy - spread], [cx + reach, cy + spread]] as Array<Graphics.Point2D>);
            }
        }
        SpriteBank.drawCentred(dc, _sprite, cx, cy, _item >= KeeperShop.FIRST_TOWER ? 4 : 6);
        Ui.shells(dc, w * 12 / 100, s.shells.toString(), _shell, sea);
        Ui.paragraph(dc, w * 61 / 100, Ui.medium(), nameOf(_item), Palette.TEXT, 1);

        var y = w * 72 / 100;
        var note = _note;
        if (note != null) {
            Ui.text(dc, y, Ui.small(), note, 0xFF9A3C);
        } else if (!KeeperShop.isOwned(s, _item)) {
            Ui.shells(dc, y, KeeperShop.PRICES[_item].toString(), _shell, sea);
        } else {
            var active = KeeperShop.isActive(s, _item);
            var decor = _item >= KeeperShop.FIRST_DECOR && _item < KeeperShop.FIRST_TOWER;
            var label = decor ? (active ? Rez.Strings.Placed : Rez.Strings.Place) : (active ? Rez.Strings.InUse : Rez.Strings.Use);
            Ui.text(dc, y, Ui.small(), Ui.str(label), active ? 0x8CE06A : Palette.TEXT);
        }
        Ui.text(dc, w * 87 / 100, Ui.small(), (_item + 1) + "/" + KeeperShop.ITEM_COUNT, Palette.MUTED);
        Ui.scrollMarks(dc);
    }
}

class ShopDelegate extends WatchUi.BehaviorDelegate {
    private var _view as ShopView;

    function initialize(view as ShopView) {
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
        _view.choose();
        return true;
    }
}
