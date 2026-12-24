import Toybox.Lang;
import Toybox.Math;

//! Aturan permainan tanpa kode tampilan: gerak rel, penyajian, tamu, dan toko.
class Game {
    enum { REVEAL_DISH, REVEAL_GUEST, REVEAL_MASTER }
    enum { COOK_OK, COOK_FULL, COOK_SHORT }

    const MEAL_TICKS = 12;
    const REVEAL_DELAY = 10;

    var state as GameState;
    var offset as Number = 0;
    //! Sisa tick makan dan menu yang sedang dimakan, per kursi.
    var mealTicks as Array<Number> = [0, 0] as Array<Number>;
    var mealDish as Array<Number> = [-1, -1] as Array<Number>;
    //! Antrean kartu selebrasi: [jenis, id].
    var reveals as Array<Array<Number>> = [] as Array<Array<Number>>;
    var revealWait as Number = 0;
    //! Hasil sajian terakhir untuk pesan HUD.
    var lastGain as Number = 0;
    var lastTimed as Boolean = false;

    function initialize(s as GameState) {
        state = s;
    }

    //! Mulai lagi dengan data baru setelah Reset Save.
    function restart(s as GameState) as Void {
        state = s;
        offset = 0;
        mealTicks = [0, 0] as Array<Number>;
        mealDish = [-1, -1] as Array<Number>;
        reveals = [] as Array<Array<Number>>;
        revealWait = 0;
    }

    //! Satu langkah animasi. Hasil: true bila ada sajian otomatis pada tick ini.
    function tick() as Boolean {
        offset = (offset + 1) % ConveyorMath.STEPS;
        if (revealWait > 0) {
            revealWait--;
        }
        var served = false;
        for (var seat = 0; seat < state.seatCount(); seat++) {
            if (mealTicks[seat] > 0) {
                mealTicks[seat] -= 1;
                if (mealTicks[seat] == 0) {
                    finishMeal(seat);
                }
            }
            // Tanpa tekanan tombol, piring tetap disajikan di ujung jendela.
            var slot = slotAt(seat);
            if (slot >= 0 && distanceOf(slot, seat) == ConveyorMath.WINDOW) {
                serve(seat, slot, false);
                served = true;
            }
        }
        return served;
    }

    function distanceOf(slot as Number, seat as Number) as Number {
        return ConveyorMath.distance(ConveyorMath.slotStep(offset, slot), ConveyorMath.seatStep(seat, state.seatCount()));
    }

    //! Slot berisi piring di depan kursi yang siap makan, atau -1.
    function slotAt(seat as Number) as Number {
        if (mealTicks[seat] > 0 || state.activeGuestIds[seat] < 0) {
            return -1;
        }
        for (var i = 0; i < GameData.BELT_SLOTS; i++) {
            var d = distanceOf(i, seat);
            if (state.activeBeltPlates[i] >= 0 && d >= -ConveyorMath.WINDOW && d <= ConveyorMath.WINDOW) {
                return i;
            }
        }
        return -1;
    }

    //! Tombol SELECT di layar utama. False bila tidak ada piring di jendela (tanpa hukuman).
    function tryServe() as Boolean {
        for (var seat = 0; seat < state.seatCount(); seat++) {
            var slot = slotAt(seat);
            if (slot >= 0) {
                serve(seat, slot, true);
                return true;
            }
        }
        return false;
    }

    //! BR-003 dan favorit: masing-masing menambah 50% dari harga dasar.
    function reward(dish as Number, guest as Number, timed as Boolean) as Number {
        var base = GameData.basePrice(dish);
        var coins = base;
        if (GameData.FAVORITE_OF[dish] == guest) {
            coins += base / 2;
        }
        if (timed) {
            coins += base / 2;
        }
        return coins;
    }

