import Toybox.Lang;
import Toybox.WatchUi;

module Menus {
    const ROW_HEIGHT = 88;

    // Row ids next to the gear slots 0-2
    enum {
        ROW_FLAGS = 10,
        ROW_CLIMBER = 11,
        ROW_HAPTIC = 12,
        ROW_RESET = 13
    }

    function openPeaks() as Void {
        WatchUi.pushView(new PeakMenu(), new PeakMenuDelegate(), WatchUi.SLIDE_LEFT);
    }

    function openLog() as Void {
        WatchUi.pushView(new LogMenu(), new LogMenuDelegate(), WatchUi.SLIDE_LEFT);
    }

    function openShop() as Void {
        WatchUi.pushView(new ShopMenu(), new ShopMenuDelegate(), WatchUi.SLIDE_LEFT);
    }

    function flagCount(state as ClimbState) as Number {
        var count = 0;
        for (var id = 0; id < PeakCatalog.COUNT; id++) {
            if (SummitLogic.isSummited(state, id)) {
                count++;
            }
        }
        return count;
    }
}
