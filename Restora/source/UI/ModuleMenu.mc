import Toybox.Lang;
import Toybox.WatchUi;

//! Session list for one module: name, then "5 steps · 10 min".
//! Breathe opens with its purpose groups (calm, sleep, focus, running,
//! work); Mind, Sleep, Morning, Recover and Desk Break open with the group
//! that fits them. A group row opens the group's own list.
module ModuleMenu {
    function build(cat as Number) as WatchUi.CustomMenu {
        var ids = SessionLibrary.idsFor(cat);
        var groups = [];
        if (cat == Models.CAT_BREATHE) {
            for (var g = 0; g < SessionLibrary.GROUP_COUNT; g++) {
                groups.add(g);
            }
        } else {
            var g = SessionLibrary.groupFor(cat);
            if (g != null) {
                groups.add(g);
            }
        }
        var total = ids.size();
        for (var i = 0; i < groups.size(); i++) {
            total += SessionLibrary.groupIds(groups[i]).size();
        }
        var menu = MenuKit.newMenu(Models.categoryName(cat), countLine(total), false);
        for (var i = 0; i < groups.size(); i++) {
            menu.addItem(new RowItem(groups[i], SessionLibrary.groupName(groups[i]),
                Tr.f(Rez.Strings.GroupSub, [SessionLibrary.groupIds(groups[i]).size()]), Icons.LUNGS, null));
        }
        addSessions(menu, ids);
        return menu;
    }

    //! One purpose group of breathing sessions.
    function buildGroup(g as Number) as WatchUi.CustomMenu {
        var ids = SessionLibrary.groupIds(g);
        var menu = MenuKit.newMenu(SessionLibrary.groupName(g), countLine(ids.size()), false);
        addSessions(menu, ids);
        return menu;
    }

    function countLine(n as Number) as String {
        return (n == 1) ? Tr.s(Rez.Strings.Sessions1) : Tr.f(Rez.Strings.SessionsN, [n]);
    }

    function addSessions(menu as WatchUi.CustomMenu, ids as Array) as Void {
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
    }
}

class ModuleMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id instanceof Number) {
            WatchUi.pushView(ModuleMenu.buildGroup(id), new ModuleMenuDelegate(), WatchUi.SLIDE_LEFT);
        } else {
            SessionDetail.push(id);
        }
    }
}
