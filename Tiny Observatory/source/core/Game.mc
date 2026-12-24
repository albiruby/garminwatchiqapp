import Toybox.Lang;

class SnapResult {
    var id as Number;
    var isNew as Boolean;
    var reward as Number;

    function initialize(objectId as Number, fresh as Boolean, stardust as Number) {
        id = objectId;
        isNew = fresh;
        reward = stardust;
    }
}

//! Game rules on top of the save. Every change that matters is stored right away (NFR-004).
class Game {
    var data as SaveData;

    function initialize(save as SaveData) {
        data = save;
    }

    function claimSteps(steps as Number or Null, dateKey as Number) as Number {
        var before = data.lastRecordedSteps;
        var beforeDate = data.lastStepDate;
        var gained = StepEconomy.claimSteps(data, steps, dateKey);
        if (before != data.lastRecordedSteps || beforeDate != data.lastStepDate) {
            StorageManager.save(data);
        }
        return gained;
    }

    //! New sky once per day.
    function refreshSky(dateKey as Number, clearNight as Boolean) as Void {
        if (data.skyDate != dateKey) {
            newSky(dateKey, clearNight);
            StorageManager.save(data);
        }
    }

    function moveSector(step as Number) as Void {
        data.currentSector = SkySectorEngine.wrap(data.currentSector + step);
    }

    function objectAt(sector as Number) as Number {
        return data.sectorObjectIds[SkySectorEngine.wrap(sector)];
    }

    function isFound(id as Number) as Boolean {
        return Atlas.contains(data.atlasBitmask, id);
    }

    function foundCount() as Number {
        return Atlas.count(data.atlasBitmask);
    }

    //! Steps to the sector the Star Radar points at, or null when it has nothing to show.
    function radarSteps() as Number or Null {
        if (data.radarCharges <= 0) {
            return null;
        }
        return SkySectorEngine.stepsToNew(data.sectorObjectIds, data.atlasBitmask, data.currentSector);
    }

    //! Photographs the object in the reticle. Null when the sector is empty.
    function snap(dateKey as Number, clearNight as Boolean) as SnapResult or Null {
        var id = objectAt(data.currentSector);
        if (id == 0) {
            return null;
        }
        var fresh = !isFound(id);
        var reward = 0;
        if (fresh) {
            Atlas.add(data.atlasBitmask, id);
            reward = StepEconomy.NEW_OBJECT_BONUS;
            if (data.radarCharges > 0) {
                data.radarCharges--; // one charge guides you to one discovery
            }
        } else {
            reward = StepEconomy.duplicateBonus(data, dateKey);
        }
        data.stardust += reward;
        data.lastObjectId = id;
        data.sectorObjectIds[data.currentSector] = 0;
        data.snapsInSky++;
        if (data.snapsInSky >= SkySectorEngine.SNAPS_PER_SKY) {
            newSky(dateKey, clearNight);
        }
        StorageManager.save(data);
        return new SnapResult(id, fresh, reward);
    }

    function buyLens(level as Number) as Boolean {
        var ok = StepEconomy.buyLens(data, level);
        if (ok) {
            StorageManager.save(data);
        }
        return ok;
    }

    function buyRadar() as Boolean {
        var ok = StepEconomy.buyRadar(data);
        if (ok) {
            StorageManager.save(data);
        }
        return ok;
    }

    //! Swaps to another owned lens; its own objects fill the sky.
    function useLens(level as Number, dateKey as Number, clearNight as Boolean) as Boolean {
        if (level < 1 || level > data.maxLensLevel || level == data.activeLensLevel) {
            return false;
        }
        data.activeLensLevel = level;
        newSky(dateKey, clearNight);
        StorageManager.save(data);
        return true;
    }

    function togglePin(id as Number) as Void {
        data.pinnedObjectId = data.pinnedObjectId == id ? 0 : id;
        StorageManager.save(data);
    }

    function toggleHaptic() as Void {
        data.hapticEnabled = !data.hapticEnabled;
        StorageManager.save(data);
    }

    //! True exactly once, when all 48 objects are in the atlas.
    function takeMasterMoment() as Boolean {
        if (data.masterSeen || foundCount() < Atlas.TOTAL) {
            return false;
        }
        data.masterSeen = true;
        StorageManager.save(data);
        return true;
    }

    function reset() as Void {
        StorageManager.reset();
        data = new SaveData();
    }

    function save() as Void {
        StorageManager.save(data);
    }

    private function newSky(dateKey as Number, clearNight as Boolean) as Void {
        data.skyCount++;
        data.skyDate = dateKey;
        data.snapsInSky = 0;
        var seed = SkySectorEngine.seedFor(dateKey, data.activeLensLevel, data.skyCount);
        data.sectorObjectIds = SkySectorEngine.generate(data.activeLensLevel, data.atlasBitmask, seed, clearNight);
    }
}
