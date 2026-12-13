import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

//! Progress. Page 1: streak, best streak, this week against last week and
//! the last seven days. Page 2 (DOWN): the twelve badges and the next one.
class ProgressView extends WatchUi.View {

    var page as Number = 0;
    hidden var _p as Dictionary;
    hidden var _weeks as Array;
    hidden var _streak as Number;

    function initialize() {
        View.initialize();
        _p = Progress.current();
        _streak = ProgressStore.streakOn(_p, ProgressStore.localDay());
        _weeks = Progress.weeks(HistoryRepository.load(), Time.now().value(), System.getClockTime().timeZoneOffset);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Theme.WHITE, Theme.BG);
        dc.clear();
        if (page == 0) {
            drawStreak(dc);
        } else {
            drawBadges(dc);
        }
    }

    // 390-px grid, safe circle r170:
    //   48 icon / 64 PROGRESS / 82 streak number (hero) / 166 "day streak" /
    //   190 "Best: 9 days" / 218 hairline / 226 THIS WEEK | LAST WEEK labels /
    //   246 values / 286 seven day dots / 304 day initials
    hidden function drawStreak(dc as Graphics.Dc) as Void {
        var cx = Theme.cx(dc);
        var safe = Theme.SAFE_PAGE;
        Icons.draw(dc, Icons.TROPHY, cx, Theme.px(dc, 48), Theme.px(dc, 20), Theme.GREEN);
        Theme.centerText(dc, Theme.px(dc, 64), Theme.label(), Theme.GREEN, Tr.s(Rez.Strings.ProgressCaps));
        Theme.centerText(dc, Theme.px(dc, 82), Theme.hero(), (_streak > 0) ? Theme.WHITE : Theme.GREY, _streak.toString());
        Theme.centerText(dc, Theme.px(dc, 162), Theme.small(), Theme.SOFT,
            Tr.s((_streak == 1) ? Rez.Strings.DayStreak1 : Rez.Strings.DayStreakN));
        Theme.centerText(dc, Theme.px(dc, 188), Theme.small(), Theme.GREY,
            Tr.f(Rez.Strings.BestStreak, [RecordUtil.getNum(_p, "best", 0)]));
        Theme.divider(dc, Theme.px(dc, 218), safe, Theme.px(dc, Theme.SP_XL));
        var cur = _weeks[0];
        var prev = _weeks[1];
        week(dc, cx - Theme.px(dc, 70), Tr.s(Rez.Strings.ThisWeekCaps), cur, Theme.WHITE);
        week(dc, cx + Theme.px(dc, 70), Tr.s(Rez.Strings.LastWeekCaps), prev, Theme.SOFT);
        // last 7 days, oldest left, today right
        var days = _weeks[2];
        var gap = Theme.px(dc, 26);
        var y = Theme.px(dc, 292);
        for (var i = 0; i < 7; i++) {
            var x = cx + (i - 3) * gap;
            if (days[i]) {
                dc.setColor(Theme.GREEN, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, Theme.px(dc, 7));
            } else {
                dc.setColor(Theme.TRACK, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(2);
                dc.drawCircle(x, y, Theme.px(dc, 6));
                dc.setPenWidth(1);
            }
        }
        Theme.centerText(dc, Theme.px(dc, 306), Theme.label(), Theme.GREY, Tr.s(Rez.Strings.Last7Days));
    }

    hidden function week(dc as Graphics.Dc, x as Number, label as String, v as Array, color as Number) as Void {
        Theme.text(dc, x, Theme.px(dc, 226), Theme.label(), Theme.GREY, label, Graphics.TEXT_JUSTIFY_CENTER);
        Theme.text(dc, x, Theme.px(dc, 246), Theme.body(), color, Tr.f(Rez.Strings.WeekValue, [v[0], v[1]]),
            Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Page 2: 48 icon / 64 BADGES / 84 "5 of 12 earned" / grid 4 x 3 discs
    //   r22 at y 130, 180, 230 / 268 "Next: Week streak" / 292 bar / 304 "4/7"
    hidden function drawBadges(dc as Graphics.Dc) as Void {
        var cx = Theme.cx(dc);
        Icons.draw(dc, Icons.TROPHY, cx, Theme.px(dc, 48), Theme.px(dc, 20), Theme.GREEN);
        Theme.centerText(dc, Theme.px(dc, 64), Theme.label(), Theme.GREEN, Tr.s(Rez.Strings.BadgesCaps));
        Theme.centerText(dc, Theme.px(dc, 82), Theme.small(), Theme.SOFT,
            Tr.f(Rez.Strings.BadgesEarned, [Progress.unlockedCount(_p), Progress.BADGE_COUNT]));
        var r = Theme.px(dc, 21);
        for (var i = 0; i < Progress.BADGE_COUNT; i++) {
            var x = cx + Theme.px(dc, -96 + 64 * (i % 4));
            var y = Theme.px(dc, 132 + 48 * (i / 4));
            var on = Progress.unlocked(_p, i);
            if (on) {
                dc.setColor(Theme.GREEN, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, r);
            } else {
                dc.setColor(Theme.SURFACE, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, r);
                dc.setColor(Theme.TRACK, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(2);
                dc.drawCircle(x, y, r);
                dc.setPenWidth(1);
            }
            var mark = Progress.badgeMark(i);
            Theme.text(dc, x, y - dc.getFontHeight(Theme.label()) / 2, Theme.label(), on ? Theme.BG : Theme.GREY, mark,
                Graphics.TEXT_JUSTIFY_CENTER);
        }
        var next = Progress.nextBadge(_p);
        if (next < 0) {
            Theme.centerText(dc, Theme.px(dc, 272), Theme.small(), Theme.GREEN, Tr.s(Rez.Strings.AllBadges));
            return;
        }
        var pr = Progress.badgeProgress(_p, next);
        Theme.fitLine(dc, Theme.px(dc, 262), Tr.f(Rez.Strings.NextBadge, [Progress.badgeName(next)]), Theme.small(), null,
            Theme.SAFE_PAGE, Theme.WHITE);
        var half = Theme.px(dc, 70);
        var y = Theme.px(dc, 292);
        dc.setColor(Theme.TRACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(cx - half, y, 2 * half, Theme.px(dc, 6), Theme.px(dc, 3));
        dc.setColor(Theme.GREEN, Graphics.COLOR_TRANSPARENT);
        var w = 2 * half * pr[0] / pr[1];
        if (w > 0) {
            dc.fillRoundedRectangle(cx - half, y, (w < Theme.px(dc, 6)) ? Theme.px(dc, 6) : w, Theme.px(dc, 6), Theme.px(dc, 3));
        }
        Theme.centerText(dc, Theme.px(dc, 304), Theme.label(), Theme.GREY, pr[0].toString() + " / " + pr[1].toString());
    }
}

class ProgressDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view as ProgressView;

    function initialize(view as ProgressView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.page = 1;
        WatchUi.requestUpdate();
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.page = 0;
        WatchUi.requestUpdate();
        return true;
    }

    function onSelect() as Boolean {
        _view.page = 1 - _view.page;
        WatchUi.requestUpdate();
        return true;
    }
}
