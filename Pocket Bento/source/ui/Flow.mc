import Toybox.Lang;
import Toybox.WatchUi;

//! Navigation. Every screen sits exactly one level above SCR-01: sub-screens
//! replace each other, so one popView() always returns to the box.
module Flow {
    function show(view as Views, delegate as InputDelegates, push as Boolean) as Void {
        if (push) {
            WatchUi.pushView(view, delegate, WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
        }
    }

    function home() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    // ---------------------------------------------------------------- box

    function openArrange(slot as Number) as Void {
        var view = new ArrangeView(slot);
        show(view, new ArrangeDelegate(view), true);
    }

    //! Puts a dish in the box, then celebrates a new set or returns home.
    function place(dishId as Number) as Void {
        Store.setSlot(dishId / GameData.PER_CATEGORY, dishId);
        finishBox();
    }

    //! Checks the box for a set, then leaves the current screen.
    function finishBox() as Void {
        var set = ComboEngine.discover();
        if (set >= 0) {
            openSetFound(set);
        } else {
            home();
        }
    }

    function openSetFound(set as Number) as Void {
        show(new SetFoundView(set), new OkBackDelegate(new Lang.Method(Flow, :home), new Lang.Method(Flow, :home)), false);
    }

    function openMaster() as Void {
        show(new MasterView(), new OkBackDelegate(new Lang.Method(Flow, :home), new Lang.Method(Flow, :home)), true);
    }

    // ---------------------------------------------------------------- kitchen

    function openKitchen(push as Boolean) as Void {
        show(new KitchenMenu(), new KitchenDelegate(), push);
    }

    function openCook(category as Number) as Void {
        show(new CookMenu(category), new CookDelegate(category), false);
    }

    function openPick(category as Number) as Void {
        show(new PickMenu(category), new PickDelegate(category), false);
    }

    function openBuy(dishId as Number) as Void {
        show(new BuyMenu(dishId), new BuyDelegate(dishId), false);
    }

    function openReveal(dishId as Number, isNew as Boolean) as Void {
        var view = new RevealView(dishId, isNew);
        show(view, new RevealDelegate(view), false);
    }

    // ---------------------------------------------------------------- dex

    function openDex(tab as Number, push as Boolean) as Void {
        var view = new DexView(tab);
        show(view, new DexDelegate(view), push);
    }

    function openDexList(tab as Number, focus as Number) as Void {
        show(new DexMenu(tab, focus), new DexMenuDelegate(tab), false);
    }

    function openDetail(tab as Number, index as Number) as Void {
        show(new DetailView(tab, index), new DetailDelegate(tab, index), false);
    }

    // ---------------------------------------------------------------- settings

    function openSettings(push as Boolean) as Void {
        show(new SettingsMenu(), new SettingsDelegate(), push);
    }

    function openPresets() as Void {
        show(new PresetMenu(), new PresetDelegate(), false);
    }

    function openPreset(index as Number) as Void {
        show(new PresetActionMenu(index), new PresetActionDelegate(index), false);
    }

    function openReset(stage as Number) as Void {
        show(new ResetMenu(stage), new ResetDelegate(stage), false);
    }
}

//! START / tap and BACK for screens with a single action.
class OkBackDelegate extends WatchUi.BehaviorDelegate {
    private var _ok as Method() as Void;
    private var _back as Method() as Void;

    function initialize(ok as Method() as Void, back as Method() as Void) {
        BehaviorDelegate.initialize();
        _ok = ok;
        _back = back;
    }

    function onSelect() as Boolean {
        _ok.invoke();
        return true;
    }

    function onBack() as Boolean {
        _back.invoke();
        return true;
    }
}
