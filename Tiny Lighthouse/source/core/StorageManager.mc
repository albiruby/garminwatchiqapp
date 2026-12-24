import Toybox.Application;
import Toybox.Lang;
import Toybox.System;

//! The whole save lives under one key, so each write is all-or-nothing.
(:glance)
module StorageManager {
    const KEY = "harbor";

    function load() as HarborState {
        var raw = Application.Storage.getValue(KEY);
        return new HarborState(raw instanceof Dictionary ? raw : null);
    }

    //! NFR-004: called right after every claim, purchase and step sync.
    function save(state as HarborState) as Boolean {
        try {
            Application.Storage.setValue(KEY, state.toDictionary());
            return true;
        } catch (e instanceof Lang.Exception) {
            System.println("save failed: " + e.getErrorMessage());
            return false;
        }
    }

    function clear() as Void {
        Application.Storage.deleteValue(KEY);
    }
}
