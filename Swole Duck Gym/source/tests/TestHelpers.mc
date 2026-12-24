import Toybox.Activity;
import Toybox.Lang;

//! Waktu tetap agar test tidak bergantung pada jam: 2026-12-24 12:00 UTC (19:00 WIB).
(:test)
module TestHelpers {
    const NOW = 1798113600;
    const WIB = 25200;
    const HOUR = 3600;
    const DAY = 86400;

    //! Store kosong yang sudah pernah sync 6 hari lalu.
    function syncedStore() as StorageManager {
        var store = new StorageManager();
        store.lastWorkoutEpoch = NOW - 6 * DAY;
        return store;
    }

    function workout(hoursAgo as Number, minutes as Number, sport as Number?) as WorkoutRecord {
        return new WorkoutRecord(NOW - hoursAgo * HOUR, minutes * 60, sport);
    }

    function applyAt(store as StorageManager, records as Array<WorkoutRecord>, steps as Number?, now as Number) as SyncResult {
        return WorkoutSyncEngine.apply(store, records, steps, now, WIB);
    }
}
