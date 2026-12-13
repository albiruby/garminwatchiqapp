import Toybox.Lang;
import Toybox.WatchUi;

//! Custom-workout builder, all on the watch:
//!   Workouts list -> one workout (Start, its moves, Add move, Rename, Delete)
//!   Add move -> category (51) -> exercises (30 a page) -> added with 3 x 10, rest 60 s
//!   a move -> sets, reps or time, rest, move up/down, remove
//! Each menu is refilled in place after a change, so BACK always returns to
//! an up-to-date list.
module WorkoutMenus {

    const PAGE = 30;

    //! Remove every item of a menu built with n items.
    function clear(menu as WatchUi.CustomMenu, n as Number) as Void {
        for (var i = n - 1; i >= 0; i--) {
            menu.deleteItem(i);
        }
    }

    function toast(s as String) as Void {
        if (WatchUi has :showToast) {
            WatchUi.showToast(s, null);
        }
    }

    function secs(v as Number) as String {
        return Tr.f(Rez.Strings.Secs, [v]);
    }

    //! "3 x 10 · rest 60 s" / "3 x 30 s · rest 60 s"
    function stepSub(s as Array) as String {
        if (s[WorkoutStore.S_MODE] == WorkoutStore.MODE_TIME) {
            return Tr.f(Rez.Strings.StepSubTime, [s[WorkoutStore.S_SETS], s[WorkoutStore.S_SECS], s[WorkoutStore.S_REST]]);
        }
        return Tr.f(Rez.Strings.StepSubReps, [s[WorkoutStore.S_SETS], s[WorkoutStore.S_REPS], s[WorkoutStore.S_REST]]);
    }

    function animSub(e as Array) as String {
        var k = WorkoutCatalog.animKind(e);
        return Tr.s((k == WorkoutCatalog.ANIM_OWN) ? Rez.Strings.Animated
            : ((k == WorkoutCatalog.ANIM_SIMILAR) ? Rez.Strings.Similar : Rez.Strings.BasicFigure));
    }

    // ---- list ---------------------------------------------------------------
    function pushList() as Void {
        var menu = MenuKit.newMenu(Tr.s(Rez.Strings.Workouts), Tr.s(Rez.Strings.WorkoutsCaps), false);
        var d = new WorkoutListDelegate(menu);
        d.fill();
        WatchUi.pushView(menu, d, WatchUi.SLIDE_LEFT);
    }

    // ---- one workout --------------------------------------------------------
    function pushEdit(wi as Number, list) as Void {
        var menu = MenuKit.newMenu(WorkoutStore.displayName(wi), Tr.s(Rez.Strings.WorkoutsCaps), false);
        var d = new WorkoutEditDelegate(menu, wi, list);
        d.fill();
        WatchUi.pushView(menu, d, WatchUi.SLIDE_LEFT);
    }

    // ---- add a move ---------------------------------------------------------
    function pushCategories(editor) as Void {
        var menu = MenuKit.newMenu(Tr.s(Rez.Strings.AddMove), Tr.s(Rez.Strings.CategoryCaps), false);
        for (var c = 0; c < WorkoutData.CAT_COUNT; c++) {
            var n = WorkoutData.CAT_SIZE[c];
            var a = WorkoutData.CAT_ANIMATED[c];
            menu.addItem(new RowItem(c, Tr.s(WorkoutData.catName(c)),
                (a > 0) ? Tr.f(Rez.Strings.CatMoves, [n, a]) : Tr.f(Rez.Strings.CatMovesN, [n]), RowItem.ICON_NONE, null));
        }
        WatchUi.pushView(menu, new WorkoutCategoryDelegate(editor), WatchUi.SLIDE_LEFT);
    }

    //! One page of a category's exercises. replace = switch (paging) instead of push.
    function showExercises(editor, cat as Number, page as Number, replace as Boolean) as Void {
        var list = WorkoutCatalog.category(cat);
        var from = page * PAGE;
        var to = from + PAGE;
        if (to > list.size()) {
            to = list.size();
        }
        var menu = MenuKit.newMenu(Tr.s(WorkoutData.catName(cat)),
            Tr.f(Rez.Strings.PageSub, [from + 1, to, list.size()]), false);
        if (page > 0) {
            menu.addItem(new RowItem(:prev, Tr.s(Rez.Strings.PagePrev), null, Icons.UP, null));
        }
        for (var i = from; i < to; i++) {
            menu.addItem(new WrapRowItem(i, list[i][WorkoutCatalog.E_NAME], animSub(list[i])));
        }
        if (to < list.size()) {
            menu.addItem(new RowItem(:more, Tr.s(Rez.Strings.PageMore), null, Icons.DOWN, null));
        }
        var d = new WorkoutExerciseDelegate(editor, cat, page);
        if (replace) {
            WatchUi.switchToView(menu, d, WatchUi.SLIDE_IMMEDIATE);
        } else {
            WatchUi.pushView(menu, d, WatchUi.SLIDE_LEFT);
        }
    }

