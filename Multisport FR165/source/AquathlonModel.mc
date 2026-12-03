import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.Application.Storage;
import Toybox.Attention;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Sensor;
import Toybox.System;
import Toybox.Timer;
import Toybox.UserProfile;
import Toybox.WatchUi;

class AquathlonModel {
    // Aquathlon states: Ready -> Run 1 -> T1 -> Pool Swim -> T2 -> Run 2 -> Summary
    public static const STATE_READY = 0;
    public static const STATE_RUN1 = 1;
    public static const STATE_T1 = 2;
    public static const STATE_SWIM = 3;
    public static const STATE_T2 = 4;
    public static const STATE_RUN2 = 5;
    public static const STATE_SUMMARY = 6;

    private static const KEY_POOL_LEN = "pool_len_m";
    private static const KEY_SAVE_TRANS = "save_trans";
    private static const KEY_SWIM_GUARD = "swim_guard";

    private static const CONFIRM_WINDOW_MS = 3500;
    private static const AUTO_LAP_DIST_M = 1000.0f;
    private static const STALE_GUARD_MS = 1500;

    public var state as Number = STATE_READY;
    public var isPaused as Boolean = false;

    // Multi-page indices (Run: 0..1, Swim: 0..2)
    public var runPage as Number = 0;
    public var swimPage as Number = 0;

    // Configurable settings (persisted in Application.Storage)
    public var poolLengthM as Float = 25.0f;
    public var saveTransitions as Boolean = false;
    public var swimDoublePressGuard as Boolean = true;

    // Live hardware/sensor state
    public var gpsQuality as Position.Quality = Position.QUALITY_NOT_AVAILABLE;
    public var liveHeartRate as Number? = null;
    private var _t2GpsLockAlerted as Boolean = false;

    // User HR zones for Run 5-zone arc: [minZ1, maxZ1, maxZ2, maxZ3, maxZ4, maxZ5]
    public var hrZones as Array<Number> = [100, 120, 140, 158, 174, 195] as Array<Number>;

    // Active recording session
    private var _session as Session? = null;
    private var _sessionStartSysMs as Number = 0;
    private var _gpsEnabled as Boolean = false;
    private var _tickTimer as Timer.Timer? = null;

    // Timing & split tracking (milliseconds & meters)
    private var _raceStartSysMs as Number = 0;
    private var _raceEndSysMs as Number = 0;
    private var _legStartSysMs as Number = 0;
    private var _pauseStartSysMs as Number = 0;
    private var _legPausedAccumMs as Number = 0;
    private var _racePausedAccumMs as Number = 0;

    // Run 3-second smoothed speed & Auto-Lap 1 km tracking
    private var _speedBuf as Array<Float> = [0.0f, 0.0f, 0.0f] as Array<Float>;
    private var _speedBufCount as Number = 0;
    private var _speedBufIdx as Number = 0;
    private var _lapStartDistM as Float = 0.0f;
    private var _lapStartLegMs as Number = 0;
    private var _nextAutoLapDistM as Float = AUTO_LAP_DIST_M;
    private var _runLapCount as Number = 0;

    // Swim interval HR stats (fallback when Activity.Info avg/max is null)
    private var _swimHrSum as Number = 0;
    private var _swimHrCount as Number = 0;
    private var _swimMaxHr as Number = 0;

    // Swim double-press confirmation window
    public var swimConfirmUntilMs as Number = 0;

    // Completed splits for Summary & transition screens
    public var r1TimeMs as Number = 0;
    public var r1DistM as Float = 0.0f;
    public var t1TimeMs as Number = 0;
    public var swimTimeMs as Number = 0;
    public var swimDistM as Float = 0.0f;
    public var t2TimeMs as Number = 0;
    public var r2TimeMs as Number = 0;
    public var r2DistM as Float = 0.0f;

