import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.UserProfile;

//! Satu workout dari riwayat jam, dengan startTime dalam epoch Unix.
class WorkoutRecord {
    public var startTime as Number;
    public var durationSec as Number?;
    public var sport as Number?;

    function initialize(startTime_ as Number, durationSec_ as Number?, sport_ as Number?) {
        startTime = startTime_;
        durationSec = durationSec_;
        sport = sport_;
    }
}

//! Hasil satu sync, untuk ditampilkan sebagai "+Cardio / +Power / +Agility".
class SyncResult {
    public var workouts as Number = 0;
    public var cardio as Number = 0;
    public var power as Number = 0;
    //! Sudah termasuk stepAgility.
    public var agility as Number = 0;
    public var stepAgility as Number = 0;
    //! Total koin, termasuk bonus Balanced Week.
    public var coins as Number = 0;
    public var balancedBonus as Boolean = false;

    function initialize() {
    }
}

//! Mengubah riwayat workout dan langkah harian menjadi XP & Quack Coins
//! (FR-001, BR-001, BR-002, BR-004).
module WorkoutSyncEngine {

    const SECONDS_PER_DAY = 86400;
    //! Selisih epoch Garmin (31-12-1989) terhadap epoch Unix.
    const GARMIN_EPOCH_OFFSET = 631065600;

    const MIN_WORKOUT_XP = 5;
    const WORKOUT_COINS = 5;
    //! Sync pertama hanya mengklaim workout sejauh ini ke belakang.
    const FIRST_SYNC_DAYS = 7;

    const BALANCED_DAYS = 7;
    const BALANCED_MIN_CATEGORIES = 2;
    const BALANCED_COINS = 50;

    const STEPS_PER_REWARD = 2000;
    const STEP_REWARD_AGILITY = 2;
    const STEP_REWARD_COINS = 10;

    //! Baca data jam, terapkan ke store, lalu simpan.
    function syncNow(store as StorageManager) as SyncResult {
        var now = Time.now().value();
        var tzOffset = System.getClockTime().timeZoneOffset;
        var records = readHistory(oldestNeeded(store.lastWorkoutEpoch, now), now);
        var result = apply(store, records, ActivityMonitor.getInfo().steps, now, tzOffset);
        if (!store.save()) {
            // Jangan tampilkan hadiah yang tidak tersimpan; sync berikutnya mencoba lagi.
            store.load();
            return new SyncResult();
        }
        return result;
    }

    //! Baca workout yang dimulai setelah `since`. Kosong bila API atau riwayat tidak tersedia.
    function readHistory(since as Number, now as Number) as Array<WorkoutRecord> {
        var records = [] as Array<WorkoutRecord>;
        if (!(UserProfile has :getUserActivityHistory)) {
            return records;
        }
        var iterator = UserProfile.getUserActivityHistory() as UserActivityHistoryIterator?;
        if (iterator == null) {
            return records;
        }
        var item = iterator.next() as UserActivity?;
        while (item != null) {
            var start = item.startTime;
            // Tanpa startTime, workout tidak bisa dideduplikasi.
            if (start != null) {
                var epoch = toUnixEpoch(start.value(), now);
                if (epoch > since) {
                    var duration = item.duration;
                    records.add(new WorkoutRecord(epoch, duration != null ? duration.value() : null, item.type as Number?));
                }
            }
            item = iterator.next() as UserActivity?;
        }
        return records;
    }

