import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-02, step 1: choose carb, main or side.
class KitchenMenu extends PixelMenu {
    static const ICONS = [0, 16, 34] as Array<Number>;

    function initialize() {
        PixelMenu.initialize(Ui.text(Rez.Strings.Kitchen), true, 0);
        for (var c = 0; c < 3; c++) {
            var n = Store.countCategory(c);
            addItem(new RowItem(c, ICONS[c], false, Ui.text(GameData.CATEGORY_NAMES[c]), n + "/16",
                n == 16 ? Ui.GOOD : Ui.GOLD));
        }
    }
}

class KitchenDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        Flow.openCook(item.getId() as Number);
    }

    function onBack() as Void {
        Flow.home();
    }
}

//! SCR-02, step 2: random dish for 30 coins or a chosen dish for 80.
class CookMenu extends PixelMenu {
    static const RANDOM = 0;
    static const PICK = 1;

    function initialize(category as Number) {
        PixelMenu.initialize(Ui.text(GameData.CATEGORY_NAMES[category]), true, 0);
        addAction(RANDOM, category, GameData.ICON_COOK, Rez.Strings.CookRandom, Cooking.RANDOM_COST);
        addAction(PICK, category, GameData.ICON_DEX, Rez.Strings.CookPick, Cooking.PICK_COST);
    }

    private function addAction(id as Number, category as Number, icon as Number, title as ResourceId, cost as Number) as Void {
        var sub = cost + "";
        var color = Ui.GOLD;
        var locked = false;
        if (Cooking.isComplete(category)) {
            sub = Ui.text(Rez.Strings.Complete);
            color = Ui.GOOD;
            locked = true;
        } else if (Store.coins < cost) {
            sub = cost + " - " + Ui.format(Rez.Strings.NeedCoins, cost - Store.coins);
            color = Ui.WARN;
            // Browsing the 80-coin dishes stays possible without the coins.
            locked = id == RANDOM;
        }
        addItem(new RowItem(id, icon, locked, Ui.text(title), sub, color));
    }
}

class CookDelegate extends WatchUi.Menu2InputDelegate {
    private var _category as Number;

    function initialize(category as Number) {
        Menu2InputDelegate.initialize();
        _category = category;
    }

    function onSelect(item as MenuItem) as Void {
        if (Cooking.isComplete(_category)) {
            Ui.buzz(20, 40);
            return;
        }
        if (item.getId() == CookMenu.PICK) {
            Flow.openPick(_category);
            return;
        }
        var result = Cooking.cookRandom(_category);
        if (result == null) {
            Ui.buzz(20, 40);
            return;
        }
        Flow.openReveal(result[0], result[1] == 1);
    }

    function onBack() as Void {
        Flow.openKitchen(false);
    }
}

//! SCR-02, step 3: the dishes still missing in one category.
class PickMenu extends PixelMenu {
    function initialize(category as Number) {
        PixelMenu.initialize(Ui.text(Rez.Strings.CookPick), true, 0);
        var can = Cooking.canPick(category);
        var sub = Cooking.PICK_COST + "";
        if (!can) {
            sub += " - " + Ui.format(Rez.Strings.NeedCoins, Cooking.PICK_COST - Store.coins);
        }
        for (var id = category * 16; id < category * 16 + 16; id++) {
            if (!Store.hasDish(id)) {
                addItem(new RowItem(id, id, false, Ui.dishName(id), sub, can ? Ui.GOLD : Ui.WARN));
            }
        }
    }
}

class PickDelegate extends WatchUi.Menu2InputDelegate {
    private var _category as Number;

    function initialize(category as Number) {
        Menu2InputDelegate.initialize();
        _category = category;
    }

    function onSelect(item as MenuItem) as Void {
        if (Cooking.canPick(_category)) {
            Flow.openBuy(item.getId() as Number);
        } else {
            Ui.buzz(20, 40);
        }
    }

    function onBack() as Void {
        Flow.openCook(_category);
    }
}

//! Confirms the 80-coin purchase.
class BuyMenu extends PixelMenu {
    static const YES = 1;

