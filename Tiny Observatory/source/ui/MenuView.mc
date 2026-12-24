import Toybox.Lang;
import Toybox.WatchUi;

//! Door from the telescope to the Star Atlas, shop and settings.
class MenuView extends ListView {
    function initialize(game as Game) {
        ListView.initialize(game, Theme.str(Rez.Strings.Menu));
    }

    function rows() as Array<ListRow> {
        return [
            new ListRow(0, Theme.str(Rez.Strings.Atlas), _game.foundCount() + "/" + Atlas.TOTAL, true),
            new ListRow(1, Theme.str(Rez.Strings.Shop), Lang.format(Theme.str(Rez.Strings.Price), [_game.data.stardust]), true),
            new ListRow(2, Theme.str(Rez.Strings.Settings), Theme.str(Rez.Strings.Haptic), true)
        ] as Array<ListRow>;
    }

    function onRow(id as Number) as Void {
        if (id == 0) {
            var atlas = new AtlasView(_game);
            WatchUi.pushView(atlas, new AtlasDelegate(_game, atlas), WatchUi.SLIDE_LEFT);
            return;
        }
        var next = id == 1 ? new ShopView(_game) : new SettingsView(_game);
        WatchUi.pushView(next, new ListDelegate(next), WatchUi.SLIDE_LEFT);
    }
}