    // ---- one move -----------------------------------------------------------
    function pushStep(editor, si as Number) as Void {
        var w = WorkoutStore.get(editor.wi);
        var s = WorkoutStore.steps(w)[si];
        var menu = MenuKit.newMenu(WorkoutCatalog.shortName(s[WorkoutStore.S_CAT], s[WorkoutStore.S_IDX]),
            Tr.s(WorkoutData.catName(s[WorkoutStore.S_CAT])).toUpper(), false);
        var d = new WorkoutStepDelegate(menu, editor, si);
        d.fill();
        WatchUi.pushView(menu, d, WatchUi.SLIDE_LEFT);
    }

    //! Pick one value from choices; target.setField(field, value) runs, then the menu closes.
    function pushValues(title as String, choices as Array, current as Number, asSecs as Boolean, target, field as Number) as Void {
        var menu = MenuKit.newMenu(title, null, false);
        for (var i = 0; i < choices.size(); i++) {
            var v = choices[i];
            var row = new RowItem(v, asSecs ? secs(v) : v.toString(), null, RowItem.ICON_NONE,
                (v == current) ? "·" : null);
            row.valueOn = true;          // the current value carries a green dot
            menu.addItem(row);
        }
        menu.setFocus(WorkoutStore.choiceIndex(choices, current));
        WatchUi.pushView(menu, new WorkoutValueDelegate(target, field), WatchUi.SLIDE_LEFT);
    }
}

class WorkoutListDelegate extends WatchUi.Menu2InputDelegate {

    hidden var _menu as WatchUi.CustomMenu;
    hidden var _n as Number = 0;

    function initialize(menu as WatchUi.CustomMenu) {
        Menu2InputDelegate.initialize();
        _menu = menu;
    }

    function fill() as Void {
        WorkoutMenus.clear(_menu, _n);
        var list = WorkoutStore.all();
        for (var i = 0; i < list.size(); i++) {
            var n = WorkoutStore.steps(list[i]).size();
            _menu.addItem(new RowItem(i, WorkoutStore.displayName(i),
                (n == 0) ? Tr.s(Rez.Strings.WorkoutEmpty) : Tr.f(Rez.Strings.WorkoutSub, [n, WorkoutStore.totalSets(list[i])]),
                Icons.DUMBBELL, null));
        }
        _menu.addItem(new RowItem(:new, Tr.s(Rez.Strings.NewWorkout), Tr.s(Rez.Strings.NewWorkoutSub), Icons.PLUS, null));
        _n = list.size() + 1;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :new) {
            var wi = WorkoutStore.create();
            if (wi < 0) {
                WorkoutMenus.toast(Tr.f(Rez.Strings.MaxWorkouts, [WorkoutStore.MAX_WORKOUTS]));
                return;
            }
            fill();
            _menu.setFocus(wi);
            WorkoutMenus.pushEdit(wi, self);
        } else if (id instanceof Number) {
            WorkoutMenus.pushEdit(id, self);
        }
    }
}

//! One workout. Also the "editor" the add / step menus report back to.
class WorkoutEditDelegate extends WatchUi.Menu2InputDelegate {

    var wi as Number;
    hidden var _menu as WatchUi.CustomMenu;
    hidden var _list;
    hidden var _n as Number = 0;

    function initialize(menu as WatchUi.CustomMenu, workoutIndex as Number, list) {
        Menu2InputDelegate.initialize();
        _menu = menu;
        wi = workoutIndex;
        _list = list;
    }

    function fill() as Void {
        WorkoutMenus.clear(_menu, _n);
        _n = 0;
        var w = WorkoutStore.get(wi);
        if (w == null) {
            return;
        }
        var steps = WorkoutStore.steps(w);
        if (steps.size() > 0) {
            _menu.addItem(new RowItem(:start, Tr.s(Rez.Strings.Start), WorkoutStore.displayName(wi), Icons.PLAY, null));
            _n++;
        }
        for (var i = 0; i < steps.size(); i++) {
            var s = steps[i];
            _menu.addItem(new WrapRowItem(i, WorkoutCatalog.name(s[WorkoutStore.S_CAT], s[WorkoutStore.S_IDX]),
                WorkoutMenus.stepSub(s)));
            _n++;
        }
        _menu.addItem(new RowItem(:add, Tr.s(Rez.Strings.AddMove), Tr.s(Rez.Strings.AddMoveSub), Icons.PLUS, null));
        _n++;
        if (WatchUi has :TextPicker) {
            _menu.addItem(new RowItem(:rename, Tr.s(Rez.Strings.Rename), null, RowItem.ICON_NONE, null));
            _n++;
        }
        _menu.addItem(new RowItem(:delete, Tr.s(Rez.Strings.DeleteWorkout), null, RowItem.ICON_NONE, null));
        _n++;
    }

