import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Satu kartu per halaman: gambar besar, nama, dan keterangan. Turunannya mengisi isi kartu.
class CardView extends WatchUi.View {
    var index as Number;
    protected var count as Number;
    protected var notice as String = "";

    function initialize(total as Number, start as Number) {
        View.initialize();
        count = total;
        index = start;
    }

    function move(step as Number) as Void {
        index = (index + step + count) % count;
        notice = "";
        WatchUi.requestUpdate();
    }

    //! Aksi SELECT.
    function activate() as Void {
    }

    function back() as Void {
    }

    protected function drawCard(dc as Dc) as Void {
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc);
        Ui.chevrons(dc);
        drawCard(dc);
    }

    function onHide() as Void {
        Ui.freeSprites();
    }

    protected function drawTitle(dc as Dc, title as String) as Void {
        Ui.label(dc, 42, title + " " + (index + 1) + "/" + count, Ui.MUTED, false, 240);
    }

    //! Baris aksi di bawah kartu; pemberitahuan sementara didahulukan.
    protected function drawAction(dc as Dc, line as String, color as Number) as Void {
        if (!notice.equals("")) {
            Ui.label(dc, 318, notice, Ui.BAD, false, 240);
        } else {
            Ui.label(dc, 318, line, color, false, 240);
        }
    }
}

class CardDelegate extends WatchUi.BehaviorDelegate {
    private var _view as CardView;

    function initialize(view as CardView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.activate();
        return true;
    }

    function onNextPage() as Boolean {
        _view.move(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.move(-1);
        return true;
    }

    function onBack() as Boolean {
        _view.back();
        return true;
    }
}

//! SCR-02: pilih resep lalu masak.
class RecipeCards extends CardView {
    const NEED_GAP = 14;

    private var _category as Number;

    function initialize(category as Number, start as Number) {
        CardView.initialize(GameData.PER_CATEGORY, start);
        _category = category;
    }

    private function dish() as Number {
        return _category * GameData.PER_CATEGORY + index;
    }

    function activate() as Void {
        var g = $.game();
        var result = g.cook(dish());
        if (result == Game.COOK_OK) {
            Ui.buzz(40, 50);
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        } else if (result == Game.COOK_FULL) {
            notice = Ui.text(Rez.Strings.BeltFull);
            WatchUi.requestUpdate();
        } else {
            // JNY-002: bahan kurang, SELECT menjadi pintasan ke Toko.
            var need = GameData.recipe(dish());
            var item = 0;
            while (g.state.ingredientStock[item] >= need[item]) {
                item++;
            }
            Nav.openShop(item);
        }
    }

    function back() as Void {
        Nav.openKitchen(_category);
    }

    protected function drawCard(dc as Dc) as Void {
        var s = $.game().state;
        var id = dish();
        drawTitle(dc, Ui.text(GameData.CATEGORY_NAME[_category]));
        Ui.drawDish(dc, id, dc.getWidth() / 2, 118, 3);
        Ui.label(dc, 203, Ui.text(GameData.SUSHI_NAME[id]), Ui.INK, true, 330);
        drawNeeds(dc, s, GameData.recipe(id));
        if (s.hasStockFor(id)) {
            drawAction(dc, Ui.text(Rez.Strings.PressCook), Ui.GOOD);
        } else {
            Ui.label(dc, 293, Ui.textWith(Rez.Strings.NeedSteps, [StepEconomy.stepsUntil(s, id)]), Ui.BAD, false, 280);
            drawAction(dc, Ui.text(Rez.Strings.ToShop), Ui.MUTED);
        }
    }

    //! Ikon bahan dengan stok/kebutuhan; merah bila kurang. Empat bahan dibagi dua baris.
    private function drawNeeds(dc as Dc, s as GameState, need as Array<Number>) as Void {
        if (need[0] > 0 && need[1] > 0 && need[2] > 0 && need[3] > 0) {
            drawNeedRow(dc, s, need, 0, 2, 238);
            drawNeedRow(dc, s, need, 2, 4, 266);
        } else {
            drawNeedRow(dc, s, need, 0, 4, 250);
        }
    }

    private function drawNeedRow(dc as Dc, s as GameState, need as Array<Number>, from as Number, to as Number, y as Number) as Void {
        var total = -NEED_GAP;
        for (var i = from; i < to; i++) {
            if (need[i] > 0) {
                total += 34 + dc.getTextWidthInPixels(needText(s, need, i), Ui.fontS) + NEED_GAP;
            }
        }
        var x = (dc.getWidth() - total) / 2;
        for (var i = from; i < to; i++) {
            if (need[i] == 0) {
                continue;
            }
            var str = needText(s, need, i);
            Ui.draw(dc, GameData.ITEM_ART[i], x + 14, y, 1);
            dc.setColor(s.ingredientStock[i] >= need[i] ? Ui.INK : Ui.BAD, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x + 34, y, Ui.fontS, str, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            x += 34 + dc.getTextWidthInPixels(str, Ui.fontS) + NEED_GAP;
        }
    }

    private function needText(s as GameState, need as Array<Number>, i as Number) as String {
        var have = s.ingredientStock[i];
        return (have > 99 ? 99 : have) + "/" + need[i];
    }
}

//! SCR-04: entri SushiDex.
class DishCards extends CardView {
    private var _category as Number;

    function initialize(category as Number) {
        CardView.initialize(GameData.PER_CATEGORY, 0);
        _category = category;
    }

    function back() as Void {
        Nav.openDex(_category);
    }

