import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.Attention;
import Toybox.FitContributor;
import Toybox.Lang;
import Toybox.Sensor;
import Toybox.System;
import Toybox.Timer;
import Toybox.UserProfile;
import Toybox.WatchUi;

class SwimSessionController {

    private var _state as SwimModels.AppState = SwimModels.STATE_PRE_START;
    private var _plan as SwimModels.WorkoutPlan;
    private var _stepIdx as Number = 0;
    private var _activePage as Number = 0; // 0 = Main Interval (mockup), 1 = Session Overview

    private var _session as ActivityRecording.Session or Null = null;
    private var _fitStepField as FitContributor.Field or Null = null;
    private var _fitDrillField as FitContributor.Field or Null = null;
    private var _fitPlanField as FitContributor.Field or Null = null;

    private var _timer as Timer.Timer or Null = null;
    private var _hrZones as Array<Number>;

    // Interval & rest tracking
    private var _intervalStartTimerMs as Number = 0;
    private var _intervalStartDistM as Float = 0.0f;
    private var _intervalElapsedSec as Number = 0;
    private var _intervalDistM as Number = 0;
    private var _intervalPeakHr as Number = 0;

    private var _restTotalSec as Number = 0;
    private var _restRemainingSec as Number = 0;
    private var _restElapsedSec as Number = 0;
    private var _restStartHr as Number = 0;

    private var _drillDistanceAccumM as Number = 0;
    private var _stepsCompleted as Number = 0;
    private var _totalElapsedSec as Number = 0;
    private var _measuredDistanceM as Number = 0;
    private var _currentHr as Number = 0;
    private var _avgHr as Number = 0;
    private var _maxHr as Number = 0;

    private var _lastSummary as SwimModels.SessionSummary;

    public function initialize() {
        _plan = WorkoutParser.getActivePlan();
        _hrZones = loadSwimHrZones();
        _lastSummary = new SwimModels.SessionSummary();
        enableHeartRateSensor();
    }

    private function enableHeartRateSensor() as Void {
        try {
            Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
        } catch (ex) {
        }
    }

