import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-00 Summit Glance: a small procedural mountain with the climber as a dot,
//! and the distance to the next camp. Uses system fonts and loads no sprites.
(:glance)
class SummitGlanceView extends WatchUi.GlanceView {
    const ROWS = 11;

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        // Counts the newest steps in memory only; the app saves them when it opens.
        var state = StorageManager.load();
        SummitLogic.addMeters(state,
            ClimbEconomy.syncMotion(state, MotionSource.today(), MotionSource.pastDays()));

        var height = dc.getHeight();
        var px = height >= 100 ? 5 : (height >= 60 ? 4 : 3);
        var target = PeakCatalog.targetMeters(state.activePeakId);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        drawMountain(dc, (height - ROWS * px) / 2, px, state.peakProgressMeters, target);

        var title;
        var detail;
        if (SummitLogic.allPeaksDone(state)) {
            title = load(Rez.Strings.AppName);
            detail = PeakCatalog.COUNT + "/" + PeakCatalog.COUNT;
        } else if (SummitLogic.isAtSummit(state)) {
            title = load(Rez.Strings.Summit);
            detail = "100%";
        } else {
            var goal = SummitLogic.nextGoal(state.activePeakId, state.peakProgressMeters);
            title = (goal == SummitLogic.CAMP_COUNT ? load(Rez.Strings.Summit)
                : Lang.format(load(Rez.Strings.Camp), [goal + 1]))
                + "  " + state.peakProgressMeters * 100 / target + "%";
            detail = Lang.format(load(Rez.Strings.ToGo),
                [SummitLogic.metersToNextGoal(state.activePeakId, state.peakProgressMeters)]);
        }
        var x = (ROWS * 2 + 1) * px;
        drawLine(dc, x, height * 32 / 100, title, 0xFFD23E);
        drawLine(dc, x, height * 68 / 100, detail, 0xFFFFFF);
    }

    private function drawLine(dc as Graphics.Dc, x as Number, y as Number, text as String, color as Number) as Void {
        var font = Graphics.FONT_GLANCE;
        if (dc.getTextWidthInPixels(text, font) > dc.getWidth() - x) {
            font = Graphics.FONT_XTINY;
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, text, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Stepped triangle; the climber walks up its zig-zag side to side.
    private function drawMountain(dc as Graphics.Dc, top as Number, px as Number, meters as Number, target as Number) as Void {
        var center = ROWS * px - px;
        for (var row = 0; row < ROWS; row++) {
            dc.setColor(row < 3 ? 0xFFFFFF : 0x5FB56A, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(center - row * px, top + row * px, (row + 1) * px, px);
            dc.setColor(row < 3 ? 0xC9D4FF : 0x3E8A55, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(center + px, top + row * px, row * px, px);
        }
        var up = (ROWS - 1) * meters / target;
        var climberRow = ROWS - 1 - up;
        var sway = up % 4 < 2 ? -climberRow / 2 : climberRow / 2;
        dc.setColor(0xE0413C, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(center + sway * px - 1, top + climberRow * px - px / 2, px + 3, px + 3);
    }

    private function load(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }
}
