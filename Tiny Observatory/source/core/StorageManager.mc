import Toybox.Application;
import Toybox.Lang;

//! The save is one dictionary, so every write is all or nothing.
(:glance)
module StorageManager {
    const KEY = "save";

    (:typecheck(disableGlanceCheck))
    function load() as SaveData {
        var raw = Application.Storage.getValue(KEY);
        return raw instanceof Dictionary ? SaveData.fromDictionary(raw as SaveDictionary) : new SaveData();
    }

    (:typecheck(disableGlanceCheck))
    function save(data as SaveData) as Void {
        Application.Storage.setValue(KEY, data.toDictionary());
    }

    function reset() as Void {
        Application.Storage.deleteValue(KEY);
    }

    //! Small read for the Glance: [objects found, object to show or 0].
    function glanceSummary() as [Number, Number] {
        var raw = Application.Storage.getValue(KEY);
        if (!(raw instanceof Dictionary)) {
            return [0, 0];
        }
        var mask = raw["atlasBitmask"];
        var found = mask instanceof Array && mask.size() == 2 ? Atlas.count(mask as Array<Number>) : 0;
        var show = raw["pinnedObjectId"];
        if (!(show instanceof Number) || show < 1) {
            show = raw["lastObjectId"];
        }
        return [found, show instanceof Number && show >= 1 && show <= Atlas.TOTAL ? show : 0];
    }
}
