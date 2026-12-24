import Toybox.Application;
import Toybox.Lang;

//! Persistensi lokal (DR-001 s.d. DR-005). Semua field dibaca sekali saat load().
//! Setiap perubahan langsung ditulis ke Application.Storage (NFR-004).
class StorageManager {
    static const SCHEMA_VERSION = 1;
    //! Isi awal: 1 vinyl Jazz (id 0) dan DJ Kucing (id 0).
    static const STARTER_VINYL = 0;
    static const STARTER_DJ = 0;

    public var crateTokens as Number = 0;
    public var vinylCoins as Number = 0;
    public var lastStepDate as Number = 0;
    public var lastRecordedSteps as Number = 0;
    public var carryTokenSteps as Number = 0;
    public var carryCoinSteps as Number = 0;
    public var activeVinylId as Number = 0;
    public var activeDjId as Number = 0;
    public var isSpinning as Boolean = true;
    public var rpmMode as Number = 33;
    public var ownedVinyl as Array<Number> = [1, 0] as Array<Number>;
    public var coloredVinyl as Array<Number> = [0, 0] as Array<Number>;
    public var ownedDj as Number = 1;
    public var hapticEnabled as Boolean = true;
    public var tonearmStyle as Number = 0;

    function initialize() {
        setDefaults();
    }

    function setDefaults() as Void {
        crateTokens = 0;
        vinylCoins = 0;
        lastStepDate = 0;
        lastRecordedSteps = 0;
        carryTokenSteps = 0;
        carryCoinSteps = 0;
        activeVinylId = STARTER_VINYL;
        activeDjId = STARTER_DJ;
        isSpinning = true;
        rpmMode = 33;
        ownedVinyl = [0, 0] as Array<Number>;
        BitMask.set(ownedVinyl, STARTER_VINYL);
        coloredVinyl = [0, 0] as Array<Number>;
        ownedDj = 1 << STARTER_DJ;
        hapticEnabled = true;
        tonearmStyle = 0;
    }

    function load() as Void {
        setDefaults();
        if (Application.Storage.getValue("schemaVersion") == null) {
            saveAll();
            return;
        }
        crateTokens = readNumber("crateTokens", 0, 0, null);
        vinylCoins = readNumber("vinylCoins", 0, 0, null);
        lastStepDate = readNumber("lastStepDate", 0, 0, null);
        lastRecordedSteps = readNumber("lastRecordedSteps", 0, 0, null);
        carryTokenSteps = readNumber("carryTokenSteps", 0, 0, StepEconomy.STEPS_PER_TOKEN - 1);
        carryCoinSteps = readNumber("carryCoinSteps", 0, 0, StepEconomy.STEPS_PER_COIN - 1);
        ownedVinyl = readMask("ownedVinylBitmask");
        BitMask.set(ownedVinyl, STARTER_VINYL);
        coloredVinyl = readMask("coloredVinylBitmask");
        ownedDj = readNumber("ownedDjBitmask", 0, 0, (1 << Catalog.GENRES) - 1) | (1 << STARTER_DJ);
        activeVinylId = readNumber("activeVinylId", STARTER_VINYL, 0, Catalog.VINYLS - 1);
        if (!BitMask.contains(ownedVinyl, activeVinylId)) {
            activeVinylId = STARTER_VINYL;
        }
        activeDjId = readNumber("activeDjId", STARTER_DJ, 0, Catalog.GENRES - 1);
        if (!ownsDj(activeDjId)) {
            activeDjId = STARTER_DJ;
        }
        isSpinning = readBoolean("isSpinning", true);
        rpmMode = readNumber("rpmMode", 33, 33, 45) == 45 ? 45 : 33;
        hapticEnabled = readBoolean("hapticEnabled", true);
        tonearmStyle = readNumber("tonearmStyle", 0, 0, 2);
    }

    function saveAll() as Void {
        Application.Storage.setValue("schemaVersion", SCHEMA_VERSION);
        saveEconomy();
        saveCollection();
        saveTurntable();
        saveSettings();
    }

    function saveEconomy() as Void {
        Application.Storage.setValue("crateTokens", crateTokens);
        Application.Storage.setValue("vinylCoins", vinylCoins);
        Application.Storage.setValue("lastStepDate", lastStepDate);
        Application.Storage.setValue("lastRecordedSteps", lastRecordedSteps);
        Application.Storage.setValue("carryTokenSteps", carryTokenSteps);
        Application.Storage.setValue("carryCoinSteps", carryCoinSteps);
    }

    function saveCollection() as Void {
        Application.Storage.setValue("ownedVinylBitmask", ownedVinyl as Array<Application.Storage.ValueType>);
        Application.Storage.setValue("coloredVinylBitmask", coloredVinyl as Array<Application.Storage.ValueType>);
        Application.Storage.setValue("ownedDjBitmask", ownedDj);
    }

    function saveTurntable() as Void {
        Application.Storage.setValue("activeVinylId", activeVinylId);
        Application.Storage.setValue("activeDjId", activeDjId);
        Application.Storage.setValue("isSpinning", isSpinning);
    }

    function saveSettings() as Void {
        Application.Storage.setValue("rpmMode", rpmMode);
        Application.Storage.setValue("hapticEnabled", hapticEnabled);
        Application.Storage.setValue("tonearmStyle", tonearmStyle);
    }

    function reset() as Void {
        // Tanggal & langkah terakhir dipertahankan agar langkah hari ini tidak diklaim dua kali.
        var date = lastStepDate;
        var steps = lastRecordedSteps;
        setDefaults();
        lastStepDate = date;
        lastRecordedSteps = steps;
        saveAll();
    }

    function ownsVinyl(id as Number) as Boolean {
        return BitMask.contains(ownedVinyl, id);
    }

    function isColored(id as Number) as Boolean {
        return BitMask.contains(coloredVinyl, id);
    }

    function ownsDj(dj as Number) as Boolean {
        return (ownedDj & (1 << dj)) != 0;
    }

    function genreCount(genre as Number) as Number {
        return BitMask.countRange(ownedVinyl, genre * Catalog.PER_GENRE, Catalog.PER_GENRE);
    }

    function total() as Number {
        return BitMask.count(ownedVinyl);
    }

    private function readNumber(key as String, fallback as Number, min as Number, max as Number?) as Number {
        var v = Application.Storage.getValue(key);
        if (v instanceof Lang.Number && v >= min && (max == null || v <= max)) {
            return v;
        }
        return fallback;
    }

    private function readBoolean(key as String, fallback as Boolean) as Boolean {
        var v = Application.Storage.getValue(key);
        return v instanceof Lang.Boolean ? v : fallback;
    }

    private function readMask(key as String) as Array<Number> {
        var out = [0, 0] as Array<Number>;
        var v = Application.Storage.getValue(key);
        if (v instanceof Lang.Array && v.size() == 2) {
            for (var i = 0; i < 2; i++) {
                var part = v[i];
                if (part instanceof Lang.Number) {
                    out[i] = part & (i == 0 ? 0x3FFFFFFF : 0x3FFFF); // hanya 48 slot terpakai
                }
            }
        }
        return out;
    }
}
