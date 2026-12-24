import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-05: crew, rocket skins, flames, helmets, haptics and reset in one list.
class HangarView extends ListView {
    private const FIRST_UPGRADE = 1;

    private var _haptics as Number;
    private var _reset as Number;

    function initialize(state as GameState) {
        ListView.initialize(state);
        var upgrades = 0;
        for (var g = 0; g < Names.UPGRADES.size(); g++) {
            upgrades += Names.UPGRADES[g].size();
        }
        _haptics = FIRST_UPGRADE + upgrades;
        _reset = _haptics + 1;
    }

    function count() as Number { return _reset + 1; }
    function heading() as String { return Names.text(Rez.Strings.Hangar); }
    function info() as String { return Names.format(Rez.Strings.Coins, _state.starCoins); }

    //! [group, choice] of an upgrade row
    private function upgradeAt(i as Number) as Array<Number> {
        var choice = i - FIRST_UPGRADE;
        var group = 0;
        while (choice >= Names.UPGRADES[group].size()) {
            choice -= Names.UPGRADES[group].size();
            group++;
        }
        return [group, choice] as Array<Number>;
    }

    function rowTitle(i as Number) as String {
        if (i == 0) {
            return Names.text(Names.CREW[_state.activeCrewId]);
        } else if (i == _haptics) {
            return Names.text(Rez.Strings.Haptic);
        } else if (i == _reset) {
            return Names.text(Rez.Strings.Reset);
        }
        var u = upgradeAt(i);
        return Names.text(Names.UPGRADES[u[0]][u[1]]);
    }

    function rowDetail(i as Number) as String {
        if (i == 0) {
            return Names.text(Rez.Strings.CrewSub);
        } else if (i == _haptics) {
            return Names.text(_state.hapticEnabled ? Rez.Strings.On : Rez.Strings.Off);
        } else if (i == _reset) {
            return Names.text(Rez.Strings.ResetSub);
        }
        var u = upgradeAt(i);
        if (HangarLogic.activeChoice(_state, u[0]) == u[1]) {
            return Names.text(Rez.Strings.Active);
        } else if (HangarLogic.isOwned(_state, u[0], u[1])) {
            return Names.text(Rez.Strings.Owned);
        }
        var cost = HangarLogic.price(u[0], u[1]);
        if (i == _selected && cost > _state.starCoins) {
            return Names.format(Rez.Strings.NeedCoins, cost - _state.starCoins);
        }
        return Names.format(Rez.Strings.Coins, cost);
    }

    function rowDetailColor(i as Number) as Number {
        if (i == 0 || i >= _haptics) {
            return Ui.MUTED;
        }
        var u = upgradeAt(i);
        if (HangarLogic.activeChoice(_state, u[0]) == u[1]) {
            return Ui.GREEN;
        }
        return HangarLogic.isOwned(_state, u[0], u[1]) || HangarLogic.price(u[0], u[1]) > _state.starCoins
            ? Ui.MUTED : Ui.GOLD;
    }

    function drawIcon(dc as Dc, i as Number, cx as Number, cy as Number) as Void {
        if (i == 0) {
            new Sprite(SpriteData.CREW[_state.activeCrewId], SpriteData.CREW_W).draw(dc, cx - 20, cy - 20, 5, Sprite.COLORS);
            return;
        }
        if (i >= _haptics) {
            dc.setColor(i == _reset ? 0xE5383B : (_state.hapticEnabled ? Ui.GREEN : Ui.LOCKED), Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx - 12, cy - 12, 24, 24);
            return;
        }
        // the player's rocket wearing this upgrade
        var u = upgradeAt(i);
        if (u[0] == HangarLogic.GROUP_FLAME) {
            RocketArt.drawFlame(dc, cx, cy - 22, 4, 11, 0, RocketArt.flameColors(u[1]));
            return;
        }
        var preview = new GameState();
        preview.activeCrewId = _state.activeCrewId;
        preview.activeRocketSkinId = u[0] == HangarLogic.GROUP_ROCKET ? u[1] : _state.activeRocketSkinId;
        preview.activeHelmetId = u[0] == HangarLogic.GROUP_HELMET ? u[1] : _state.activeHelmetId;
        new RocketArt(preview).draw(dc, cx, cy - 28, 2, 0, 0);
    }

    function pick(i as Number) as Void {
        if (i == _reset) {
            WatchUi.pushView(new WatchUi.Confirmation(Names.text(Rez.Strings.ResetConfirm)),
                new ResetDelegate(_state), WatchUi.SLIDE_UP);
            return;
        }
        if (i == 0) {
            _state.activeCrewId = (_state.activeCrewId + 1) % Names.CREW.size();
        } else if (i == _haptics) {
            _state.hapticEnabled = !_state.hapticEnabled;
        } else {
            var u = upgradeAt(i);
            if (!HangarLogic.select(_state, u[0], u[1])) {
                return;
            }
        }
        StorageManager.save(_state);
        Ui.click(_state);
    }
}

class ResetDelegate extends WatchUi.ConfirmationDelegate {
    private var _state as GameState;

    function initialize(state as GameState) {
        ConfirmationDelegate.initialize();
        _state = state;
    }

    function onResponse(response as Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            StorageManager.reset(_state);
        }
        return true;
    }
}