    // Subtle top-pill toast (only for in-leg events: Auto-Lap, GPS Lock, Run 2 Lap)
    public var statusToast as String? = null;
    private var _toastUntilMs as Number = 0;

    function initialize() {
        loadSettings();
        loadHrZones();
        var timer = new Timer.Timer();
        timer.start(method(:onTick), 1000, true);
        _tickTimer = timer;
    }

    private function loadSettings() as Void {
        var storedPool = Storage.getValue(KEY_POOL_LEN);
        if (storedPool instanceof Float) {
            poolLengthM = storedPool;
        } else if (storedPool instanceof Number) {
            poolLengthM = storedPool.toFloat();
        }

        var storedTrans = Storage.getValue(KEY_SAVE_TRANS);
        if (storedTrans instanceof Boolean) {
            saveTransitions = storedTrans;
        }

        var storedGuard = Storage.getValue(KEY_SWIM_GUARD);
        if (storedGuard instanceof Boolean) {
            swimDoublePressGuard = storedGuard;
        }
    }

    private function loadHrZones() as Void {
        if (Toybox has :UserProfile) {
            var zones = UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_RUNNING);
            if (zones != null && zones.size() >= 6) {
                hrZones = zones;
            }
        }
    }

    public function setPoolLength(meters as Float) as Void {
        poolLengthM = meters;
        Storage.setValue(KEY_POOL_LEN, meters);
        WatchUi.requestUpdate();
    }

    public function toggleSaveTransitions() as Void {
        saveTransitions = !saveTransitions;
        Storage.setValue(KEY_SAVE_TRANS, saveTransitions);
        WatchUi.requestUpdate();
    }

    public function toggleSwimGuard() as Void {
        swimDoublePressGuard = !swimDoublePressGuard;
        Storage.setValue(KEY_SWIM_GUARD, swimDoublePressGuard);
        WatchUi.requestUpdate();
    }

    // --- Page Switching (UP / DOWN) ---

    public function nextPage() as Void {
        if (state == STATE_RUN1 || state == STATE_RUN2) {
            runPage = (runPage + 1) % 2;
            WatchUi.requestUpdate();
        } else if (state == STATE_SWIM) {
            swimPage = (swimPage + 1) % 3;
            WatchUi.requestUpdate();
        }
    }

    public function prevPage() as Void {
        if (state == STATE_RUN1 || state == STATE_RUN2) {
            runPage = (runPage + 1) % 2;
            WatchUi.requestUpdate();
        } else if (state == STATE_SWIM) {
            swimPage = (swimPage + 2) % 3;
            WatchUi.requestUpdate();
        }
    }

    // --- GPS Management ---

    public function enableGps() as Void {
        if (!_gpsEnabled) {
            Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPosition));
            _gpsEnabled = true;
        }
    }

    public function disableGps() as Void {
        if (_gpsEnabled) {
            Position.enableLocationEvents(Position.LOCATION_DISABLE, null);
            _gpsEnabled = false;
            gpsQuality = Position.QUALITY_NOT_AVAILABLE;
        }
    }

    public function onPosition(info as Position.Info) as Void {
        gpsQuality = info.accuracy;
        if (state == STATE_T2 && !_t2GpsLockAlerted) {
            if (gpsQuality == Position.QUALITY_USABLE || gpsQuality == Position.QUALITY_GOOD) {
                _t2GpsLockAlerted = true;
                alertGpsLock();
                showToast("GPS LOCKED", 2000);
            }
        }
        WatchUi.requestUpdate();
    }

    public function updateSensorInfo(info as Sensor.Info) as Void {
        var hr = info.heartRate;
        if (hr != null) {
            liveHeartRate = hr;
        }
    }

    public function onTick() as Void {
        var now = System.getTimer();
        if (swimConfirmUntilMs > 0 && now >= swimConfirmUntilMs) {
            swimConfirmUntilMs = 0;
        }
        if (statusToast != null && now >= _toastUntilMs) {
            statusToast = null;
        }

        if (!isPaused) {
            if (state == STATE_RUN1 || state == STATE_RUN2) {
                sampleRunMetrics();
            } else if (state == STATE_SWIM) {
                sampleSwimHr();
            }
        }

        WatchUi.requestUpdate();
    }

    private function sampleRunMetrics() as Void {
        var info = Activity.getActivityInfo();
        if (info != null) {
            var spd = info.currentSpeed;
            if (spd != null && spd > 0.2f) {
                _speedBuf[_speedBufIdx] = spd;
                _speedBufIdx = (_speedBufIdx + 1) % 3;
                if (_speedBufCount < 3) {
                    _speedBufCount += 1;
                }
            } else {
                _speedBufCount = 0;
                _speedBufIdx = 0;
            }
        }

        // Auto-Lap every 1.00 km during Run 1 and Run 2
        var distM = getLegDistanceM();
        if (distM >= _nextAutoLapDistM) {
            var nowLegMs = getLegElapsedMs();
            var lapTimeMs = nowLegMs - _lapStartLegMs;
            var lapDistM = distM - _lapStartDistM;
            _runLapCount += 1;

            var sess = _session;
            if (sess != null && sess.isRecording()) {
                sess.addLap();
            }

            var paceTxt = "--:--";
            if (lapDistM > 50.0f && lapTimeMs > 0) {
                var secPerKm = ((lapTimeMs.toFloat() / 1000.0f) / (lapDistM / 1000.0f)).toNumber();
                paceTxt = formatPaceStatic(secPerKm);
            }

            _lapStartDistM = distM;
            _lapStartLegMs = nowLegMs;
            _nextAutoLapDistM += AUTO_LAP_DIST_M;

            alertShortBuzz();
            showToast("KM " + _runLapCount.toString() + "  " + paceTxt, 2500);
        }
    }

    private function sampleSwimHr() as Void {
        var hr = getCurrentHeartRate();
        if (hr != null && hr > 30) {
            _swimHrSum += hr;
            _swimHrCount += 1;
            if (hr > _swimMaxHr) {
                _swimMaxHr = hr;
            }
        }
    }

    public function showToast(msg as String, durationMs as Number) as Void {
        statusToast = msg;
        _toastUntilMs = System.getTimer() + durationMs;
        WatchUi.requestUpdate();
    }

    public function isSwimConfirmActive() as Boolean {
        return (swimConfirmUntilMs > 0) && (System.getTimer() < swimConfirmUntilMs);
    }

    // --- Race Flow Control ---

    public function startRace() as Void {
        if (state != STATE_READY) {
            return;
        }
        var now = System.getTimer();
        _raceStartSysMs = now;
        _raceEndSysMs = 0;
        _racePausedAccumMs = 0;
        r1TimeMs = 0;
        r1DistM = 0.0f;
        t1TimeMs = 0;
        swimTimeMs = 0;
        swimDistM = 0.0f;
        t2TimeMs = 0;
        r2TimeMs = 0;
        r2DistM = 0.0f;

        enterLeg(STATE_RUN1);
        alertLegChange();
    }

    public function handleLapAdvance() as Void {
        if (isPaused) {
            return;
        }

        if (state == STATE_RUN1) {
            captureCurrentLegMetrics();
            closeActiveSession(true);
            enterLeg(STATE_T1);
            alertLegChange();
        } else if (state == STATE_T1) {
            captureCurrentLegMetrics();
            closeActiveSession(true);
            enterLeg(STATE_SWIM);
            alertLegChange();
        } else if (state == STATE_SWIM) {
            if (swimDoublePressGuard && !isSwimConfirmActive()) {
                swimConfirmUntilMs = System.getTimer() + CONFIRM_WINDOW_MS;
                alertShortBuzz();
                WatchUi.requestUpdate();
                return;
            }
            swimConfirmUntilMs = 0;
            captureCurrentLegMetrics();
            closeActiveSession(true);
            enterLeg(STATE_T2);
            alertLegChange();
        } else if (state == STATE_T2) {
            captureCurrentLegMetrics();
            closeActiveSession(true);
            enterLeg(STATE_RUN2);
            alertLegChange();
        } else if (state == STATE_RUN2) {
            // Manual lap inside Run 2
            var sess = _session;
            if (sess != null && sess.isRecording()) {
                sess.addLap();
                _lapStartDistM = getLegDistanceM();
                _lapStartLegMs = getLegElapsedMs();
                _nextAutoLapDistM = _lapStartDistM + AUTO_LAP_DIST_M;
                alertShortBuzz();
                showToast("LAP", 1600);
            }
        }
    }

    public function pauseActiveLeg() as Void {
        if (isPaused || state == STATE_READY || state == STATE_SUMMARY) {
            return;
        }
        isPaused = true;
        _pauseStartSysMs = System.getTimer();
        var sess = _session;
        if (sess != null && sess.isRecording()) {
            sess.stop();
        }
        alertShortBuzz();
        WatchUi.requestUpdate();
    }

    public function resumeActiveLeg() as Void {
        if (!isPaused) {
            return;
        }
        var pausedDelta = System.getTimer() - _pauseStartSysMs;
        if (pausedDelta > 0) {
            _legPausedAccumMs += pausedDelta;
            _racePausedAccumMs += pausedDelta;
        }
        isPaused = false;
        var sess = _session;
        if (sess != null && !sess.isRecording()) {
            sess.start();
        }
        alertShortBuzz();
        WatchUi.requestUpdate();
    }

    public function finishRace(saveCurrentLeg as Boolean) as Void {
        if (isPaused) {
            var pausedDelta = System.getTimer() - _pauseStartSysMs;
            if (pausedDelta > 0) {
                _legPausedAccumMs += pausedDelta;
                _racePausedAccumMs += pausedDelta;
            }
            isPaused = false;
        }
        captureCurrentLegMetrics();
        closeActiveSession(saveCurrentLeg);
        disableGps();
        _raceEndSysMs = System.getTimer();
        state = STATE_SUMMARY;
        statusToast = null;
        alertFinish();
        WatchUi.requestUpdate();
    }

    private function enterLeg(nextState as Number) as Void {
        state = nextState;
        isPaused = false;
        statusToast = null;
        _legStartSysMs = System.getTimer();
        _legPausedAccumMs = 0;

        _speedBufCount = 0;
        _speedBufIdx = 0;
        _lapStartDistM = 0.0f;
        _lapStartLegMs = 0;
        _nextAutoLapDistM = AUTO_LAP_DIST_M;
        _runLapCount = 0;

        if (nextState == STATE_RUN1) {
            runPage = 0;
            enableGps();
            startFitSession("Aqua Run 1", Activity.SPORT_RUNNING, Activity.SUB_SPORT_GENERIC, null);
        } else if (nextState == STATE_T1) {
            disableGps();
            if (saveTransitions) {
                startFitSession("Aqua T1", Activity.SPORT_TRANSITION, Activity.SUB_SPORT_GENERIC, null);
            }
        } else if (nextState == STATE_SWIM) {
            swimPage = 0;
            _swimHrSum = 0;
            _swimHrCount = 0;
            _swimMaxHr = 0;
            disableGps();
            startFitSession("Aqua Swim", Activity.SPORT_SWIMMING, Activity.SUB_SPORT_LAP_SWIMMING, poolLengthM);
        } else if (nextState == STATE_T2) {
            _t2GpsLockAlerted = false;
            enableGps();
            if (saveTransitions) {
                startFitSession("Aqua T2", Activity.SPORT_TRANSITION, Activity.SUB_SPORT_GENERIC, null);
            }
        } else if (nextState == STATE_RUN2) {
            runPage = 0;
            enableGps();
            startFitSession("Aqua Run 2", Activity.SPORT_RUNNING, Activity.SUB_SPORT_GENERIC, null);
        }

        WatchUi.requestUpdate();
    }

    private function startFitSession(
        name as String,
        sport as Activity.Sport,
        subSport as Activity.SubSport,
        poolLen as Float?
    ) as Void {
        if (!(Toybox has :ActivityRecording)) {
            return;
        }
        closeActiveSession(false);

        var opts = {
            :name => name,
            :sport => sport,
            :subSport => subSport
        };
        if (poolLen != null) {
            opts[:poolLength] = poolLen;
        }
        var sess = ActivityRecording.createSession(opts);

        _session = sess;
        _sessionStartSysMs = System.getTimer();
        sess.start();
    }

    private function closeActiveSession(saveIt as Boolean) as Void {
        var sess = _session;
        if (sess != null) {
            if (sess.isRecording()) {
                sess.stop();
            }
            if (saveIt) {
                sess.save();
            } else {
                sess.discard();
            }
            _session = null;
        }
    }

    private function captureCurrentLegMetrics() as Void {
        var legMs = getLegElapsedMs();
        var distM = getLegDistanceM();

        if (state == STATE_RUN1) {
            r1TimeMs = legMs;
            r1DistM = distM;
        } else if (state == STATE_T1) {
            t1TimeMs = legMs;
        } else if (state == STATE_SWIM) {
            swimTimeMs = legMs;
            swimDistM = distM;
        } else if (state == STATE_T2) {
            t2TimeMs = legMs;
        } else if (state == STATE_RUN2) {
            r2TimeMs = legMs;
            r2DistM = distM;
        }
    }

    // --- Live Metric Getters ---

    public function getTotalRaceMs() as Number {
        if (state == STATE_READY) {
            return 0;
        }
        var refMs = (state == STATE_SUMMARY) ? _raceEndSysMs : (isPaused ? _pauseStartSysMs : System.getTimer());
        var elapsed = refMs - _raceStartSysMs - _racePausedAccumMs;
        return (elapsed > 0) ? elapsed : 0;
    }

    public function getLegElapsedMs() as Number {
        if (state == STATE_READY || state == STATE_SUMMARY) {
            return 0;
        }
        var refMs = isPaused ? _pauseStartSysMs : System.getTimer();
        var wallElapsed = refMs - _legStartSysMs - _legPausedAccumMs;
        if (wallElapsed < 0) {
            wallElapsed = 0;
        }

        var sess = _session;
        var info = Activity.getActivityInfo();
        if (sess != null && info != null) {
            var tTime = info.timerTime;
            if (tTime != null && tTime > 0 && (System.getTimer() - _sessionStartSysMs >= STALE_GUARD_MS || tTime <= 3000)) {
                return tTime;
            }
        }
        return wallElapsed;
    }

    public function getLegDistanceM() as Float {
        var sess = _session;
        var info = Activity.getActivityInfo();
        if (sess != null && info != null) {
            var d = info.elapsedDistance;
            if (d != null) {
                if ((System.getTimer() - _sessionStartSysMs < STALE_GUARD_MS) && d > 50.0f) {
                    return 0.0f;
                }
                return d;
            }
        }
        return 0.0f;
    }

    public function getLapDistanceM() as Float {
        var d = getLegDistanceM() - _lapStartDistM;
        return (d > 0.0f) ? d : 0.0f;
    }

    public function getLapPaceSecPerKm() as Number? {
        var lapDistM = getLapDistanceM();
        var lapMs = getLegElapsedMs() - _lapStartLegMs;
        if (lapDistM >= 20.0f && lapMs > 0) {
            return ((lapMs.toFloat() / 1000.0f) / (lapDistM / 1000.0f)).toNumber();
        }
        return null;
    }

    // 3-second smoothed run pace in sec/km
    public function getRunPaceSecPerKm() as Number? {
        if (_speedBufCount > 0) {
            var sum = 0.0f;
            for (var i = 0; i < _speedBufCount; i++) {
                sum += _speedBuf[i];
            }
            var avgSpd = sum / _speedBufCount.toFloat();
            if (avgSpd > 0.3f) {
                return (1000.0f / avgSpd).toNumber();
            }
        }
        return null;
    }

    public function getCurrentHeartRate() as Number? {
        var info = Activity.getActivityInfo();
        if (info != null) {
            var hr = info.currentHeartRate;
            if (hr != null) {
                return hr;
            }
        }
        return liveHeartRate;
    }

    public function getHrZoneIndex(hr as Number?) as Number {
        if (hr == null || hrZones.size() < 6) {
            return -1;
        }
        if (hr < hrZones[1]) {
            return 0;
        } else if (hr < hrZones[2]) {
            return 1;
        } else if (hr < hrZones[3]) {
            return 2;
        } else if (hr < hrZones[4]) {
            return 3;
        }
        return 4;
    }

    public function getSwimAvgPaceSecPer100m() as Number? {
        var distM = getLegDistanceM();
        var timeMs = getLegElapsedMs();
        if (distM >= 20.0f && timeMs > 0) {
            return ((timeMs.toFloat() / 1000.0f) / (distM / 100.0f)).toNumber();
        }
        return null;
    }

    public function getSwimAvgHr() as Number? {
        var info = Activity.getActivityInfo();
        if (info != null && info.averageHeartRate != null && info.averageHeartRate > 0) {
            return info.averageHeartRate;
        }
        if (_swimHrCount > 0) {
            return _swimHrSum / _swimHrCount;
        }
        return null;
    }

    public function getSwimMaxHr() as Number? {
        var info = Activity.getActivityInfo();
        if (info != null && info.maxHeartRate != null && info.maxHeartRate > 0) {
            return info.maxHeartRate;
        }
        if (_swimMaxHr > 0) {
            return _swimMaxHr;
        }
        return null;
    }

    public function formatPoolLabel() as String {
        if (poolLengthM == 33.3f) {
            return "33.3m";
        }
        return poolLengthM.toNumber().toString() + "m";
    }

    private function formatPaceStatic(secTotal as Number) as String {
        if (secTotal <= 0 || secTotal > 3599) {
            return "--:--";
        }
        var mins = secTotal / 60;
        var secs = secTotal % 60;
        return mins.toString() + ":" + secs.format("%02d");
    }

    public function shutdown() as Void {
        var timer = _tickTimer;
        if (timer != null) {
            timer.stop();
            _tickTimer = null;
        }
        if (_session != null) {
            closeActiveSession(true);
        }
        disableGps();
    }

    // --- Haptics & Tones ---

    private function alertLegChange() as Void {
        if (Attention has :vibrate) {
            Attention.vibrate([
                new Attention.VibeProfile(80, 180),
                new Attention.VibeProfile(0, 80),
                new Attention.VibeProfile(100, 260)
            ]);
        }
        if (Attention has :playTone) {
            Attention.playTone(Attention.TONE_LAP);
        }
    }

    private function alertGpsLock() as Void {
        if (Attention has :vibrate) {
            Attention.vibrate([
                new Attention.VibeProfile(70, 120),
                new Attention.VibeProfile(0, 70),
                new Attention.VibeProfile(90, 160)
            ]);
        }
        if (Attention has :playTone) {
            Attention.playTone(Attention.TONE_ALERT_HI);
        }
    }

    private function alertShortBuzz() as Void {
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(65, 110)]);
        }
    }

    private function alertFinish() as Void {
        if (Attention has :vibrate) {
            Attention.vibrate([
                new Attention.VibeProfile(100, 250),
                new Attention.VibeProfile(0, 100),
                new Attention.VibeProfile(100, 450)
            ]);
        }
        if (Attention has :playTone) {
            Attention.playTone(Attention.TONE_SUCCESS);
        }
    }
}