    function initialize(dishId as Number) {
        PixelMenu.initialize(Ui.text(Rez.Strings.BuyTitle), true, 0);
        addItem(new RowItem(YES, dishId, false, Ui.text(Rez.Strings.Buy), Ui.dishName(dishId), Ui.GOLD));
        addItem(new RowItem(0, GameData.ICON_ARRANGE, false, Ui.text(Rez.Strings.Cancel), "", Ui.MUTED));
    }
}

class BuyDelegate extends WatchUi.Menu2InputDelegate {
    private var _dish as Number;

    function initialize(dishId as Number) {
        Menu2InputDelegate.initialize();
        _dish = dishId;
    }

    function onSelect(item as MenuItem) as Void {
        if (item.getId() == BuyMenu.YES && Cooking.buy(_dish)) {
            Flow.openReveal(_dish, true);
        } else {
            onBack();
        }
    }

    function onBack() as Void {
        Flow.openPick(_dish / GameData.PER_CATEGORY);
    }
}

//! Short cooking animation, then the dish. The result is already saved.
class RevealView extends WatchUi.View {
    static const COOK_TICKS = 5;

    public var dish as Number;
    public var isNew as Boolean;
    private var _tick as Number = 0;
    private var _timer as Timer.Timer = new Timer.Timer();

    function initialize(dishId as Number, fresh as Boolean) {
        View.initialize();
        dish = dishId;
        isNew = fresh;
    }

    function onShow() as Void {
        _timer.start(method(:onTick), BentoView.FRAME_MS, true);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTick() as Void {
        _tick++;
        if (_tick == COOK_TICKS) {
            Ui.buzz(isNew ? 60 : 25, isNew ? 120 : 50);
        }
        WatchUi.requestUpdate();
    }

    function isDone() as Boolean {
        return _tick >= COOK_TICKS;
    }

    function skip() as Void {
        _tick = COOK_TICKS;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        Ui.clear(dc);
        if (!isDone()) {
            var shake = _tick % 2 == 0 ? -5 : 5;
            Sprites.centered(dc, GameData.ICON_COOK, cx + shake, h * 43 / 100, 5);
            Ui.write(dc, cx, h * 74 / 100, Ui.medium(), Ui.TEXT, Ui.text(Rez.Strings.Cooking), Ui.CENTER);
            return;
        }
        dc.setColor(isNew ? 0x5DA336 : 0x4A3022, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, h * 43 / 100, w * 23 / 100);
        if (isNew) {
            Sparkles.draw(dc, cx, h * 43 / 100, w * 29 / 100, _tick);
        }
        Sprites.centered(dc, dish, cx, h * 43 / 100, 5);
        Ui.write(dc, cx, h * 14 / 100, Ui.medium(), isNew ? Ui.GOLD : Ui.MUTED,
            Ui.text(isNew ? Rez.Strings.NewDish : Rez.Strings.Duplicate), Ui.CENTER);
        var name = Ui.dishName(dish);
        Ui.write(dc, cx, h * 74 / 100, Ui.fit(dc, name, w * 82 / 100), Ui.TEXT, name, Ui.CENTER);
        if (isNew) {
            Ui.write(dc, cx, h * 86 / 100, Ui.small(), Ui.GOOD, Ui.text(Rez.Strings.PlaceHint), Ui.CENTER);
        } else {
            Ui.write(dc, cx, h * 86 / 100, Ui.medium(), Ui.GOLD, "+" + Cooking.DUPLICATE_REFUND, Ui.CENTER);
        }
    }
}

class RevealDelegate extends WatchUi.BehaviorDelegate {
    private var _view as RevealView;

    function initialize(view as RevealView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    //! START or tap: a new dish goes straight into its slot (JNY-001).
    function onSelect() as Boolean {
        if (!_view.isDone()) {
            _view.skip();
        } else if (_view.isNew) {
            Flow.place(_view.dish);
        } else {
            onBack();
        }
        return true;
    }

    function onBack() as Boolean {
        Flow.openCook(_view.dish / GameData.PER_CATEGORY);
        return true;
    }
}
