import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Guestbook, Shop, Settings
class MenuView extends ListScreen {
    function initialize() {
        ListScreen.initialize();
    }

    function count() { return 3; }
    function title() { return Ui.str(Rez.Strings.AppName); }

    function rowName(i) {
        var r = [Rez.Strings.Guestbook, Rez.Strings.Shop, Rez.Strings.Settings];
        return Ui.str(r[i]);
    }

    function rowNote(i) {
        var st = Onsen.state;
        if (i == 0) { return st.met() + "/" + GuestData.COUNT; }
        if (i == 1) { return st.yuzu + " Yuzu"; }
        return null;
    }

    function rowIcon(dc, i, x, y) {
        var r = [SpriteData.ICON_BOOK, SpriteData.ICON_SHOP, SpriteData.ICON_GEAR];
        SpriteRenderer.drawIcon(dc, r[i], x, y, Ui.B);
    }

    function open(i) {
        if (i == 0) {
            Ui.open(new GuestbookView());
        } else if (i == 1) {
            Ui.open(new ShopView());
        } else {
            Ui.open(new SettingsView());
        }
    }
}

// SCR-02: hot water is free; a snack comes from stock or is bought on the spot.
class TossView extends ListScreen {
    function initialize() {
        ListScreen.initialize();
    }

    function count() { return 1 + SnackData.COUNT; }
    function title() { return Ui.str(Rez.Strings.TossTitle); }
    function subtitle() { return Onsen.state.yuzu + " Yuzu"; }

    function rowName(i) {
        return Ui.str(i == 0 ? Rez.Strings.HotWater : SnackData.nameRes(i - 1));
    }

    function rowNote(i) {
        if (i == 0) { return Ui.str(Rez.Strings.Free); }
        var n = Onsen.state.snacks[i - 1];
        if (n > 0) { return Lang.format(Ui.str(Rez.Strings.InStock), [n]); }
        return Lang.format(Ui.str(Rez.Strings.BuyFor), [Config.SNACK_PRICE[i - 1]]);
    }

    function rowNoteColor(i) {
        return (i == 0 || Onsen.state.snacks[i - 1] > 0) ? Ui.GOOD : Ui.MUTED;
    }

    function rowIcon(dc, i, x, y) {
        SpriteRenderer.drawIcon(dc, i == 0 ? SpriteData.ICON_WATER : i - 1, x, y, Ui.B);
    }