    //! Terapkan workout dan langkah ke store tanpa menyimpannya.
    //! Urutan `records` bebas; workout yang sudah diklaim boleh ikut serta.
    function apply(store as StorageManager, records as Array<WorkoutRecord>, steps as Number?, now as Number, tzOffset as Number) as SyncResult {
        var result = new SyncResult();
        var today = dayNumber(now, tzOffset);

        var claimedUntil = store.lastWorkoutEpoch;
        if (claimedUntil == 0) {
            claimedUntil = now - FIRST_SYNC_DAYS * SECONDS_PER_DAY;
        }
        var newest = claimedUntil;
        var weekMask = 0;
        var workoutToday = false;

        for (var i = 0; i < records.size(); i++) {
            var record = records[i];
            var start = record.startTime;
            if (start > now) {
                continue; // Jam sempat salah; diklaim nanti saat waktunya sudah lewat.
            }
            var category = categoryFor(record.sport);
            var daysAgo = today - dayNumber(start, tzOffset);
            if (daysAgo < BALANCED_DAYS) {
                weekMask = weekMask | (1 << category);
            }
            if (daysAgo <= 0) {
                workoutToday = true;
            }
            if (start <= claimedUntil) {
                continue;
            }

            var xp = xpFor(record.durationSec);
            store.addXp(category, xp);
            if (category == Category.CARDIO) {
                result.cardio += xp;
            } else if (category == Category.POWER) {
                result.power += xp;
            } else {
                result.agility += xp;
            }
            result.workouts += 1;
            result.coins += WORKOUT_COINS;
            if (start > newest) {
                newest = start;
                store.lastAnimationType = category;
            }
        }
        store.lastWorkoutEpoch = newest;
        store.weeklyCategoriesMask = weekMask;

        // Jarak minimal 7 hari antar bonus, jadi workout yang sama tidak dihitung dua kali.
        if (countCategories(weekMask) >= BALANCED_MIN_CATEGORIES
                && today - store.balancedWeekKey >= BALANCED_DAYS) {
            store.balancedWeekKey = today;
            result.balancedBonus = true;
            result.coins += BALANCED_COINS;
        }

        // BR-004 hanya berlaku di hari tanpa workout.
        if (steps != null && !workoutToday) {
            var rewards = claimSteps(store, steps, today);
            result.stepAgility = rewards * STEP_REWARD_AGILITY;
            result.agility += result.stepAgility;
            result.coins += rewards * STEP_REWARD_COINS;
            store.addXp(Category.AGILITY, result.stepAgility);
        }

        store.quackCoins += result.coins;
        return result;
    }

    //! Pemetaan jenis olahraga ke stat (BR-001). Riwayat jam tidak memuat sub-sport,
    //! jadi semua SPORT_TRAINING (termasuk Strength dan Core) dihitung sebagai Power.
    function categoryFor(sport as Number?) as Number {
        if (sport == null) {
            return Category.AGILITY;
        }
        if (sport == Activity.SPORT_RUNNING) {
            return Category.CARDIO;
        }
        if (sport == Activity.SPORT_TRAINING || sport == Activity.SPORT_HIIT) {
            return Category.POWER;
        }
        return Category.AGILITY;
    }

    function xpFor(durationSec as Number?) as Number {
        if (durationSec == null) {
            return MIN_WORKOUT_XP;
        }
        var minutes = durationSec / 60;
        return minutes > MIN_WORKOUT_XP ? minutes : MIN_WORKOUT_XP;
    }

    //! Sebagian firmware mengembalikan startTime dalam epoch Garmin, bukan Unix.
    //! Bila dibaca sebagai Unix, nilainya jatuh sekitar 20 tahun di masa lalu.
    function toUnixEpoch(value as Number, now as Number) as Number {
        if (value <= now - GARMIN_EPOCH_OFFSET + SECONDS_PER_DAY) {
            return value + GARMIN_EPOCH_OFFSET;
        }
        return value;
    }

    function dayNumber(epoch as Number, tzOffset as Number) as Number {
        return (epoch + tzOffset) / SECONDS_PER_DAY;
    }

    function countCategories(mask as Number) as Number {
        var count = 0;
        for (var i = 0; i < Category.COUNT; i++) {
            if ((mask & (1 << i)) != 0) {
                count++;
            }
        }
        return count;
    }

    //! Batas bawah riwayat yang perlu dibaca: yang belum diklaim, dan 7 hari
    //! terakhir untuk Balanced Week.
    function oldestNeeded(lastWorkoutEpoch as Number, now as Number) as Number {
        var weekAgo = now - BALANCED_DAYS * SECONDS_PER_DAY;
        if (lastWorkoutEpoch != 0 && lastWorkoutEpoch < weekAgo) {
            return lastWorkoutEpoch;
        }
        return weekAgo;
    }

    //! Jumlah hadiah 2.000 langkah yang belum diberikan hari ini.
    function claimSteps(store as StorageManager, steps as Number, today as Number) as Number {
        var recorded = store.lastStepDate == today ? store.lastRecordedSteps : 0;
        if (steps < recorded) {
            return 0;
        }
        store.lastStepDate = today;
        store.lastRecordedSteps = steps;
        return steps / STEPS_PER_REWARD - recorded / STEPS_PER_REWARD;
    }
}
