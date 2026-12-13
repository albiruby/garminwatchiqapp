import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! First launch: a short intro, then the health note the user accepts with
//! START before the home menu opens. Also reachable from Settings
//! ("About & safety"), where BACK simply returns.
module Onboarding {
    const KEY = "onboarded";

    function needed() as Boolean {
        try {
            return Application.Storage.getValue(KEY) != true;
        } catch (e) {
            return false;
        }
    }

    function accept() as Void {
        try {
            Application.Storage.setValue(KEY, true);
        } catch (e) {
        }
    }
}

class OnboardingView extends WatchUi.View {

    var page as Number;
    var first as Boolean;

    function initialize(startPage as Number, firstLaunch as Boolean) {
        View.initialize();
        page = startPage;
        first = firstLaunch;
    }

    // 390-px grid, safe circle r170:
    //   64 caps label / 84 title / 120-245 body (5 lines of small) / 296 pill
    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Theme.WHITE, Theme.BG);
        dc.clear();
        var safe = Theme.SAFE_PAGE;
        var health = (page == 1);
        Theme.centerText(dc, Theme.px(dc, 64), Theme.label(), health ? Theme.AMBER : Theme.GREEN,
            Tr.s(health ? Rez.Strings.HealthCaps : Rez.Strings.WelcomeCaps));
        Theme.fitLine(dc, Theme.px(dc, 84), health ? Tr.s(Rez.Strings.HealthTitle) : "RESTORA", Theme.title(), Theme.body(),
            safe, Theme.WHITE);

        var lineH = Theme.px(dc, 25);
        var top = Theme.px(dc, 120);
        var maxW = 0;
        for (var i = 0; i < 5; i++) {
            var w = Theme.lineWidth(dc, top + lineH * i, lineH, safe);
            maxW = (i == 0 || w < maxW) ? w : maxW;
        }
        var lines = Theme.wrap(dc, Tr.s(health ? Rez.Strings.HealthBody : Rez.Strings.WelcomeBody), Theme.small(),
            maxW - Theme.px(dc, Theme.SP_M), 5);
        for (var i = 0; i < lines.size(); i++) {
            Theme.centerText(dc, top + lineH * i, Theme.small(), health ? Theme.WHITE : Theme.GREY, lines[i]);
        }
        Theme.pill(dc, 296, Tr.s(health ? Rez.Strings.Understand : Rez.Strings.Next));
        Theme.startHint(dc);
    }
}

class OnboardingDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view as OnboardingView;

    function initialize(view as OnboardingView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        if (_view.page == 0) {
            _view.page = 1;
            WatchUi.requestUpdate();
            return true;
        }
        Onboarding.accept();
        if (_view.first) {
            WatchUi.switchToView(HomeMenu.build(), new HomeMenuDelegate(), WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }

    function onNextPage() as Boolean {
        if (_view.page == 0) {
            _view.page = 1;
            WatchUi.requestUpdate();
        }
        return true;
    }

    function onPreviousPage() as Boolean {
        if (_view.page == 1) {
            _view.page = 0;
            WatchUi.requestUpdate();
        }
        return true;
    }

    function onBack() as Boolean {
        if (_view.page == 1) {
            _view.page = 0;
            WatchUi.requestUpdate();
            return true;
        }
        // first launch: BACK on the intro leaves the app (default);
        // from Settings: return to the menu
        if (!_view.first) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return true;
        }
        return false;
    }
}
