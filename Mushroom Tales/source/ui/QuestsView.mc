import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class QuestsView extends WatchUi.View {
    var state as GameState;
    var scrollIdx as Number = 0;
    var visibleIndices as Array<Number> = [];
    var rowRects as Array<Array<Number>> = [];
    var btnRects as Array<Array<Number>> = [];

    function initialize(st as GameState) {
        View.initialize();
        state = st;
        rebuildVisible();
    }

    function rebuildVisible() as Void {
        visibleIndices = [];
        // Show unclaimed quests first so players immediately see active goals
        for (var i = 0; i < GameConfig.QUEST_COUNT; i++) {
            if (!state.isQuestClaimed(i)) { visibleIndices.add(i); }
        }
        for (var i = 0; i < GameConfig.QUEST_COUNT; i++) {
            if (state.isQuestClaimed(i)) { visibleIndices.add(i); }
        }
        if (scrollIdx >= visibleIndices.size()) { scrollIdx = 0; }
    }

    function onUpdate(dc as Dc) as Void {
        var lay = new Layout(dc);
        PixelWidgets.drawGreenhouseBackdrop(dc, lay, state.isNightModeOn() && state.isNightHour());

        dc.setColor(Theme.COL_AQUA, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lay.cx, lay.headerY + 6, Theme.fntMd, "QUESTS " + state.getClaimedQuestCount().toString() + "/25", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        rowRects = [];
        var startY = (lay.h * 25) / 100;
        var rowH = (lay.h * 14) / 100;
        var gap = 8;

        for (var slot = 0; slot < 3; slot++) {
            var idx = scrollIdx + slot;
            if (idx >= visibleIndices.size()) { break; }
            var qId = visibleIndices[idx];
            var ry = startY + slot * (rowH + gap);
            var rw = (lay.safeWidthAt(ry + rowH / 2, 22) * 90) / 100;
            var rx = lay.cx - rw / 2;
            rowRects.add([rx, ry, rw, rowH]);

            var border = (slot == 0) ? Theme.COL_CORAL : Theme.COL_INK;
            PixelWidgets.drawSteppedPanel(dc, rx, ry, rw, rowH, Theme.COL_BG, border);

            var prog = state.getQuestProgress(qId);
            var tgt = GameConfig.QUEST_TARGETS[qId];
            if (prog > tgt) { prog = tgt; }
            var done = state.isQuestClaimed(qId);

            dc.setColor(done ? Theme.COL_INK : Theme.COL_CREAM, Graphics.COLOR_TRANSPARENT);
            dc.drawText(rx + 10, ry + rowH / 2, Theme.fntXs, GameConfig.QUEST_LABELS[qId], Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

            var rightTxt = done ? "DONE" : ("+" + GameConfig.QUEST_REWARDS[qId].toString() + "C");
            dc.setColor(state.isQuestClaimable(qId) ? Theme.COL_GOLD : Theme.COL_AQUA, Graphics.COLOR_TRANSPARENT);
            dc.drawText(rx + rw - 10, ry + rowH / 2, Theme.fntXs, rightTxt, Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        btnRects = PixelWidgets.getTwoButtonRects(lay);
        PixelWidgets.drawPrimaryButton(dc, btnRects[0], "CLAIM", true);
        PixelWidgets.drawSecondaryButton(dc, btnRects[1], "BACK", false);
    }
}

class QuestsDelegate extends WatchUi.BehaviorDelegate {
    var view as QuestsView;
    var state as GameState;

    function initialize(v as QuestsView, st as GameState) {
        BehaviorDelegate.initialize();
        view = v;
        state = st;
    }

    function onPreviousPage() as Boolean {
        if (view.scrollIdx > 0) { view.scrollIdx -= 1; }
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        if (view.scrollIdx + 1 < view.visibleIndices.size()) { view.scrollIdx += 1; }
        Theme.tapFeedback(state);
        WatchUi.requestUpdate();
        return true;
    }

    function onSelect() as Boolean {
        if (view.scrollIdx < view.visibleIndices.size()) {
            var qId = view.visibleIndices[view.scrollIdx];
            if (state.claimQuest(qId)) {
                Theme.tapFeedback(state);
                view.rebuildVisible();
                WatchUi.requestUpdate();
            }
        }
        return true;
    }

    function onBack() as Boolean { WatchUi.popView(WatchUi.SLIDE_RIGHT); return true; }

    function onTap(evt as ClickEvent) as Boolean {
        var c = evt.getCoordinates();
        if (view.btnRects.size() == 2) {
            if (Layout.hitRect(c[0], c[1], view.btnRects[0])) { return onSelect(); }
            if (Layout.hitRect(c[0], c[1], view.btnRects[1])) { WatchUi.popView(WatchUi.SLIDE_RIGHT); return true; }
        }
        for (var i = 0; i < view.rowRects.size(); i++) {
            if (Layout.hitRect(c[0], c[1], view.rowRects[i])) {
                view.scrollIdx = view.scrollIdx + i;
                Theme.tapFeedback(state);
                WatchUi.requestUpdate();
                return true;
            }
        }
        return false;
    }
}
