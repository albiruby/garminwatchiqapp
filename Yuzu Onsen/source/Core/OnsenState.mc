import Toybox.Lang;

// The whole game state and every action that changes it. Each action saves right away,
// so closing the app at any moment never loses progress (NFR-004).
class OnsenState {
    // Economy
    var yuzu = 0;
    var stepDate = "";
    var lastSteps = 0;
    var carrySteps = 0;
    var breatheToday = 0;

    // Pool
    var warmedAt = 0;
    var lastSpawn = 0;
    var decor = [-1, -1];
    var snackId = -1;
    var snackUntil = 0;
    var guests = [];
    var theme = 0;

    // Collection
    var ownedDecor = 0;
    var ownedThemes = 1;
    var snacks = [0, 0, 0, 0];
    var visits = [];
    var rankPaid = 0;
    var bookPaid = 0;

    // Preferences
    var haptic = true;
    var breatheSec = 60;

    // Celebrations waiting to be shown: [kind, value, yuzu]. Not saved; the reward already is.
    var parties = [];

    function initialize() {
        StorageManager.load(self);
    }

    function addYuzu(n) {
        yuzu += n;
        if (yuzu > Config.MAX_YUZU) { yuzu = Config.MAX_YUZU; }
        if (yuzu < 0) { yuzu = 0; }
    }

    // Takes the price only when the balance covers it.
    function pay(price) {
        if (price < 0 || yuzu < price) { return false; }
        yuzu -= price;
        return true;
    }

    // ---- Water

    // 100 right after warming, 0 once WARM_SECS have passed
    function warmth(now) {
        var age = now - warmedAt;
        if (age <= 0) { return 100; }
        if (age >= Config.WARM_SECS) { return 0; }
        return 100 - (age * 100) / Config.WARM_SECS;
    }

    function warm(now) {
        warmedAt = now;
        StorageManager.savePool(self);
    }

    // ---- Snacks

    function activeSnack(now) {
        return (snackId >= 0 && now < snackUntil) ? snackId : -1;
    }

    // Throws one snack: from stock, or bought on the spot when there is none.
    function toss(id, now) {
        if (snacks[id] > 0) {
            snacks[id] = snacks[id] - 1;
            StorageManager.saveCollection(self);
        } else if (pay(Config.SNACK_PRICE[id])) {
            StorageManager.saveEconomy(self);
        } else {
            return false;
        }
        snackId = id;
        snackUntil = now + Config.SNACK_SECS;
        warmedAt = now;
        StorageManager.savePool(self);
        return true;
    }

    function buySnack(id) {
        if (snacks[id] >= Config.MAX_STOCK || !pay(Config.SNACK_PRICE[id])) { return false; }
        snacks[id] = snacks[id] + 1;
        StorageManager.saveEconomy(self);
        StorageManager.saveCollection(self);
        return true;
    }

    // ---- Decor

    function ownsDecor(id) {
        return (ownedDecor & (1 << id)) != 0;
    }

    function hasDecor(id) {
        return decor[0] == id || decor[1] == id;
    }

    function buyDecor(id) {
        if (ownsDecor(id) || !pay(Config.DECOR_PRICE[id])) { return false; }
        ownedDecor = ownedDecor | (1 << id);
        StorageManager.saveEconomy(self);
        StorageManager.saveCollection(self);
        return true;
    }

    function placeDecor(slot, id) {
        if (!ownsDecor(id)) { return false; }
        removeDecor(id);
        decor[slot] = id;
        StorageManager.savePool(self);
        return true;
    }

    function removeDecor(id) {
        for (var i = 0; i < 2; i++) {
            if (decor[i] == id) { decor[i] = -1; }
        }
        StorageManager.savePool(self);
    }

    // ---- Pool themes

    function ownsTheme(id) {
        return (ownedThemes & (1 << id)) != 0;
    }

    function buyTheme(id) {
        if (ownsTheme(id) || !pay(Config.THEME_PRICE[id])) { return false; }
        ownedThemes = ownedThemes | (1 << id);
        StorageManager.saveEconomy(self);
        StorageManager.saveCollection(self);
        return true;
    }

    function useTheme(id) {
        if (!ownsTheme(id)) { return; }
        theme = id;
        StorageManager.savePool(self);
    }

    // ---- Breathe

    // A finished session warms the pool; the Yuzu bonus is capped per day (BR-004).
    function finishBreathe(today, now) {
        StepEconomy.rollDay(self, today);
        var paid = 0;
        if (breatheToday < Config.BREATHE_REWARDS_PER_DAY) {
            breatheToday += 1;
            paid = Config.BREATHE_REWARD;
            addYuzu(paid);
        }
        warmedAt = now;
        StorageManager.saveEconomy(self);
        StorageManager.savePool(self);
        return paid;
    }

    // ---- Guestbook

    function met() {
        var n = 0;
        for (var i = 0; i < visits.size(); i++) {
            if (visits[i] > 0) { n++; }
        }
        return n;
    }

    function totalVisits() {
        var n = 0;
        for (var i = 0; i < visits.size(); i++) { n += visits[i]; }
        return n;
    }

    function reset() {
        StorageManager.wipe();
        StorageManager.load(self);
        parties = [];
        StorageManager.saveAll(self);
    }
}

// The one live state, shared by every screen.
module Onsen {
    var state = null;
    // Item thrown from the toss drawer, animated once the pool is back on screen:
    // -1 none, 0..3 a snack, HOT_WATER a refill
    const HOT_WATER = 99;
    var thrown = -1;
    var arrivals = [];
    // Short message the pool shows next time it is on screen
    var note = null;
}