    //! Something changed: refill this menu and the list behind it.
    function changed() as Void {
        fill();
        if (_list != null) {
            _list.fill();
        }
    }

    //! Focus a move row after a refill (start row first when present).
    function focusStep(si as Number) as Void {
        var w = WorkoutStore.get(wi);
        var offset = (w != null && WorkoutStore.steps(w).size() > 0) ? 1 : 0;
        _menu.setFocus(si + offset);
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :start) {
            WorkoutPlayer.start(wi);
        } else if (id == :add) {
            var w = WorkoutStore.get(wi);
            if (w != null && WorkoutStore.steps(w).size() >= WorkoutStore.MAX_STEPS) {
                WorkoutMenus.toast(Tr.f(Rez.Strings.MaxMoves, [WorkoutStore.MAX_STEPS]));
                return;
            }
            WorkoutMenus.pushCategories(self);
        } else if (id == :rename) {
            var w = WorkoutStore.get(wi);
            var cur = (w != null && w["n"] != null) ? w["n"] : WorkoutStore.displayName(wi);
            WatchUi.pushView(new WatchUi.TextPicker(cur), new WorkoutRenameDelegate(self), WatchUi.SLIDE_LEFT);
        } else if (id == :delete) {
            WatchUi.pushView(new WatchUi.Confirmation(Tr.s(Rez.Strings.DeleteAsk)), new WorkoutDeleteDelegate(self),
                WatchUi.SLIDE_UP);
        } else if (id instanceof Number) {
            WorkoutMenus.pushStep(self, id);
        }
    }

    function deleted() as Void {
        WorkoutStore.remove(wi);
        if (_list != null) {
            _list.fill();
        }
    }
}

class WorkoutRenameDelegate extends WatchUi.TextPickerDelegate {

    hidden var _editor;

    function initialize(editor) {
        TextPickerDelegate.initialize();
        _editor = editor;
    }

    function onTextEntered(text as String, changed as Boolean) as Boolean {
        if (changed) {
            WorkoutStore.rename(_editor.wi, text);
            _editor.changed();
        }
        return true;
    }

    function onCancel() as Boolean {
        return true;
    }
}

class WorkoutDeleteDelegate extends WatchUi.ConfirmationDelegate {

    hidden var _editor;

    function initialize(editor) {
        ConfirmationDelegate.initialize();
        _editor = editor;
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _editor.deleted();
            // the Confirmation closes itself; this closes the workout menu
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }
}

class WorkoutCategoryDelegate extends WatchUi.Menu2InputDelegate {

    hidden var _editor;

    function initialize(editor) {
        Menu2InputDelegate.initialize();
        _editor = editor;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var c = item.getId();
        if (c instanceof Number) {
            WorkoutMenus.showExercises(_editor, c, 0, false);
        }
    }
}

class WorkoutExerciseDelegate extends WatchUi.Menu2InputDelegate {

    hidden var _editor;
    hidden var _cat as Number;
    hidden var _page as Number;

    function initialize(editor, cat as Number, page as Number) {
        Menu2InputDelegate.initialize();
        _editor = editor;
        _cat = cat;
        _page = page;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :more) {
            WorkoutMenus.showExercises(_editor, _cat, _page + 1, true);
        } else if (id == :prev) {
            WorkoutMenus.showExercises(_editor, _cat, _page - 1, true);
        } else if (id instanceof Number) {
            var step = WorkoutStore.newStep(_cat, id, WorkoutCatalog.isHold(_cat, id));
            if (!WorkoutStore.addStep(_editor.wi, step)) {
                WorkoutMenus.toast(Tr.f(Rez.Strings.MaxMoves, [WorkoutStore.MAX_STEPS]));
                return;
            }
            _editor.changed();
            var n = WorkoutStore.steps(WorkoutStore.get(_editor.wi)).size();
            _editor.focusStep(n - 1);
            WorkoutMenus.toast(Tr.s(Rez.Strings.Added));
            // back to the workout: close the exercise list and the categories
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}

//! One move's settings, with its value shown on the right.
class WorkoutStepDelegate extends WatchUi.Menu2InputDelegate {