    private function loadSwimHrZones() as Array<Number> {
        try {
            var z = UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_SWIMMING);
            if (z != null && z.size() >= 6) {
                return z;
            }
        } catch (ex) {
        }
        return [95, 114, 133, 152, 171, 190] as Array<Number>;
    }

    public function reloadPlan() as Void {
        if (_state == SwimModels.STATE_PRE_START) {
            _plan = WorkoutParser.getActivePlan();
            WatchUi.requestUpdate();
        }
    }

    // --- Public getters for View ---

    public function getState() as SwimModels.AppState { return _state; }
    public function getPlan() as SwimModels.WorkoutPlan { return _plan; }
    public function getStepIndex() as Number { return _stepIdx; }
    public function getActivePage() as Number { return _activePage; }
    public function getHrZones() as Array<Number> { return _hrZones; }

    public function getCurrentStep() as SwimModels.WorkoutStep {
        if (_stepIdx >= 0 && _stepIdx < _plan.steps.size()) {
            return _plan.steps[_stepIdx];
        }
        return _plan.steps[_plan.steps.size() - 1];
    }

    public function getNextStep() as SwimModels.WorkoutStep or Null {
        var nextIdx = _stepIdx + 1;
        if (nextIdx >= 0 && nextIdx < _plan.steps.size()) {
            return _plan.steps[nextIdx];
        }
        return null;
    }

    public function getIntervalElapsedSec() as Number { return _intervalElapsedSec; }
    public function getIntervalDistanceM() as Number { return _intervalDistM; }
    public function getRestTotalSec() as Number { return _restTotalSec; }
    public function getRestRemainingSec() as Number { return _restRemainingSec; }
    public function getRestElapsedSec() as Number { return _restElapsedSec; }
    public function getRestStartHr() as Number { return _restStartHr; }
    public function getCurrentHr() as Number { return _currentHr; }
    public function getAvgHr() as Number { return _avgHr; }
    public function getMaxHr() as Number { return _maxHr; }
    public function getTotalElapsedSec() as Number { return _totalElapsedSec; }
    public function getMeasuredDistanceM() as Number { return _measuredDistanceM; }
    public function getDrillDistanceM() as Number { return _drillDistanceAccumM; }
    public function getStepsCompleted() as Number { return _stepsCompleted; }
    public function getSummary() as SwimModels.SessionSummary { return _lastSummary; }

    public function getIntervalPaceSecPer100() as Number {
        if (_intervalDistM <= 0 || _intervalElapsedSec <= 0) {
            return 0;
        }
        return ((_intervalElapsedSec.toFloat() * 100.0f) / _intervalDistM.toFloat()).toNumber();
    }

    public function getOverallPaceSecPer100() as Number {
        var totalDist = _measuredDistanceM + _drillDistanceAccumM;
        if (totalDist <= 0 || _totalElapsedSec <= 0) {
            return 0;
        }
        return ((_totalElapsedSec.toFloat() * 100.0f) / totalDist.toFloat()).toNumber();
    }

    // Returns 1..5 HR zone index (0 if HR unavailable)
    public function getCurrentHrZone() as Number {
        if (_currentHr <= 0 || _hrZones.size() < 6) {
            return 0;
        }
        if (_currentHr < _hrZones[1]) { return 1; }
        if (_currentHr < _hrZones[2]) { return 2; }
        if (_currentHr < _hrZones[3]) { return 3; }
        if (_currentHr < _hrZones[4]) { return 4; }
        return 5;
    }

    public function toggleActivePage() as Void {
        if (_state == SwimModels.STATE_SWIMMING) {
            _activePage = (_activePage == 0) ? 1 : 0;
            WatchUi.requestUpdate();
        }
    }

    // --- Session Lifecycle ---

    public function startWorkout() as Void {
        if (_state != SwimModels.STATE_PRE_START) {
            return;
        }

        _plan = WorkoutParser.getActivePlan();
        _stepIdx = 0;
        _activePage = 0;
        _drillDistanceAccumM = 0;
        _stepsCompleted = 0;
        _totalElapsedSec = 0;
        _measuredDistanceM = 0;
        _intervalElapsedSec = 0;
        _intervalDistM = 0;
        _intervalPeakHr = 0;

        var poolMeters = StorageManager.getPoolLengthMeters();
        var sessionName = _plan.name;
        if (sessionName.length() > 15) {
            var cut = sessionName.substring(0, 15);
            if (cut != null) {
                sessionName = cut;
            }
        }

        _session = ActivityRecording.createSession({
            :name => sessionName,
            :sport => Activity.SPORT_SWIMMING,
            :subSport => Activity.SUB_SPORT_LAP_SWIMMING,
            :poolLength => poolMeters
        });

        if (_session != null) {
            _fitStepField = _session.createField(
                "workout_step",
                0,
                FitContributor.DATA_TYPE_UINT16,
                { :mesgType => FitContributor.MESG_TYPE_LAP, :units => "step" }
            );
            _fitDrillField = _session.createField(
                "drill_distance",
                1,
                FitContributor.DATA_TYPE_UINT32,
                { :mesgType => FitContributor.MESG_TYPE_SESSION, :units => "m" }
            );
            _fitPlanField = _session.createField(
                "planned_distance",
                2,
                FitContributor.DATA_TYPE_UINT32,
                { :mesgType => FitContributor.MESG_TYPE_SESSION, :units => "m" }
            );
            if (_fitPlanField != null) {
                _fitPlanField.setData(_plan.totalMeters);
            }
            if (_fitDrillField != null) {
                _fitDrillField.setData(0);
            }
            if (_fitStepField != null) {
                _fitStepField.setData(1);
            }
            _session.start();
        }

        var info = Activity.getActivityInfo();
        _intervalStartTimerMs = (info != null && info.timerTime != null) ? (info.timerTime as Number) : 0;
        _intervalStartDistM = (info != null && info.elapsedDistance != null) ? (info.elapsedDistance as Float) : 0.0f;

        _state = SwimModels.STATE_SWIMMING;
        triggerAlert(true, 180);
        startTickTimer();
        WatchUi.requestUpdate();
    }

    // LAP button pressed: Swimming -> Rest (or Next Step), Resting -> Start Next Step immediately
    public function onLapPressed() as Void {
        if (_state == SwimModels.STATE_SWIMMING) {
            completeCurrentInterval();
        } else if (_state == SwimModels.STATE_RESTING) {
            advanceToNextStep();
        }
    }

    private function completeCurrentInterval() as Void {
        var step = getCurrentStep();
        _stepsCompleted++;

        // If this was a Drill/Kick step and accelerometer recorded < planned distance, log drill distance
        if (step.isDrill) {
            var shortfall = step.distanceMeters - _intervalDistM;
            if (shortfall > 0) {
                _drillDistanceAccumM += shortfall;
                if (_fitDrillField != null) {
                    _fitDrillField.setData(_drillDistanceAccumM);
                }
            }
        }

        if (_session != null && _session.isRecording()) {
            _session.addLap();
        }

        var hasNext = (_stepIdx + 1 < _plan.steps.size());
        if (!hasNext) {
            // Final step finished -> open summary/save prompt
            pauseWorkout();
            triggerAlert(true, 350);
            return;
        }

        if (step.restSeconds > 0) {
            _restTotalSec = step.restSeconds;
            _restRemainingSec = step.restSeconds;
            _restElapsedSec = 0;
            _restStartHr = (_intervalPeakHr > 0) ? _intervalPeakHr : _currentHr;
            _state = SwimModels.STATE_RESTING;
            triggerAlert(false, 160);
            WatchUi.requestUpdate();
        } else {
            advanceToNextStep();
        }
    }

    private function advanceToNextStep() as Void {
        if (_stepIdx + 1 < _plan.steps.size()) {
            _stepIdx++;
        } else {
            pauseWorkout();
            return;
        }

        if (_session != null && _session.isRecording()) {
            _session.addLap();
            if (_fitStepField != null) {
                _fitStepField.setData(_stepIdx + 1);
            }
        }

        var info = Activity.getActivityInfo();
        _intervalStartTimerMs = (info != null && info.timerTime != null) ? (info.timerTime as Number) : (_totalElapsedSec * 1000);
        _intervalStartDistM = (info != null && info.elapsedDistance != null) ? (info.elapsedDistance as Float) : _measuredDistanceM.toFloat();
        _intervalElapsedSec = 0;
        _intervalDistM = 0;
        _intervalPeakHr = _currentHr;
        _activePage = 0;

        _state = SwimModels.STATE_SWIMMING;
        triggerAlert(true, 260);
        WatchUi.requestUpdate();
    }

    public function pauseWorkout() as Void {
        if (_state == SwimModels.STATE_SWIMMING || _state == SwimModels.STATE_RESTING) {
            if (_session != null && _session.isRecording()) {
                _session.stop();
            }
            _state = SwimModels.STATE_PAUSED;
            WatchUi.requestUpdate();
        }
    }

    public function resumeWorkout() as Void {
        if (_state == SwimModels.STATE_PAUSED) {
            if (_session != null && !_session.isRecording()) {
                _session.start();
            }
            _state = SwimModels.STATE_SWIMMING;
            triggerAlert(true, 120);
            WatchUi.requestUpdate();
        }
    }

    public function saveAndFinish() as Void {
        stopTickTimer();
        var saved = false;
        if (_session != null) {
            if (_session.isRecording()) {
                _session.stop();
            }
            if (_fitDrillField != null) {
                _fitDrillField.setData(_drillDistanceAccumM);
            }
            saved = _session.save();
            _session = null;
            _fitStepField = null;
            _fitDrillField = null;
            _fitPlanField = null;
        }
        populateSummary(saved);
        _state = SwimModels.STATE_SUMMARY;
        triggerAlert(true, 300);
        WatchUi.requestUpdate();
    }

    public function discardAndReset() as Void {
        stopTickTimer();
        if (_session != null) {
            if (_session.isRecording()) {
                _session.stop();
            }
            _session.discard();
            _session = null;
            _fitStepField = null;
            _fitDrillField = null;
            _fitPlanField = null;
        }
        _state = SwimModels.STATE_PRE_START;
        _stepIdx = 0;
        _activePage = 0;
        WatchUi.requestUpdate();
    }

    public function returnToPreStart() as Void {
        _state = SwimModels.STATE_PRE_START;
        _stepIdx = 0;
        _activePage = 0;
        _plan = WorkoutParser.getActivePlan();
        WatchUi.requestUpdate();
    }

    private function populateSummary(saved as Boolean) as Void {
        var sum = new SwimModels.SessionSummary();
        sum.workoutName = _plan.name;
        sum.totalElapsedSec = _totalElapsedSec;
        sum.measuredDistanceM = _measuredDistanceM;
        sum.drillDistanceM = _drillDistanceAccumM;
        sum.combinedDistanceM = _measuredDistanceM + _drillDistanceAccumM;
        sum.stepsCompleted = _stepsCompleted;
        sum.totalSteps = _plan.steps.size();
        sum.avgPaceSecPer100 = getOverallPaceSecPer100();
        sum.avgHr = _avgHr;
        sum.maxHr = _maxHr;
        sum.savedToFit = saved;
        _lastSummary = sum;
    }

    // --- 1Hz Tick Engine ---

    private function startTickTimer() as Void {
        stopTickTimer();
        _timer = new Timer.Timer();
        _timer.start(method(:onTick), 1000, true);
    }

    private function stopTickTimer() as Void {
        if (_timer != null) {
            _timer.stop();
            _timer = null;
        }
    }

    public function onTick() as Void {
        pollActivityMetrics();

        if (_state == SwimModels.STATE_SWIMMING) {
            _intervalElapsedSec++;
            if (_currentHr > _intervalPeakHr) {
                _intervalPeakHr = _currentHr;
            }
        } else if (_state == SwimModels.STATE_RESTING) {
            _restElapsedSec++;
            if (_restTotalSec > 0) {
                _restRemainingSec--;
                if (_restRemainingSec == 3 || _restRemainingSec == 2 || _restRemainingSec == 1) {
                    triggerCountdownBeep();
                } else if (_restRemainingSec <= 0) {
                    advanceToNextStep();
                    return;
                }
            }
        }

        WatchUi.requestUpdate();
    }

    private function pollActivityMetrics() as Void {
        var info = Activity.getActivityInfo();
        if (info == null) {
            return;
        }

        if (info.currentHeartRate != null) {
            _currentHr = info.currentHeartRate as Number;
        }
        if (info.averageHeartRate != null) {
            _avgHr = info.averageHeartRate as Number;
        }
        if (info.maxHeartRate != null) {
            _maxHr = info.maxHeartRate as Number;
        }
        if (info.timerTime != null) {
            _totalElapsedSec = ((info.timerTime as Number) / 1000);
            if (_state == SwimModels.STATE_SWIMMING) {
                var deltaMs = (info.timerTime as Number) - _intervalStartTimerMs;
                if (deltaMs >= 0) {
                    _intervalElapsedSec = deltaMs / 1000;
                }
            }
        }
        if (info.elapsedDistance != null) {
            var d = info.elapsedDistance as Float;
            // Anti-stale guard: only accept non-negative monotonic readings
            if (d >= 0.0f) {
                _measuredDistanceM = d.toNumber();
                if (_state == SwimModels.STATE_SWIMMING) {
                    var deltaD = d - _intervalStartDistM;
                    if (deltaD >= 0.0f) {
                        _intervalDistM = deltaD.toNumber();
                    }
                }
            }
        }
    }

    // --- Haptic & Tone Alerts ---

    private function triggerAlert(isStart as Boolean, vibeMs as Number) as Void {
        if (!StorageManager.isAlertsEnabled()) {
            return;
        }
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(80, vibeMs)]);
        }
        if (Attention has :playTone) {
            Attention.playTone(isStart ? Attention.TONE_START : Attention.TONE_LAP);
        }
    }

    private function triggerCountdownBeep() as Void {
        if (!StorageManager.isAlertsEnabled()) {
            return;
        }
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(60, 100)]);
        }
        if (Attention has :playTone) {
            Attention.playTone(Attention.TONE_LOUD_BEEP);
        }
    }

    public function shutdown() as Void {
        stopTickTimer();
        if (_session != null && _session.isRecording()) {
            _session.stop();
        }
    }
}
