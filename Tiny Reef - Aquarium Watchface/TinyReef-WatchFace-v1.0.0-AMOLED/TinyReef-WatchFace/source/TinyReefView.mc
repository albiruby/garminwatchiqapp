import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Timer;
import Toybox.WatchUi;

class TinyReefView extends WatchUi.WatchFace {
    private var _renderer as TinyReefRenderer or Null = null;
    private var _isAwake as Boolean = true;
    private var _animTimer as Timer.Timer or Null = null;
    private var _burstTicksLeft as Number = 0;
    private var _animTick as Number = 0;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        var fTime = WatchUi.loadResource(Rez.Fonts.FontTime) as Graphics.FontType;
        var fTimeAod = WatchUi.loadResource(Rez.Fonts.FontTimeAod) as Graphics.FontType;
        var fSec = WatchUi.loadResource(Rez.Fonts.FontSec) as Graphics.FontType;
        var fUi = WatchUi.loadResource(Rez.Fonts.FontUi) as Graphics.FontType;
        _renderer = new TinyReefRenderer(fTime, fTimeAod, fSec, fUi);
    }

    function onShow() as Void {
        _isAwake = true;
        maybeStartSmoothBurst();
    }

    function onHide() as Void {
        _isAwake = false;
        stopAnimTimer();
    }

    function onExitSleep() as Void {
        _isAwake = true;
        maybeStartSmoothBurst();
        WatchUi.requestUpdate();
    }

    function onEnterSleep() as Void {
        _isAwake = false;
        stopAnimTimer();
        WatchUi.requestUpdate();
    }

    function onSettingsUpdated() as Void {
        stopAnimTimer();
        if (_isAwake) {
            maybeStartSmoothBurst();
        }
    }

    function stopAnimTimer() as Void {
        if (_animTimer != null) {
            _animTimer.stop();
            _animTimer = null;
        }
        _burstTicksLeft = 0;
    }

    private function maybeStartSmoothBurst() as Void {
        stopAnimTimer();
        if (TinyReefSettings.animationMode == TinyReefSettings.ANIM_SMOOTH && _isAwake) {
            // 4 FPS for 6 seconds (24 ticks) on wrist wake, then auto-stops to save battery
            _burstTicksLeft = 24;
            _animTimer = new Timer.Timer();
            _animTimer.start(method(:onAnimTimerTick), 250, true);
        }
    }

    function onAnimTimerTick() as Void {
        if (!_isAwake || _burstTicksLeft <= 0) {
            stopAnimTimer();
            return;
        }
        _burstTicksLeft -= 1;
        _animTick += 1;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        if (_renderer == null) {
            return;
        }

        var clockTime = System.getClockTime();
        var now = Time.now();
        var dateInfo = Gregorian.info(now, Time.FORMAT_MEDIUM);
        var dateStr = (dateInfo.day_of_week.toUpper() + " " + dateInfo.day.format("%02d") + " " + dateInfo.month.toUpper());

        // Low-power / AMOLED Always-On Display path (<10% lit pixels)
        if (!_isAwake) {
            _renderer.drawAod(dc, clockTime, dateStr);
            return;
        }

        // Gather live daily metrics safely (null-checked)
        var actInfo = ActivityMonitor.getInfo();
        var stepsVal = 0;
        var stepGoal = 8000;
        var calVal = 0;
        if (actInfo != null) {
            if (actInfo.steps != null) { stepsVal = actInfo.steps as Number; }
            if (actInfo.stepGoal != null && (actInfo.stepGoal as Number) > 0) {
                stepGoal = actInfo.stepGoal as Number;
            }
            if (actInfo.calories != null) { calVal = actInfo.calories as Number; }
        }

        var hrVal as Number or Null = null;
        var liveAct = Activity.getActivityInfo();
        if (liveAct != null && liveAct.currentHeartRate != null) {
            hrVal = liveAct.currentHeartRate as Number;
        }

        var stats = System.getSystemStats();
        var batPct = (stats != null && stats.battery != null) ? (stats.battery.toNumber()) : 0;

        // Choose tick source according to Animation & Battery Mode
        var tick = clockTime.min;
        if (TinyReefSettings.animationMode == TinyReefSettings.ANIM_SMOOTH) {
            tick = _animTick;
        } else if (TinyReefSettings.animationMode == TinyReefSettings.ANIM_ECO) {
            tick = clockTime.min * 60 + clockTime.sec;
        }

        _renderer.drawActive(
            dc,
            clockTime,
            dateInfo,
            dateStr,
            hrVal,
            stepsVal,
            stepGoal,
            batPct,
            calVal,
            tick
        );
    }
}
