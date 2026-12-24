import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// SCR-03 (Garage) and SCR-04 (Track Select): one item per page.
class ShopView extends WatchUi.View {
    private var _tracks as Boolean;
    private var _id as Number;

    function initialize(tracks as Boolean) {
        View.initialize();
        _tracks = tracks;
        _id = tracks ? Game.state.activeTrackId : Game.state.activeCarId;
    }

    private function count() as Number {
        return _tracks ? Catalog.TRACK_COUNT : Catalog.CAR_COUNT;
    }

    private function price() as Number {
        return _tracks ? Catalog.TRACK_PRICES[_id] : Catalog.CAR_PRICES[_id];
    }

    private function owned(id as Number) as Boolean {
        return StorageManager.hasBit(_tracks ? Game.state.ownedTracksBitmask : Game.state.ownedCarsBitmask, id);
    }

    private function active() as Boolean {
        return _id == (_tracks ? Game.state.activeTrackId : Game.state.activeCarId);
    }

    private function name() as String {
        return Ui.str(_tracks ? ItemNames.track(_id) : ItemNames.car(_id));
    }

    function move(step as Number) as Void {
        _id = (_id + step + count()) % count();
        WatchUi.requestUpdate();
    }

    // Equips an owned item, or asks before buying an affordable one.
    function select() as Void {
        var state = Game.state;
        if (owned(_id)) {
            if (_tracks) {
                state.activeTrackId = _id;
            } else {
                state.activeCarId = _id;
            }
            Game.save();
            WatchUi.requestUpdate();
        } else if (state.turboCoins >= price()) {
            var dialog = new WatchUi.Confirmation(Ui.fmt(Rez.Strings.BuyAsk, [name()]));
            WatchUi.pushView(dialog, new BuyDelegate(self), WatchUi.SLIDE_UP);
        }
    }

    function buy() as Void {
        var bought = _tracks ? FuelEconomy.buyTrack(Game.state, _id) : FuelEconomy.buyCar(Game.state, _id);
        if (bought) {
            Game.save();
            Ui.buzz(75, 300);
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var state = Game.state;
        var accent = Ui.THEMES[state.activeTrackId][3];
        var total = 0;
        for (var i = 0; i < count(); i++) {
            if (owned(i)) {
                total += 1;
            }
        }
        Ui.clear(dc);
        Ui.text(dc, 195, 50, Ui.str(_tracks ? Rez.Strings.Tracks : Rez.Strings.Garage) + " " + total + "/" + count(), accent, Ui.CENTER);
        Ui.coins(dc, 82, state.turboCoins);

        if (_tracks) {
            Ui.ring(dc, Ui.px(dc, 195), Ui.px(dc, 162), Ui.px(dc, 58), Ui.px(dc, 28), _id);
        } else {
            CarSprites.draw(dc, _id, Ui.px(dc, 195), Ui.px(dc, 162), Ui.px(dc, 7));
        }
        Ui.text(dc, 195, 244, name(), Ui.WHITE, Ui.CENTER);

        if (active()) {
            Ui.button(dc, 290, Ui.str(Rez.Strings.InUse), Ui.GREEN);
        } else if (owned(_id)) {
            Ui.button(dc, 290, Ui.str(Rez.Strings.Use), Ui.WHITE);
        } else if (state.turboCoins >= price()) {
            Ui.button(dc, 290, Ui.fmt(Rez.Strings.Buy, [price()]), Ui.GOLD);
        } else {
            Ui.button(dc, 290, Ui.fmt(Rez.Strings.Short, [price() - state.turboCoins]), Ui.DIM);
        }

        // Up and down arrows
        dc.setColor(Ui.DIM, Graphics.COLOR_TRANSPARENT);
        var c = Ui.px(dc, 195);
        for (var i = 0; i < 4; i++) {
            var u = Ui.px(dc, 3);
            dc.fillRectangle(c - (i + 1) * u, Ui.px(dc, 16) + i * u, 2 * (i + 1) * u, u);
            dc.fillRectangle(c - (4 - i) * u, Ui.px(dc, 360) + i * u, 2 * (4 - i) * u, u);
        }
    }
}

class ShopDelegate extends WatchUi.BehaviorDelegate {
    private var _view as ShopView;

    function initialize(view as ShopView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.select();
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
}

class BuyDelegate extends WatchUi.ConfirmationDelegate {
    private var _view as ShopView;

    function initialize(view as ShopView) {
        ConfirmationDelegate.initialize();
        _view = view;
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _view.buy();
        }
        return true;
    }
}