    hidden var _menu as WatchUi.CustomMenu;
    hidden var _editor;
    hidden var _si as Number;
    hidden var _n as Number = 0;

    function initialize(menu as WatchUi.CustomMenu, editor, si as Number) {
        Menu2InputDelegate.initialize();
        _menu = menu;
        _editor = editor;
        _si = si;
    }

    hidden function step() {
        var w = WorkoutStore.get(_editor.wi);
        if (w == null) {
            return null;
        }
        var s = WorkoutStore.steps(w);
        return (_si < s.size()) ? s[_si] : null;
    }

    function fill() as Void {
        WorkoutMenus.clear(_menu, _n);
        _n = 0;
        var s = step();
        if (s == null) {
            return;
        }
        var timed = s[WorkoutStore.S_MODE] == WorkoutStore.MODE_TIME;
        _menu.addItem(new RowItem(:sets, Tr.s(Rez.Strings.Sets), null, RowItem.ICON_NONE, s[WorkoutStore.S_SETS].toString()));
        _menu.addItem(new RowItem(:mode, Tr.s(Rez.Strings.CountBy), null, RowItem.ICON_NONE,
            Tr.s(timed ? Rez.Strings.ByTime : Rez.Strings.ByReps)));
        if (timed) {
            _menu.addItem(new RowItem(:secs, Tr.s(Rez.Strings.ByTime), null, RowItem.ICON_NONE,
                WorkoutMenus.secs(s[WorkoutStore.S_SECS])));
        } else {
            _menu.addItem(new RowItem(:reps, Tr.s(Rez.Strings.ByReps), null, RowItem.ICON_NONE, s[WorkoutStore.S_REPS].toString()));
        }
        _menu.addItem(new RowItem(:rest, Tr.s(Rez.Strings.Rest), null, RowItem.ICON_NONE, WorkoutMenus.secs(s[WorkoutStore.S_REST])));
        _menu.addItem(new RowItem(:up, Tr.s(Rez.Strings.MoveUp), null, Icons.UP, null));
        _menu.addItem(new RowItem(:down, Tr.s(Rez.Strings.MoveDown), null, Icons.DOWN, null));
        _menu.addItem(new RowItem(:remove, Tr.s(Rez.Strings.RemoveMove), null, RowItem.ICON_NONE, null));
        _n = 7;
    }

    //! A value was picked in WorkoutValueDelegate.
    function setField(field as Number, value as Number) as Void {
        WorkoutStore.setStepField(_editor.wi, _si, field, value);
        fill();
        _editor.changed();
        _editor.focusStep(_si);
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var s = step();
        if (s == null) {
            return;
        }
        var id = item.getId();
        if (id == :sets) {
            WorkoutMenus.pushValues(Tr.s(Rez.Strings.Sets), WorkoutStore.SETS_CHOICES, s[WorkoutStore.S_SETS], false, self, WorkoutStore.S_SETS);
        } else if (id == :reps) {
            WorkoutMenus.pushValues(Tr.s(Rez.Strings.ByReps), WorkoutStore.REPS_CHOICES, s[WorkoutStore.S_REPS], false, self, WorkoutStore.S_REPS);
        } else if (id == :secs) {
            WorkoutMenus.pushValues(Tr.s(Rez.Strings.ByTime), WorkoutStore.SECS_CHOICES, s[WorkoutStore.S_SECS], true, self, WorkoutStore.S_SECS);
        } else if (id == :rest) {
            WorkoutMenus.pushValues(Tr.s(Rez.Strings.Rest), WorkoutStore.REST_CHOICES, s[WorkoutStore.S_REST], true, self, WorkoutStore.S_REST);
        } else if (id == :mode) {
            var timed = s[WorkoutStore.S_MODE] == WorkoutStore.MODE_TIME;
            setField(WorkoutStore.S_MODE, timed ? WorkoutStore.MODE_REPS : WorkoutStore.MODE_TIME);
            _menu.setFocus(1);
        } else if (id == :up || id == :down) {
            var to = WorkoutStore.moveStep(_editor.wi, _si, (id == :up) ? -1 : 1);
            if (to != _si) {
                _si = to;
                _editor.changed();
                _editor.focusStep(_si);
            }
        } else if (id == :remove) {
            WorkoutStore.removeStep(_editor.wi, _si);
            _editor.changed();
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}

class WorkoutValueDelegate extends WatchUi.Menu2InputDelegate {

    hidden var _target;
    hidden var _field as Number;

    function initialize(target, field as Number) {
        Menu2InputDelegate.initialize();
        _target = target;
        _field = field;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var v = item.getId();
        if (v instanceof Number) {
            _target.setField(_field, v);
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
