import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Today's pick: the session, why it was picked, and the readings behind it.
//! START plays it, DOWN shows its steps.
class SmartPickView extends WatchUi.View {

    hidden var _pick as Array;      // [id, cat, minutes, why]
    hidden var _ctx as Dictionary;
    hidden var _def;

    function initialize() {
        View.initialize();
        _ctx = SmartPick.context();
        _pick = SmartPick.choose(_ctx, ProgressStore.todayIds());
        _def = SessionLibrary.planned(_pick[0]);
    }

    function sessionId() {
        return _pick[0];
    }

    function def() {
        return _def;
    }

    //! "45 min", "5 h", "3 d" since the last run.
    static function agoText(min as Number) as String {
        if (min < 60) {
            return Tr.f(Rez.Strings.AgoMin, [min]);
        }
        if (min < 48 * 60) {
            return Tr.f(Rez.Strings.AgoHour, [min / 60]);
        }
        return Tr.f(Rez.Strings.AgoDay, [min / 1440]);
    }

    //! The reason line, with the reading it rests on.
    static function why(w as Number, c as Dictionary) as String {
        var ids = [Rez.Strings.Why0, Rez.Strings.Why1, Rez.Strings.Why2, Rez.Strings.Why3, Rez.Strings.Why4,
            Rez.Strings.Why5, Rez.Strings.Why6, Rez.Strings.Why7, Rez.Strings.Why8, Rez.Strings.Why9,
            Rez.Strings.Why10, Rez.Strings.Why11];
        var runMin = c.get(SmartPick.C_RUN_MIN);
        var ago = c.get(SmartPick.C_RUN_AGO);
        var args = [];
        if (w == SmartPick.WHY_LONG_RUN || w == SmartPick.WHY_RUN) {
            args = [(runMin != null) ? runMin : 0, agoText((ago != null) ? ago : 0)];
        } else if (w == SmartPick.WHY_SHORT_RUN) {
            args = [agoText((ago != null) ? ago : 0)];
        } else if (w == SmartPick.WHY_RECOVERY) {
            args = [c.get(SmartPick.C_RECOVERY)];
        } else if (w == SmartPick.WHY_STRESS || w == SmartPick.WHY_STRESS_NIGHT) {
            args = [c.get(SmartPick.C_STRESS)];
        } else if (w == SmartPick.WHY_LOW_BB || w == SmartPick.WHY_FRESH) {
            args = [c.get(SmartPick.C_BB)];
        }
        return Tr.f(ids[w], args);
    }

    // 390-px grid, safe circle r170:
    //   50 icon / 66 TODAY'S PICK / 84 session name / 113 "12 min · Recover" /
    //   140 hairline / 150 + 174 reason (2 lines) / 208 hairline /
    //   216 labels + 236 values (Body Battery, stress, last run) / 300 Start pill
    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Theme.WHITE, Theme.BG);
        dc.clear();
        var cx = Theme.cx(dc);
        var safe = Theme.SAFE_PAGE;
        Icons.draw(dc, Icons.SPARK, cx, Theme.px(dc, 50), Theme.px(dc, 22), Theme.GREEN);
        Theme.centerText(dc, Theme.px(dc, 66), Theme.label(), Theme.GREEN, Tr.s(Rez.Strings.PickCaps));
        if (_def == null) {
            return;
        }
        Theme.fitLine(dc, Theme.px(dc, 84), _def[SessionLibrary.F_NAME], Theme.title(), Theme.body(), safe, Theme.WHITE);
        Theme.centerText(dc, Theme.px(dc, 113), Theme.small(), Theme.GREY,
            Tr.f(Rez.Strings.PickSub, [RecordUtil.toMinutes(SessionLibrary.totalSeconds(_def)), Models.categoryName(_def[SessionLibrary.F_CAT])]));
        Theme.divider(dc, Theme.px(dc, 140), safe, Theme.px(dc, Theme.SP_XL));
        var w = Theme.lineWidth(dc, Theme.px(dc, 174), Theme.px(dc, 25), safe) - Theme.px(dc, Theme.SP_XXL);
        var lines = Theme.wrap(dc, why(_pick[3], _ctx), Theme.small(), w, 2);
        for (var i = 0; i < lines.size(); i++) {
            Theme.centerText(dc, Theme.px(dc, 150 + 24 * i), Theme.small(), Theme.WHITE, lines[i]);
        }
        Theme.divider(dc, Theme.px(dc, 208), safe, Theme.px(dc, Theme.SP_XL));
        var bb = _ctx.get(SmartPick.C_BB);
        var st = _ctx.get(SmartPick.C_STRESS);
        var ago = _ctx.get(SmartPick.C_RUN_AGO);
        stat(dc, cx - Theme.px(dc, 100), Tr.s(Rez.Strings.BatteryCaps), (bb != null) ? bb.toString() : "--");
        stat(dc, cx, Tr.s(Rez.Strings.StressCaps), (st != null) ? st.toString() : "--");
        stat(dc, cx + Theme.px(dc, 100), Tr.s(Rez.Strings.LastRunCaps), (ago != null) ? agoText(ago) : "--");
        Theme.centerText(dc, Theme.px(dc, 270), Theme.label(), Theme.GREY, Tr.s(Rez.Strings.StepsHint));
        Theme.pill(dc, 300, Tr.s(Rez.Strings.Start));
        Theme.startHint(dc);
    }

    hidden function stat(dc as Graphics.Dc, x as Number, label as String, value as String) as Void {
        Theme.text(dc, x, Theme.px(dc, 216), Theme.label(), Theme.GREY, label, Graphics.TEXT_JUSTIFY_CENTER);
        Theme.text(dc, x, Theme.px(dc, 236), Theme.body(), value.equals("--") ? Theme.GREY : Theme.WHITE, value,
            Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class SmartPickDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view as SmartPickView;

    function initialize(view as SmartPickView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        var def = _view.def();
        if (def != null) {
            var player = new SessionPlayerView(_view.sessionId(), def);
            WatchUi.switchToView(player, new SessionPlayerDelegate(player), WatchUi.SLIDE_LEFT);
        }
        return true;
    }

    function onNextPage() as Boolean {
        SessionDetail.push(_view.sessionId());
        return true;
    }
}
