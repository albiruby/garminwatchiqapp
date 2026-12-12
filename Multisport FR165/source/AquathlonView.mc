import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Position;
import Toybox.WatchUi;

// HUD style: a thin progress ring on the bezel and, on every race screen, the same bands:
// title, hero number, status line, a pair of values split by a hairline, footer.
class AquathlonView extends WatchUi.View {
    private var _model as AquathlonModel;
    private var _text as AquathlonText;
    private var _lay as AquathlonLayout;

    // AMOLED palette for FR165 (390x390): neutral greys plus one accent per leg.
    private static const COL_BG = 0x000000;
    private static const COL_SURFACE = 0x161B22;
    private static const COL_LABEL = 0x9E9E9E;
    private static const COL_TEXT = 0xFFFFFF;
    private static const COL_TRACK = 0x3A3A3A;
    private static const COL_RUN = 0x4FD1C5;
    private static const COL_SWIM = 0x4DA6FF;
    private static const COL_TRANS = 0xFF8A3D;
    private static const COL_GREEN = 0x2EE56B;
    private static const COL_DANGER = 0xFF3B30;

    // 5-zone HR colors (Z1 gray, Z2 blue, Z3 green, Z4 orange, Z5 red)
    private static const ZONE_COLS = [0x9CA3AF, 0x38BDF8, 0x22C55E, 0xF97316, 0xEF4444] as Array<Number>;

    // Vertical centre of each band, as a share of the screen height.
    private static const Y_TITLE = 0.15f;
    private static const Y_HERO = 0.315f;
    private static const Y_STATUS = 0.47f;
    private static const Y_PAIR = 0.625f;
    private static const Y_PAIR_LABEL = 0.755f;
    private static const Y_FOOTER = 0.875f;

    private static const RING_PEN = 6;
    private static const SWIM_HINT_MS = 3000;

    // Font ladders: the first font that fits the space is used.
    // Number fonts have digits and punctuation only, so text with letters uses the F_TEXT ladder.
    private static const F_HERO = [Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_MILD] as Array<Graphics.FontDefinition>;
    private static const F_VALUE = [Graphics.FONT_NUMBER_MILD, Graphics.FONT_LARGE, Graphics.FONT_MEDIUM] as Array<Graphics.FontDefinition>;
    private static const F_TEXT = [Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL] as Array<Graphics.FontDefinition>;
    private static const F_LABEL = [Graphics.FONT_XTINY] as Array<Graphics.FontDefinition>;

    function initialize(model as AquathlonModel, text as AquathlonText) {
        View.initialize();
        _model = model;
        _text = text;
        _lay = new AquathlonLayout();
    }

    function onLayout(dc as Dc) as Void {
        _lay.update(dc);
    }

    function onUpdate(dc as Dc) as Void {
        _lay.update(dc);
        dc.setColor(COL_TEXT, COL_BG);
        dc.clear();
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        var st = _model.state;
        if (st == AquathlonModel.STATE_READY) {
            drawReady(dc);
        } else if (st == AquathlonModel.STATE_RUN1 || st == AquathlonModel.STATE_RUN2) {
            drawRun(dc, st == AquathlonModel.STATE_RUN1);
        } else if (st == AquathlonModel.STATE_T1 || st == AquathlonModel.STATE_T2) {
            drawTransition(dc, st == AquathlonModel.STATE_T1);
        } else if (st == AquathlonModel.STATE_SWIM) {
            drawSwim(dc);
        } else if (st == AquathlonModel.STATE_SUMMARY) {
            drawSummary(dc);
        }
    }

    // --- 1. Ready: full ring in the GPS color ---
    private function drawReady(dc as Dc) as Void {
        var L = _lay;
        var gps = gpsColor();
        drawRing(dc, 1.0f, gps);
        drawHeader(dc, gpsText(), gps, gps);

        L.centerText(dc, L.y(Y_HERO), _text.lblAquathlon, F_TEXT, COL_TEXT);

        var hr = _model.getCurrentHeartRate();
        var hrStr = "HR " + ((hr != null) ? hr.toString() : "--");
        L.centerFirstFit(dc, L.y(Y_STATUS), [hrStr + "  |  " + _text.lblUpSetup, _text.lblUpSetup] as Array<String>, Graphics.FONT_XTINY, COL_LABEL);

        drawPair(dc,
            _model.formatPoolLabel(), [_text.lblPool] as Array<String>,
            _model.saveTransitions ? "5 FIT" : "3 FIT", [_text.lblFiles] as Array<String>,
            COL_TEXT, F_TEXT);

        drawFooter(dc, _text.lblStart, COL_GREEN);
    }