    function serve(seat as Number, slot as Number, timed as Boolean) as Void {
        var dish = state.activeBeltPlates[slot];
        state.activeBeltPlates[slot] = -1;
        lastGain = reward(dish, state.activeGuestIds[seat], timed);
        lastTimed = timed;
        state.sushiCoins += lastGain;
        state.servedCount[dish] += 1;
        state.visitDishes[seat] += 1;
        mealTicks[seat] = MEAL_TICKS;
        mealDish[seat] = dish;
        if (!DexBits.isSet(state.discoveredSushi, dish)) {
            DexBits.mark(state.discoveredSushi, dish);
            queueReveal(REVEAL_DISH, dish);
            if (state.sushiFound() == GameData.SUSHI_COUNT && !state.masterSeen) {
                state.masterSeen = true;
                queueReveal(REVEAL_MASTER, 0);
            }
        }
        StorageManager.save(state);
    }

    function finishMeal(seat as Number) as Void {
        mealDish[seat] = -1;
        if (state.visitDishes[seat] >= GameData.DISHES_PER_VISIT) {
            seatNextGuest(seat);
            StorageManager.save(state);
        }
    }

    //! Isi kursi kedua begitu dekorasinya dimiliki.
    function fillSeats() as Void {
        if (state.seatCount() == 2 && state.activeGuestIds[1] < 0) {
            seatNextGuest(1);
            StorageManager.save(state);
        }
    }

    function seatNextGuest(seat as Number) as Void {
        var next = pickGuest();
        state.visitDishes[seat] = 0;
        state.activeGuestIds[seat] = next;
        if (!DexBits.isSet(state.discoveredGuests, next)) {
            DexBits.mark(state.discoveredGuests, next);
            queueReveal(REVEAL_GUEST, next);
        }
    }

    //! Tamu undangan yang belum pernah datang didahulukan, lalu acak.
    function pickGuest() as Number {
        var pool = [] as Array<Number>;
        for (var g = 0; g < GameData.GUEST_COUNT; g++) {
            if (!state.guestInvited(g) || g == state.activeGuestIds[0] || g == state.activeGuestIds[1]) {
                continue;
            }
            if (!DexBits.isSet(state.discoveredGuests, g)) {
                return g;
            }
            pool.add(g);
        }
        return pool[(Math.rand() & 0x7fffffff) % pool.size()];
    }

    function queueReveal(kind as Number, id as Number) as Void {
        reveals.add([kind, id] as Array<Number>);
        revealWait = REVEAL_DELAY;
    }

    function nextReveal() as Array<Number>? {
        if (revealWait > 0 || reveals.size() == 0) {
            return null;
        }
        var r = reveals[0];
        reveals = reveals.slice(1, null);
        return r;
    }

    function cook(dish as Number) as Number {
        if (!state.hasStockFor(dish)) {
            return COOK_SHORT;
        }
        var slot = ConveyorMath.bestFreeSlot(state.activeBeltPlates, offset, state.seatCount());
        if (slot < 0) {
            return COOK_FULL;
        }
        var need = GameData.recipe(dish);
        for (var i = 0; i < need.size(); i++) {
            state.ingredientStock[i] -= need[i];
        }
        state.activeBeltPlates[slot] = dish;
        StorageManager.save(state);
        return COOK_OK;
    }

    function buyIngredient(item as Number) as Boolean {
        if (state.sushiCoins < GameData.SHOP_PRICE[item]) {
            return false;
        }
        state.sushiCoins -= GameData.SHOP_PRICE[item];
        state.ingredientStock[item] += GameData.SHOP_QTY[item];
        StorageManager.save(state);
        return true;
    }

    //! Beli dekorasi (langsung terpasang), atau pasang/simpan bila sudah dimiliki.
    function useDecor(id as Number) as Boolean {
        if (DexBits.isSet(state.ownedDecor, id)) {
            state.shownDecor[0] = state.shownDecor[0] ^ (1 << id);
        } else {
            if (state.sushiCoins < GameData.DECOR_PRICE[id]) {
                return false;
            }
            state.sushiCoins -= GameData.DECOR_PRICE[id];
            DexBits.mark(state.ownedDecor, id);
            DexBits.mark(state.shownDecor, id);
        }
        StorageManager.save(state);
        return true;
    }
}
