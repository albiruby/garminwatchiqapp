import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;

//! Haptic (and optional tone) cues. Forerunner devices use a single
//! vibration strength, so cues are distinguished by count and length, not
//! intensity.
//!
//! Breathing: one cue at every phase change, timed to the phase edge by the
//! player (SessionPlayerView schedules a tick on the boundary):
//!   inhale = medium pulse, hold = short tap, exhale = long pulse.
//! Breath-synced movements (cat-cow ...) keep a throttled cue, so a 2-minute
//! movement does not buzz every few seconds.
module HapticEngine {

    const PULSE_MS = 120;
    const GAP_MS = 140;
    const MOVE_PHASE_MIN_GAP_MS = 9000;
    const INHALE_MS = 160;
    const HOLD_MS = 60;
    const EXHALE_MS = 380;
    var _lastPhaseMs = null;

    function single() as Void {
        pulses(1, PULSE_MS);
    }

    function doublePulse() as Void {
        pulses(2, PULSE_MS);
        tone(:TONE_LAP);
    }

    function triple() as Void {
        pulses(3, 200);
        tone(:TONE_SUCCESS);
    }

    //! Side change: one long pulse.
    function side() as Void {
        pulses(1, 400);
        tone(:TONE_LAP);
    }

    //! Breathing phase change: phase 0 inhale, 1 hold, 2 exhale, 3 hold.
    function breathPhase(phase) as Void {
        if (phase == null) {
            return;
        }
        var len = (phase == 0) ? INHALE_MS : ((phase == 2) ? EXHALE_MS : HOLD_MS);
        pulses(1, len);
        tone(:TONE_KEY);
    }

    //! Optional sound cue (Settings > Sound cues, off by default). Also needs
    //! the watch's own tones on, and a device that can play tones.
    function tone(kind as Symbol) as Void {
        if (!SettingsRepository.tonesEnabled() || !(Attention has :playTone)) {
            return;
        }
        try {
            var ds = System.getDeviceSettings();
            if ((ds has :tonesOn) && !ds.tonesOn) {
                return;
            }
            var t = Attention.TONE_KEY;
            if (kind == :TONE_LAP) {
                t = Attention.TONE_LAP;
            } else if (kind == :TONE_SUCCESS) {
                t = Attention.TONE_SUCCESS;
            }
            Attention.playTone(t);
        } catch (e) {
        }
    }

    function pulses(count as Number, lengthMs as Number) as Void {
        if (!SettingsRepository.hapticsEnabled()) {
            return;
        }
        if (!(Attention has :vibrate)) {
            return;
        }
        var profile = [];
        for (var i = 0; i < count; i++) {
            if (i > 0) {
                profile.add(new Attention.VibeProfile(0, GAP_MS));
            }
            profile.add(new Attention.VibeProfile(50, lengthMs));
        }
        Attention.vibrate(profile);
    }

    //! Map engine event bits to a cue (highest priority wins). breathPhase is
    //! the breathing phase after the event (null outside breathing).
    function forEvents(evt as Number, phase) as Void {
        if ((evt & SessionEngine.EVT_COMPLETE) != 0) {
            triple();
        } else if ((evt & SessionEngine.EVT_STEP_START) != 0) {
            doublePulse();
        } else if ((evt & SessionEngine.EVT_SIDE) != 0) {
            side();
        } else if ((evt & SessionEngine.EVT_PHASE) != 0) {
            breathPhase(phase);
        }
    }

    //! Breath-synced movement phase change (cat <-> cow). These change every
    //! few seconds: buzz at most about once per breath cycle so the wrist is
    //! not vibrating constantly.
    function phaseCue() as Void {
        var now = System.getTimer();
        if (_lastPhaseMs == null || now - _lastPhaseMs >= MOVE_PHASE_MIN_GAP_MS) {
            _lastPhaseMs = now;
            single();
        }
    }
}
