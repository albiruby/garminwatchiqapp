import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;

enum ChestType {
    CHEST_50,
    CHEST_100
}

class ChestReward {
    var coins as Number;
    var runnerId as Number?; // null = tidak ada skin baru

    function initialize(coins_ as Number, runnerId_ as Number?) {
        coins = coins_;
        runnerId = runnerId_;
    }
}

// Pergantian hari, Escape Streak, dan klaim peti (FR-003, BR-002).
// Fungsi di sini hanya mengubah SaveData. Pemanggil wajib memanggil
// StorageManager.save() sesudahnya.
module DailyChestEngine {

    // Dipanggil setiap aplikasi dibuka atau langkah diperbarui.
    // hitDayKeys = hari-hari sebelum hari ini yang targetnya tercapai, urut dari yang terlama.
    function sync(data as SaveData, todayKey as String, steps as Number, goal as Number, hitDayKeys as Array<String>) as Void {
        var today = DateKey.toDayNumber(todayKey);
        if (today == null) {
            return;
        }

        var last = DateKey.toDayNumber(data.lastDateKey);
        if (last == null) {
            // Pertama kali dipakai: riwayat sebelum instalasi tidak dihitung.
            data.lastDateKey = todayKey;
        } else if (today > last) {
            // Hari terakhir dibuka ikut diperiksa, karena targetnya bisa saja
            // baru tercapai setelah aplikasi ditutup.
            for (var i = 0; i < hitDayKeys.size(); i++) {
                var day = DateKey.toDayNumber(hitDayKeys[i]);
                if (day != null && day >= last && day < today) {
                    creditDay(data, hitDayKeys[i]);
                }
            }
            data.chest50ClaimedToday = false;
            data.chest100ClaimedToday = false;
            data.lastDateKey = todayKey;
        } else if (today < last - 1) {
            // Jam sempat disetel ke masa depan lalu dikoreksi. Flag klaim
            // dipertahankan supaya trik ini tidak membuka peti lagi.
            data.lastDateKey = todayKey;
            var lastStreak = DateKey.toDayNumber(data.lastStreakDateKey);
            if (lastStreak != null && lastStreak > today) {
                data.lastStreakDateKey = todayKey;
            }
        }
        // Mundur satu hari (pindah zona waktu): tunggu sampai tanggalnya menyusul.

        if (steps >= goal) {
            creditDay(data, todayKey);
        }

        // Streak putus bila kemarin dan hari ini sama-sama belum tercatat.
        var credited = DateKey.toDayNumber(data.lastStreakDateKey);
        if (credited == null || credited < today - 1) {
            data.escapeStreak = 0;
        }
    }

    function creditDay(data as SaveData, key as String) as Void {
        var day = DateKey.toDayNumber(key);
        var last = DateKey.toDayNumber(data.lastStreakDateKey);
        if (day == null || (last != null && day <= last)) {
            return;
        }
        data.escapeStreak = (last != null && day == last + 1) ? data.escapeStreak + 1 : 1;
        data.lastStreakDateKey = key;
    }

    // Peti yang siap dibuka, atau null. Peti 50% didahulukan.
    function claimable(data as SaveData, steps as Number, goal as Number) as ChestType? {
        if (canClaim(data, CHEST_50, steps, goal)) {
            return CHEST_50;
        }
        return canClaim(data, CHEST_100, steps, goal) ? CHEST_100 : null;
    }

    function canClaim(data as SaveData, chest as ChestType, steps as Number, goal as Number) as Boolean {
        if (chest == CHEST_50) {
            // Dibulatkan ke atas untuk target ganjil.
            return !data.chest50ClaimedToday && steps >= goal - goal / 2;
        }
        return !data.chest100ClaimedToday && steps >= goal;
    }

    // Setiap roll adalah angka acak >= 0 (Math.rand()), dikirim dari luar agar bisa diuji.
    // Mengembalikan null bila peti tidak berhak diklaim.
    function claim(data as SaveData, chest as ChestType, steps as Number, goal as Number,
            dropRoll as Number, tierRoll as Number, pickRoll as Number) as ChestReward? {
        if (!canClaim(data, chest, steps, goal)) {
            return null;
        }
        if (chest == CHEST_50) {
            data.chest50ClaimedToday = true;
            data.carrotCoins += Catalog.CHEST_50_COINS;
            return new ChestReward(Catalog.CHEST_50_COINS, null);
        }

        data.chest100ClaimedToday = true;
        data.carrotCoins += Catalog.CHEST_100_COINS;
        var runnerId = null as Number?;
        if (dropRoll % 100 < Catalog.DROP_CHANCE) {
            runnerId = pickRunner(data.ownedRunnersBitmask, tierRoll % 100, pickRoll);
            if (runnerId != null) {
                data.ownedRunnersBitmask = Ownership.add(data.ownedRunnersBitmask, runnerId);
            }
        }
        return new ChestReward(Catalog.CHEST_100_COINS, runnerId);
    }

    // Hanya memilih skin yang belum dimiliki. Bila tier hasil undian sudah
    // lengkap, lanjut ke tier berikutnya. null = semua skin sudah dimiliki.
    function pickRunner(ownedMask as Number, tierPercent as Number, pickRoll as Number) as Number? {
        var tier = 2;
        if (tierPercent < Catalog.DROP_COMMON) {
            tier = 0;
        } else if (tierPercent < Catalog.DROP_COMMON + Catalog.DROP_RARE) {
            tier = 1;
        }
        for (var i = 0; i < 3; i++) {
            var candidates = [] as Array<Number>;
            for (var id = 0; id < Catalog.RUNNER_COUNT; id++) {
                if (!Ownership.contains(ownedMask, id) && (Catalog.runnerTier(id) as Number) == (tier + i) % 3) {
                    candidates.add(id);
                }
            }
            if (candidates.size() > 0) {
                return candidates[pickRoll % candidates.size()];
            }
        }
        return null;
    }

    // Membaca maksimal 7 hari riwayat dari jam, diurutkan dari yang terlama.
    function readHitDayKeys() as Array<String> {
        var history = ActivityMonitor.getHistory();
        var keys = [] as Array<String>;
        for (var i = history.size() - 1; i >= 0; i--) {
            var steps = history[i].steps;
            var start = history[i].startOfDay;
            if (steps != null && start != null && steps >= ChaseMath.effectiveGoal(history[i].stepGoal)) {
                keys.add(DateKey.fromMoment(start));
            }
        }
        return keys;
    }
}
