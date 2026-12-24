import Toybox.Lang;

// Localised names, indexed by catalog id
module ItemNames {
    function car(id as Number) as ResourceId {
        var names = [
            Rez.Strings.Car00, Rez.Strings.Car01, Rez.Strings.Car02, Rez.Strings.Car03,
            Rez.Strings.Car04, Rez.Strings.Car05, Rez.Strings.Car06, Rez.Strings.Car07,
            Rez.Strings.Car08, Rez.Strings.Car09, Rez.Strings.Car10, Rez.Strings.Car11,
            Rez.Strings.Car12, Rez.Strings.Car13, Rez.Strings.Car14, Rez.Strings.Car15,
            Rez.Strings.Car16, Rez.Strings.Car17, Rez.Strings.Car18, Rez.Strings.Car19,
            Rez.Strings.Car20, Rez.Strings.Car21, Rez.Strings.Car22, Rez.Strings.Car23
        ] as Array<ResourceId>;
        return names[id];
    }

    function track(id as Number) as ResourceId {
        var names = [
            Rez.Strings.Track0, Rez.Strings.Track1, Rez.Strings.Track2,
            Rez.Strings.Track3, Rez.Strings.Track4, Rez.Strings.Track5
        ] as Array<ResourceId>;
        return names[id];
    }
}