    // --- 2. Run 1 & Run 2: ring = current kilometre ---
    private function drawRun(dc as Dc, isRun1 as Boolean) as Void {
        var page = _model.runPage;
        drawRing(dc, _model.getLapDistanceM() / 1000.0f, COL_RUN);
        drawPageDots(dc, 2, page);

        var dist = AquathlonMath.formatKm(_model.getLegDistanceM());
        var distLabels = [_text.lblDist + " KM", _text.lblDist] as Array<String>;

        if (page == 0) {
            drawHeader(dc, isRun1 ? _text.lblRun1 : _text.lblRun2, COL_LABEL, gpsColor());
            drawHero(dc, AquathlonMath.formatDuration(_model.getLegElapsedMs()));
            drawHeartLine(dc);
            drawPair(dc,
                dist, distLabels,
                AquathlonMath.formatPace(_model.getRunPaceSecPerKm()), [_text.lblPace + " /KM", _text.lblPace] as Array<String>,
                COL_RUN, F_VALUE);
        } else {
            drawHeader(dc, _text.lblLapPace, COL_LABEL, gpsColor());
            drawHero(dc, AquathlonMath.formatPace(_model.getLapPaceSecPerKm()));
            drawHeartLine(dc);
            drawPair(dc,
                AquathlonMath.formatKm(_model.getLapDistanceM()), [_text.lblLap + " KM", _text.lblLap] as Array<String>,
                AquathlonMath.formatDuration(_model.getLegElapsedMs()), [_text.lblTime] as Array<String>,
                COL_RUN, F_VALUE);
        }

        drawFooter(dc, _text.lblTotal + " " + AquathlonMath.formatDuration(_model.getTotalRaceMs()), COL_LABEL);
    }

    // --- 3. T1 & T2: ring sweeps once a minute ---
    private function drawTransition(dc as Dc, isT1 as Boolean) as Void {
        var L = _lay;
        var legMs = _model.getLegElapsedMs();
        drawRing(dc, AquathlonMath.loopProgress(legMs, 60000), COL_TRANS);
        drawHeader(dc, isT1 ? "T1" : "T2", COL_TRANS, null);
        drawHero(dc, AquathlonMath.formatDuration(legMs));

        if (isT1) {
            drawHeartLine(dc);
        } else {
            drawDotLine(dc, L.y(Y_STATUS), gpsText(), gpsColor(), gpsColor());
        }

        // Previous leg: the distance is always shown; the leg name gets shorter when both do not fit.
        var prevName = isT1 ? _text.lblRun1 : _text.lblSwim;
        var prevTag = isT1 ? "R1" : "SW";
        var prevDist = isT1
            ? (AquathlonMath.formatKm(_model.r1DistM) + "km")
            : (_model.swimDistM.toNumber().toString() + "m");
        drawPair(dc,
            AquathlonMath.formatDuration(_model.getTotalRaceMs()), [_text.lblTotal] as Array<String>,
            AquathlonMath.formatDuration(isT1 ? _model.r1TimeMs : _model.swimTimeMs),
            [prevName + " " + prevDist, prevTag + " " + prevDist, prevDist] as Array<String>,
            COL_TRANS, F_VALUE);

        drawFooter(dc, isT1 ? _text.lblNextSwim : _text.lblNextRun2, COL_TRANS);
    }

