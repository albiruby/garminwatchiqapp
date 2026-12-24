import Toybox.Lang;
import Toybox.WatchUi;

//! Perpindahan layar. Tumpukan selalu [Conveyor] atau [Conveyor, satu layar],
//! jadi satu popView selalu kembali ke rel.
module Nav {
    function show(view as Views, delegate as InputDelegates, push as Boolean) as Void {
        if (push) {
            WatchUi.pushView(view, delegate, WatchUi.SLIDE_UP);
        } else {
            WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
        }
    }

    function showList(title as ResourceId, rows as Array<ListRow>, start as Number, actions as ListActions, push as Boolean) as Void {
        var view = new ListView(Ui.text(title), rows, start);
        show(view, new ListDelegate(view, actions.method(:pick), actions.method(:back)), push);
    }

    function openMenu(push as Boolean) as Void {
        var rows = [
            [Rez.Drawables.ic_cook, Ui.text(Rez.Strings.Cook), null],
            [Rez.Drawables.ic_dex, Ui.text(Rez.Strings.Dex), null],
            [Rez.Drawables.ic_shop, Ui.text(Rez.Strings.Shop), null],
            [Rez.Drawables.ic_gear, Ui.text(Rez.Strings.Settings), null]
        ] as Array<ListRow>;
        showList(Rez.Strings.Menu, rows, 0, new MenuActions(), push);
    }

    //! Baris kategori dengan progres "3/8".
    function categoryRows() as Array<ListRow> {
        var s = $.game().state;
        var rows = [] as Array<ListRow>;
        for (var c = 0; c < GameData.CATEGORY_COUNT; c++) {
            var found = 0;
            for (var i = 0; i < GameData.PER_CATEGORY; i++) {
                if (DexBits.isSet(s.discoveredSushi, c * GameData.PER_CATEGORY + i)) {
                    found++;
                }
            }
            rows.add([GameData.SUSHI_ART[c * GameData.PER_CATEGORY], Ui.text(GameData.CATEGORY_NAME[c]), found + "/" + GameData.PER_CATEGORY] as ListRow);
        }
        return rows;
    }

    function openKitchen(start as Number) as Void {
        showList(Rez.Strings.Kitchen, categoryRows(), start, new KitchenActions(), false);
    }

    function openDex(start as Number) as Void {
        var s = $.game().state;
        var rows = categoryRows();
        rows.add([Rez.Drawables.ic_heart, Ui.text(Rez.Strings.Guests), DexBits.count(s.discoveredGuests) + "/" + GameData.GUEST_COUNT] as ListRow);
        showList(Rez.Strings.Dex, rows, start, new DexActions(), false);
    }

    function openCards(view as CardView) as Void {
        show(view, new CardDelegate(view), false);
    }

    function openShop(start as Number) as Void {
        openCards(new ShopCards(start));
    }

    function openSettings() as Void {
        var on = $.game().state.hapticEnabled;
        var rows = [
            [null, Ui.text(on ? Rez.Strings.HapticOn : Rez.Strings.HapticOff), null],
            [null, Ui.text(Rez.Strings.Reset), null]
        ] as Array<ListRow>;
        showList(Rez.Strings.Settings, rows, 0, new SettingsActions(), false);
    }

    //! Hapus data butuh dua konfirmasi; pilihan awal selalu Batal.
    function openReset(step as Number) as Void {
        var rows = [
            [null, Ui.text(Rez.Strings.Cancel), null],
            [null, Ui.text(step == 1 ? Rez.Strings.Continue : Rez.Strings.Erase), null]
        ] as Array<ListRow>;
        showList(step == 1 ? Rez.Strings.ResetAsk : Rez.Strings.ResetSure, rows, 0, new ResetActions(step), false);
    }
}

class ListActions {
    function pick(index as Number) as Void {
    }

    function back() as Void {
        Nav.openMenu(false);
    }
}

class MenuActions extends ListActions {
    function initialize() {
        ListActions.initialize();
    }

    function pick(index as Number) as Void {
        if (index == 0) {
            Nav.openKitchen(0);
        } else if (index == 1) {
            Nav.openDex(0);
        } else if (index == 2) {
            Nav.openShop(0);
        } else {
            Nav.openSettings();
        }
    }

    function back() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class KitchenActions extends ListActions {
    function initialize() {
        ListActions.initialize();
    }

    function pick(index as Number) as Void {
        Nav.openCards(new RecipeCards(index, 0));
    }
}

class DexActions extends ListActions {
    function initialize() {
        ListActions.initialize();
    }

    function pick(index as Number) as Void {
        if (index < GameData.CATEGORY_COUNT) {
            Nav.openCards(new DishCards(index));
        } else {
            Nav.openCards(new GuestCards());
        }
    }
}

class SettingsActions extends ListActions {
    function initialize() {
        ListActions.initialize();
    }

    function pick(index as Number) as Void {
        if (index == 0) {
            var s = $.game().state;
            s.hapticEnabled = !s.hapticEnabled;
            StorageManager.save(s);
            Ui.buzz(50, 80);
            Nav.openSettings();
        } else {
            Nav.openReset(1);
        }
    }
}

class ResetActions extends ListActions {
    private var _step as Number;

    function initialize(step as Number) {
        ListActions.initialize();
        _step = step;
    }

    function pick(index as Number) as Void {
        if (index == 0) {
            Nav.openSettings();
        } else if (_step == 1) {
            Nav.openReset(2);
        } else {
            StorageManager.erase();
            $.game().restart(StorageManager.load());
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
    }

    function back() as Void {
        Nav.openSettings();
    }
}
