import Toybox.Application.Storage;
import Toybox.Lang;

module SaveManager {
    const KEY_PRIMARY = "mt_save_v1";
    const KEY_BACKUP  = "mt_save_v1_bak";

    function computeChecksum(data as Dictionary) as Number {
        var h = 2166136261l;
        var keys = ["ver", "coins", "biome", "steps", "harv", "wat", "days", "dayKey", "lSteps", "lMin", "store", "sAct", "qMask", "flags"];
        for (var i = 0; i < keys.size(); i++) {
            var v = data[keys[i]];
            var n = (v instanceof Number) ? v : 0;
            h = ((h ^ (n & 0xFFFFFFFFl)) * 16777619l) & 0x7FFFFFFFl;
        }
        var dex = data["dex"];
        if (dex instanceof Array) {
            for (var i = 0; i < dex.size(); i++) {
                h = ((h ^ (dex[i] as Number)) * 16777619l) & 0x7FFFFFFFl;
            }
        }
        var pots = data["pots"];
        if (pots instanceof Array) {
            for (var i = 0; i < pots.size(); i++) {
                h = ((h ^ (pots[i] as Number)) * 16777619l) & 0x7FFFFFFFl;
            }
        }
        return h.toNumber();
    }

    function isValidPayload(payload as Object?) as Boolean {
        if (!(payload instanceof Dictionary)) {
            return false;
        }
        var dict = payload as Dictionary;
        if (!dict.hasKey("ver") || !dict.hasKey("crc") || !dict.hasKey("dex") || !dict.hasKey("pots")) {
            return false;
        }
        var savedCrc = dict["crc"];
        if (!(savedCrc instanceof Number)) {
            return false;
        }
        return computeChecksum(dict) == (savedCrc as Number);
    }

    function load() as Dictionary? {
        try {
            var primary = Storage.getValue(KEY_PRIMARY);
            if (isValidPayload(primary)) {
                return primary as Dictionary;
            }
            var backup = Storage.getValue(KEY_BACKUP);
            if (isValidPayload(backup)) {
                Storage.setValue(KEY_PRIMARY, backup);
                return backup as Dictionary;
            }
        } catch (ex) {
            return null;
        }
        return null;
    }

    function save(data as Dictionary) as Boolean {
        try {
            data["ver"] = GameConfig.SAVE_VERSION;
            data["crc"] = computeChecksum(data);
            var existing = Storage.getValue(KEY_PRIMARY);
            if (isValidPayload(existing)) {
                Storage.setValue(KEY_BACKUP, existing);
            }
            Storage.setValue(KEY_PRIMARY, data);
            return true;
        } catch (ex) {
            return false;
        }
    }

    function clearAll() as Void {
        try {
            Storage.deleteValue(KEY_PRIMARY);
            Storage.deleteValue(KEY_BACKUP);
        } catch (ex) {
        }
    }
}
