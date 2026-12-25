import Toybox.Lang;

//! Ring of 12 sectors (0..330 degrees) and what floats in them (FR-001, BR-003).
module SkySectorEngine {
    const SECTORS = 12;
    const OBJECTS_PER_SKY = 6; // 3 snaps per sky, so at least 4 sectors are always filled
    const SNAPS_PER_SKY = 3;
    const NEW_WEIGHT = 3;

    function wrap(sector as Number) as Number {
        return ((sector % SECTORS) + SECTORS) % SECTORS;
    }

    //! Undiscovered objects weigh 3x. Rare ones weigh half, or full on a Clear Night.
    function weight(id as Number, found as Boolean, clearNight as Boolean) as Number {
        var w = Atlas.isRare(id) && !clearNight ? 1 : 2;
        return found ? w : w * NEW_WEIGHT;
    }

    //! Same day, lens and sky number always give the same seed.
    function seedFor(dateKey as Number, lens as Number, skyCount as Number) as Number {
        return (dateKey % 100000) * 97 + lens * 7919 + (skyCount % 10000) * 104729 + 1;
    }

    //! Park-Miller generator, written so it never leaves 32 bits.
    function nextRandom(seed as Number) as Number {
        var t = 16807 * (seed % 127773) - 2836 * (seed / 127773);
        return t > 0 ? t : t + 0x7FFFFFFF;
    }

    //! Picks distinct objects from the lens pool and scatters them over distinct sectors.
    function generate(lens as Number, mask as Array<Number>, seed as Number, clearNight as Boolean) as Array<Number> {
        var sky = new [SECTORS] as Array<Number>;
        var weights = new [Atlas.PER_LAYER] as Array<Number>;
        var free = new [SECTORS] as Array<Number>;
        var total = 0;
        var first = (lens - 1) * Atlas.PER_LAYER + 1;
        for (var i = 0; i < SECTORS; i++) {
            sky[i] = 0;
            free[i] = i;
            weights[i] = weight(first + i, Atlas.contains(mask, first + i), clearNight);
            total += weights[i];
        }
        var r = nextRandom(nextRandom(seed));
        for (var n = 0; n < OBJECTS_PER_SKY; n++) {
            r = nextRandom(r);
            var roll = (r / 7) % total;
            var pick = 0;
            while (roll >= weights[pick]) {
                roll -= weights[pick];
                pick++;
            }
            total -= weights[pick];
            weights[pick] = 0;

            r = nextRandom(r);
            var left = SECTORS - n;
            var slot = (r / 7) % left;
            sky[free[slot]] = first + pick;
            free[slot] = free[left - 1];
        }
        return sky;
    }

    //! Signed steps (-5..6) to the closest undiscovered object, or null when there is none.
    function stepsToNew(sky as Array<Number>, mask as Array<Number>, from as Number) as Number or Null {
        for (var d = 0; d <= SECTORS / 2; d++) {
            var right = sky[wrap(from + d)];
            if (right > 0 && !Atlas.contains(mask, right)) {
                return d;
            }
            var left = sky[wrap(from - d)];
            if (left > 0 && !Atlas.contains(mask, left)) {
                return -d;
            }
        }
        return null;
    }
}
