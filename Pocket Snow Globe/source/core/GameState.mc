import Toybox.Lang;
import Toybox.System;

// Status permainan. Setiap perubahan langsung ditulis ke Storage (NFR-004).
class GameState {
    public var starflakes as Number = 0;
    public var ownedThemes as Array<Number> = [0, 0] as Array<Number>;
    public var favoriteThemes as Array<Number> = [0, 0] as Array<Number>;
    public var ownedParticles as Number = 1;
    public var ownedBases as Number = 1;
    public var activeThemeId as Number = 0;
    // -1 = ikuti bawaan tema.
    public var customParticleId as Number = -1;
    public var customBaseId as Number = -1;
    public var hapticEnabled as Boolean = true;
    public var autoTimeSkyEnabled as Boolean = true;

    private var _lastStepDate as Number = 0;
    private var _lastRecordedSteps as Number = 0;
    private var _carrySteps as Number = 0;

    function initialize() {
        load();
    }

    private function load() as Void {
        var data = StorageManager.read();
        starflakes = StorageManager.number(data, "starflakes", 0);
        _lastStepDate = StorageManager.number(data, "lastStepDate", 0);
        _lastRecordedSteps = StorageManager.number(data, "lastRecordedSteps", 0);
        _carrySteps = StorageManager.number(data, "carrySteps", 0);
        ownedThemes = StorageManager.mask(data, "ownedThemesBitmask");
        favoriteThemes = StorageManager.mask(data, "favoriteThemesBitmask");
        ownedParticles = StorageManager.number(data, "ownedParticlesBitmask", 0) | 1;
        ownedBases = StorageManager.number(data, "ownedBasesBitmask", 0) | 1;
        activeThemeId = StorageManager.number(data, "activeThemeId", ThemeCatalog.STARTER);
        customParticleId = StorageManager.number(data, "customParticleId", -1);
        customBaseId = StorageManager.number(data, "customBaseId", -1);
        hapticEnabled = StorageManager.flag(data, "hapticEnabled", true);
        autoTimeSkyEnabled = StorageManager.flag(data, "autoTimeSkyEnabled", true);

        ThemeMask.set(ownedThemes, ThemeCatalog.STARTER, true);
        if (activeThemeId < 0 || activeThemeId >= THEME_COUNT || !ownsTheme(activeThemeId)) {
            activeThemeId = ThemeCatalog.STARTER;
        }
        if (customParticleId < 0 || customParticleId >= PARTICLE_KINDS || !ownsParticle(customParticleId)) {
            customParticleId = -1;
        }
        if (customBaseId < 0 || customBaseId >= BASE_KINDS || !ownsBase(customBaseId)) {
            customBaseId = -1;
        }
    }

    private function save() as Void {
        StorageManager.write({
            "starflakes" => starflakes,
            "lastStepDate" => _lastStepDate,
            "lastRecordedSteps" => _lastRecordedSteps,
            "carrySteps" => _carrySteps,
            "ownedThemesBitmask" => ownedThemes,
            "favoriteThemesBitmask" => favoriteThemes,
            "ownedParticlesBitmask" => ownedParticles,
            "ownedBasesBitmask" => ownedBases,
            "activeThemeId" => activeThemeId,
            "customParticleId" => customParticleId,
            "customBaseId" => customBaseId,
            // Disiapkan untuk Custom Mixer (di luar v1).
            "customFigurineId" => -1,
            "isCustomActive" => false,
            "hapticEnabled" => hapticEnabled,
            "autoTimeSkyEnabled" => autoTimeSkyEnabled
        });
    }

    // Mengklaim langkah baru. Mengembalikan Starflakes yang didapat.
    function claimSteps(steps as Number?, today as Number) as Number {
        var result = StepEconomy.convert(steps, today, _lastStepDate, _lastRecordedSteps, _carrySteps);
        if (result[1] != _lastStepDate || result[2] != _lastRecordedSteps) {
            starflakes += result[0];
            _lastStepDate = result[1];
            _lastRecordedSteps = result[2];
            _carrySteps = result[3];
            save();
        }
        return result[0];
    }

    function ownsTheme(id as Number) as Boolean {
        return ThemeMask.contains(ownedThemes, id);
    }

    function ownsParticle(id as Number) as Boolean {
        return (ownedParticles & (1 << id)) != 0;
    }

    function ownsBase(id as Number) as Boolean {
        return (ownedBases & (1 << id)) != 0;
    }

    function ownedCount() as Number {
        return ThemeMask.count(ownedThemes);
    }

    function isFavorite(id as Number) as Boolean {
        return ThemeMask.contains(favoriteThemes, id);
    }

    // Beli & pasang. Mengembalikan false bila sudah dimiliki atau saldo kurang.
    function buyTheme(id as Number) as Boolean {
        if (ownsTheme(id) || !pay(ThemeCatalog.price(id))) {
            return false;
        }
        ThemeMask.set(ownedThemes, id, true);
        activeThemeId = id;
        save();
        return true;
    }

    function buyParticle(id as Number) as Boolean {
        if (ownsParticle(id) || !pay(ThemeCatalog.PARTICLE_PRICE[id])) {
            return false;
        }
        ownedParticles |= 1 << id;
        customParticleId = id;
        save();
        return true;
    }

    function buyBase(id as Number) as Boolean {
        if (ownsBase(id) || !pay(ThemeCatalog.BASE_PRICE[id])) {
            return false;
        }
        ownedBases |= 1 << id;
        customBaseId = id;
        save();
        return true;
    }

    private function pay(price as Number) as Boolean {
        if (starflakes < price) {
            return false;
        }
        starflakes -= price;
        return true;
    }

    function displayTheme(id as Number) as Void {
        activeThemeId = id;
        save();
    }

    function useParticle(id as Number) as Void {
        customParticleId = id;
        save();
    }

    function useBase(id as Number) as Void {
        customBaseId = id;
        save();
    }

    function toggleFavorite(id as Number) as Boolean {
        var on = !isFavorite(id);
        ThemeMask.set(favoriteThemes, id, on);
        save();
        return on;
    }

    // Globe berikutnya di antara favorit; tanpa favorit, di antara yang dimiliki.
    function cycleTheme(direction as Number) as Void {
        var pool = ThemeMask.count(favoriteThemes) > 0 ? favoriteThemes : ownedThemes;
        var id = activeThemeId;
        do {
            id = (id + direction + THEME_COUNT) % THEME_COUNT;
        } while (!ThemeMask.contains(pool, id));
        if (id != activeThemeId) {
            displayTheme(id);
        }
    }

    function setHaptic(on as Boolean) as Void {
        hapticEnabled = on;
        save();
    }

    function setAutoTimeSky(on as Boolean) as Void {
        autoTimeSkyEnabled = on;
        save();
    }

    // Menghapus koleksi. Langkah hari ini yang sudah diklaim tidak diberikan lagi.
    function reset() as Void {
        var date = _lastStepDate;
        var steps = _lastRecordedSteps;
        StorageManager.clear();
        load();
        _lastStepDate = date;
        _lastRecordedSteps = steps;
        save();
    }
}
