import Toybox.Lang;
import Toybox.WatchUi;

//! Localised names (EN/ID), loaded from resources only when they are drawn.
module Names {
    const SOUVENIRS = [
        Rez.Strings.Souvenir0,
        Rez.Strings.Souvenir1,
        Rez.Strings.Souvenir2,
        Rez.Strings.Souvenir3,
        Rez.Strings.Souvenir4,
        Rez.Strings.Souvenir5,
        Rez.Strings.Souvenir6,
        Rez.Strings.Souvenir7,
        Rez.Strings.Souvenir8,
        Rez.Strings.Souvenir9,
        Rez.Strings.Souvenir10,
        Rez.Strings.Souvenir11,
        Rez.Strings.Souvenir12,
        Rez.Strings.Souvenir13,
        Rez.Strings.Souvenir14,
        Rez.Strings.Souvenir15,
        Rez.Strings.Souvenir16,
        Rez.Strings.Souvenir17,
        Rez.Strings.Souvenir18,
        Rez.Strings.Souvenir19,
        Rez.Strings.Souvenir20,
        Rez.Strings.Souvenir21,
        Rez.Strings.Souvenir22,
        Rez.Strings.Souvenir23,
    ] as Array<ResourceId>;

    const CREW = [
        Rez.Strings.Crew0,
        Rez.Strings.Crew1,
    ] as Array<ResourceId>;

    //! Indexed by HangarLogic group, then choice.
    const UPGRADES = [
        [Rez.Strings.Rocket0, Rez.Strings.Rocket1, Rez.Strings.Rocket2, Rez.Strings.Rocket3, Rez.Strings.Rocket4, Rez.Strings.Rocket5],
        [Rez.Strings.Flame0, Rez.Strings.Flame1, Rez.Strings.Flame2, Rez.Strings.Flame3, Rez.Strings.Flame4],
        [Rez.Strings.Helmet0, Rez.Strings.Helmet1, Rez.Strings.Helmet2, Rez.Strings.Helmet3],
    ] as Array<Array<ResourceId> >;

    function text(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function format(id as ResourceId, value as String or Number) as String {
        return Lang.format(text(id), [value]);
    }
}