    protected function drawCard(dc as Dc) as Void {
        var s = $.game().state;
        var c = dc.getWidth() / 2;
        var id = _category * GameData.PER_CATEGORY + index;
        drawTitle(dc, Ui.text(GameData.CATEGORY_NAME[_category]));
        if (!DexBits.isSet(s.discoveredSushi, id)) {
            Ui.draw(dc, Rez.Drawables.plate_x, c, 126, 3);
            Ui.label(dc, 216, "???", Ui.MUTED, true, 330);
            Ui.label(dc, 258, Ui.text(Rez.Strings.Locked), Ui.MUTED, false, 330);
            return;
        }
        Ui.drawDish(dc, id, c, 126, 3);
        Ui.label(dc, 216, Ui.text(GameData.SUSHI_NAME[id]), Ui.INK, true, 330);
        Ui.label(dc, 258, Ui.textWith(Rez.Strings.Served, [s.servedCount[id]]), Ui.GOLD, false, 330);
        var fan = GameData.FAVORITE_OF[id];
        var name = DexBits.isSet(s.discoveredGuests, fan) ? Ui.text(GameData.GUEST_NAME[fan]) : "???";
        Ui.iconLabel(dc, 294, Rez.Drawables.ic_heart, name, Ui.INK);
    }
}

//! SCR-04: buku tamu.
class GuestCards extends CardView {
    function initialize() {
        CardView.initialize(GameData.GUEST_COUNT, 0);
    }

    function back() as Void {
        Nav.openDex(GameData.CATEGORY_COUNT);
    }

    protected function drawCard(dc as Dc) as Void {
        var s = $.game().state;
        var c = dc.getWidth() / 2;
        drawTitle(dc, Ui.text(Rez.Strings.Guests));
        if (!DexBits.isSet(s.discoveredGuests, index)) {
            Ui.draw(dc, Rez.Drawables.plate_x, c, 126, 3);
            Ui.label(dc, 216, "???", Ui.MUTED, true, 330);
            var decor = GameData.decorForGuest(index);
            if (decor >= 0) {
                Ui.label(dc, 256, Ui.text(Rez.Strings.Invited), Ui.MUTED, false, 330);
                Ui.label(dc, 288, Ui.text(GameData.DECOR_NAME[decor]), Ui.GOLD, false, 300);
            }
            return;
        }
        Ui.draw(dc, GameData.GUEST_ART[index], c, 130, 2);
        Ui.label(dc, 228, Ui.text(GameData.GUEST_NAME[index]), Ui.INK, true, 330);
        Ui.label(dc, 260, Ui.text(Rez.Strings.Favorite), Ui.MUTED, false, 330);
        var fav = GameData.favorites(index);
        for (var i = 0; i < fav.size(); i++) {
            var x = c + (i - 1) * 56;
            if (DexBits.isSet(s.discoveredSushi, fav[i])) {
                Ui.drawDish(dc, fav[i], x, 300, 1);
            } else {
                Ui.draw(dc, Rez.Drawables.plate_x, x, 300, 1);
            }
        }
    }
}

//! SCR-05: 4 paket bahan lalu 6 dekorasi.
class ShopCards extends CardView {
    function initialize(start as Number) {
        CardView.initialize(4 + GameData.DECOR_COUNT, start);
    }

    function back() as Void {
        Nav.openMenu(false);
    }

    function activate() as Void {
        var g = $.game();
        var ok = index < 4 ? g.buyIngredient(index) : g.useDecor(index - 4);
        notice = ok ? "" : Ui.text(Rez.Strings.Missing);
        if (ok) {
            Ui.buzz(40, 50);
        }
        WatchUi.requestUpdate();
    }

    protected function drawCard(dc as Dc) as Void {
        var s = $.game().state;
        var c = dc.getWidth() / 2;
        drawTitle(dc, Ui.text(Rez.Strings.Shop));
        Ui.iconLabel(dc, 72, Rez.Drawables.ic_coin, Ui.coins(s.sushiCoins), Ui.GOLD);
        if (index < 4) {
            Ui.draw(dc, GameData.ITEM_ART[index], c, 146, 4);
            Ui.label(dc, 222, Ui.text(GameData.ITEM_NAME[index]) + " ×" + GameData.SHOP_QTY[index], Ui.INK, true, 330);
            Ui.label(dc, 256, Ui.text(Rez.Strings.Owned) + ": " + s.ingredientStock[index], Ui.MUTED, false, 330);
            drawPrice(dc, s, GameData.SHOP_PRICE[index]);
            return;
        }
        var id = index - 4;
        Ui.draw(dc, GameData.DECOR_ART[id], c, 146, 2);
        Ui.label(dc, 222, Ui.text(GameData.DECOR_NAME[id]), Ui.INK, true, 330);
        if (!DexBits.isSet(s.ownedDecor, id)) {
            drawPrice(dc, s, GameData.DECOR_PRICE[id]);
            return;
        }
        var shown = DexBits.isSet(s.shownDecor, id);
        Ui.label(dc, 264, Ui.text(shown ? Rez.Strings.Shown : Rez.Strings.Owned), Ui.GOOD, false, 330);
        drawAction(dc, Ui.text(shown ? Rez.Strings.PressHide : Rez.Strings.PressShow), Ui.INK);
    }

    private function drawPrice(dc as Dc, s as GameState, price as Number) as Void {
        var enough = s.sushiCoins >= price;
        Ui.iconLabel(dc, 288, Rez.Drawables.ic_coin, price.toString(), enough ? Ui.GOLD : Ui.BAD);
        drawAction(dc, Ui.text(Rez.Strings.PressBuy), enough ? Ui.GOOD : Ui.MUTED);
    }
}
