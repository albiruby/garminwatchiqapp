import Toybox.Lang;
import Toybox.WatchUi;

//! The 8 items of one slot. In the shop they can be bought, in both places
//! owned items are put on or taken off.
class GearMenu extends PixelMenu {
    function initialize(slot as Number, inShop as Boolean) {
        PixelMenu.initialize(Names.slot(slot), inShop);
        for (var i = 0; i < GearCatalog.ITEMS_PER_SLOT; i++) {
            addItem(new GearRow(slot * GearCatalog.ITEMS_PER_SLOT + i, inShop));
        }
    }
}

class GearRow extends PixelRow {
    private var _gearId as Number;
    private var _inShop as Boolean;

    function initialize(gearId as Number, inShop as Boolean) {
        PixelRow.initialize(gearId, Names.gear(gearId));
        _gearId = gearId;
        _inShop = inShop;
    }

    function update(state as ClimbState) as Void {
        if (_sprite == null) {
            _sprite = Sprite.gear(_gearId);   // loaded when the row first comes into view
        }
        _subColor = Ui.SOFT;
        if (state.equippedGearIds[GearCatalog.slotOf(_gearId)] == _gearId) {
            _sub = Ui.str(Rez.Strings.Worn);
            _subColor = Ui.GREEN;
        } else if (ClimbEconomy.ownsGear(state, _gearId)) {
            _sub = Ui.str(Rez.Strings.Owned);
        } else if (_inShop) {
            _sub = Ui.format(Rez.Strings.Coins, [GearCatalog.price(_gearId)]);
            if (state.summitCoins >= GearCatalog.price(_gearId)) {
                _subColor = Ui.GOLD;
            }
        } else {
            _sub = Ui.str(Rez.Strings.InShop);
        }
    }
}

class GearMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _inShop as Boolean;

    function initialize(inShop as Boolean) {
        Menu2InputDelegate.initialize();
        _inShop = inShop;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var app = getApp();
        var state = app.state();
        var gearId = item.getId() as Number;
        if (ClimbEconomy.ownsGear(state, gearId)) {
            var slot = GearCatalog.slotOf(gearId);
            if (state.equippedGearIds[slot] == gearId) {
                ClimbEconomy.unequipSlot(state, slot);
            } else {
                ClimbEconomy.equipGear(state, gearId);
            }
            app.save();
            WatchUi.requestUpdate();
        } else if (!_inShop) {
            Ui.toast(Rez.Strings.InShop);
        } else if (state.summitCoins < GearCatalog.price(gearId)) {
            Ui.toast(Rez.Strings.NoCoins);
        } else {
            var question = Ui.format(Rez.Strings.BuyAsk, [Names.gear(gearId), GearCatalog.price(gearId)]);
            WatchUi.pushView(new WatchUi.Confirmation(question), new BuyDelegate(gearId), WatchUi.SLIDE_UP);
        }
    }
}

class BuyDelegate extends WatchUi.ConfirmationDelegate {
    private var _gearId as Number;

    function initialize(gearId as Number) {
        ConfirmationDelegate.initialize();
        _gearId = gearId;
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        var app = getApp();
        var state = app.state();
        if (response == WatchUi.CONFIRM_YES && ClimbEconomy.buyGear(state, _gearId)) {
            ClimbEconomy.equipGear(state, _gearId);
            app.save();
            Ui.buzz(state, 100);
        }
        return true;
    }
}
