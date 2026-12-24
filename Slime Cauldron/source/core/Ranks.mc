import Toybox.Lang;

//! BR-006
module Ranks {
    const GOALS = [50, 150, 300, 600, 1000, 3456];

    //! Indeks rank tertinggi yang tercapai, -1 bila belum ada.
    function reached(found as Number) as Number {
        var r = -1;
        for (var i = 0; i < GOALS.size(); i++) {
            if (found >= GOALS[i]) {
                r = i;
            }
        }
        return r;
    }
}
