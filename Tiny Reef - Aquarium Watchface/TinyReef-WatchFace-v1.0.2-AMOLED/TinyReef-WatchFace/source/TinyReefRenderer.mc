import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time.Gregorian;

class TinyReefRenderer {
    private var _fontTime as Graphics.FontType;
    private var _fontTimeAod as Graphics.FontType;
    private var _fontSec as Graphics.FontType;
    private var _fontUi as Graphics.FontType;
    private var _fontMetric as Graphics.FontType;

    function initialize(
        fTime as Graphics.FontType,
        fTimeAod as Graphics.FontType,
        fSec as Graphics.FontType,
        fUi as Graphics.FontType,
        fMetric as Graphics.FontType
    ) {
        _fontTime = fTime;
        _fontTimeAod = fTimeAod;
        _fontSec = fSec;
        _fontUi = fUi;
        _fontMetric = fMetric;
    }

    // AMOLED Always-On Display (<10% active pixel budget, anti-burn-in shift per minute)
    function drawAod(dc as Dc, clockTime as System.ClockTime, dateStr as String) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var shiftX = ((clockTime.min % 5) - 2) * 4;
        var shiftY = (((clockTime.min / 5) % 3) - 1) * 3;

        dc.setColor(0x3B5F6B, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + shiftX, (h * 17) / 100 + shiftY, _fontUi, dateStr, Graphics.TEXT_JUSTIFY_CENTER);

        var timeStr = formatTime(clockTime);
        dc.setColor(0x7FA6B2, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + shiftX, (h * 25) / 100 + shiftY, _fontTimeAod, timeStr, Graphics.TEXT_JUSTIFY_CENTER);

        if (TinyReefSettings.aodStyle == TinyReefSettings.AOD_TIME_AND_FISH) {
            var px = (w >= 410) ? 3 : 2;
            var fishX = cx - (4 * px) + shiftX * 2;
            var fishY = (h * 52) / 100 + shiftY;
            TinyReefSprites.drawAodMiniFish(dc, fishX, fishY, px);
            dc.setColor(0x3B5F6B, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(fishX + 9 * px, fishY - 2 * px, px, px);
            dc.fillRectangle(fishX + 10 * px, fishY - 5 * px, px, px);
        }
    }

    // Full-View High-Power pixel aquarium watch face
    function drawActive(
        dc as Dc,
        clockTime as System.ClockTime,
        dateInfo as Gregorian.Info,
        dateStr as String,
        metrics as Dictionary<Symbol, Object or Null>,
        stepGoal as Number,
        tick as Number
    ) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var px = (w >= 440) ? 4 : 3;

        var stepsVal = (metrics[:steps] != null) ? (metrics[:steps] as Number) : 0;

        // Compute 5-stage step progress (1..5)
        var stage = 2;
        if (TinyReefSettings.stepReactive) {
            var safeGoal = (stepGoal > 0) ? stepGoal : 8000;
            var pct = (stepsVal * 100) / safeGoal;
            if (pct < 25) { stage = 1; }
            else if (pct < 50) { stage = 2; }
            else if (pct < 75) { stage = 3; }
            else if (pct < 100) { stage = 4; }
            else { stage = 5; }
        }

        var eventId = TinyReefThemes.getActiveEvent(dateInfo, TinyReefSettings.seasonalEvents);
        var pal = TinyReefThemes.getPalette(TinyReefSettings.aquariumTheme, clockTime.hour, stage, eventId);

        var yWave = (h * 11) / 100;
        var yBand1 = (h * 34) / 100;
        var yBand2 = (h * 45) / 100;
        var yBand3 = (h * 56) / 100;
        var yGravel = (h * 66) / 100;
        var gravelH = (h * 5) / 100;
        var yPocketTop = yGravel + gravelH;

        // 1. Stepped horizontal water bands
        dc.setColor(pal[:sky] as Number, Graphics.COLOR_BLACK);
        dc.fillRectangle(0, 0, w, yWave);

        dc.setColor(pal[:band0] as Number, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, yWave, w, yBand1 - yWave);

        dc.setColor(pal[:band1] as Number, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, yBand1, w, yBand2 - yBand1);

        dc.setColor(pal[:band2] as Number, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, yBand2, w, yBand3 - yBand2);

        dc.setColor(pal[:band3] as Number, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, yBand3, w, yGravel - yBand3);

        // 2. Wavy pixel waterline
        dc.setColor(pal[:wave] as Number, Graphics.COLOR_TRANSPARENT);
        for (var wx = 0; wx < w; wx += px * 2) {
            var wyOff = (((wx / (px * 4)) + (tick / 2)) % 2 == 0) ? 0 : px;
            dc.fillRectangle(wx, yWave + wyOff, px * 2, px);
        }

