import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-03: the eight planets with their distance and X/3 souvenirs.
class MapView extends ListView {
    function initialize(state as GameState) {
        ListView.initialize(state);
        _selected = state.activePlanetId;
    }

    function count() as Number { return MissionLogic.PLANET_COUNT; }
    function heading() as String { return Names.text(Rez.Strings.Map); }
    function rowTitle(i as Number) as String { return PlanetNames.get(i); }

    function info() as String {
        return Names.format(Rez.Strings.Planets, MissionLogic.countBits(_state.visitedPlanetsBitmask));
    }

    function rowDetail(i as Number) as String {
        return PlanetNames.distance(MissionLogic.targetMeters(i)) + " - "
            + MissionLogic.souvenirCount(_state.souvenirsBitmask, i) + "/3";
    }

    function rowDetailColor(i as Number) as Number {
        return i == _state.activePlanetId ? Ui.ORANGE : Ui.MUTED;
    }

    function drawIcon(dc as Dc, i as Number, cx as Number, cy as Number) as Void {
        PlanetArt.draw(dc, i, cx, cy, 11, 2);
    }

    //! Progress towards the old target turns back into fuel, so switching is free.
    function pick(i as Number) as Void {
        MissionLogic.selectPlanet(_state, i);
        StorageManager.save(_state);
        Ui.click(_state);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
