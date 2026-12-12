import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.WatchUi;

class AquathlonView extends WatchUi.View {
    private var _model as AquathlonModel;

    // AMOLED native-grade palette for FR165 (390x390)
    private static const COL_BG = 0x000000;
    private static const COL_SURFACE = 0x161B22;
    private static const COL_LABEL = 0xCBD5E1;      // Crisp silver-white labels
    private static const COL_MUTED = 0x94A3B8;
    private static const COL_TEXT = 0xFFFFFF;
    private static const COL_RUN_GRID = 0xE11D48;   // Native FR165 Run crimson-red
    private static const COL_SWIM_GRID = 0x2563EB;  // Native FR165 Pool Swim cobalt-blue
    private static const COL_TRANS = 0xF59E0B;      // Transition amber
    private static const COL_GREEN = 0x22C55E;      // Ready / GPS Lock / Run badge
    private static const COL_CYAN = 0x06B6D4;       // Swim badge
    private static const COL_DANGER = 0xEF4444;     // GPS Wait / Red

    // 5-Zone HR arc colors (Z1 Gray, Z2 Blue, Z3 Green, Z4 Orange, Z5 Red)
    private static const ZONE_COLS = [0x9CA3AF, 0x38BDF8, 0x22C55E, 0xF97316, 0xEF4444] as Array<Number>;

    function initialize(model as AquathlonModel) {
        View.initialize();
        _model = model;
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;

        dc.setColor(COL_TEXT, COL_BG);
        dc.clear();

        var st = _model.state;
        if (st == AquathlonModel.STATE_READY) {
            drawReadyScreen(dc, w, h, cx);
        } else if (st == AquathlonModel.STATE_RUN1 || st == AquathlonModel.STATE_RUN2) {
            drawRunScreen(dc, w, h, cx, st == AquathlonModel.STATE_RUN1);
        } else if (st == AquathlonModel.STATE_T1 || st == AquathlonModel.STATE_T2) {
            drawTransitionScreen(dc, w, h, cx, st == AquathlonModel.STATE_T1);
        } else if (st == AquathlonModel.STATE_SWIM) {
            drawSwimScreen(dc, w, h, cx);
        } else if (st == AquathlonModel.STATE_SUMMARY) {
            drawSummaryScreen(dc, w, h, cx);
        }

        // Sleek top-pill toast only for in-leg events (Auto-Lap, GPS Lock, Manual Lap)
        var toast = _model.statusToast;
        if (toast != null) {
            drawTopToast(dc, w, h, cx, toast);
        }
    }

    // --- 1. Pre-Start Screen ---
    private function drawReadyScreen(dc as Dc, w as Number, h as Number, cx as Number) as Void {
        // Native-style GPS status arc along top bezel
        drawTopGpsArc(dc, w, h);

        drawGpsBadge(dc, cx, (h * 0.17).toNumber());

        dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.31).toNumber(), Graphics.FONT_SMALL, "AQUATHLON", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Clean horizontal divider
        drawColorDivider(dc, w, (h * 0.40).toNumber(), COL_SWIM_GRID, 0.16f);

