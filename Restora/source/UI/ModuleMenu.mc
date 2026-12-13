import Toybox.Lang;
import Toybox.WatchUi;

//! Session list for one module: name, then "5 steps · 10 min".
module ModuleMenu {
    function build(cat as Number) as WatchUi.CustomMenu {
        var ids = SessionLibrary.idsFor(cat);
        var menu = MenuKit.newMenu(Models.categoryName(cat), (ids.size() == 1) ? Tr.s(Rez.Strings.Sessions1) : Tr.f(Rez.Strings.SessionsN, [ids.size()]), false);
        for (var i = 0; i < ids.size(); i++) {
            var def = SessionLibrary.get(ids[i]);
            if (def != null) {
                var steps = def[SessionLibrary.F_STEPS].size();
                menu.addItem(new RowItem(ids[i], def[SessionLibrary.F_NAME],
                    (steps == 1)
                        ? Tr.f(Rez.Strings.StepsMin1, [RecordUtil.toMinutes(SessionLibrary.totalSeconds(def))])
                        : Tr.f(Rez.Strings.StepsMinN, [steps, RecordUtil.toMinutes(SessionLibrary.totalSeconds(def))]),
                    RowItem.ICON_NONE, null));
            }
        }
        return menu;
    }
}

class ModuleMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        SessionDetail.push(item.getId());
    }
}