    function open(i) {
        var st = Onsen.state;
        var now = DayClock.now();
        if (i == 0) {
            st.warm(now);
            Onsen.thrown = Onsen.HOT_WATER;
            Onsen.note = Ui.str(Rez.Strings.PoolWarm);
        } else if (st.toss(i - 1, now)) {
            // The guests are decided and saved now; the pool shows them after the splash.
            Onsen.arrivals = SpawnEngine.run(st, SpawnEngine.context(st, now), now);
            Onsen.thrown = i - 1;
        } else {
            Ui.open(new NoticeView(Ui.str(Rez.Strings.NotEnough)));
            return;
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// SCR-05, first level
class ShopView extends ListScreen {
    function initialize() {
        ListScreen.initialize();
    }

    function count() { return 3; }
    function title() { return Ui.str(Rez.Strings.Shop); }
    function subtitle() { return Onsen.state.yuzu + " Yuzu"; }

    function rowName(i) {
        var r = [Rez.Strings.Snacks, Rez.Strings.Decor, Rez.Strings.PoolStyle];
        return Ui.str(r[i]);
    }

    function rowIcon(dc, i, x, y) {
        if (i == 1) {
            SpriteRenderer.drawArt(dc, SpriteData.DECOR[0], x, y + Ui.s(22), 2);
            return;
        }
        SpriteRenderer.drawIcon(dc, i == 0 ? SpriteData.ICON_DANGO : SpriteData.ICON_THEME, x, y, Ui.B);
    }

    function open(i) {
        if (i == 0) {
            Ui.open(new SnackShopView());
        } else if (i == 1) {
            Ui.open(new DecorShopView());
        } else {
            Ui.open(new ThemeShopView());
        }
    }
}

// Shared by the three shelves: the purchase always asks first.
class ShelfScreen extends ListScreen {
    var _want = 0;

    function initialize() {
        ListScreen.initialize();
    }

    function subtitle() { return Onsen.state.yuzu + " Yuzu"; }

    // Asks before paying, or says the balance is too low.
    function offer(i, name, price) {
        _want = i;
        if (Onsen.state.yuzu < price) {
            Ui.open(new NoticeView(Ui.str(Rez.Strings.NotEnough)));
            return;
        }
        Ui.open(new ConfirmView(Lang.format(Ui.str(Rez.Strings.AskBuy), [name, price]), method(:onBuy), true));
    }

    function onBuy() as Void {
    }
}

class SnackShopView extends ShelfScreen {
    function initialize() {
        ShelfScreen.initialize();
    }

    function count() { return SnackData.COUNT; }
    function title() { return Ui.str(Rez.Strings.Snacks); }
    function rowName(i) { return Ui.str(SnackData.nameRes(i)); }

    function rowNote(i) {
        return Lang.format(Ui.str(Rez.Strings.PriceStock), [Config.SNACK_PRICE[i], Onsen.state.snacks[i]]);
    }

    function rowIcon(dc, i, x, y) {
        SpriteRenderer.drawIcon(dc, i, x, y, Ui.B);
    }

    function open(i) {
        offer(i, Ui.str(SnackData.nameRes(i)), Config.SNACK_PRICE[i]);
    }

    function onBuy() as Void {
        Onsen.state.buySnack(_want);
    }
}

class DecorShopView extends ShelfScreen {
    function initialize() {
        ShelfScreen.initialize();
    }

    function count() { return DecorData.COUNT; }
    function title() { return Ui.str(Rez.Strings.Decor); }
    function rowName(i) { return Ui.str(DecorData.nameRes(i)); }

    function rowNote(i) {
        var st = Onsen.state;
        if (st.hasDecor(i)) { return Lang.format(Ui.str(Rez.Strings.InSlot), [st.decor[0] == i ? 1 : 2]); }
        if (st.ownsDecor(i)) { return Ui.str(Rez.Strings.Owned); }
        return Config.DECOR_PRICE[i] + " Yuzu";
    }

    function rowNoteColor(i) {
        return Onsen.state.ownsDecor(i) ? Ui.GOOD : Ui.MUTED;
    }

    function rowIcon(dc, i, x, y) {
        var art = SpriteData.DECOR[i];
        var b = (Ui.B == 4) ? 2 : ((art[1] > 18) ? 1 : 2);
        SpriteRenderer.drawArt(dc, art, x, y + (art[2] * b) / 2, b);
    }

    // Not owned: buy. Owned: choose a slot. In the pool: take it out.
    function open(i) {
        var st = Onsen.state;
        if (!st.ownsDecor(i)) {
            offer(i, Ui.str(DecorData.nameRes(i)), Config.DECOR_PRICE[i]);
        } else if (st.hasDecor(i)) {
            st.removeDecor(i);
        } else {
            Ui.open(new SlotView(i));
        }
    }

    function onBuy() as Void {
        if (Onsen.state.buyDecor(_want)) { Ui.open(new SlotView(_want)); }
    }
}

// Which of the two places a decoration goes to
class SlotView extends ListScreen {
    var _decor;

    function initialize(decor) {
        ListScreen.initialize();
        _decor = decor;
    }

    function count() { return 2; }
    function title() { return Ui.str(Rez.Strings.PutWhere); }
    function subtitle() { return Ui.str(DecorData.nameRes(_decor)); }
    function rowName(i) { return Lang.format(Ui.str(Rez.Strings.Slot), [i + 1]); }

    function rowNote(i) {
        var d = Onsen.state.decor[i];
        return Ui.str(d < 0 ? Rez.Strings.Empty : DecorData.nameRes(d));
    }

    function open(i) {
        Onsen.state.placeDecor(i, _decor);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function rowIcon(dc, i, x, y) {
        Ui.text(dc, x, y, Ui.large(), (i + 1).toString(), Ui.ACCENT, Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class ThemeShopView extends ShelfScreen {
    function initialize() {
        ShelfScreen.initialize();
    }

    function count() { return ThemeData.COUNT; }
    function title() { return Ui.str(Rez.Strings.PoolStyle); }
    function rowName(i) { return Ui.str(ThemeData.nameRes(i)); }

    function rowNote(i) {
        var st = Onsen.state;
        if (st.theme == i) { return Ui.str(Rez.Strings.InUse); }
        if (st.ownsTheme(i)) { return Ui.str(Rez.Strings.Owned); }
        return Config.THEME_PRICE[i] + " Yuzu";
    }

    function rowNoteColor(i) {
        return Onsen.state.ownsTheme(i) ? Ui.GOOD : Ui.MUTED;
    }

    function rowIcon(dc, i, x, y) {
        var c = [0xA6AAB0, 0xD9A060, 0xE8F4FF];
        dc.setColor(c[i], Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x - Ui.s(15), y - Ui.s(12), Ui.s(30), Ui.s(24), Ui.s(8));
        dc.setColor(0x4DB0D2, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x - Ui.s(9), y - Ui.s(7), Ui.s(18), Ui.s(14), Ui.s(5));
    }

    function open(i) {
        if (Onsen.state.ownsTheme(i)) {
            Onsen.state.useTheme(i);
        } else {
            offer(i, Ui.str(ThemeData.nameRes(i)), Config.THEME_PRICE[i]);
        }
    }

    function onBuy() as Void {
        if (Onsen.state.buyTheme(_want)) { Onsen.state.useTheme(_want); }
    }
}

// SCR-06
class SettingsView extends ListScreen {
    function initialize() {
        ListScreen.initialize();
    }

    function count() { return 3; }
    function title() { return Ui.str(Rez.Strings.Settings); }

    function rowName(i) {
        var r = [Rez.Strings.Haptic, Rez.Strings.BreatheLength, Rez.Strings.Reset];
        return Ui.str(r[i]);
    }

    function rowNote(i) {
        var st = Onsen.state;
        if (i == 0) { return Ui.str(st.haptic ? Rez.Strings.On : Rez.Strings.Off); }
        if (i == 1) { return Lang.format(Ui.str(Rez.Strings.Seconds), [st.breatheSec]); }
        return null;
    }

    function rowNoteColor(i) {
        return (i == 0 && !Onsen.state.haptic) ? Ui.MUTED : Ui.GOOD;
    }

    function rowIcon(dc, i, x, y) {
        var r = [SpriteData.ICON_GEAR, SpriteData.ICON_BREATHE, SpriteData.ICON_BOOK];
        SpriteRenderer.drawIcon(dc, r[i], x, y, Ui.B);
    }

    function open(i) {
        var st = Onsen.state;
        if (i == 0) {
            st.haptic = !st.haptic;
            StorageManager.savePrefs(st);
            Ui.buzz([[50, 100]]);
        } else if (i == 1) {
            st.breatheSec = (st.breatheSec == 60) ? 90 : 60;
            StorageManager.savePrefs(st);
        } else {
            Ui.open(new ConfirmView(Ui.str(Rez.Strings.AskReset), method(:onFirstYes), false));
        }
    }

    // Two confirmations before anything is erased.
    function onFirstYes() as Void {
        Ui.open(new ConfirmView(Ui.str(Rez.Strings.AskReset2), method(:onSecondYes), false));
    }

    function onSecondYes() as Void {
        Onsen.state.reset();
        SpriteRenderer.keepOnly([]);
        Ui.open(new NoticeView(Ui.str(Rez.Strings.ResetDone)));
    }
}
