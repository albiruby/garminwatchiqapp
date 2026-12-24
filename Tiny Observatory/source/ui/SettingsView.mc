import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-05: haptic toggle and save reset.
class SettingsView extends ListView {
    function initialize(game as Game) {
        ListView.initialize(game, Theme.str(Rez.Strings.Settings));
    }

    function rows() as Array<ListRow> {
        return [
            new ListRow(0, Theme.str(Rez.Strings.Haptic), Theme.str(_game.data.hapticEnabled ? Rez.Strings.On : Rez.Strings.Off), true),
            new ListRow(1, Theme.str(Rez.Strings.Reset), Theme.str(Rez.Strings.ResetSub), true)
        ] as Array<ListRow>;
    }

    function onRow(id as Number) as Void {
        if (id == 0) {
            _game.toggleHaptic();
            Haptics.pulse(_game.data.hapticEnabled, 50, 80);
            refresh();
            return;
        }
        var ask = new ResetView(_game, 1);
        WatchUi.pushView(ask, new ListDelegate(ask), WatchUi.SLIDE_LEFT);
    }
}

//! Two-stage confirmation. "Cancel" is always the highlighted choice.
class ResetView extends ListView {
    private var _stage as Number;

    function initialize(game as Game, stage as Number) {
        ListView.initialize(game, Theme.str(stage == 1 ? Rez.Strings.Reset1 : Rez.Strings.Reset2));
        _stage = stage;
    }

    function rows() as Array<ListRow> {
        var erase = _stage == 1
            ? new ListRow(1, Theme.str(Rez.Strings.Erase), Theme.str(Rez.Strings.EraseSub), true)
            : new ListRow(1, Theme.str(Rez.Strings.EraseAll), Theme.str(Rez.Strings.EraseAllSub), true);
        return [new ListRow(0, Theme.str(Rez.Strings.Cancel), Theme.str(Rez.Strings.CancelSub), true), erase] as Array<ListRow>;
    }

    function onRow(id as Number) as Void {
        if (id == 1 && _stage == 1) {
            var again = new ResetView(_game, 2);
            WatchUi.switchToView(again, new ListDelegate(again), WatchUi.SLIDE_LEFT);
            return;
        }
        if (id == 1) {
            _game.reset();
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