        // Two-column config summary (Pool | Files)
        var leftX = (w * 0.30).toNumber();
        var rightX = (w * 0.70).toNumber();

        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftX, (h * 0.48).toNumber(), Graphics.FONT_XTINY, "POOL", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(rightX, (h * 0.48).toNumber(), Graphics.FONT_XTINY, "FILES", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftX, (h * 0.58).toNumber(), Graphics.FONT_SMALL, _model.formatPoolLabel(), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(rightX, (h * 0.58).toNumber(), Graphics.FONT_SMALL, _model.saveTransitions ? "5 FIT" : "3 FIT", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        drawColorDivider(dc, w, (h * 0.67).toNumber(), COL_SWIM_GRID, 0.18f);

        var hr = _model.getCurrentHeartRate();
        var hrStr = (hr != null) ? ("HR " + hr.toString()) : "HR --";
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.75).toNumber(), Graphics.FONT_XTINY, hrStr + "  |  UP: Setup", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(COL_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.87).toNumber(), Graphics.FONT_XTINY, "START TO RACE", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // --- 2. Run 1 & Run 2 (Native FR165 2-Page Red Grid Layout) ---
    private function drawRunScreen(dc as Dc, w as Number, h as Number, cx as Number, isRun1 as Boolean) as Void {
        var page = _model.runPage;
        drawPageDots(dc, w, h, 2, page);
        drawGpsDot(dc, w, h);

        var topLineY = (h * 0.40).toNumber();
        var botLineY = (h * 0.67).toNumber();

        // Top Field: TIMER (using FONT_NUMBER_MEDIUM so it never crowds the red divider)
        var legLabel = isRun1 ? "R1 TIMER" : "R2 TIMER";
        dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.13).toNumber(), Graphics.FONT_XTINY, legLabel, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.27).toNumber(), Graphics.FONT_NUMBER_MEDIUM, formatDuration(_model.getLegElapsedMs()), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Native FR165 crimson-red T-grid dividers (2px crisp)
        dc.setColor(COL_RUN_GRID, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine((w * 0.08).toNumber(), topLineY, (w * 0.92).toNumber(), topLineY);
        dc.drawLine((w * 0.12).toNumber(), botLineY, (w * 0.88).toNumber(), botLineY);
        dc.drawLine(cx, topLineY, cx, botLineY);
        dc.setPenWidth(1);

        var leftX = (w * 0.29).toNumber();
        var rightX = (w * 0.71).toNumber();
        var midLabelY = (h * 0.47).toNumber();
        var midValY = (h * 0.58).toNumber();

        // Middle-Left (both pages): DISTANCE (km)
        var distKm = _model.getLegDistanceM() / 1000.0f;
        dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftX, midLabelY, Graphics.FONT_XTINY, "DIST", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftX, midValY, Graphics.FONT_NUMBER_MILD, distKm.format("%.2f"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        if (page == 0) {
            // Page 1: Middle-Right = PACE, Bottom = Heart + HR + 5-Zone Gauge Arc
            var paceSec = _model.getRunPaceSecPerKm();
            var paceStr = (paceSec != null) ? formatPace(paceSec) : "0:00";
            dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
            dc.drawText(rightX, midLabelY, Graphics.FONT_XTINY, "PACE", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(rightX, midValY, Graphics.FONT_NUMBER_MILD, paceStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            var hr = _model.getCurrentHeartRate();
            var hrStr = (hr != null) ? hr.toString() : "--";
            var hrY = (h * 0.78).toNumber();
            var hrW = dc.getTextWidthInPixels(hrStr, Graphics.FONT_NUMBER_MILD);
            drawHeartIcon(dc, cx - (hrW / 2) - 16, hrY);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx + 8, hrY, Graphics.FONT_NUMBER_MILD, hrStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            drawHrZoneArc(dc, w, h, _model.getHrZoneIndex(hr));
        } else {
            // Page 2: Middle-Right = LAP DIST, Bottom = LAP PACE
            var lapDistKm = _model.getLapDistanceM() / 1000.0f;
            dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
            dc.drawText(rightX, midLabelY, Graphics.FONT_XTINY, "LAP", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(rightX, midValY, Graphics.FONT_NUMBER_MILD, lapDistKm.format("%.2f"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            var lapPaceSec = _model.getLapPaceSecPerKm();
            var lapPaceStr = (lapPaceSec != null) ? formatPace(lapPaceSec) : "0:00";
            dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.74).toNumber(), Graphics.FONT_XTINY, "LAP PACE", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.85).toNumber(), Graphics.FONT_NUMBER_MILD, lapPaceStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    // --- 3. Transition 1 & Transition 2 (Structured Native Amber Grid) ---
    private function drawTransitionScreen(dc as Dc, w as Number, h as Number, cx as Number, isT1 as Boolean) as Void {
        // Subtle amber top accent arc
        drawTopAccentArc(dc, w, h, COL_TRANS);

        var topLineY = (h * 0.42).toNumber();
        var botLineY = (h * 0.68).toNumber();

        // Top Field: T1/T2 Timer
        var title = isT1 ? "T1" : "T2";
        dc.setColor(COL_TRANS, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.14).toNumber(), Graphics.FONT_XTINY, title, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.28).toNumber(), Graphics.FONT_NUMBER_MEDIUM, formatDuration(_model.getLegElapsedMs()), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Native-style amber T-grid dividers matching Run's grid architecture
        dc.setColor(COL_TRANS, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine((w * 0.08).toNumber(), topLineY, (w * 0.92).toNumber(), topLineY);
        dc.drawLine((w * 0.12).toNumber(), botLineY, (w * 0.88).toNumber(), botLineY);
        dc.drawLine(cx, topLineY, cx, botLineY);
        dc.setPenWidth(1);

        var leftX = (w * 0.29).toNumber();
        var rightX = (w * 0.71).toNumber();
        var midLabelY = (h * 0.49).toNumber();
        var midValY = (h * 0.60).toNumber();

        // Middle-Left: TOTAL race time
        dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftX, midLabelY, Graphics.FONT_XTINY, "TOTAL", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftX, midValY, Graphics.FONT_NUMBER_MILD, formatDuration(_model.getTotalRaceMs()), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Middle-Right: Previous leg time
        var prevLabel = isT1
            ? ("RUN 1 | " + (_model.r1DistM / 1000.0f).format("%.2f") + "km")
            : ("SWIM | " + _model.swimDistM.toNumber().toString() + "m");
        var prevTime = isT1 ? formatDuration(_model.r1TimeMs) : formatDuration(_model.swimTimeMs);
        dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightX, midLabelY, Graphics.FONT_XTINY, prevLabel, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightX, midValY, Graphics.FONT_NUMBER_MILD, prevTime, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Bottom Field: T1 shows HR + next cue, T2 shows auto-sized GPS Lock pill + next cue
        if (isT1) {
            var hr = _model.getCurrentHeartRate();
            var hrStr = (hr != null) ? hr.toString() : "--";
            var hrY = (h * 0.77).toNumber();
            var hrW = dc.getTextWidthInPixels(hrStr, Graphics.FONT_SMALL);
            drawHeartIcon(dc, cx - (hrW / 2) - 14, hrY);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx + 6, hrY, Graphics.FONT_SMALL, hrStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            dc.setColor(COL_TRANS, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.89).toNumber(), Graphics.FONT_XTINY, "LAP > SWIM", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            drawGpsBadge(dc, cx, (h * 0.77).toNumber());
            dc.setColor(COL_TRANS, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.89).toNumber(), Graphics.FONT_XTINY, "LAP > RUN 2", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    // --- 4. Pool Swim (Native FR165 3-Page Blue Divider Layout — Zero Overlap) ---
    private function drawSwimScreen(dc as Dc, w as Number, h as Number, cx as Number) as Void {
        var page = _model.swimPage;
        drawPageDots(dc, w, h, 3, page);

        var distM = _model.getLegDistanceM().toNumber();
        var legTimeStr = formatDuration(_model.getLegElapsedMs());
        var lenCount = _model.getSwimLengthCount();
        var distLabel = (lenCount > 0) ? ("DIST | " + lenCount.toString() + " LEN") : "DIST";
        var distanceLabel = (lenCount > 0) ? ("DISTANCE | " + lenCount.toString() + " LEN") : "DISTANCE";

        if (page == 0) {
            // Swim Page 1: DISTANCE / TIME / PACE (manual length count)
            var line1Y = (h * 0.32).toNumber();
            var line2Y = (h * 0.68).toNumber();

            dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.13).toNumber(), Graphics.FONT_XTINY, distLabel, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.24).toNumber(), Graphics.FONT_NUMBER_MILD, (distM > 0) ? distM.toString() : "--", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            drawColorDivider(dc, w, line1Y, COL_SWIM_GRID, 0.10f);

            dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.39).toNumber(), Graphics.FONT_XTINY, "TIME", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.54).toNumber(), Graphics.FONT_NUMBER_MEDIUM, legTimeStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            drawColorDivider(dc, w, line2Y, COL_SWIM_GRID, 0.10f);

            var pace100 = _model.getSwimAvgPaceSecPer100m();
            var paceStr = (pace100 != null) ? formatPace(pace100) : "0:00";
            dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.75).toNumber(), Graphics.FONT_XTINY, "PACE /100m", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.86).toNumber(), Graphics.FONT_NUMBER_MILD, paceStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else if (page == 1) {
            // Swim Page 2: TIMER / DISTANCE (2 spacious rows)
            var midY = (h * 0.50).toNumber();

            dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.19).toNumber(), Graphics.FONT_XTINY, "TIMER", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.35).toNumber(), Graphics.FONT_NUMBER_MEDIUM, legTimeStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            drawColorDivider(dc, w, midY, COL_SWIM_GRID, 0.08f);

            dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.59).toNumber(), Graphics.FONT_XTINY, distanceLabel, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.75).toNumber(), Graphics.FONT_NUMBER_MEDIUM, distM.toString(), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            // Swim Page 3: INT. AVG. HR / HEART RATE / INT. MAX. HR
            var line1Y = (h * 0.32).toNumber();
            var line2Y = (h * 0.68).toNumber();

            var avgHr = _model.getSwimAvgHr();
            var curHr = _model.getCurrentHeartRate();
            var maxHr = _model.getSwimMaxHr();

            dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.13).toNumber(), Graphics.FONT_XTINY, "AVG HR", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.24).toNumber(), Graphics.FONT_NUMBER_MILD, (avgHr != null) ? avgHr.toString() : "--", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            drawColorDivider(dc, w, line1Y, COL_SWIM_GRID, 0.10f);

            dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.39).toNumber(), Graphics.FONT_XTINY, "HEART RATE", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.54).toNumber(), Graphics.FONT_NUMBER_MEDIUM, (curHr != null) ? curHr.toString() : "--", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            drawColorDivider(dc, w, line2Y, COL_SWIM_GRID, 0.10f);

            dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.75).toNumber(), Graphics.FONT_XTINY, "MAX HR", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, (h * 0.86).toNumber(), Graphics.FONT_NUMBER_MILD, (maxHr != null) ? maxHr.toString() : "--", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.94).toNumber(), Graphics.FONT_XTINY, "LAP=LEN | START=MENU", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // --- 5. Summary Screen ---
    private function drawSummaryScreen(dc as Dc, w as Number, h as Number, cx as Number) as Void {
        drawTopAccentArc(dc, w, h, COL_GREEN);

        dc.setColor(COL_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.13).toNumber(), Graphics.FONT_XTINY, "COMPLETE", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.24).toNumber(), Graphics.FONT_NUMBER_MILD, formatDuration(_model.getTotalRaceMs()), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        drawColorDivider(dc, w, (h * 0.33).toNumber(), COL_GREEN, 0.16f);

        var leftX = (w * 0.17).toNumber();
        var rightX = (w * 0.83).toNumber();
        var startY = (h * 0.40).toNumber();
        var stepY = (h * 0.092).toNumber();

        drawSplitRow(dc, leftX, rightX, startY,             "R1", (_model.r1DistM / 1000.0f).format("%.2f") + "km  " + formatDuration(_model.r1TimeMs), COL_GREEN);
        drawSplitRow(dc, leftX, rightX, startY + stepY,     "T1", formatDuration(_model.t1TimeMs), COL_TRANS);
        drawSplitRow(dc, leftX, rightX, startY + stepY * 2, "SW", _model.swimDistM.toNumber().toString() + "m  " + formatDuration(_model.swimTimeMs), COL_CYAN);
        drawSplitRow(dc, leftX, rightX, startY + stepY * 3, "T2", formatDuration(_model.t2TimeMs), COL_TRANS);
        drawSplitRow(dc, leftX, rightX, startY + stepY * 4, "R2", (_model.r2DistM / 1000.0f).format("%.2f") + "km  " + formatDuration(_model.r2TimeMs), COL_GREEN);

        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.89).toNumber(), Graphics.FONT_XTINY, "START: DONE", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // --- Shared Visual Helpers (Dynamic Font Metrics — Zero Clipping) ---

    private function drawColorDivider(dc as Dc, w as Number, y as Number, col as Number, marginRatio as Float) as Void {
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine((w * marginRatio).toNumber(), y, (w * (1.0f - marginRatio)).toNumber(), y);
        dc.setPenWidth(1);
    }

    private function drawTopAccentArc(dc as Dc, w as Number, h as Number, col as Number) as Void {
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(5);
        dc.drawArc(w / 2, h / 2, (w / 2) - 5, Graphics.ARC_CLOCKWISE, 125, 55);
        dc.setPenWidth(1);
    }

    private function drawTopGpsArc(dc as Dc, w as Number, h as Number) as Void {
        var q = _model.gpsQuality;
        var col = COL_DANGER;
        if (q == Position.QUALITY_GOOD || q == Position.QUALITY_USABLE) {
            col = COL_GREEN;
        } else if (q == Position.QUALITY_POOR) {
            col = COL_TRANS;
        }
        drawTopAccentArc(dc, w, h, col);
    }

    private function drawPageDots(dc as Dc, w as Number, h as Number, total as Number, activeIdx as Number) as Void {
        var x = (w * 0.055).toNumber();
        var spacing = 14;
        var startY = (h / 2) - (((total - 1) * spacing) / 2);
        for (var i = 0; i < total; i++) {
            var y = startY + (i * spacing);
            if (i == activeIdx) {
                dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, 4);
            } else {
                dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
                dc.drawCircle(x, y, 3);
            }
        }
    }

    private function drawHrZoneArc(dc as Dc, w as Number, h as Number, activeZone as Number) as Void {
        var cx = w / 2;
        var cy = h / 2;
        var r = (w / 2) - 10;

        var starts = [220, 241, 262, 283, 304] as Array<Number>;
        var ends   = [237, 258, 279, 300, 321] as Array<Number>;

        for (var i = 0; i < 5; i++) {
            dc.setColor(ZONE_COLS[i], Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth((i == activeZone) ? 10 : 5);
            dc.drawArc(cx, cy, r, Graphics.ARC_COUNTER_CLOCKWISE, starts[i], ends[i]);
        }
        dc.setPenWidth(1);
    }

    private function drawHeartIcon(dc as Dc, x as Number, y as Number) as Void {
        dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x - 4, y - 3, 5);
        dc.fillCircle(x + 4, y - 3, 5);
        dc.fillPolygon([[x - 9, y - 1], [x + 9, y - 1], [x, y + 9]]);
    }

    private function drawSplitRow(
        dc as Dc,
        leftX as Number,
        rightX as Number,
        y as Number,
        tag as String,
        val as String,
        tagCol as Number
    ) as Void {
        dc.setColor(tagCol, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftX, y, Graphics.FONT_XTINY, tag, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightX, y, Graphics.FONT_XTINY, val, Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawGpsDot(dc as Dc, w as Number, h as Number) as Void {
        var q = _model.gpsQuality;
        var col = COL_DANGER;
        if (q == Position.QUALITY_GOOD || q == Position.QUALITY_USABLE) {
            col = COL_GREEN;
        } else if (q == Position.QUALITY_POOR) {
            col = COL_TRANS;
        }
        var x = (w * 0.08).toNumber();
        var y = (h * 0.13).toNumber();
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, 4);
        dc.setColor(COL_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + 10, y, Graphics.FONT_XTINY, "GPS", Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Auto-sized GPS badge using real text dimensions so dot & text never collide
    private function drawGpsBadge(dc as Dc, cx as Number, y as Number) as Void {
        var q = _model.gpsQuality;
        var col = COL_DANGER;
        var label = "GPS WAIT";
        if (q == Position.QUALITY_GOOD) {
            col = COL_GREEN;
            label = "GPS LOCK";
        } else if (q == Position.QUALITY_USABLE) {
            col = COL_GREEN;
            label = "GPS OK";
        } else if (q == Position.QUALITY_POOR) {
            col = COL_TRANS;
            label = "GPS POOR";
        }

        var tw = dc.getTextWidthInPixels(label, Graphics.FONT_XTINY);
        var th = dc.getFontHeight(Graphics.FONT_XTINY);
        var dotR = 5;
        var padX = 16;
        var dotGap = 10;
        var contentW = (dotR * 2) + dotGap + tw;
        var pillW = contentW + (padX * 2);
        var pillH = th + 10;

        dc.setColor(COL_SURFACE, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(cx - (pillW / 2), y - (pillH / 2), pillW, pillH, pillH / 2);

        var startX = cx - (contentW / 2);
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(startX + dotR, y, dotR);
        dc.drawText(startX + (dotR * 2) + dotGap, y, Graphics.FONT_XTINY, label, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Sleek compact top pill toast (never covers center numbers)
    private function drawTopToast(dc as Dc, w as Number, h as Number, cx as Number, msg as String) as Void {
        var tw = dc.getTextWidthInPixels(msg, Graphics.FONT_XTINY);
        var th = dc.getFontHeight(Graphics.FONT_XTINY);
        var pillW = tw + 30;
        var pillH = th + 10;
        var y = (h * 0.06).toNumber();

        dc.setColor(COL_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(cx - (pillW / 2), y - (pillH / 2), pillW, pillH, pillH / 2);
        dc.setColor(COL_BG, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, y, Graphics.FONT_XTINY, msg, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function formatDuration(ms as Number) as String {
        var totalSec = ms / 1000;
        var hrs = totalSec / 3600;
        var mins = (totalSec % 3600) / 60;
        var secs = totalSec % 60;
        if (hrs > 0) {
            return hrs.toString() + ":" + mins.format("%02d") + ":" + secs.format("%02d");
        }
        return mins.toString() + ":" + secs.format("%02d");
    }

    private function formatPace(secTotal as Number) as String {
        if (secTotal <= 0 || secTotal > 3599) {
            return "--:--";
        }
        var mins = secTotal / 60;
        var secs = secTotal % 60;
        return mins.toString() + ":" + secs.format("%02d");
    }
}
