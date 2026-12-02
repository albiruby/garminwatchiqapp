import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

module SpriteLoader {
    var _cache as Dictionary<Number, BitmapResource> = {};
    const MAX_CACHED = 16;

    function getSpeciesBitmap(speciesIdx as Number) as BitmapResource? {
        if (speciesIdx < 0 || speciesIdx >= GameConfig.TOTAL_SPECIES) {
            return null;
        }
        if (_cache.hasKey(speciesIdx)) {
            return _cache[speciesIdx];
        }
        if (_cache.size() >= MAX_CACHED) {
            _cache = {};
        }
        try {
            var bmp = WatchUi.loadResource(SpeciesData.getDrawableId(speciesIdx)) as BitmapResource;
            _cache[speciesIdx] = bmp;
            return bmp;
        } catch (ex) {
            return null;
        }
    }

    function clearCache() as Void {
        _cache = {};
    }
}
