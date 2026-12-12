import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.UserProfile;

module FitnessSync {
    // Gregorian.Info fields are Strings on some SDK/device combinations and
    // Numbers on others; normalize both so the day key never throws.
    function toNum(v as Object?) as Number {
        if (v instanceof Number) { return v as Number; }
        if (v instanceof String) { return (v as String).toNumber() as Number; }
        return 0;
    }

    function syncAll() as Dictionary {
        SaveStore.ensureInit();
        var stepCoins = syncSteps();
        var actRes = syncActivities();
        var cardioCoins = actRes[:cardioCoins] as Number;
        var strCoins = actRes[:strCoins] as Number;
        var cardioTok = actRes[:cardioTok] as Number;
        var strTok = actRes[:strTok] as Number;
        var totalCoins = stepCoins + cardioCoins + strCoins;

        if (totalCoins > 0) { SaveStore.addCoins(totalCoins); }
        if (cardioTok > 0) { SaveStore.addTokens(1, cardioTok); }
        if (strTok > 0) { SaveStore.addTokens(2, strTok); }

        return {
            :stepCoins => stepCoins,
            :cardioCoins => cardioCoins,
            :strCoins => strCoins,
            :cardioTok => cardioTok,
            :strTok => strTok,
            :totalCoins => totalCoins,
            :todaySteps => getTodaySteps()
        };
    }

    function getTodaySteps() as Number {
        var info = ActivityMonitor.getInfo();
        if (info != null && info.steps != null) { return info.steps as Number; }
        return 0;
    }

    function syncSteps() as Number {
        var nowInfo = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var todayKey = toNum(nowInfo.year) * 10000 + toNum(nowInfo.month) * 100 + toNum(nowInfo.day);
        var savedDay = Storage.getValue("step_day") as Number?;
        var synced = Storage.getValue("step_synced") as Number?;
        if (savedDay == null || savedDay != todayKey) { savedDay = todayKey; synced = 0; }
        if (synced == null) { synced = 0; }

        var curSteps = getTodaySteps();
        if (curSteps < synced) { synced = 0; }
        var delta = curSteps - synced;
        var coins = delta / 100;
        if (coins > 0) { synced = synced + (coins * 100); }
        Storage.setValue("step_day", savedDay);
        Storage.setValue("step_synced", synced);
        return coins;
    }

    function syncActivities() as Dictionary {
        var res = { :cardioCoins => 0, :strCoins => 0, :cardioTok => 0, :strTok => 0 };
        try {
            if (!(UserProfile has :getUserActivityHistory)) { return res; }
            var lastTs = Storage.getValue("last_act_ts") as Number?;
            if (lastTs == null) { lastTs = 0; }
            var maxTs = lastTs;

            var iter = UserProfile.getUserActivityHistory() as UserProfile.UserActivityHistoryIterator?;
            if (iter == null) { return res; }
            var act = iter.next();
            var guard = 0;
            while (act != null && guard < 20) {
                guard++;
                var st = act.startTime as Time.Moment?;
                var dur = act.duration as Time.Duration?;
                var t = act.type;
                if (st != null && dur != null && t != null) {
                    var ts = st.value();
                    if (ts > lastTs) {
                        if (ts > maxTs) { maxTs = ts; }
                        var mins = dur.value() / 60;
                        if (mins >= 10) {
                            var blocks = mins / 15;
                            if (blocks < 1) { blocks = 1; }
                            if (blocks > 4) { blocks = 4; }
                            var coins = blocks * 20;
                            var tok = (mins >= 15) ? 1 : 0;
                            if (t == Activity.SPORT_TRAINING || t == Activity.SPORT_FITNESS_EQUIPMENT) {
                                res[:strCoins] = (res[:strCoins] as Number) + coins;
                                res[:strTok] = (res[:strTok] as Number) + tok;
                            } else if (t == Activity.SPORT_RUNNING || t == Activity.SPORT_CYCLING ||
                                       t == Activity.SPORT_SWIMMING || t == Activity.SPORT_WALKING) {
                                res[:cardioCoins] = (res[:cardioCoins] as Number) + coins;
                                res[:cardioTok] = (res[:cardioTok] as Number) + tok;
                            }
                        }
                    }
                }
                act = iter.next();
            }
            if (maxTs > lastTs) { Storage.setValue("last_act_ts", maxTs); }
        } catch (ex) {
            // Activity history is not available on every device/simulator;
            // never let it block app startup.
        }
        return res;
    }
}
