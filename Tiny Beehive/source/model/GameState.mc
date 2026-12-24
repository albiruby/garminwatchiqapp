import Toybox.Lang;

//! Everything the player owns. Mirrors the persisted fields DR-001..DR-005.
(:glance)
class GameState {
    static const CELL_COUNT = 6;
    static const HONEY_COUNT = 36;
    static const BEE_COUNT = 24;
    static const GARDEN_COUNT = 4;
    static const MAX_ACTIVE_BEES = 3;
    static const MAX_UPGRADE = 5;
    static const THEME_COUNT = 3;
    static const BITS_PER_INT = 30;

    var honeyDrops as Number = 0;
    //! Local day as yyyymmdd; 0 means "never synced".
    var lastStepDate as Number = 0;
    var lastRecordedSteps as Number = 0;
    var carrySteps as Number = 0;
    var activeGardenId as Number = 0;
    var nectarUpgradeLevel as Number = 0;
    //! Nectar waiting for a free cell, in cell-percent points (100 = one full cell).
    var storedNectar as Number = 0;
    var cellProgress as Array<Number> = [0, 0, 0, 0, 0, 0] as Array<Number>;
    var honeyBitmask as Array<Number> = [0, 0] as Array<Number>;
    var beeBitmask as Number = 1;
    var unlockedGardensBitmask as Number = 1;
    var activeBeeIds as Array<Number> = [0] as Array<Number>;
    var hapticEnabled as Boolean = true;
    var hiveTheme as Number = 0;
    var goldenSeen as Boolean = false;

    function initialize() {
    }

    function readyCells() as Number {
        var n = 0;
        for (var i = 0; i < CELL_COUNT; i++) {
            if (cellProgress[i] >= 100) {
                n++;
            }
        }
        return n;
    }

    function hasHoney(id as Number) as Boolean {
        return (honeyBitmask[id / BITS_PER_INT] & (1 << (id % BITS_PER_INT))) != 0;
    }

    function addHoney(id as Number) as Void {
        var slot = id / BITS_PER_INT;
        honeyBitmask[slot] = honeyBitmask[slot] | (1 << (id % BITS_PER_INT));
    }

    function honeyCount() as Number {
        return countRange(true, 0, HONEY_COUNT);
    }

    function hasBee(id as Number) as Boolean {
        return (beeBitmask & (1 << id)) != 0;
    }

    function addBee(id as Number) as Void {
        beeBitmask = beeBitmask | (1 << id);
    }

    function beeCount() as Number {
        return countRange(false, 0, BEE_COUNT);
    }

    function hasGarden(id as Number) as Boolean {
        return (unlockedGardensBitmask & (1 << id)) != 0;
    }

    //! Unlocked entries with from <= id < to.
    function countRange(honey as Boolean, from as Number, to as Number) as Number {
        var n = 0;
        for (var i = from; i < to; i++) {
            if (honey ? hasHoney(i) : hasBee(i)) {
                n++;
            }
        }
        return n;
    }

    function isComplete() as Boolean {
        return honeyCount() == HONEY_COUNT && beeCount() == BEE_COUNT;
    }
}