        // 3. Stage 4+ diagonal pixel sunlight shafts
        if (stage >= 4) {
            dc.setColor(pal[:ray] as Number, Graphics.COLOR_TRANSPARENT);
            for (var r = 0; r < 3; r += 1) {
                var rxBase = (w * (22 + r * 26)) / 100;
                for (var ry = yWave + px * 2; ry < yBand2; ry += px * 2) {
                    var dx = ((ry - yWave) / 3);
                    dc.fillRectangle(rxBase + dx, ry, px * 2, px);
                }
            }
        }

        // 4. Lower dark navy pocket + horizontal gravel shelf + curved bottom rim
        dc.setColor(pal[:pocketBg] as Number, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, yPocketTop, w, h - yPocketTop);

        drawGravelShelf(dc, w, yGravel, gravelH, px, pal);

        var rimThickness = (h * 6) / 100;
        var rimRadius = (w / 2) - (rimThickness / 2);
        dc.setColor(pal[:gravelMid] as Number, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(rimThickness);
        dc.drawArc(cx, h / 2, rimRadius, Graphics.ARC_COUNTER_CLOCKWISE, 200, 340);
        dc.setColor(pal[:gravelTop] as Number, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(px);
        dc.drawArc(cx, h / 2, rimRadius - (rimThickness / 2), Graphics.ARC_COUNTER_CLOCKWISE, 204, 336);
        dc.setPenWidth(1);

        // 5. Ornaments on horizontal gravel shelf
        var sway = ((tick / 3) % 2 == 0) ? 0 : (px / 2);
        TinyReefSprites.drawLeftOrnament(
            dc,
            TinyReefSettings.leftOrnament,
            (w * 20) / 100,
            yGravel + px,
            px,
            (stage >= 4),
            sway
        );
        TinyReefSprites.drawRightOrnament(
            dc,
            TinyReefSettings.rightOrnament,
            (w * 64) / 100,
            yGravel + px,
            px,
            (stage >= 4)
        );

        // 6. Rising pixel bubbles
        drawBubbles(dc, w, yWave, yGravel, px, stage, tick, pal, eventId);

        // 7. Selectable Fish (Slots 1..3) with separated swim lanes & initial phases
        var swimYBase = (stage == 1) ? ((h * 56) / 100) : ((h * 47) / 100);
        drawFishSlot(dc, TinyReefSettings.fishSlot1, 0, w, swimYBase, px, stage, tick);
        drawFishSlot(dc, TinyReefSettings.fishSlot2, 1, w, swimYBase + (stage == 1 ? 0 : 4 * px), px, stage, tick);
        drawFishSlot(dc, TinyReefSettings.fishSlot3, 2, w, swimYBase - (stage == 1 ? 0 : 4 * px), px, stage, tick);

        // 8. Bonus Step Creatures: Stage 3+ Crab & Stage 5 (100%+) Sea Turtle
        if (stage >= 3) {
            var crabX = cx - 5 * px + (((tick / 2) % 7) - 3) * px;
            TinyReefSprites.drawCrab(dc, crabX, yGravel - 5 * px, px, (tick % 2));
        }
        if (stage >= 5 || eventId == TinyReefThemes.EVENT_TURTLE_DAY) {
            var turtleX = (w * 38) / 100 + ((tick * 2) % (w / 5)) - (w / 10);
            var turtleY = (h * 41) / 100;
            TinyReefSprites.drawTurtle(dc, turtleX, turtleY, px, false, ((tick / 2) % 2));
        }

        // 9. Upper-water Pixelify Sans Date + Outlined Time + Seconds
        var outCol = pal[:outlineColor] as Number;
        drawOutlinedText(dc, cx, (h * 16) / 100, _fontUi, dateStr, pal[:dateColor] as Number, outCol, Graphics.TEXT_JUSTIFY_CENTER);

        var timeStr = formatTime(clockTime);
        var timeY = (h * 24) / 100;
        var timeW = dc.getTextWidthInPixels(timeStr, _fontTime);
        var secOffset = 0;
        if (TinyReefSettings.showSeconds) {
            secOffset = -(px * 5);
        }
        drawOutlinedText(dc, cx + secOffset, timeY, _fontTime, timeStr, pal[:timeColor] as Number, outCol, Graphics.TEXT_JUSTIFY_CENTER);

        if (TinyReefSettings.showSeconds) {
            var secStr = clockTime.sec.format("%02d");
            var secX = cx + secOffset + (timeW / 2) + (px * 2);
            var secY = timeY + (h * 6) / 100;
            drawOutlinedText(dc, secX, secY, _fontSec, secStr, pal[:secColor] as Number, outCol, Graphics.TEXT_JUSTIFY_LEFT);
        }

        // 10. Auto-centered custom 3-slot bottom metrics with exact 1:1 icon & text height (16px)
        drawCustomBottomMetrics(dc, w, h, metrics, (stage >= 5));
    }

    private function drawCustomBottomMetrics(
        dc as Dc,
        w as Number,
        h as Number,
        metrics as Dictionary<Symbol, Object or Null>,
        goldSteps as Boolean
    ) as Void {
        var slotTypes = [
            TinyReefSettings.metricLeft,
            TinyReefSettings.metricCenter,
            TinyReefSettings.metricRight
        ];

        var iconPx = 2; // 8 rows * 2px = 16px, matching 16px FontMetric 1:1!
        var iconTextGap = (w >= 416) ? 8 : 6; // generous breathing space between icon and value
        var groupGap = (w >= 416) ? 18 : 14;   // generous space between each metric group

        var activeTypes = [] as Array<Number>;
        var activeTexts = [] as Array<String>;
        var activeIconW = [] as Array<Number>;
        var activeTextW = [] as Array<Number>;

        var totalW = 0;
        for (var i = 0; i < 3; i += 1) {
            var mType = slotTypes[i];
            if (mType == TinyReefSettings.METRIC_NONE) {
                continue;
            }
            var txt = formatMetricValue(mType, metrics);
            var iw = TinyReefSprites.getMetricIconWidth(mType, iconPx);
            var tw = dc.getTextWidthInPixels(txt, _fontMetric);
            activeTypes.add(mType);
            activeTexts.add(txt);
            activeIconW.add(iw);
            activeTextW.add(tw);
            totalW += iw + iconTextGap + tw;
        }

        var count = activeTypes.size();
        if (count == 0) {
            return;
        }
        totalW += groupGap * (count - 1);

        var curX = (w - totalW) / 2;
        var rowY = (h * 76) / 100; // optically centered in the dark navy pocket
        var batPct = (metrics[:bat] != null) ? (metrics[:bat] as Number) : 0;

        for (var j = 0; j < count; j += 1) {
            var t = activeTypes[j];
            var valStr = activeTexts[j];
            var iw = activeIconW[j];
            var tw = activeTextW[j];

            // Draw 16px icon aligned cleanly to the same top baseline as 16px FontMetric
            TinyReefSprites.drawMetricIcon(dc, t, curX, rowY, iconPx, batPct, goldSteps);

            var txtCol = (t == TinyReefSettings.METRIC_STEPS && goldSteps) ? 0xFFC83D : 0xFFFFFF;
            dc.setColor(txtCol, Graphics.COLOR_TRANSPARENT);
            dc.drawText(curX + iw + iconTextGap, rowY, _fontMetric, valStr, Graphics.TEXT_JUSTIFY_LEFT);

            curX += iw + iconTextGap + tw + groupGap;
        }
    }

    private function formatMetricValue(mType as Number, metrics as Dictionary<Symbol, Object or Null>) as String {
        if (mType == TinyReefSettings.METRIC_HR) {
            var hr = metrics[:hr];
            return (hr != null) ? (hr as Number).format("%d") : "--";
        }
        if (mType == TinyReefSettings.METRIC_STEPS) {
            var st = (metrics[:steps] != null) ? (metrics[:steps] as Number) : 0;
            return formatWithComma(st);
        }
        if (mType == TinyReefSettings.METRIC_BATTERY) {
            var bat = (metrics[:bat] != null) ? (metrics[:bat] as Number) : 0;
            return bat.format("%d") + "%";
        }
        if (mType == TinyReefSettings.METRIC_CALORIES) {
            var cal = (metrics[:cal] != null) ? (metrics[:cal] as Number) : 0;
            return formatWithComma(cal);
        }
        if (mType == TinyReefSettings.METRIC_DISTANCE) {
            var distCm = (metrics[:distCm] != null) ? (metrics[:distCm] as Number) : 0;
            var isStatute = (System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE);
            if (isStatute) {
                var miles = distCm / 160934.4;
                return miles.format("%.1f") + "MI";
            }
            var km = distCm / 100000.0;
            return km.format("%.1f") + "KM";
        }
        if (mType == TinyReefSettings.METRIC_FLOORS) {
            var fl = (metrics[:floors] != null) ? (metrics[:floors] as Number) : 0;
            return fl.format("%d") + "F";
        }
        if (mType == TinyReefSettings.METRIC_ACTIVE_MIN) {
            var am = (metrics[:activeMin] != null) ? (metrics[:activeMin] as Number) : 0;
            return am.format("%d") + "M";
        }
        if (mType == TinyReefSettings.METRIC_NOTIF) {
            var nf = (metrics[:notif] != null) ? (metrics[:notif] as Number) : 0;
            return nf.format("%d");
        }
        if (mType == TinyReefSettings.METRIC_STRESS) {
            var stScore = metrics[:stress];
            return (stScore != null) ? (stScore as Number).format("%d") : "--";
        }
        return "--";
    }

    private function drawGravelShelf(dc as Dc, w as Number, yTop as Number, gh as Number, px as Number, pal as Dictionary<Symbol, Number>) as Void {
        dc.setColor(pal[:gravelTop] as Number, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, yTop, w, px * 2);
        dc.setColor(pal[:gravelMid] as Number, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, yTop + px * 2, w, gh - px * 3);
        dc.setColor(pal[:gravelDark] as Number, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, yTop + gh - px, w, px);

        dc.setColor(pal[:gravelSpark] as Number, Graphics.COLOR_TRANSPARENT);
        for (var gx = px * 3; gx < w - px * 3; gx += px * 7) {
            var gy = yTop + ((gx % 2 == 0) ? px : (px * 2));
            dc.fillRectangle(gx, gy, px, px);
        }
    }

    private function drawBubbles(
        dc as Dc,
        w as Number,
        yWave as Number,
        yGravel as Number,
        px as Number,
        stage as Number,
        tick as Number,
        pal as Dictionary<Symbol, Number>,
        eventId as Number
    ) as Void {
        var count = 6;
        if (stage == 1) { count = 2; }
        else if (stage == 3) { count = 9; }
        else if (stage >= 4) { count = 12; }

        var spanY = yGravel - (yWave + px * 6);
        if (spanY < 20) { return; }

        for (var i = 0; i < count; i += 1) {
            var bx = (w * (18 + ((i * 19) % 64))) / 100;
            var rawY = ((i * 29 + tick * 6) % spanY);
            var by = yGravel - px * 3 - rawY;
            var isGold = (stage >= 5 && (i % 3 == 0));
            var isHeart = (eventId == TinyReefThemes.EVENT_VALENTINE && (i % 4 == 0));

            if (isGold) {
                dc.setColor(0xFFC83D, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(bx, by, px * 2, px * 2);
                dc.setColor(0xFFF6B8, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(bx, by, px, px);
            } else if (isHeart) {
                dc.setColor(0xFF70A6, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(bx, by, px * 2, px * 2);
            } else {
                dc.setColor(pal[:bubbleColor] as Number, Graphics.COLOR_TRANSPARENT);
                dc.drawRectangle(bx, by, px + 1, px + 1);
            }
        }
    }

    private function drawFishSlot(
        dc as Dc,
        species as Number,
        slotIdx as Number,
        w as Number,
        yBase as Number,
        px as Number,
        stage as Number,
        tick as Number
    ) as Void {
        if (species == TinyReefSettings.FISH_NONE) {
            return;
        }
        var minX = (w * 20) / 100;
        var maxX = (w * 70) / 100;
        var range = maxX - minX;
        if (range < 20) { range = 20; }

        // Start fish on opposite sides so Slot 1 & Slot 2 never overlap on initial wake
        var speed = (stage == 1) ? 1 : (2 + (slotIdx % 2));
        var initOffset = 0;
        if (slotIdx == 0) { initOffset = (range / 4); }
        else if (slotIdx == 1) { initOffset = range + (range / 4); }
        else { initOffset = (range * 3) / 4; }

        var phase = (tick * speed + initOffset) % (range * 2);
        var movingRight = (phase < range);
        var fx = movingRight ? (minX + phase) : (maxX - (phase - range));
        var bob = (((tick + slotIdx * 3) / 2) % 2 == 0) ? 0 : px;
        var fy = yBase + bob;

        TinyReefSprites.drawFish(dc, species, fx, fy, px, !movingRight, (tick % 2));
    }

    private function drawOutlinedText(
        dc as Dc,
        x as Number,
        y as Number,
        font as Graphics.FontType,
        text as String,
        fg as Number,
        outline as Number,
        justify as Number
    ) as Void {
        dc.setColor(outline, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x - 2, y, font, text, justify);
        dc.drawText(x + 2, y, font, text, justify);
        dc.drawText(x, y - 2, font, text, justify);
        dc.drawText(x, y + 2, font, text, justify);
        dc.setColor(fg, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, text, justify);
    }

    private function formatTime(clockTime as System.ClockTime) as String {
        var h = clockTime.hour;
        if (!System.getDeviceSettings().is24Hour) {
            if (h == 0) { h = 12; }
            else if (h > 12) { h -= 12; }
        }
        return h.format("%02d") + ":" + clockTime.min.format("%02d");
    }

    private function formatWithComma(val as Number) as String {
        if (val >= 1000) {
            var thousands = val / 1000;
            var rem = val % 1000;
            return thousands.format("%d") + "," + rem.format("%03d");
        }
        return val.format("%d");
    }
}
