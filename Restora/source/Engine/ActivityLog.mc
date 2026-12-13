import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.Lang;

//! Records a session as a Garmin Connect activity (FIT file): duration,
//! heart rate from the watch and one lap per exercise. Runs only when the
//! user left "Save to Garmin Connect" on, and only on devices with
//! ActivityRecording. Every call is best effort: a failure never stops the
//! session itself, it only means no activity is saved.
//!
//! Lifecycle (driven by SessionPlayerView):
//!   start()  first exercise starts (after the countdown)
//!   pause()/resume()  follow the session's pause state
//!   lap()    each later exercise starts
//!   finish(save)  save when the session record is saved, else discard
class ActivityLog {

    hidden var _session = null;
    hidden var _cat as Number;
    hidden var _name as String;
    hidden var _running as Boolean = false;

    function initialize(cat as Number, name as String) {
        _cat = cat;
        _name = name;
    }

    function isRecording() as Boolean {
        return _session != null;
    }

    function start() as Void {
        if (_session != null || !ActivityLogKit.enabled()) {
            return;
        }
        try {
            _session = ActivityRecording.createSession({
                :name => ActivityLogKit.title(_name),
                :sport => Activity.SPORT_TRAINING,
                :subSport => ActivityLogKit.subSportFor(_cat)
            });
            _session.start();
            _running = true;
            ActivityLogKit.active = self;
        } catch (e) {
            _session = null;
            _running = false;
        }
    }

    function pause() as Void {
        if (_session == null || !_running) {
            return;
        }
        try {
            _session.stop();
            _running = false;
        } catch (e) {
        }
    }

    function resume() as Void {
        if (_session == null || _running) {
            return;
        }
        try {
            _session.start();
            _running = true;
        } catch (e) {
        }
    }

    function lap() as Void {
        if (_session == null || !_running) {
            return;
        }
        try {
            _session.addLap();
        } catch (e) {
        }
    }

    //! save: true when the session is kept in RESTORA history too, so the
    //! watch history and Garmin Connect always agree.
    function finish(save as Boolean) as Boolean {
        if (_session == null) {
            return false;
        }
        var ok = false;
        try {
            if (_running) {
                _session.stop();
            }
            _running = false;
            ok = save ? _session.save() : false;
            if (!save) {
                _session.discard();
            }
        } catch (e) {
            ok = false;
        }
        _session = null;
        ActivityLogKit.active = null;
        return ok;
    }
}

//! Helpers for ActivityLog (kept in a module so they need no instance).
module ActivityLogKit {

    //! The recording in progress, so the app can close it if it is stopped
    //! by the system mid-session (RestoraApp.onStop discards it, matching
    //! the session, which is not saved to history either).
    var active = null;

    function supported() as Boolean {
        return (Toybox has :ActivityRecording) && (ActivityRecording has :createSession);
    }

    function enabled() as Boolean {
        return SettingsRepository.recordActivity() && supported();
    }

    //! Activity name shown in Garmin Connect, e.g. "RESTORA Leg Relief".
    //! FIT names are short: keep it to 32 characters.
    function title(name as String) as String {
        var t = "RESTORA " + name;
        return (t.length() > 32) ? t.substring(0, 32) : t;
    }

    //! Training + a sub sport that matches the module. Sub sports that an
    //! older firmware does not know fall back to generic.
    //! Category id for custom strength workouts (not a RESTORA module).
    const CAT_STRENGTH = -1;

    function subSportFor(cat as Number) {
        if (cat == CAT_STRENGTH) {
            if (Activity has :SUB_SPORT_STRENGTH_TRAINING) {
                return Activity.SUB_SPORT_STRENGTH_TRAINING;
            }
            return Activity.SUB_SPORT_GENERIC;
        }
        if (cat == Models.CAT_BREATHE || cat == Models.CAT_MIND) {
            if (Activity has :SUB_SPORT_BREATHING) {
                return Activity.SUB_SPORT_BREATHING;
            }
        } else if (cat == Models.CAT_PREHAB || cat == Models.CAT_CORE) {
            if (Activity has :SUB_SPORT_STRENGTH_TRAINING) {
                return Activity.SUB_SPORT_STRENGTH_TRAINING;
            }
        } else if (cat == Models.CAT_WARMUP || cat == Models.CAT_DRILLS) {
            if (Activity has :SUB_SPORT_CARDIO_TRAINING) {
                return Activity.SUB_SPORT_CARDIO_TRAINING;
            }
        } else if (Activity has :SUB_SPORT_FLEXIBILITY_TRAINING) {
            return Activity.SUB_SPORT_FLEXIBILITY_TRAINING;
        }
        return Activity.SUB_SPORT_GENERIC;
    }
}
