import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

module SessionDetail {
    function push(sessionId) as Void {
        var def = SessionLibrary.planned(sessionId);
        if (def == null) {
            return;
        }
        WatchUi.pushView(new SessionDetailView(sessionId, def), new SessionDetailDelegate(sessionId, def), WatchUi.SLIDE_LEFT);
    }
}

//! Session detail: module, name, total / steps, step table, safety note,
//! START hint on the bezel next to the START button.
class SessionDetailView extends WatchUi.View {

    hidden var _id;
    hidden var _def;

    function initialize(id, def) {
        View.initialize();
        _id = id;
        _def = def;
    }

    // 390-px grid, safe circle r170:
    //   52 module icon / 68 MODULE / 84 name / 113 "10 min · 5 steps" / 140 hairline
    //   146 + 22n purpose lines (short sessions) and step table / 260 hairline / 266-284 safety note / 312 Start pill
    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Theme.WHITE, Theme.BG);
        dc.clear();
        var cx = Theme.cx(dc);
        var safe = Theme.SAFE_PAGE;
        var cat = _def[SessionLibrary.F_CAT];
        var steps = _def[SessionLibrary.F_STEPS];

        Icons.draw(dc, cat, cx, Theme.px(dc, 52), Theme.px(dc, 22), Theme.GREEN);
        Theme.centerText(dc, Theme.px(dc, 68), Theme.label(), Theme.GREEN, Models.categoryName(cat).toUpper());
        Theme.fitLine(dc, Theme.px(dc, 84), _def[SessionLibrary.F_NAME], Theme.title(), Theme.body(), safe, Theme.WHITE);
        Theme.centerText(dc, Theme.px(dc, 113), Theme.small(), Theme.GREY,
            (steps.size() == 1)
                ? Tr.f(Rez.Strings.MinSteps1, [RecordUtil.toMinutes(SessionLibrary.totalSeconds(_def))])
                : Tr.f(Rez.Strings.MinStepsN, [RecordUtil.toMinutes(SessionLibrary.totalSeconds(_def)), steps.size()]));
        Theme.divider(dc, Theme.px(dc, 140), safe, Theme.px(dc, Theme.SP_XL));

        // What the session is for, above the step table, when the table is
        // short enough to leave room (up to 3 lines with one step, 2 with three).
        var rowH = Theme.px(dc, 22);
        var y = Theme.px(dc, 146);
        var maxRows = 5;
        var desc = _def[SessionLibrary.F_DESC];
        if (desc != null && steps.size() <= 3) {
            var dl = maxRows - steps.size();
            if (dl > 3) {
                dl = 3;
            }
            var dw = Theme.lineWidth(dc, y, rowH * dl, safe) - Theme.px(dc, Theme.SP_M);
            var descLines = Theme.wrap(dc, desc, Theme.small(), dw, dl);
            for (var k = 0; k < descLines.size(); k++) {
                Theme.centerText(dc, y, Theme.small(), Theme.SOFT, descLines[k]);
                y += rowH;
            }
            maxRows -= descLines.size();
        }

        // Step table: "1  Name ............ 2:00", each row inside the safe circle.
        var shown = (steps.size() > maxRows) ? maxRows - 1 : steps.size();
        // one column width for every row (from the lowest row) so the numbers,
        // names and times line up vertically
        var lastY = y + rowH * (maxRows - 1);
        var half = Theme.lineWidth(dc, lastY + Theme.px(dc, Theme.SP_S), Theme.px(dc, 14), safe) / 2 - Theme.px(dc, Theme.SP_M);
        for (var i = 0; i < shown; i++) {
            var ex = ExerciseLibrary.get(steps[i][0]);
            var name = (ex != null) ? ex[ExerciseLibrary.F_NAME] : steps[i][0];
            var time = Hud.mss(steps[i][1]);
            var x0 = cx - half;
            var x1 = cx + half;
            var nameX = x0 + dc.getTextWidthInPixels("5  ", Theme.small());
            var nameMax = x1 - nameX - dc.getTextWidthInPixels("  " + time, Theme.small());
            Theme.text(dc, x0, y, Theme.small(), Theme.GREEN, (i + 1).toString(), Graphics.TEXT_JUSTIFY_LEFT);
            Theme.text(dc, nameX, y, Theme.small(), Theme.WHITE, Theme.fit(dc, name, Theme.small(), nameMax), Graphics.TEXT_JUSTIFY_LEFT);
            Theme.text(dc, x1, y, Theme.small(), Theme.GREY, time, Graphics.TEXT_JUSTIFY_RIGHT);
            y += rowH;
        }
        if (shown < steps.size()) {
            Theme.centerText(dc, y, Theme.small(), Theme.GREY, Tr.f(Rez.Strings.More, [steps.size() - shown]));
        }

        Theme.divider(dc, Theme.px(dc, 260), safe, Theme.px(dc, Theme.SP_XL));
        var noteW = Theme.lineWidth(dc, Theme.px(dc, 266), Theme.px(dc, 40), safe) - Theme.px(dc, Theme.SP_M);
        // Own wrap: Graphics.fitTextToArea appends U+2026, which the bitmap
        // fonts do not contain (it rendered as a box).
        var lines = Theme.wrap(dc, _def[SessionLibrary.F_SAFETY], Theme.label(), noteW, 2);
        for (var i = 0; i < lines.size(); i++) {
            Theme.centerText(dc, Theme.px(dc, 266 + 18 * i), Theme.label(), Theme.GREY, lines[i]);
        }
        Theme.pill(dc, 312, Tr.s(Rez.Strings.Start));
        Theme.startHint(dc);
    }
}

class SessionDetailDelegate extends WatchUi.BehaviorDelegate {

    hidden var _id;
    hidden var _def;

    function initialize(id, def) {
        BehaviorDelegate.initialize();
        _id = id;
        _def = def;
    }

    function onSelect() as Boolean {
        var view = new SessionPlayerView(_id, _def);
        WatchUi.switchToView(view, new SessionPlayerDelegate(view), WatchUi.SLIDE_LEFT);
        return true;
    }
}
