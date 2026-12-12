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

    private static const AUTO_LAP_DIST_M = 1000.0f;
    private static const STALE_GUARD_MS = 1500;
    private static const START_CONFIRM_MS = 3000;
    private static const HR_STALE_MS = 10000;
    // A LAP press this soon after a leg change does not change leg again (double press / bounce).
    private static const LEG_GUARD_MS = 2000;
    // Shortest time between two counted pool lengths (also measured from the swim start).
    private static const LENGTH_GUARD_MS = 4000;

    public var state as Number = STATE_READY;
    public var isPaused as Boolean = false;

    // Multi-page indices (Run: 0..1, Swim: 0..2)
    public var runPage as Number = 0;
    public var swimPage as Number = 0;

    // Configurable settings (persisted in Application.Storage)
    public var poolLengthM as Float = 25.0f;
    public var saveTransitions as Boolean = false;

    // Live hardware/sensor state
    public var gpsQuality as Position.Quality = Position.QUALITY_NOT_AVAILABLE;
    public var liveHeartRate as Number? = null;
    private var _lastHrUpdateMs as Number = 0;
    private var _t2GpsLockAlerted as Boolean = false;

    // User HR zones for Run 5-zone arc: [minZ1, maxZ1, maxZ2, maxZ3, maxZ4, maxZ5]
    public var hrZones as Array<Number> = [100, 120, 140, 158, 174, 195] as Array<Number>;

    private var _text as AquathlonText;

    // Active recording session
    private var _session as Session? = null;
    private var _sessionStartSysMs as Number = 0;
    private var _legSessionOffsetMs as Number = 0;
    private var _gpsEnabled as Boolean = false;
    private var _tickTimer as Timer.Timer? = null;

    // Timing & split tracking (milliseconds & meters)
    private var _raceStartSysMs as Number = 0;
    private var _raceEndSysMs as Number = 0;
    private var _legStartSysMs as Number = 0;
    private var _legChangeSysMs as Number = 0;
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

    // Manual pool length counting (LAP = one length)
    private var _swimLengthCount as Number = 0;
    private var _lastLengthSysMs as Number = 0;

    // GPS start confirmation window (second START overrides)
    public var startConfirmUntilMs as Number = 0;

    // Completed splits for Summary & transition screens
    public var r1TimeMs as Number = 0;
    public var r1DistM as Float = 0.0f;
    public var t1TimeMs as Number = 0;
    public var swimTimeMs as Number = 0;
    public var swimDistM as Float = 0.0f;
    public var t2TimeMs as Number = 0;
    public var r2TimeMs as Number = 0;
    public var r2DistM as Float = 0.0f;

    // Summary bookkeeping: the leg the race ended in, and whether that leg was discarded.
    public var finalLeg as Number = STATE_READY;
    public var finalLegDiscarded as Boolean = false;

    // Subtle top-pill toast (only for in-leg events: Auto-Lap, GPS Lock, Run 2 Lap)
    public var statusToast as String? = null;
    private var _toastUntilMs as Number = 0;

    function initialize(text as AquathlonText) {
        _text = text;
        loadSettings();
        loadHrZones();
        var timer = new Timer.Timer();
        timer.start(method(:onTick), 1000, true);
        _tickTimer = timer;
    }

    private function loadSettings() as Void {
        var storedPool = Storage.getValue(KEY_POOL_LEN);
        if (storedPool instanceof Float) {
            poolLengthM = AquathlonMath.normalizePool(storedPool);
        } else if (storedPool instanceof Number) {
            poolLengthM = AquathlonMath.normalizePool(storedPool.toFloat());
        }

        var storedTrans = Storage.getValue(KEY_SAVE_TRANS);
        if (storedTrans instanceof Boolean) {
            saveTransitions = storedTrans;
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

    // --- Settings ---

    public function cyclePoolLength() as Void {
        poolLengthM = AquathlonMath.nextPool(poolLengthM);
        Storage.setValue(KEY_POOL_LEN, poolLengthM);
        WatchUi.requestUpdate();
    }

    public function formatPoolLabel() as String {
        return AquathlonMath.poolLabel(poolLengthM);
    }

    public function setSaveTransitions(enabled as Boolean) as Void {
        saveTransitions = enabled;
        Storage.setValue(KEY_SAVE_TRANS, saveTransitions);
        WatchUi.requestUpdate();
    }

    // --- GPS start guard ---

    public function isGpsReady() as Boolean {
        return gpsQuality == Position.QUALITY_GOOD || gpsQuality == Position.QUALITY_USABLE;
    }

    public function armStartConfirm() as Void {
        startConfirmUntilMs = System.getTimer() + START_CONFIRM_MS;
        showToast(_text.toastPressAgain, 2500);
    }

    public function isStartConfirmActive() as Boolean {
        return (startConfirmUntilMs > 0) && (System.getTimer() < startConfirmUntilMs);
    }

    // --- Page switching (UP / DOWN) ---

    public function nextPage() as Void {
        if (state == STATE_RUN1 || state == STATE_RUN2) {
            runPage = (runPage + 1) % 2;
        } else if (state == STATE_SWIM) {
            swimPage = (swimPage + 1) % 3;
        }
        WatchUi.requestUpdate();
    }

    public function prevPage() as Void {
        if (state == STATE_RUN1 || state == STATE_RUN2) {
            runPage = (runPage + 1) % 2;
        } else if (state == STATE_SWIM) {
            swimPage = (swimPage + 2) % 3;
        }
        WatchUi.requestUpdate();
    }

    // --- GPS management ---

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
        }
        gpsQuality = Position.QUALITY_NOT_AVAILABLE;
    }

    public function onPosition(info as Position.Info) as Void {
        gpsQuality = info.accuracy;
        if (state == STATE_T2 && !_t2GpsLockAlerted && isGpsReady()) {
            _t2GpsLockAlerted = true;
            alertGpsLock();
            showToast(_text.toastGpsLocked, 2000);
        }
        WatchUi.requestUpdate();
    }

    public function updateSensorInfo(info as Sensor.Info) as Void {
        var hr = info.heartRate;
        if (hr != null && hr > 0) {
            liveHeartRate = hr;
            _lastHrUpdateMs = System.getTimer();
        }
    }

    public function onTick() as Void {
        var now = System.getTimer();
        if (startConfirmUntilMs > 0 && now >= startConfirmUntilMs) {
            startConfirmUntilMs = 0;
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

            var paceTxt = AquathlonMath.formatPace(AquathlonMath.paceSec(lapTimeMs, lapDistM, 50.0f, 1000.0f));

            _lapStartDistM = distM;
            _lapStartLegMs = nowLegMs;
            // Catch up if GPS jumped past more than one boundary.
            while (_nextAutoLapDistM <= distM) {
                _nextAutoLapDistM += AUTO_LAP_DIST_M;
            }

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

    public function getSwimLengthCount() as Number {
        return _swimLengthCount;
    }

    // --- Race flow control ---

    public function startRace() as Void {
        if (state != STATE_READY) {
            return;
        }
        var now = System.getTimer();
        _raceStartSysMs = now;
        _raceEndSysMs = 0;
        _racePausedAccumMs = 0;
        startConfirmUntilMs = 0;
        r1TimeMs = 0;
        r1DistM = 0.0f;
        t1TimeMs = 0;
        swimTimeMs = 0;
        swimDistM = 0.0f;
        t2TimeMs = 0;
        r2TimeMs = 0;
        r2DistM = 0.0f;
        finalLeg = STATE_READY;
        finalLegDiscarded = false;

        enterLeg(STATE_RUN1, now);
        alertLegChange();
    }

    // BACK/LAP button during the race.
    public function handleLapAdvance() as Void {
        if (isPaused) {
            return;
        }

        if (state == STATE_SWIM) {
            countSwimLength();
            return;
        }

        var now = System.getTimer();
        var isLegChange = (state == STATE_RUN1 || state == STATE_T1 || state == STATE_T2);
        if (isLegChange && (now - _legChangeSysMs) < LEG_GUARD_MS) {
            return;
        }

        if (state == STATE_RUN1) {
            advanceLeg(STATE_T1, now);
        } else if (state == STATE_T1) {
            advanceLeg(STATE_SWIM, now);
        } else if (state == STATE_T2) {
            advanceLeg(STATE_RUN2, now);
        } else if (state == STATE_RUN2) {
            // Manual lap inside Run 2
            var sess = _session;
            if (sess != null && sess.isRecording()) {
                sess.addLap();
                _lapStartDistM = getLegDistanceM();
                _lapStartLegMs = getLegElapsedMs();
                _nextAutoLapDistM = _lapStartDistM + AUTO_LAP_DIST_M;
                alertShortBuzz();
                showToast(_text.toastLap, 1600);
            }
        }
    }

    private function advanceLeg(nextState as Number, atMs as Number) as Void {
        captureCurrentLegMetrics();
        closeActiveSession(true);
        enterLeg(nextState, atMs);
        alertLegChange();
    }

    // LAP during swim = one completed pool length.
    public function countSwimLength() as Void {
        if (state != STATE_SWIM || isPaused) {
            return;
        }
        var now = System.getTimer();
        if ((now - _lastLengthSysMs) < LENGTH_GUARD_MS || (now - _legChangeSysMs) < LENGTH_GUARD_MS) {
            return;
        }
        _lastLengthSysMs = now;
        _swimLengthCount += 1;

        var sess = _session;
        if (sess != null && sess.isRecording()) {
            sess.addLap();
        }

        showToast(_text.lblLen + " " + _swimLengthCount.toString() + " | " + getSwimDistanceWholeM().toString() + "m", 1600);
        alertShortBuzz();
    }

    // From the swim pause menu: take back the last counted length (screen and summary only;
    // the FIT lap already written cannot be removed).
    public function undoSwimLength() as Void {
        if (state != STATE_SWIM || _swimLengthCount <= 0) {
            return;
        }
        _swimLengthCount -= 1;
        showToast(_text.toastUndo, 1600);
    }

    // Called from the pause menu: finish swim and start T2 at the moment
    // START was pressed, so the menu time belongs to T2, not to the swim.
    public function finishSwim() as Void {
        if (state != STATE_SWIM) {
            return;
        }

        var transitionStart = isPaused ? _pauseStartSysMs : System.getTimer();
        captureCurrentLegMetrics();
        isPaused = false;

        closeActiveSession(true);
        enterLeg(STATE_T2, transitionStart);
        alertLegChange();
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

    public function canUndoLength() as Boolean {
        return state == STATE_SWIM && _swimLengthCount > 0;
    }

    public function finishRace(saveCurrentLeg as Boolean) as Void {
        if (state == STATE_READY || state == STATE_SUMMARY) {
            return;
        }
        if (isPaused) {
            var pausedDelta = System.getTimer() - _pauseStartSysMs;
            if (pausedDelta > 0) {
                _legPausedAccumMs += pausedDelta;
                _racePausedAccumMs += pausedDelta;
            }
            isPaused = false;
        }
        finalLeg = state;
        finalLegDiscarded = !saveCurrentLeg;
        if (saveCurrentLeg) {
            captureCurrentLegMetrics();
        }
        closeActiveSession(saveCurrentLeg);
        disableGps();
        _raceEndSysMs = System.getTimer();
        state = STATE_SUMMARY;
        statusToast = null;
        alertFinish();
        WatchUi.requestUpdate();
    }

    private function enterLeg(nextState as Number, startAtMs as Number) as Void {
        state = nextState;
        isPaused = false;
        statusToast = null;
        _legStartSysMs = startAtMs;
        _legChangeSysMs = System.getTimer();
        _legPausedAccumMs = 0;
        _legSessionOffsetMs = 0;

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
            _swimLengthCount = 0;
            _lastLengthSysMs = 0;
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
        // Only one Session may exist at a time: close any leftover before creating the next.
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
        _legSessionOffsetMs = _sessionStartSysMs - _legStartSysMs;
        if (_legSessionOffsetMs < 0) {
            _legSessionOffsetMs = 0;
        }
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

    // --- Live metric getters ---

    // Live race clock; on the summary it is the sum of the kept splits, so a discarded
    // leg is not counted and the total always matches the rows shown.
    public function getTotalRaceMs() as Number {
        if (state == STATE_READY) {
            return 0;
        }
        if (state == STATE_SUMMARY) {
            return r1TimeMs + t1TimeMs + swimTimeMs + t2TimeMs + r2TimeMs;
        }
        var refMs = isPaused ? _pauseStartSysMs : System.getTimer();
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
        if (sess != null && (System.getTimer() - _sessionStartSysMs) >= STALE_GUARD_MS) {
            var info = Activity.getActivityInfo();
            if (info != null) {
                var tTime = info.timerTime;
                if (tTime != null && tTime > 0) {
                    return tTime + _legSessionOffsetMs;
                }
            }
        }
        return wallElapsed;
    }

    public function getLegDistanceM() as Float {
        if (state == STATE_SWIM) {
            return getSwimDistanceWholeM().toFloat();
        }
        if (state != STATE_RUN1 && state != STATE_RUN2) {
            return 0.0f;
        }

        var sess = _session;
        if (sess != null) {
            var info = Activity.getActivityInfo();
            if (info != null) {
                var d = info.elapsedDistance;
                if (d != null) {
                    // Right after a new session starts the info can still carry the old leg.
                    if ((System.getTimer() - _sessionStartSysMs < STALE_GUARD_MS) && d > 50.0f) {
                        return 0.0f;
                    }
                    return d;
                }
            }
        }
        return 0.0f;
    }

    public function getSwimDistanceWholeM() as Number {
        return AquathlonMath.poolDistanceM(_swimLengthCount, poolLengthM);
    }

    public function getLapDistanceM() as Float {
        var d = getLegDistanceM() - _lapStartDistM;
        return (d > 0.0f) ? d : 0.0f;
    }

    public function getLapPaceSecPerKm() as Number? {
        return AquathlonMath.paceSec(getLegElapsedMs() - _lapStartLegMs, getLapDistanceM(), 20.0f, 1000.0f);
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
        if (state == STATE_SWIM) {
            return getFreshLiveHeartRate();
        }

        if (_session != null) {
            var info = Activity.getActivityInfo();
            if (info != null) {
                var hr = info.currentHeartRate;
                if (hr != null && hr > 0) {
                    return hr;
                }
            }
        }
        return getFreshLiveHeartRate();
    }

    private function getFreshLiveHeartRate() as Number? {
        var hr = liveHeartRate;
        if (hr == null || hr <= 0) {
            return null;
        }
        if (_lastHrUpdateMs <= 0 || (System.getTimer() - _lastHrUpdateMs) > HR_STALE_MS) {
            return null;
        }
        return hr;
    }

    public function getHrZoneIndex(hr as Number?) as Number {
        return AquathlonMath.zoneIndex(hr, hrZones);
    }

    public function getSwimAvgPaceSecPer100m() as Number? {
        return AquathlonMath.paceSec(getLegElapsedMs(), getLegDistanceM(), 20.0f, 100.0f);
    }

    public function getSwimAvgHr() as Number? {
        if (_swimHrCount > 0) {
            return _swimHrSum / _swimHrCount;
        }
        if (_session != null) {
            var info = Activity.getActivityInfo();
            if (info != null) {
                var avg = info.averageHeartRate;
                if (avg != null && avg > 0) {
                    return avg;
                }
            }
        }
        return null;
    }

    public function getSwimMaxHr() as Number? {
        if (_swimMaxHr > 0) {
            return _swimMaxHr;
        }
        if (_session != null) {
            var info = Activity.getActivityInfo();
            if (info != null) {
                var max = info.maxHeartRate;
                if (max != null && max > 0) {
                    return max;
                }
            }
        }
        return null;
    }

    public function shutdown() as Void {
        var timer = _tickTimer;
        if (timer != null) {
            timer.stop();
            _tickTimer = null;
        }
        // App closed by the system mid-race: keep what was recorded.
        closeActiveSession(true);
        disableGps();
    }

    // --- Haptics & tones ---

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
