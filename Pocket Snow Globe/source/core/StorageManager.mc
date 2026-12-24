import Toybox.Application.Storage;
import Toybox.Lang;

// Seluruh save disimpan sebagai satu dictionary, sehingga saldo dan kepemilikan
// selalu tertulis bersama (NFR-004).
(:glance)
module StorageManager {
    const SCHEMA_VERSION = 1;
    const SAVE_KEY = "save";

    // Dictionary kosong berarti belum ada save yang valid.
    function read() as Dictionary {
        var raw = Storage.getValue(SAVE_KEY);
        if (raw instanceof Dictionary) {
            var version = raw["schemaVersion"];
            if (version instanceof Number && version == SCHEMA_VERSION) {
                return raw as Dictionary;
            }
        }
        return {};
    }

    function write(save as Dictionary) as Void {
        save["schemaVersion"] = SCHEMA_VERSION;
        Storage.setValue(SAVE_KEY, save as Storage.ValueType);
    }

    function clear() as Void {
        Storage.deleteValue(SAVE_KEY);
    }

    function number(save as Dictionary, key as String, fallback as Number) as Number {
        var value = save[key];
        return (value instanceof Number) ? value : fallback;
    }

    function flag(save as Dictionary, key as String, fallback as Boolean) as Boolean {
        var value = save[key];
        return (value instanceof Boolean) ? value : fallback;
    }

    // Selalu mengembalikan salinan 2 integer yang aman diubah.
    function mask(save as Dictionary, key as String) as Array<Number> {
        var value = save[key];
        if (value instanceof Array && value.size() == 2
                && value[0] instanceof Number && value[1] instanceof Number) {
            return [value[0], value[1]] as Array<Number>;
        }
        return [0, 0] as Array<Number>;
    }
}