    // --- 4. Pool swim: ring = current 100 m ---
    private function drawSwim(dc as Dc) as Void {
        var page = _model.swimPage;
        var distM = _model.getSwimDistanceWholeM();
        var legMs = _model.getLegElapsedMs();
        var legTimeStr = AquathlonMath.formatDuration(legMs);
        var lenCount = _model.getSwimLengthCount();

        drawRing(dc, AquathlonMath.loopProgress(distM, 100), COL_SWIM);
        drawPageDots(dc, 3, page);

        if (page == 0) {
            var title = _text.lblDist + ((lenCount > 0) ? (" | " + lenCount.toString() + " " + _text.lblLen) : "");
            drawHeader(dc, title, COL_LABEL, null);
            drawHero(dc, (distM > 0) ? distM.toString() : "--");
            drawHeartLine(dc);
            drawPair(dc,
                legTimeStr, [_text.lblTime] as Array<String>,
                AquathlonMath.formatPace(_model.getSwimAvgPaceSecPer100m()), [_text.lblPace100, "/100M"] as Array<String>,
                COL_SWIM, F_VALUE);
        } else if (page == 1) {
            drawHeader(dc, _text.lblTime, COL_LABEL, null);
            drawHero(dc, legTimeStr);
            drawHeartLine(dc);
            drawPair(dc,
                distM.toString(), [_text.lblDist + " M", _text.lblDist] as Array<String>,
                lenCount.toString(), [_text.lblLen] as Array<String>,
                COL_SWIM, F_VALUE);
        } else {
            var avgHr = _model.getSwimAvgHr();
            var curHr = _model.getCurrentHeartRate();
            var maxHr = _model.getSwimMaxHr();

            drawHeader(dc, _text.lblHeart, COL_LABEL, null);
            drawHero(dc, (curHr != null) ? curHr.toString() : "--");
            drawPair(dc,
                (avgHr != null) ? avgHr.toString() : "--", [_text.lblAvgHr] as Array<String>,
                (maxHr != null) ? maxHr.toString() : "--", [_text.lblMaxHr] as Array<String>,
                COL_SWIM, F_VALUE);
        }

        // Both button actions do not fit side by side inside the ring, so they take turns,
        // starting with LAP.
        var showMenuHint = (legMs / SWIM_HINT_MS) % 2 == 1;
        drawFooter(dc, showMenuHint ? _text.lblSwimHintMenu : _text.lblSwimHintLap, COL_LABEL);
    }

    // --- 5. Summary ---
    private function drawSummary(dc as Dc) as Void {
        var L = _lay;
        drawRing(dc, 1.0f, COL_GREEN);

        L.centerText(dc, L.y(0.13f), _text.lblComplete, F_LABEL, COL_GREEN);
        L.centerText(dc, L.y(0.235f), AquathlonMath.formatDuration(_model.getTotalRaceMs()), F_VALUE, COL_TEXT);
        L.hRule(dc, L.y(0.33f), 44, COL_TRACK, 2);

        var startY = L.y(0.405f);
        var stepY = L.y(0.09f);
        drawSplitRow(dc, startY, "R1", AquathlonModel.STATE_RUN1, AquathlonMath.formatKm(_model.r1DistM) + "km  " + AquathlonMath.formatDuration(_model.r1TimeMs), COL_RUN);
        drawSplitRow(dc, startY + stepY, "T1", AquathlonModel.STATE_T1, AquathlonMath.formatDuration(_model.t1TimeMs), COL_TRANS);
        drawSplitRow(dc, startY + stepY * 2, "SW", AquathlonModel.STATE_SWIM, _model.swimDistM.toNumber().toString() + "m  " + AquathlonMath.formatDuration(_model.swimTimeMs), COL_SWIM);
        drawSplitRow(dc, startY + stepY * 3, "T2", AquathlonModel.STATE_T2, AquathlonMath.formatDuration(_model.t2TimeMs), COL_TRANS);
        drawSplitRow(dc, startY + stepY * 4, "R2", AquathlonModel.STATE_RUN2, AquathlonMath.formatKm(_model.r2DistM) + "km  " + AquathlonMath.formatDuration(_model.r2TimeMs), COL_RUN);

        drawFooter(dc, _text.lblDone, COL_LABEL);
    }

