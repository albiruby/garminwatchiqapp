import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Planet names and distance text, shared by the app and the glance.
(:glance)
module PlanetNames {
    function get(planetId as Number) as String {
        var ids = [
            Rez.Strings.Planet0, Rez.Strings.Planet1, Rez.Strings.Planet2, Rez.Strings.Planet3,
            Rez.Strings.Planet4, Rez.Strings.Planet5, Rez.Strings.Planet6, Rez.Strings.Planet7
        ] as Array<ResourceId>;
        return WatchUi.loadResource(ids[planetId]) as String;
    }

    //! "1.4 km", or miles when the watch is set to statute units.
    function distance(meters as Number) as String {
        return System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE
            ? tenths(meters, 1609) + " mi"
            : tenths(meters, 1000) + " km";
    }

    //! One decimal, rounded up so "0.0" only shows when nothing is left.
    function tenths(meters as Number, unitMeters as Number) as String {
        var t = (meters * 10 + unitMeters - 1) / unitMeters;
        return (t / 10) + "." + (t % 10);
    }

    //! "1.4 km to go" / "1.4 km lagi"
    function remaining(state as GameState) as String {
        var left = MissionLogic.remainingMeters(state);
        if (left == 0) {
            return WatchUi.loadResource(Rez.Strings.ReadyToLand) as String;
        }
        return Lang.format(WatchUi.loadResource(Rez.Strings.ToGo) as String, [distance(left)]);
    }
}
