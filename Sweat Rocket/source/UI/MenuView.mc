import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class MenuView extends ListView {
    function initialize(state as GameState) {
        ListView.initialize(state);
    }

    function count() as Number { return 3; }
    function heading() as String { return Names.text(Rez.Strings.Menu); }
    function info() as String { return Names.format(Rez.Strings.Coins, _state.starCoins); }

    function rowTitle(i as Number) as String {
        var ids = [Rez.Strings.Map, Rez.Strings.Log, Rez.Strings.Hangar] as Array<ResourceId>;
        return Names.text(ids[i]);
    }

    function rowDetail(i as Number) as String {
        var ids = [Rez.Strings.MapSub, Rez.Strings.LogSub, Rez.Strings.HangarSub] as Array<ResourceId>;
        return Names.text(ids[i]);
    }

    function drawIcon(dc as Dc, i as Number, cx as Number, cy as Number) as Void {
        if (i == 0) {
            PlanetArt.draw(dc, 4, cx, cy, 10, 2);
        } else if (i == 1) {
            new Sprite(SpriteData.SOUVENIRS[0], SpriteData.SOUVENIR_W).draw(dc, cx - 18, cy - 18, 3, Sprite.COLORS);
        } else {
            new RocketArt(_state).draw(dc, cx, cy - 28, 2, 0, 0);
        }
    }

    function pick(i as Number) as Void {
        if (i == 1) {
            var log = new LogView(_state);
            WatchUi.pushView(log, new LogDelegate(log), WatchUi.SLIDE_LEFT);
            return;
        }
        var list = i == 0 ? new MapView(_state) : new HangarView(_state);
        WatchUi.pushView(list, new ListDelegate(list), WatchUi.SLIDE_LEFT);
    }
}
