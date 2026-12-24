import Toybox.Lang;

//! The 12 virtual peaks, in climbing order. The index is the peak id.
//! Ids are stored in the save file: never reorder them.
(:glance)
module PeakCatalog {
    const COUNT = 12;

    const TARGET_METERS as Array<Number> = [
        500, 1250, 2000, 2800, 3550, 4300,
        5050, 5800, 6600, 7350, 8100, 8848
    ];

    function targetMeters(peakId as Number) as Number {
        return TARGET_METERS[peakId];
    }
}
