import Toybox.Application;
import Toybox.Lang;

//! State permanen pemain (DR-001 s/d DR-005).
//!
//! Seluruh state disimpan sebagai satu nilai Storage. XP dan lastWorkoutEpoch
//! dengan begitu selalu tersimpan bersama, sehingga app yang mati di tengah
//! penyimpanan tidak bisa menggandakan XP (NFR-004).
class StorageManager {

    static const STORAGE_KEY = "save";
    static const SCHEMA_VERSION = 1;
    static const COSTUME_SLOTS = 3;
    static const NO_COSTUME = -1;

    public var quackCoins as Number = 0;
    public var cardioXp as Number = 0;
    public var powerXp as Number = 0;
    public var agilityXp as Number = 0;
    //! startTime (epoch Unix) workout terbaru yang sudah diklaim; 0 = belum pernah sync.
    public var lastWorkoutEpoch as Number = 0;
    public var lastAnimationType as Number = Category.NONE;
    //! Nomor hari lokal dari pencatatan langkah terakhir.
    public var lastStepDate as Number = 0;
    public var lastRecordedSteps as Number = 0;
    public var medalsBitmask as Number = 0;
    public var ownedCostumesBitmask as Number = 0;
    //! ID kostum terpasang per slot: [Head, Body, Gear].
    public var equippedCostumeIds as Array<Number> = [NO_COSTUME, NO_COSTUME, NO_COSTUME] as Array<Number>;
    //! Nomor hari lokal saat bonus Balanced Week terakhir diberikan; 0 = belum pernah.
    public var balancedWeekKey as Number = 0;
    public var weeklyCategoriesMask as Number = 0;
    public var hapticEnabled as Boolean = true;

    function initialize() {
    }

    //! Baca state dari Storage. Field yang hilang atau rusak memakai nilai awal.
    function load() as Void {
        setDefaults();
        var raw = Application.Storage.getValue(STORAGE_KEY);
        if (!(raw instanceof Dictionary)) {
            return;
        }
        var data = raw as Dictionary;
        quackCoins = readCount(data, "quackCoins");
        cardioXp = readCount(data, "cardioXp");
        powerXp = readCount(data, "powerXp");
        agilityXp = readCount(data, "agilityXp");
        lastWorkoutEpoch = readCount(data, "lastWorkoutEpoch");
        lastStepDate = readCount(data, "lastStepDate");
        lastRecordedSteps = readCount(data, "lastRecordedSteps");
        medalsBitmask = readCount(data, "medalsBitmask");
        ownedCostumesBitmask = readCount(data, "ownedCostumesBitmask");
        balancedWeekKey = readCount(data, "balancedWeekKey");
        weeklyCategoriesMask = readCount(data, "weeklyCategoriesMask");

        var animation = data["lastAnimationType"];
        if (animation instanceof Number && animation >= 0 && animation < Category.COUNT) {
            lastAnimationType = animation;
        }
        var haptic = data["hapticEnabled"];
        if (haptic instanceof Boolean) {
            hapticEnabled = haptic;
        }
        var equipped = data["equippedCostumeIds"];
        if (equipped instanceof Array && equipped.size() == COSTUME_SLOTS) {
            for (var i = 0; i < COSTUME_SLOTS; i++) {
                var id = equipped[i];
                if (id instanceof Number) {
                    equippedCostumeIds[i] = id;
                }
            }
        }
    }

    //! Simpan state. Mengembalikan false bila Storage menolak (mis. penuh);
    //! data lama di Storage tetap utuh.
    function save() as Boolean {
        var data = {
            "schemaVersion" => SCHEMA_VERSION,
            "quackCoins" => quackCoins,
            "cardioXp" => cardioXp,
            "powerXp" => powerXp,
            "agilityXp" => agilityXp,
            "lastWorkoutEpoch" => lastWorkoutEpoch,
            "lastAnimationType" => lastAnimationType,
            "lastStepDate" => lastStepDate,
            "lastRecordedSteps" => lastRecordedSteps,
            "medalsBitmask" => medalsBitmask,
            "ownedCostumesBitmask" => ownedCostumesBitmask,
            "equippedCostumeIds" => equippedCostumeIds,
            "balancedWeekKey" => balancedWeekKey,
            "weeklyCategoriesMask" => weeklyCategoriesMask,
            "hapticEnabled" => hapticEnabled
        };
        try {
            Application.Storage.setValue(STORAGE_KEY, data as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>);
        } catch (e) {
            return false;
        }
        return true;
    }

    //! Hapus seluruh progres (Reset Save di SCR-05).
    function reset() as Void {
        Application.Storage.deleteValue(STORAGE_KEY);
        setDefaults();
    }

    //! Tambah XP ke stat kategori terkait. XP tidak pernah berkurang (BR-003).
    function addXp(category as Number, amount as Number) as Void {
        if (amount <= 0) {
            return;
        }
        if (category == Category.CARDIO) {
            cardioXp += amount;
        } else if (category == Category.POWER) {
            powerXp += amount;
        } else if (category == Category.AGILITY) {
            agilityXp += amount;
        }
    }

    function hasMedal(index as Number) as Boolean {
        return (medalsBitmask & (1 << index)) != 0;
    }

    function addMedal(index as Number) as Void {
        medalsBitmask = medalsBitmask | (1 << index);
    }

    function ownsCostume(id as Number) as Boolean {
        return (ownedCostumesBitmask & (1 << id)) != 0;
    }

    function addCostume(id as Number) as Void {
        ownedCostumesBitmask = ownedCostumesBitmask | (1 << id);
    }

    private function setDefaults() as Void {
        quackCoins = 0;
        cardioXp = 0;
        powerXp = 0;
        agilityXp = 0;
        lastWorkoutEpoch = 0;
        lastAnimationType = Category.NONE;
        lastStepDate = 0;
        lastRecordedSteps = 0;
        medalsBitmask = 0;
        ownedCostumesBitmask = 0;
        equippedCostumeIds = [NO_COSTUME, NO_COSTUME, NO_COSTUME] as Array<Number>;
        balancedWeekKey = 0;
        weeklyCategoriesMask = 0;
        hapticEnabled = true;
    }

    private function readCount(data as Dictionary, key as String) as Number {
        var value = data[key];
        if (value instanceof Number && value > 0) {
            return value;
        }
        return 0;
    }
}
