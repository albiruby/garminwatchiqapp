import Toybox.Lang;
import Toybox.WatchUi;

//! My routines: the routines set up in the Garmin Connect app.
module RoutineMenu {
    function build() as WatchUi.CustomMenu {
        var menu = MenuKit.newMenu(Tr.s(Rez.Strings.MyRoutines), Tr.s(Rez.Strings.RoutinesCaps), false);
        var ready = Routines.ready();
        for (var i = 0; i < ready.size(); i++) {
            var id = Routines.PREFIX + ready[i].toString();
            var def = SessionLibrary.get(id);
            var steps = def[SessionLibrary.F_STEPS].size();
            menu.addItem(new RowItem(id, def[SessionLibrary.F_NAME],
                (steps == 1)
                    ? Tr.f(Rez.Strings.StepsMin1, [RecordUtil.toMinutes(SessionLibrary.totalSeconds(def))])
                    : Tr.f(Rez.Strings.StepsMinN, [steps, RecordUtil.toMinutes(SessionLibrary.totalSeconds(def))]),
                Icons.LIST, null));
        }
        if (ready.size() == 0) {
            menu.addItem(new RowItem(:howto, Tr.s(Rez.Strings.NoRoutines), Tr.s(Rez.Strings.NoRoutinesSub), RowItem.ICON_NONE, null));
        }
        return menu;
    }
}

class RoutineMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id instanceof String) {
            SessionDetail.push(id);
        }
    }
}
