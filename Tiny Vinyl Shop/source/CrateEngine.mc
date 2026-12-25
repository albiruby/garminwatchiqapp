import Toybox.Lang;
import Toybox.Math;

//! Hasil satu kali dig atau pembelian.
class DigResult {
    public var vinylId as Number;
    public var isNew as Boolean = false;
    public var isColored as Boolean = false;
    public var coins as Number = 0;
    //! Id Hewan DJ yang baru bergabung, atau -1.
    public var unlockedDj as Number = -1;
    //! true bila aksi ini melengkapi koleksi menjadi 48/48.
    public var completed as Boolean = false;

    function initialize(id as Number) {
        vinylId = id;
    }
}

//! Crate digging, duplikat, dan Shop (FR-003, BR-003, BR-004).
module CrateEngine {
    const WEIGHT_NEW = 3;
    const WEIGHT_OWNED = 1;
    const COLORED_PERCENT = 10;
    const DUP_COINS = 20;
    const DUP_COLORED_COINS = 40;
    const DJ_UNLOCK_COUNT = 4;
    const PRICE_VINYL = 200;
    const PRICE_DJ = 300;

    //! Total bobot 8 album pada satu genre.
    function genreWeight(store as StorageManager, genre as Number) as Number {
        var owned = store.genreCount(genre);
        return (Catalog.PER_GENRE - owned) * WEIGHT_NEW + owned * WEIGHT_OWNED;
    }

    //! Memetakan roll [0, genreWeight) ke id vinyl.
    function pick(store as StorageManager, genre as Number, roll as Number) as Number {
        var first = genre * Catalog.PER_GENRE;
        for (var id = first; id < first + Catalog.PER_GENRE; id++) {
            roll -= store.ownsVinyl(id) ? WEIGHT_OWNED : WEIGHT_NEW;
            if (roll < 0) {
                return id;
            }
        }
        return first + Catalog.PER_GENRE - 1;
    }

    //! Buka satu crate. null bila token habis.
    function dig(store as StorageManager, genre as Number) as DigResult? {
        if (store.crateTokens < 1) {
            return null;
        }
        var id = pick(store, genre, random(genreWeight(store, genre)));
        return applyDig(store, id, random(100) < COLORED_PERCENT);
    }

    //! Bagian deterministik dari dig (dipisah agar bisa diuji).
    function applyDig(store as StorageManager, id as Number, colored as Boolean) as DigResult {
        var result = new DigResult(id);
        result.isColored = colored;
        store.crateTokens -= 1;
        if (store.ownsVinyl(id) && (!colored || store.isColored(id))) {
            result.coins = colored ? DUP_COLORED_COINS : DUP_COINS;
            store.vinylCoins += result.coins;
        } else {
            result.isNew = !store.ownsVinyl(id);
            if (colored) {
                BitMask.set(store.coloredVinyl, id);
            }
            addVinyl(store, result);
        }
        store.saveCollection();
        store.saveEconomy();
        return result;
    }

    //! Beli album tertentu. null bila coins kurang atau sudah dimiliki.
    function buyVinyl(store as StorageManager, id as Number) as DigResult? {
        if (store.ownsVinyl(id) || store.vinylCoins < PRICE_VINYL) {
            return null;
        }
        var result = new DigResult(id);
        result.isNew = true;
        store.vinylCoins -= PRICE_VINYL;
        addVinyl(store, result);
        store.saveCollection();
        store.saveEconomy();
        return result;
    }

    function buyDj(store as StorageManager, dj as Number) as Boolean {
        if (store.ownsDj(dj) || store.vinylCoins < PRICE_DJ) {
            return false;
        }
        store.vinylCoins -= PRICE_DJ;
        store.ownedDj = store.ownedDj | (1 << dj);
        store.saveCollection();
        store.saveEconomy();
        return true;
    }

    function addVinyl(store as StorageManager, result as DigResult) as Void {
        if (!result.isNew) {
            return;
        }
        BitMask.set(store.ownedVinyl, result.vinylId);
        var genre = result.vinylId / Catalog.PER_GENRE;
        if (!store.ownsDj(genre) && store.genreCount(genre) >= DJ_UNLOCK_COUNT) {
            store.ownedDj = store.ownedDj | (1 << genre);
            result.unlockedDj = genre;
        }
        result.completed = store.total() == Catalog.VINYLS;
    }

    function random(limit as Number) as Number {
        return (Math.rand() & 0x7FFFFFFF) % limit;
    }
}
