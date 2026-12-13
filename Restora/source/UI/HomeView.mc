import Toybox.Lang;
import Toybox.WatchUi;

//! Home: today's pick, continue last session, sore spot, my routines,
//! fourteen modules, progress, history, settings.
//! Any session is reachable in <= 3 presses: module -> session -> START.
module HomeMenu {
    function build() as WatchUi.CustomMenu {
        var menu = MenuKit.newMenu("RESTORA", Tr.s(Rez.Strings.HomeSub), true);
        var pick = SmartPick.today();
        var pickDef = SessionLibrary.get(pick[0]);
        if (pickDef != null) {
            menu.addItem(new RowItem(:pick, Tr.s(Rez.Strings.TodaysPick), Tr.f(Rez.Strings.ContinueSub,
                [pickDef[SessionLibrary.F_NAME], pick[2]]), Icons.SPARK, null));
        }
        var lastId = HistoryRepository.lastSessionId();
        var last = SessionLibrary.get(lastId);
        if (last != null) {
            menu.addItem(new RowItem(:continue, Tr.s(Rez.Strings.Continue), Tr.f(Rez.Strings.ContinueSub,
                [last[SessionLibrary.F_NAME], RecordUtil.toMinutes(SessionLibrary.totalSeconds(last))]), Icons.PLAY, null));
        }
        menu.addItem(new RowItem(:sore, Tr.s(Rez.Strings.SoreSpot), Tr.s(Rez.Strings.SoreSpotSub), Icons.TARGET, null));
        var nRoutines = Routines.ready().size();
        menu.addItem(new RowItem(:routines, Tr.s(Rez.Strings.MyRoutines),
            (nRoutines == 0) ? Tr.s(Rez.Strings.RoutinesSub0) : Tr.f(Rez.Strings.RoutinesSubN, [nRoutines]), Icons.LIST, null));
        var nWorkouts = WorkoutStore.count();
        menu.addItem(new RowItem(:workouts, Tr.s(Rez.Strings.Workouts),
            (nWorkouts == 0) ? Tr.s(Rez.Strings.WorkoutsSub0) : Tr.f(Rez.Strings.WorkoutsSubN, [nWorkouts]), Icons.DUMBBELL, null));
        for (var c = 0; c < Models.CAT_COUNT; c++) {
            menu.addItem(new RowItem(c, Models.categoryName(c), Models.categorySubtitle(c), c, null));
        }
        var streak = ProgressStore.streak();
        menu.addItem(new RowItem(:progress, Tr.s(Rez.Strings.Progress),
            (streak > 0) ? Tr.f(Rez.Strings.ProgressSubN, [streak]) : Tr.s(Rez.Strings.ProgressSub0), Icons.TROPHY, null));
        menu.addItem(new RowItem(:history, Tr.s(Rez.Strings.History), Tr.s(Rez.Strings.HistorySub), Icons.HISTORY, null));
        menu.addItem(new RowItem(:settings, Tr.s(Rez.Strings.Settings), Tr.s(Rez.Strings.SettingsSub), Icons.SETTINGS, null));
        return menu;
    }
}

class HomeMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :continue) {
            var lastId = HistoryRepository.lastSessionId();
            if (SessionLibrary.get(lastId) != null) {
                SessionDetail.push(lastId);
            }
        } else if (id == :pick) {
            var pick = new SmartPickView();
            WatchUi.pushView(pick, new SmartPickDelegate(pick), WatchUi.SLIDE_LEFT);
        } else if (id == :sore) {
            var sore = new SoreSpotView();
            WatchUi.pushView(sore, new SoreSpotDelegate(sore), WatchUi.SLIDE_LEFT);
        } else if (id == :routines) {
            WatchUi.pushView(RoutineMenu.build(), new RoutineMenuDelegate(), WatchUi.SLIDE_LEFT);
        } else if (id == :workouts) {
            WorkoutMenus.pushList();
        } else if (id == :progress) {
            var pv = new ProgressView();
            WatchUi.pushView(pv, new ProgressDelegate(pv), WatchUi.SLIDE_LEFT);
        } else if (id == :history) {
            WatchUi.pushView(HistoryList.build(), new HistoryListDelegate(), WatchUi.SLIDE_LEFT);
        } else if (id == :settings) {
            WatchUi.pushView(SettingsMenu.build(), new SettingsMenuDelegate(), WatchUi.SLIDE_LEFT);
        } else if (id instanceof Number) {
            WatchUi.pushView(ModuleMenu.build(id), new ModuleMenuDelegate(), WatchUi.SLIDE_LEFT);
        }
    }
}