    // A leg the race never reached shows "--"; the leg that was discarded says so.
    private function drawSplitRow(dc as Dc, y as Number, tag as String, legState as Number, value as String, tagCol as Number) as Void {
        var L = _lay;
        var shown = value;
        var valueCol = COL_TEXT;
        if (legState > _model.finalLeg) {
            shown = "--";
            valueCol = COL_LABEL;
        } else if (legState == _model.finalLeg && _model.finalLegDiscarded) {
            shown = _text.lblDiscarded;
            valueCol = COL_DANGER;
        }
        var inset = L.halfAt(y) - 34;
        var maxInset = L.x(0.33f);
        if (inset > maxInset) {
            inset = maxInset;
        }
        L.drawAt(dc, L.cx - inset, y, Graphics.FONT_XTINY, tag, tagCol, Graphics.TEXT_JUSTIFY_LEFT);
        L.drawAt(dc, L.cx + inset, y, Graphics.FONT_XTINY, shown, valueCol, Graphics.TEXT_JUSTIFY_RIGHT);
    }

    // --- HUD pieces ---

    // Thin ring on the bezel; the accent arc grows clockwise from 12 o'clock with a dot at its head.
    private function drawRing(dc as Dc, progress as Float, accent as Number) as Void {
        var L = _lay;
        var r = L.cx - RING_PEN - 1;
        dc.setPenWidth(RING_PEN);
        if (progress >= 0.999f) {
            dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(L.cx, L.cy, r);
        } else {
            dc.setColor(COL_TRACK, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(L.cx, L.cy, r);
            var sweep = (360.0f * progress).toNumber();
            if (sweep > 0) {
                var endDeg = (450 - sweep) % 360;
                dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
                dc.drawArc(L.cx, L.cy, r, Graphics.ARC_CLOCKWISE, 90, endDeg);
                var rad = endDeg * Math.PI / 180.0f;
                dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(L.cx + (r * Math.cos(rad)).toNumber(), L.cy - (r * Math.sin(rad)).toNumber(), RING_PEN);
            }
        }
        dc.setPenWidth(1);
    }

    // Title band. A toast takes the title's place, so it never covers other text.
    private function drawHeader(dc as Dc, title as String, color as Number, dotCol as Number?) as Void {
        var L = _lay;
        var y = L.y(Y_TITLE);
        var toast = _model.statusToast;
        if (toast != null) {
            drawToast(dc, y, toast);
        } else if (dotCol != null) {
            drawDotLine(dc, y, title, color, dotCol);
        } else {
            L.centerText(dc, y, title, F_LABEL, color);
        }
    }

    private function drawHero(dc as Dc, value as String) as Void {
        var L = _lay;
        var empty = value.equals("--") || value.equals("--:--");
        L.centerText(dc, L.y(Y_HERO), value, F_HERO, empty ? COL_LABEL : COL_TEXT);
    }

    // Heart icon, value and zone tag, centred as one group.
    private function drawHeartLine(dc as Dc) as Void {
        var L = _lay;
        var y = L.y(Y_STATUS);
        var font = Graphics.FONT_SMALL;
        var hr = _model.getCurrentHeartRate();
        var value = (hr != null) ? hr.toString() : "--";
        var zone = _model.getHrZoneIndex(hr);
        var tag = (zone >= 0) ? ("Z" + (zone + 1).toString()) : "";

        var tw = dc.getTextWidthInPixels(value, font);
        var tagW = (zone >= 0) ? (dc.getTextWidthInPixels(tag, font) + 12) : 0;
        var iconW = 18;
        var gap = 10;
        var startX = L.cx - ((iconW + gap + tw + tagW) / 2);

        drawHeartIcon(dc, startX + (iconW / 2), y);
        L.drawAt(dc, startX + iconW + gap, y, font, value, COL_TEXT, Graphics.TEXT_JUSTIFY_LEFT);
        if (zone >= 0) {
            L.drawAt(dc, startX + iconW + gap + tw + 12, y, font, tag, ZONE_COLS[zone], Graphics.TEXT_JUSTIFY_LEFT);
        }
    }

    // Two values split by a hairline, each with its label below; the right value takes the accent.
    // Labels are lists from long to short: the first one that fits is used.
    private function drawPair(dc as Dc, leftValue as String, leftLabels as Array<String>, rightValue as String, rightLabels as Array<String>, accent as Number, fonts as Array<Graphics.FontDefinition>) as Void {
        var L = _lay;
        var cellW = L.x(0.355f);
        var offset = (cellW / 2) + 8;
        var leftX = L.cx - offset;
        var rightX = L.cx + offset;

        dc.setColor(COL_TRACK, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(L.cx, L.y(0.565f), L.cx, L.y(0.785f));
        dc.setPenWidth(1);

        L.cellText(dc, leftX, L.y(Y_PAIR), leftValue, cellW, fonts, leftValue.equals("--:--") ? COL_LABEL : COL_TEXT);
        L.cellText(dc, rightX, L.y(Y_PAIR), rightValue, cellW, fonts, rightValue.equals("--:--") ? COL_LABEL : accent);
        L.cellFirstFit(dc, leftX, L.y(Y_PAIR_LABEL), leftLabels, cellW, Graphics.FONT_XTINY, COL_LABEL);
        L.cellFirstFit(dc, rightX, L.y(Y_PAIR_LABEL), rightLabels, cellW, Graphics.FONT_XTINY, COL_LABEL);
    }

    private function drawFooter(dc as Dc, text as String, color as Number) as Void {
        var L = _lay;
        L.centerText(dc, L.y(Y_FOOTER), text, F_LABEL, color);
    }

    private function gpsColor() as Number {
        var q = _model.gpsQuality;
        if (q == Position.QUALITY_GOOD || q == Position.QUALITY_USABLE) {
            return COL_GREEN;
        } else if (q == Position.QUALITY_POOR) {
            return COL_TRANS;
        }
        return COL_DANGER;
    }

    private function gpsText() as String {
        var q = _model.gpsQuality;
        if (q == Position.QUALITY_GOOD) {
            return _text.gpsLock;
        } else if (q == Position.QUALITY_USABLE) {
            return _text.gpsOk;
        } else if (q == Position.QUALITY_POOR) {
            return _text.gpsPoor;
        }
        return _text.gpsWait;
    }

    // Small status dot followed by text, centred as one group.
    private function drawDotLine(dc as Dc, y as Number, title as String, color as Number, dotCol as Number) as Void {
        var L = _lay;
        var font = Graphics.FONT_XTINY;
        var tw = dc.getTextWidthInPixels(title, font);
        var dotR = 5;
        var gap = 8;
        var total = (dotR * 2) + gap + tw;
        var startX = L.cx - (total / 2);
        dc.setColor(dotCol, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(startX + dotR, y, dotR);
        L.drawAt(dc, startX + (dotR * 2) + gap, y, font, title, color, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawPageDots(dc as Dc, total as Number, activeIdx as Number) as Void {
        var L = _lay;
        var x = L.cx - L.halfAt(L.cy) + 28;
        var spacing = 14;
        var startY = L.cy - (((total - 1) * spacing) / 2);
        for (var i = 0; i < total; i++) {
            var y = startY + (i * spacing);
            if (i == activeIdx) {
                dc.setColor(COL_TEXT, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, 4);
            } else {
                dc.setColor(COL_LABEL, Graphics.COLOR_TRANSPARENT);
                dc.drawCircle(x, y, 3);
            }
        }
    }

    private function drawHeartIcon(dc as Dc, x as Number, y as Number) as Void {
        dc.setColor(COL_DANGER, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x - 4, y - 3, 5);
        dc.fillCircle(x + 4, y - 3, 5);
        dc.fillPolygon([[x - 9, y - 1], [x + 9, y - 1], [x, y + 9]]);
    }

    // Toast pill in the title band, never wider than the visible circle there.
    private function drawToast(dc as Dc, y as Number, msg as String) as Void {
        var L = _lay;
        var font = Graphics.FONT_XTINY;
        var th = dc.getFontHeight(font);
        var pillH = th + 6;
        var maxW = 2 * L.halfAt(y - (pillH / 2)) - 32;
        var pillW = dc.getTextWidthInPixels(msg, font) + 28;
        if (pillW > maxW) {
            pillW = maxW;
        }

        dc.setColor(COL_SURFACE, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(L.cx - (pillW / 2), y - (pillH / 2), pillW, pillH, pillH / 2);
        L.drawAt(dc, L.cx, y, font, msg, COL_GREEN, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
