import Toybox.Lang;

// The 24 cars and 6 tracks. An item's id is its index here and its bit in the
// ownership bitmask, so entries must never be reordered once released.
(:glance)
module Catalog {
    const CAR_COUNT = 24;
    const TRACK_COUNT = 6;

    const CAR_PRICES = [
        0, 60, 60, 60, 60, 60, 60, 60,
        60, 120, 120, 120, 120, 120, 120, 120,
        120, 200, 200, 200, 200, 200, 200, 200
    ] as Array<Number>;

    const TRACK_PRICES = [0, 100, 150, 150, 200, 250] as Array<Number>;

    function isCarId(id as Number) as Boolean {
        return id >= 0 && id < CAR_COUNT;
    }

    function isTrackId(id as Number) as Boolean {
        return id >= 0 && id < TRACK_COUNT;
    }
}
