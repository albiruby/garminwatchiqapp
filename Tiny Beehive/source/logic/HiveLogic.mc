import Toybox.Lang;
import Toybox.Math;

//! Harvest, hatch, shop and collection rules (BR-002..BR-004). No drawing, no storage.
module HiveLogic {
    const HONEY_PER_GARDEN = 9;
    const BEES_PER_GARDEN = 6;
    const NEW_WEIGHT = 3;
    const DROPS_PER_CELL = 10;
    const DROPS_NEW_HONEY = 20;

    const GARDEN_COST = [0, 150, 300, 500] as Array<Number>;
    const EGG_COST = [40, 60, 80, 100] as Array<Number>;
    const UPGRADE_COST = [50, 100, 150, 200, 250] as Array<Number>;

    class HarvestResult {
        var cells as Number = 0;
        var drops as Number = 0;
        var newHoney as Array<Number> = [] as Array<Number>;

        function initialize() {
        }
    }

    function random(limit as Number) as Number {
        return Math.rand() % limit;
    }

    //! Sum of roll weights in a garden: undiscovered honey counts 3, known honey 1 (BR-003).
    function honeyWeight(s as GameState, garden as Number) as Number {
        var first = garden * HONEY_PER_GARDEN;
        var known = s.countRange(true, first, first + HONEY_PER_GARDEN);
        return (HONEY_PER_GARDEN - known) * NEW_WEIGHT + known;
    }

    //! Maps roll (0 <= roll < honeyWeight) to a honey id of the garden.
    function pickHoney(s as GameState, garden as Number, roll as Number) as Number {
        var id = garden * HONEY_PER_GARDEN;
        for (var i = 0; i < HONEY_PER_GARDEN - 1; i++) {
            roll -= s.hasHoney(id) ? 1 : NEW_WEIGHT;
            if (roll < 0) {
                return id;
            }
            id++;
        }
        return id;
    }

    //! Empties every full cell, one honey roll per cell, then refills from stored Nectar.
    function harvest(s as GameState) as HarvestResult {
        var result = new HarvestResult();
        for (var i = 0; i < GameState.CELL_COUNT; i++) {
            if (s.cellProgress[i] < 100) {
                continue;
            }
            s.cellProgress[i] = 0;
            result.cells++;
            var id = pickHoney(s, s.activeGardenId, random(honeyWeight(s, s.activeGardenId)));
            if (s.hasHoney(id)) {
                result.drops += DROPS_PER_CELL;
            } else {
                s.addHoney(id);
                result.newHoney.add(id);
                result.drops += DROPS_NEW_HONEY;
            }
        }
        s.honeyDrops += result.drops;
        StepEconomy.pour(s);
        return result;
    }

    function eggCost(garden as Number) as Number {
        return EGG_COST[garden];
    }

    function beesLeft(s as GameState, garden as Number) as Number {
        var first = garden * BEES_PER_GARDEN;
        return BEES_PER_GARDEN - s.countRange(false, first, first + BEES_PER_GARDEN);
    }

    //! Hatches a random bee that is still missing in the active garden.
    //! Returns its id, or -1 when nothing is left or the drops do not suffice.
    function hatch(s as GameState) as Number {
        var garden = s.activeGardenId;
        var left = beesLeft(s, garden);
        if (left == 0 || !pay(s, eggCost(garden))) {
            return -1;
        }
        var skip = random(left);
        var id = garden * BEES_PER_GARDEN;
        while (s.hasBee(id) || skip > 0) {
            if (!s.hasBee(id)) {
                skip--;
            }
            id++;
        }
        s.addBee(id);
        if (s.activeBeeIds.size() < GameState.MAX_ACTIVE_BEES) {
            s.activeBeeIds.add(id);
        }
        return id;
    }

    //! Cost of the next level, or -1 at the maximum.
    function upgradeCost(s as GameState) as Number {
        return s.nectarUpgradeLevel >= GameState.MAX_UPGRADE ? -1 : UPGRADE_COST[s.nectarUpgradeLevel];
    }

    function upgrade(s as GameState) as Boolean {
        var cost = upgradeCost(s);
        if (cost < 0 || !pay(s, cost)) {
            return false;
        }
        s.nectarUpgradeLevel++;
        return true;
    }

    //! Moves to a garden, buying it first when it is still locked.
    function enterGarden(s as GameState, garden as Number) as Boolean {
        if (!s.hasGarden(garden)) {
            if (!pay(s, GARDEN_COST[garden])) {
                return false;
            }
            s.unlockedGardensBitmask = s.unlockedGardensBitmask | (1 << garden);
        }
        s.activeGardenId = garden;
        return true;
    }

    //! Toggles a bee around the hive. A fourth bee replaces the one chosen longest ago;
    //! the last flying bee always stays.
    function toggleBee(s as GameState, id as Number) as Boolean {
        if (!s.hasBee(id)) {
            return false;
        }
        if (s.activeBeeIds.indexOf(id) >= 0) {
            if (s.activeBeeIds.size() == 1) {
                return false;
            }
            s.activeBeeIds.remove(id);
            return true;
        }
        if (s.activeBeeIds.size() >= GameState.MAX_ACTIVE_BEES) {
            s.activeBeeIds = s.activeBeeIds.slice(1, null);
        }
        s.activeBeeIds.add(id);
        return true;
    }

    function pay(s as GameState, cost as Number) as Boolean {
        if (s.honeyDrops < cost) {
            return false;
        }
        s.honeyDrops -= cost;
        return true;
    }
}
