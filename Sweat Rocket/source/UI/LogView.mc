import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-04: the souvenir album, one planet per page. Only that page's three sprites are
//! in memory. Locked souvenirs are silhouettes.
class LogView extends WatchUi.View {
    private var _state as GameState;
    private var _planetId as Number;
    private var _sprites as Array<Sprite> = [] as Array<Sprite>;

    function initialize(state as GameState) {
        View.initialize();
        _state = state;
        _planetId = 0;
        load();
    }

    private function load() as Void {
        _sprites = [] as Array<Sprite>;
        for (var i = 0; i < MissionLogic.SOUVENIRS_PER_PLANET; i++) {
            _sprites.add(new Sprite(SpriteData.SOUVENIRS[_planetId * MissionLogic.SOUVENIRS_PER_PLANET + i], SpriteData.SOUVENIR_W));
        }
    }

    function move(delta as Number) as Void {
        _planetId = (_planetId + delta + MissionLogic.PLANET_COUNT) % MissionLogic.PLANET_COUNT;
        load();
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc);
        Ui.text(dc, 195, 42, Ui.medium(), Ui.WHITE, PlanetNames.get(_planetId), Ui.CENTER);
        Ui.text(dc, 195, 72, Ui.small(), Ui.GOLD,
            Names.format(Rez.Strings.Souvenirs, MissionLogic.countBits(_state.souvenirsBitmask)), Ui.CENTER);
        for (var i = 0; i < _sprites.size(); i++) {
            var id = _planetId * MissionLogic.SOUVENIRS_PER_PLANET + i;
            var y = 98 + i * 66;
            if (MissionLogic.hasBit(_state.souvenirsBitmask, id)) {
                _sprites[i].draw(dc, 62, y, 5, Sprite.COLORS);
                Ui.text(dc, 140, y + 30, Ui.small(), Ui.WHITE, Names.text(Names.SOUVENIRS[id]), Ui.LEFT);
            } else {
                _sprites[i].drawSilhouette(dc, 62, y, 5, Ui.LOCKED);
                Ui.text(dc, 140, y + 30, Ui.small(), Ui.MUTED, Names.text(Rez.Strings.Unknown), Ui.LEFT);
            }
        }
        Ui.text(dc, 195, 318, Ui.small(), Ui.MUTED, (_planetId + 1) + "/" + MissionLogic.PLANET_COUNT, Ui.CENTER);
    }
}

class LogDelegate extends WatchUi.BehaviorDelegate {
    private var _view as LogView;

    function initialize(view as LogView) {
        BehaviorDelegate.initialize();
        _view = view;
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
