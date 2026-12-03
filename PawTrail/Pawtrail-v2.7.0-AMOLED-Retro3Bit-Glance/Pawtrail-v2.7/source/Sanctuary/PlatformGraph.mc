import Toybox.Lang;

// Realistic 6-Platform Sanctuary Layout & Adjacency Graph
// Scaled cleanly from 390x390 reference to any round AMOLED watch (360..454 px), snapped to 3px pixel grid.
module PlatformGraph {
    const P_FLOOR = 0;        // Floor & Oval Rug
    const P_LOW_STEP = 1;     // Low Step Shelf (left below window)
    const P_WINDOW = 2;       // Centered 4-pane Window Sill
    const P_LEFT_SHELF = 3;   // Left Wall Shelf
    const P_TREE_LOW = 4;     // Right Mid Shelf / Cat Tree Lower
    const P_TREE_TOP = 5;     // Cat Tree Upper Perch

    const COUNT = 6;

    // Reference coordinates on 390x390 AMOLED canvas: [xMin, xMax, yFoot]
    const REF_PLATFORMS = [
        [72,  318, 267], // P0 Floor & Oval Rug (safe above bottom dock)
        [105, 156, 222], // P1 Low Step Shelf (realistic stepping stone to window)
        [114, 240, 192], // P2 Window Sill (sunbeam nap spot)
        [24,  96,  162], // P3 Left Wall Shelf (clean separation from window)
        [255, 345, 195], // P4a Right Mid Shelf / Cat Tree Lower
        [285, 348, 135]  // P4b Cat Tree Upper Perch
    ];

    // Adjacency graph so cats hop step-by-step instead of teleporting across the room
    const ADJ = [
        [P_LOW_STEP, P_TREE_LOW],                 // From Floor -> Low Step or Cat Tree Lower
        [P_FLOOR, P_WINDOW, P_LEFT_SHELF],        // From Low Step -> Floor, Window, Left Shelf
        [P_LOW_STEP, P_LEFT_SHELF, P_TREE_LOW, P_FLOOR], // From Window -> Low Step, Left, Tree Low, or hop down to Floor
        [P_LOW_STEP, P_WINDOW],                   // From Left Shelf -> Low Step or Window
        [P_FLOOR, P_WINDOW, P_TREE_TOP],          // From Tree Lower -> Floor, Window, Tree Top
        [P_TREE_LOW]                              // From Tree Top -> Tree Lower
    ];

    function snap3(v as Number) as Number {
        return (v / 3) * 3;
    }

    function sx(refX as Number, w as Number) as Number {
        return snap3((refX * w) / 390);
    }

    function sy(refY as Number, h as Number) as Number {
        return snap3((refY * h) / 390);
    }

    function getBounds(platId as Number, w as Number, h as Number) as Array {
        var idx = platId;
        if (idx < 0 || idx >= COUNT) { idx = 0; }
        var ref = REF_PLATFORMS[idx] as Array;
        return [
            sx(ref[0] as Number, w),
            sx(ref[1] as Number, w),
            sy(ref[2] as Number, h)
        ];
    }

    function getNeighbors(platId as Number) as Array {
        var idx = platId;
        if (idx < 0 || idx >= COUNT) { idx = 0; }
        return ADJ[idx] as Array;
    }

    function getNextStepToward(fromPlat as Number, targetPlat as Number) as Number {
        if (fromPlat == targetPlat) { return targetPlat; }
        // Direct neighbor check
        var nbrs = getNeighbors(fromPlat);
        for (var i = 0; i < nbrs.size(); i++) {
            if ((nbrs[i] as Number) == targetPlat) {
                return targetPlat;
            }
        }
        // Step down toward floor cleanly
        if (targetPlat == P_FLOOR) {
            if (fromPlat == P_TREE_TOP) { return P_TREE_LOW; }
            if (fromPlat == P_LEFT_SHELF) { return P_LOW_STEP; }
            if (fromPlat == P_WINDOW) { return P_FLOOR; }
            return P_FLOOR;
        }
        return nbrs[0] as Number;
    }
}
