import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-05: beli bahan spesifik atau Lucky Charm. SELECT pertama memilih, SELECT kedua mengonfirmasi.
class ShopView extends Screen {
    private const BUTTON_Y = 288;
    private const TITLES = [Rez.Strings.CatElement, Rez.Strings.CatShape, Rez.Strings.CatTopping, Rez.Strings.LuckyCharm];

    private var _category as Number;
    private var _item as Number;
    private var _direct as Boolean;     // dibuka dari Mixer langsung ke bahan yang habis
    private var _open as Boolean;       // sedang di dalam kategori
    private var _confirm as Boolean = false;
    private var _bought as Boolean = false;

    //! category -1 = mulai dari daftar kategori.
    function initialize(category as Number, item as Number) {
        Screen.initialize();
        _direct = category >= 0;
        _open = _direct;
        _category = _direct ? category : 0;
        _item = item;
    }

    function draw(dc as Dc) as Void {
        var s = StorageManager.state();
        Ui.backdrop(dc);
        Ui.tally(dc, Ui.cx, Ui.px(60), 0, s.jellyCoins);
        if (_open) {
            drawItem(dc, s);
            return;
        }
        for (var o = -1; o <= 1; o++) {
            var c = Ui.wrap(_category + o, TITLES.size());
            var n = 0;
            for (var i = 0; i < ShopEngine.itemCount(s, c); i++) {
                n += ShopEngine.owned(s, c, i);
            }
            Ui.row(dc, o, Names.get(TITLES[c] as ResourceId), Names.fill(Rez.Strings.Owned, n));
        }
    }

    private function drawItem(dc as Dc, s as GameState) as Void {
        var y = Ui.px(166);
        Ui.fit(dc, Ui.px(94), _bought ? Ui.GREEN : Ui.WHITE,
            _bought ? Names.get(Rez.Strings.Bought) : Names.item(_category, _item), false);
        if (_category == ShopEngine.CHARM) {
            SlimeRenderer.drawIcon(dc, 2, Ui.cx, y, Ui.scale(224));
        } else if (_category == 2) {
            if (_item == 0) {
                Ui.panel(dc, Ui.cx, y, Ui.px(48), Ui.px(14), Ui.MUTED);
            } else {
                SlimeRenderer.drawTopping(dc, _item, Ui.cx, y, Ui.scale(192));
            }
        } else {
            var k = Ui.scale(128);
            SlimeRenderer.drawBody(dc, _category == 0 ? _item : 0, _category == 1 ? _item : 0, Ui.cx - 16 * k, y - 22 * k, k);
        }
        if (_category != ShopEngine.CHARM) {
            Ui.arrow(dc, Ui.cx - Ui.px(112), y, 2, Ui.MUTED);
            Ui.arrow(dc, Ui.cx + Ui.px(112), y, 3, Ui.MUTED);
        }
        Ui.fit(dc, Ui.px(238), Ui.MUTED, Names.fill(Rez.Strings.Owned, ShopEngine.owned(s, _category, _item)), false);

        var price = ShopEngine.PRICES[_category] as Number;
        if (s.jellyCoins < price) {
            Ui.button(dc, Ui.px(BUTTON_Y), Names.fill(Rez.Strings.NoCoins, price), 0x3A2430, false);
        } else if (_confirm) {
            Ui.button(dc, Ui.px(BUTTON_Y), Names.fill(Rez.Strings.Confirm, price), 0xD2451E, false);
        } else {
            Ui.button(dc, Ui.px(BUTTON_Y), Names.fill(Rez.Strings.Buy, price), Ui.PANEL_ON, false);
        }
    }

    function move(step as Number) as Void {
        _confirm = false;
        _bought = false;
        if (_open) {
            _item = Ui.wrap(_item + step, ShopEngine.itemCount(StorageManager.state(), _category));
        } else {
            _category = Ui.wrap(_category + step, TITLES.size());
        }
    }

    function select() as Void {
        var s = StorageManager.state();
        if (!_open) {
            _open = true;
            _item = 0;
        } else if (!_confirm) {
            _confirm = s.jellyCoins >= (ShopEngine.PRICES[_category] as Number);
            _bought = false;
        } else {
            _confirm = false;
            _bought = ShopEngine.buy(s, _category, _item);
            StorageManager.saveInventory(s);
            StorageManager.saveEconomy(s);
        }
    }

    function back() as Boolean {
        if (_confirm) {
            _confirm = false;
            return true;
        }
        if (_open && !_direct) {
            _open = false;
            _bought = false;
            return true;
        }
        return Screen.back();
    }

    function tap(x as Number, y as Number) as Void {
        if (!_open) {
            if ((y - Ui.cx).abs() <= Ui.px(36)) {
                select();
            } else {
                move(y < Ui.cx ? -1 : 1);
            }
        } else if ((y - Ui.px(BUTTON_Y)).abs() <= Ui.px(30)) {
            select();
        } else if ((x - Ui.cx).abs() > Ui.px(70)) {
            move(x < Ui.cx ? -1 : 1);
        }
    }
}
