import Toybox.Lang;

//! The one live GameState, shared by all screens. Every change goes through commit().
class Game {
    var state as GameState;

    function initialize(s as GameState) {
        state = s;
        Haptics.enabled = s.hapticEnabled;
    }

    function commit() as Void {
        StorageManager.save(state);
    }

    function sync() as Void {
        if (StepEconomy.syncFromDevice(state)) {
            commit();
        }
    }

    function reset() as Void {
        state = StorageManager.reset(state);
    }
}
