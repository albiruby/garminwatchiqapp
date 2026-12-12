import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class SwimMainView extends WatchUi.View {

    // AMOLED palette calibrated for Garmin Forerunner 165 (390x390 round)
    const COL_BG          = 0x000000;
    const COL_CYAN        = 0x24D8FF;
    const COL_BLUE_DIV    = 0x18A8FF;
    const COL_HAIRLINE    = 0x134E66;
    const COL_WHITE       = 0xFFFFFF;
    const COL_MUTED       = 0x9AA8B6;
    const COL_GREEN       = 0x25E066;
    const COL_AMBER       = 0xFF9F1C;
    const COL_AMBER_DIM   = 0x4A2E08;
    const COL_RED         = 0xFF3B30;
    const COL_HEART       = 0xFF3344;

    private var _ctrl as SwimSessionController;

    public function initialize(ctrl as SwimSessionController) {
        View.initialize();
        _ctrl = ctrl;
    }

    public function onUpdate(dc as Dc) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        dc.setColor(COL_WHITE, COL_BG);
        dc.clear();

        var state = _ctrl.getState();
        if (state == SwimModels.STATE_PRE_START) {
            drawPreStart(dc);
        } else if (state == SwimModels.STATE_SWIMMING) {
            if (_ctrl.getActivePage() == 0) {
                drawActiveInterval(dc);
            } else {
                drawSessionOverview(dc);
            }
        } else if (state == SwimModels.STATE_RESTING) {
            drawRestCountdown(dc);
        } else if (state == SwimModels.STATE_PAUSED) {
            drawPausedOverlay(dc);
        } else {
            drawSummary(dc);
        }
    }

    // =========================================================================
    // SCREEN 1: PRE-START / WORKOUT READY
    // =========================================================================
    private function drawPreStart(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var r = (w < h ? w : h) / 2;
        var plan = _ctrl.getPlan();

        // Top cyan header arc + title
        dc.setColor(COL_CYAN, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(5);
        dc.drawArc(cx, cy, r - 8, Graphics.ARC_COUNTER_CLOCKWISE, 52, 128);
        dc.drawText(cx, (h * 0.14).toNumber(), Graphics.FONT_XTINY, "LANEPILOT", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Green START cue arc & compact triangle near START-STOP button
        dc.setColor(COL_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(5);
        dc.drawArc(cx, cy, r - 8, Graphics.ARC_COUNTER_CLOCKWISE, 12, 40);
        var triX = (w * 0.83).toNumber();
        var triY = (h * 0.35).toNumber();
        dc.fillPolygon([
            [triX - 7, triY - 10],
            [triX + 10, triY],
            [triX - 7, triY + 10]
        ]);

        // Cyan pill badge: "[wave] 25m POOL"
        var poolLbl = StorageManager.getPoolLengthLabel();
        var pillW = (w * 0.48).toNumber();
        var pillH = (h * 0.10).toNumber();
        var pillX = cx - (pillW / 2);
        var pillY = (h * 0.25).toNumber();
        dc.setColor(COL_CYAN, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(pillX, pillY, pillW, pillH, pillH / 2);

        drawMiniSwimmerIcon(dc, pillX + 20, pillY + (pillH / 2), COL_BG);
        dc.setColor(COL_BG, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx + 10,
            pillY + (pillH / 2),
            Graphics.FONT_XTINY,
            poolLbl,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // Bold white Workout Headline (auto-fit width)
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        var headlineFont = fitTextFont(dc, plan.name, (w * 0.80).toNumber(), Graphics.FONT_MEDIUM);
        dc.drawText(cx, (h * 0.47).toNumber(), headlineFont, plan.name, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Subtitle (e.g. "REST 20s • 1200m")
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.59).toNumber(), Graphics.FONT_XTINY, plan.subtitle, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Clean hairline separator
        dc.setColor(COL_HAIRLINE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine((w * 0.22).toNumber(), (h * 0.68).toNumber(), (w * 0.78).toNumber(), (h * 0.68).toNumber());

        // Padlock icon + menu hint
        drawPadlockIcon(dc, cx, (h * 0.76).toNumber(), StorageManager.isAutoTouchLockEnabled());
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.87).toNumber(), Graphics.FONT_XTINY, "UP: MENU", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // =========================================================================
    // SCREEN 2: ACTIVE SWIM INTERVAL - PAGE 1
    // =========================================================================
    private function drawActiveInterval(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var r = (w < h ? w : h) / 2;
        var step = _ctrl.getCurrentStep();

        // Top cyan/amber bezel arc + step title
        var accent = step.isDrill ? COL_AMBER : COL_CYAN;
        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(5);
        dc.drawArc(cx, cy, r - 8, Graphics.ARC_COUNTER_CLOCKWISE, 50, 130);
        dc.drawText(cx, (h * 0.13).toNumber(), Graphics.FONT_XTINY, step.title, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Hero interval distance using FONT_NUMBER_HOT (clean fit on FR165 390x390)
        var distStr = _ctrl.getIntervalDistanceM().toString();
        var targetStr = "/" + step.distanceMeters + "m";
        var bigFont = Graphics.FONT_NUMBER_HOT;
        var distW = dc.getTextWidthInPixels(distStr, bigFont);
        var suffixW = dc.getTextWidthInPixels(targetStr, Graphics.FONT_XTINY);
        var totalBlockW = distW + 8 + suffixW;
        var startX = cx - (totalBlockW / 2);
        var numY = (h * 0.32).toNumber();

        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(startX, numY, bigFont, distStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        var suffixX = startX + distW + 6;
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(suffixX, numY - 13, Graphics.FONT_XTINY, "m", Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(suffixX, numY + 13, Graphics.FONT_XTINY, targetStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        // Structured 2-column metric grid
        var divTopY = (h * 0.48).toNumber();
        var divBotY = (h * 0.72).toNumber();
        dc.setColor(COL_BLUE_DIV, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine((w * 0.08).toNumber(), divTopY, (w * 0.92).toNumber(), divTopY);
        dc.drawLine((w * 0.14).toNumber(), divBotY, (w * 0.86).toNumber(), divBotY);
        dc.drawLine(cx, divTopY, cx, divBotY);

        var leftCx = (w * 0.29).toNumber();
        var rightCx = (w * 0.71).toNumber();
        var valY = (h * 0.56).toNumber();
        var lblY = (h * 0.66).toNumber();

        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftCx, valY, Graphics.FONT_SMALL, formatMinSec(_ctrl.getIntervalElapsedSec()), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftCx, lblY, Graphics.FONT_XTINY, "INT TIME", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var paceText = step.isDrill ? "DRILL" : formatPace(_ctrl.getIntervalPaceSecPer100());
        var paceLbl = step.isDrill ? "LAP END" : "/100m";
        dc.setColor(step.isDrill ? COL_AMBER : COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightCx, valY, Graphics.FONT_SMALL, paceText, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightCx, lblY, Graphics.FONT_XTINY, paceLbl, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Bottom Heart Rate + 5-segment HR Zone Arc
        var hr = _ctrl.getCurrentHr();
        var hrStr = (hr > 0) ? hr.toString() : "--";
        var hrY = (h * 0.81).toNumber();
        var hrW = dc.getTextWidthInPixels(hrStr, Graphics.FONT_SMALL);
        drawHeartIcon(dc, cx - (hrW / 2) - 14, hrY, COL_HEART);
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 8, hrY, Graphics.FONT_SMALL, hrStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        drawHrZoneArc(dc, cx, cy, r - 9, _ctrl.getCurrentHrZone());
    }

    // =========================================================================
    // SCREEN 2B: SESSION OVERVIEW - PAGE 2 (Calibrated for FR165 5.2.0 fonts)
    // =========================================================================
    private function drawSessionOverview(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var r = (w < h ? w : h) / 2;
        var plan = _ctrl.getPlan();

        // Top arc + title
        dc.setColor(COL_CYAN, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(5);
        dc.drawArc(cx, cy, r - 8, Graphics.ARC_COUNTER_CLOCKWISE, 50, 130);
        dc.drawText(cx, (h * 0.13).toNumber(), Graphics.FONT_XTINY, "SESSION TOTAL", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Total distance in FONT_NUMBER_MEDIUM + compact "m" suffix (zero overlap)
        var totalDist = _ctrl.getMeasuredDistanceM() + _ctrl.getDrillDistanceM();
        drawHeroMeters(dc, cx, (h * 0.28).toNumber(), totalDist.toString(), Graphics.FONT_NUMBER_MEDIUM);

        // Plan & step progress cleanly separated below hero distance
        var stepLine = "PLAN " + plan.totalMeters + "m • " + (_ctrl.getStepIndex() + 1) + "/" + plan.steps.size();
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.41).toNumber(), Graphics.FONT_XTINY, stepLine, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Structured 2-column grid with generous vertical clearance
        var divTopY = (h * 0.48).toNumber();
        var divBotY = (h * 0.74).toNumber();
        dc.setColor(COL_BLUE_DIV, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine((w * 0.08).toNumber(), divTopY, (w * 0.92).toNumber(), divTopY);
        dc.drawLine((w * 0.14).toNumber(), divBotY, (w * 0.86).toNumber(), divBotY);
        dc.drawLine(cx, divTopY, cx, divBotY);

        var leftCx = (w * 0.29).toNumber();
        var rightCx = (w * 0.71).toNumber();
        var valY = (h * 0.56).toNumber();
        var lblY = (h * 0.67).toNumber();

        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftCx, valY, Graphics.FONT_SMALL, formatMinSec(_ctrl.getTotalElapsedSec()), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftCx, lblY, Graphics.FONT_XTINY, "TIME", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightCx, valY, Graphics.FONT_SMALL, formatPace(_ctrl.getOverallPaceSecPer100()), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightCx, lblY, Graphics.FONT_XTINY, "AVG /100", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Bottom HR summary
        var avgHr = _ctrl.getAvgHr();
        var maxHr = _ctrl.getMaxHr();
        var hrLine = "HR " + ((avgHr > 0) ? avgHr.toString() : "--") + " / MAX " + ((maxHr > 0) ? maxHr.toString() : "--");
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.83).toNumber(), Graphics.FONT_XTINY, hrLine, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // =========================================================================
    // SCREEN 3: REST COUNTDOWN
    // =========================================================================
    private function drawRestCountdown(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var r = (w < h ? w : h) / 2;

        var total = _ctrl.getRestTotalSec();
        var rem = _ctrl.getRestRemainingSec();
        var isWarning = (total > 0 && rem <= 5);
        var ringColor = isWarning ? COL_RED : COL_AMBER;

        // Background dim ring
        dc.setColor(COL_AMBER_DIM, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(10);
        dc.drawCircle(cx, cy, r - 12);

        // Active depleting progress ring (clockwise from 12 o'clock)
        if (total > 0 && rem > 0) {
            var frac = rem.toFloat() / total.toFloat();
            if (frac > 1.0f) { frac = 1.0f; }
            var sweep = (frac * 360.0f).toNumber();
            if (sweep > 0) {
                dc.setColor(ringColor, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(10);
                if (sweep >= 360) {
                    dc.drawCircle(cx, cy, r - 12);
                } else {
                    var endDeg = 90 - sweep;
                    if (endDeg < 0) { endDeg += 360; }
                    dc.drawArc(cx, cy, r - 12, Graphics.ARC_CLOCKWISE, 90, endDeg);
                }
            }
        }

        // Top label: "REST" (or "GET READY" in final 3s)
        var topLabel = (total > 0 && rem <= 3) ? "GET READY" : "REST";
        dc.setColor(ringColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.23).toNumber(), Graphics.FONT_SMALL, topLabel, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Large countdown numeral using FONT_NUMBER_HOT
        var dispSec = (total > 0) ? rem : _ctrl.getRestElapsedSec();
        dc.setColor(ringColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.46).toNumber(), Graphics.FONT_NUMBER_HOT, formatMinSec(dispSec), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Heart Rate Recovery line
        var curHr = _ctrl.getCurrentHr();
        var peakHr = _ctrl.getRestStartHr();
        var hrRecStr = "HR --";
        if (curHr > 0) {
            if (peakHr > 0) {
                var delta = curHr - peakHr;
                var sign = (delta > 0) ? "+" : "";
                hrRecStr = "HR " + curHr + " (" + sign + delta + ")";
            } else {
                hrRecStr = "HR " + curHr;
            }
        }
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.67).toNumber(), Graphics.FONT_TINY, hrRecStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Bottom cyan preview
        var nextStep = _ctrl.getNextStep();
        var nextText = (nextStep != null) ? ("NEXT: " + nextStep.shortLabel) : "FINAL SET DONE";
        dc.setColor(COL_CYAN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.80).toNumber(), Graphics.FONT_XTINY, nextText, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // =========================================================================
    // SCREEN 4: PAUSED OVERLAY
    // =========================================================================
    private function drawPausedOverlay(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var r = (w < h ? w : h) / 2;

        dc.setColor(COL_AMBER, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(8);
        dc.drawCircle(cx, cy, r - 10);

        dc.setColor(COL_AMBER, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.23).toNumber(), Graphics.FONT_SMALL, "PAUSED", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var totalDist = _ctrl.getMeasuredDistanceM() + _ctrl.getDrillDistanceM();
        drawHeroMeters(dc, cx, (h * 0.41).toNumber(), totalDist.toString(), Graphics.FONT_NUMBER_MEDIUM);

        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.57).toNumber(), Graphics.FONT_SMALL, formatMinSec(_ctrl.getTotalElapsedSec()), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(COL_CYAN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.72).toNumber(), Graphics.FONT_XTINY, "START: MENU / SAVE", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.82).toNumber(), Graphics.FONT_XTINY, "BACK: RESUME", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // =========================================================================
    // SCREEN 5: SESSION SUMMARY (Structured 2x2 Grid, Zero Overlap)
    // =========================================================================
    private function drawSummary(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var r = (w < h ? w : h) / 2;
        var sum = _ctrl.getSummary();

        // Top green arc + status
        dc.setColor(COL_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(5);
        dc.drawArc(cx, cy, r - 8, Graphics.ARC_COUNTER_CLOCKWISE, 50, 130);
        dc.drawText(cx, (h * 0.12).toNumber(), Graphics.FONT_XTINY, sum.savedToFit ? "SWIM SAVED" : "SWIM DONE", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Hero distance using FONT_NUMBER_MEDIUM (clean clearance above workout name)
        drawHeroMeters(dc, cx, (h * 0.25).toNumber(), sum.combinedDistanceM.toString(), Graphics.FONT_NUMBER_MEDIUM);

        // Workout name
        dc.setColor(COL_CYAN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.37).toNumber(), Graphics.FONT_XTINY, sum.workoutName, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Structured 2x2 summary grid
        var gridTop = (h * 0.43).toNumber();
        var gridMid = (h * 0.60).toNumber();
        var gridBot = (h * 0.77).toNumber();
        dc.setColor(COL_HAIRLINE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine((w * 0.08).toNumber(), gridTop, (w * 0.92).toNumber(), gridTop);
        dc.drawLine((w * 0.08).toNumber(), gridMid, (w * 0.92).toNumber(), gridMid);
        dc.drawLine((w * 0.16).toNumber(), gridBot, (w * 0.84).toNumber(), gridBot);
        dc.drawLine(cx, gridTop, cx, gridBot);

        var leftCx = (w * 0.29).toNumber();
        var rightCx = (w * 0.71).toNumber();

        // Row 1: TIME | AVG /100
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftCx, (h * 0.49).toNumber(), Graphics.FONT_TINY, formatMinSec(sum.totalElapsedSec), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftCx, (h * 0.56).toNumber(), Graphics.FONT_XTINY, "TIME", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightCx, (h * 0.49).toNumber(), Graphics.FONT_TINY, formatPace(sum.avgPaceSecPer100), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightCx, (h * 0.56).toNumber(), Graphics.FONT_XTINY, "AVG /100", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Row 2: STEPS | HR AVG/MAX
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftCx, (h * 0.66).toNumber(), Graphics.FONT_TINY, sum.stepsCompleted + "/" + sum.totalSteps, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        var stepLbl = (sum.drillDistanceM > 0) ? ("DRILL " + sum.drillDistanceM + "m") : "STEPS";
        dc.drawText(leftCx, (h * 0.73).toNumber(), Graphics.FONT_XTINY, stepLbl, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var hrPair = ((sum.avgHr > 0) ? sum.avgHr.toString() : "--") + "/" + ((sum.maxHr > 0) ? sum.maxHr.toString() : "--");
        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightCx, (h * 0.66).toNumber(), Graphics.FONT_TINY, hrPair, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightCx, (h * 0.73).toNumber(), Graphics.FONT_XTINY, "HR AVG/MAX", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Bottom exit cue comfortably inside circular safe zone
        dc.setColor(COL_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.86).toNumber(), Graphics.FONT_XTINY, "START: DONE", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // =========================================================================
    // CUSTOM VECTOR & TYPOGRAPHY HELPERS
    // =========================================================================

    private function drawHeroMeters(dc as Dc, cx as Number, y as Number, numStr as String, numFont as Graphics.FontType) as Void {
        var numW = dc.getTextWidthInPixels(numStr, numFont);
        var unitW = dc.getTextWidthInPixels("m", Graphics.FONT_SMALL);
        var totalW = numW + 4 + unitW;
        var startX = cx - (totalW / 2);

        dc.setColor(COL_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(startX, y, numFont, numStr, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(startX + numW + 4, y + 6, Graphics.FONT_SMALL, "m", Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function fitTextFont(dc as Dc, text as String, maxWidth as Number, preferred as Graphics.FontType) as Graphics.FontType {
        if (dc.getTextWidthInPixels(text, preferred) <= maxWidth) {
            return preferred;
        }
        if (dc.getTextWidthInPixels(text, Graphics.FONT_SMALL) <= maxWidth) {
            return Graphics.FONT_SMALL;
        }
        if (dc.getTextWidthInPixels(text, Graphics.FONT_TINY) <= maxWidth) {
            return Graphics.FONT_TINY;
        }
        return Graphics.FONT_XTINY;
    }

    private function drawHrZoneArc(dc as Dc, cx as Number, cy as Number, radius as Number, activeZone as Number) as Void {
        var colors = [0x8A949E, 0x1E88E5, 0x25E066, 0x24D8FF, 0xFF3B30] as Array<Number>;
        var segStart = [224, 243, 262, 281, 300] as Array<Number>;
        var segEnd   = [239, 258, 277, 296, 316] as Array<Number>;

        for (var i = 0; i < 5; i++) {
            var isAct = (activeZone == (i + 1));
            dc.setColor(colors[i], Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(isAct ? 10 : 5);
            dc.drawArc(cx, cy, radius, Graphics.ARC_COUNTER_CLOCKWISE, segStart[i], segEnd[i]);
        }
    }

    private function drawHeartIcon(dc as Dc, x as Number, y as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x - 4, y - 3, 4);
        dc.fillCircle(x + 4, y - 3, 4);
        dc.fillPolygon([
            [x - 8, y - 1],
            [x + 8, y - 1],
            [x, y + 8]
        ]);
    }

    private function drawMiniSwimmerIcon(dc as Dc, x as Number, y as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x + 5, y - 4, 3);
        dc.setPenWidth(2);
        dc.drawLine(x - 6, y + 1, x + 2, y - 3);
        dc.drawLine(x - 8, y + 5, x + 8, y + 5);
    }

    private function drawPadlockIcon(dc as Dc, cx as Number, cy as Number, locked as Boolean) as Void {
        dc.setColor(locked ? COL_WHITE : COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        if (locked) {
            dc.drawArc(cx, cy - 6, 6, Graphics.ARC_COUNTER_CLOCKWISE, 0, 180);
            dc.drawLine(cx - 6, cy - 6, cx - 6, cy - 1);
            dc.drawLine(cx + 6, cy - 6, cx + 6, cy - 1);
        } else {
            dc.drawArc(cx + 3, cy - 8, 6, Graphics.ARC_COUNTER_CLOCKWISE, 0, 180);
            dc.drawLine(cx + 9, cy - 8, cx + 9, cy - 1);
        }
        dc.fillRoundedRectangle(cx - 9, cy - 2, 18, 15, 3);
        dc.setColor(COL_BG, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy + 5, 2);
    }

    private function formatMinSec(totalSec as Number) as String {
        if (totalSec < 0) {
            totalSec = 0;
        }
        var mins = totalSec / 60;
        var secs = totalSec % 60;
        return mins.toString() + ":" + secs.format("%02d");
    }

    private function formatPace(secPer100 as Number) as String {
        if (secPer100 <= 0 || secPer100 > 900) {
            return "--:--";
        }
        var mins = secPer100 / 60;
        var secs = secPer100 % 60;
        return mins.toString() + ":" + secs.format("%02d");
    }
}
