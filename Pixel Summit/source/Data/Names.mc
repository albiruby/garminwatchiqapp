import Toybox.Lang;
import Toybox.WatchUi;

//! Localized names. Kept apart from the catalogs because the glance uses the
//! catalogs but has no room for these strings.
module Names {
    function peak(peakId as Number) as String {
        return WatchUi.loadResource([
            Rez.Strings.Peak00, Rez.Strings.Peak01, Rez.Strings.Peak02, Rez.Strings.Peak03,
            Rez.Strings.Peak04, Rez.Strings.Peak05, Rez.Strings.Peak06, Rez.Strings.Peak07,
            Rez.Strings.Peak08, Rez.Strings.Peak09, Rez.Strings.Peak10, Rez.Strings.Peak11
        ][peakId]) as String;
    }

    function gear(gearId as Number) as String {
        return WatchUi.loadResource([
            Rez.Strings.Gear00, Rez.Strings.Gear01, Rez.Strings.Gear02, Rez.Strings.Gear03,
            Rez.Strings.Gear04, Rez.Strings.Gear05, Rez.Strings.Gear06, Rez.Strings.Gear07,
            Rez.Strings.Gear08, Rez.Strings.Gear09, Rez.Strings.Gear10, Rez.Strings.Gear11,
            Rez.Strings.Gear12, Rez.Strings.Gear13, Rez.Strings.Gear14, Rez.Strings.Gear15,
            Rez.Strings.Gear16, Rez.Strings.Gear17, Rez.Strings.Gear18, Rez.Strings.Gear19,
            Rez.Strings.Gear20, Rez.Strings.Gear21, Rez.Strings.Gear22, Rez.Strings.Gear23
        ][gearId]) as String;
    }

    function slot(slotId as Number) as String {
        return WatchUi.loadResource(
            [Rez.Strings.Jackets, Rez.Strings.Hats, Rez.Strings.Poles][slotId]) as String;
    }

    function animal(animalId as Number) as String {
        return WatchUi.loadResource([
            Rez.Strings.Animal00, Rez.Strings.Animal01,
            Rez.Strings.Animal02, Rez.Strings.Animal03
        ][animalId]) as String;
    }
}
