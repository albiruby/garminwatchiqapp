import Toybox.Application;
import Toybox.Application.Storage;
import Toybox.Lang;

module SaveStore {
    const SCHEMA_V = 1;
    const FLAG_S1     = 1;
    const FLAG_S2     = 2;
    const FLAG_S3     = 4;
    const FLAG_SEEN   = 8;
    const FLAG_BEATEN = 16;

    function ensureInit() as Void {
        if (Storage.getValue("v") == null) {
            Storage.setValue("v", SCHEMA_V);
            Storage.setValue("active_dex", 0);
            Storage.setValue("coins", 0);
            Storage.setValue("tok_cardio", 0);
            Storage.setValue("tok_strength", 0);
            Storage.setValue("wins", 0);
            Storage.setValue("losses", 0);
            Storage.setValue("step_day", 0);
            Storage.setValue("step_synced", 0);
            Storage.setValue("last_act_ts", 0);
            var flags = new [DinoData.TOTAL_LINES] as Array<Number>;
            var lwins = new [DinoData.TOTAL_LINES] as Array<Number>;
            for (var i = 0; i < DinoData.TOTAL_LINES; i++) {
                flags[i] = 0;
                lwins[i] = 0;
            }
            Storage.setValue("dex_flags", flags as Array<Application.Storage.ValueType>);
            Storage.setValue("line_wins", lwins as Array<Application.Storage.ValueType>);
        }
    }

    function hasStarter() as Boolean {
        ensureInit();
        var active = Storage.getValue("active_dex") as Number?;
        return (active != null && active > 0);
    }

    function selectStarter(dexId as Number) as Void {
        ensureInit();
        var lineId = DinoData.getLineId(dexId);
        var flags = getFlags();
        flags[lineId - 1] = flags[lineId - 1] | FLAG_S1 | FLAG_SEEN;
        Storage.setValue("dex_flags", flags as Array<Application.Storage.ValueType>);
        Storage.setValue("active_dex", dexId);
    }

    function getActiveDex() as Number {
        ensureInit();
        var v = Storage.getValue("active_dex") as Number?;
        return (v != null && v > 0) ? v : 1;
    }

    function setActiveDex(dexId as Number) as Void { Storage.setValue("active_dex", dexId); }

    function getCoins() as Number {
        ensureInit();
        var c = Storage.getValue("coins") as Number?;
        return (c != null) ? c : 0;
    }

    function addCoins(delta as Number) as Void {
        var cur = getCoins() + delta;
        if (cur < 0) { cur = 0; }
        Storage.setValue("coins", cur);
    }

    function getTokens(bias as Number) as Number {
        ensureInit();
        var key = (bias == 2) ? "tok_strength" : "tok_cardio";
        var v = Storage.getValue(key) as Number?;
        return (v != null) ? v : 0;
    }

    function addTokens(bias as Number, delta as Number) as Void {
        var key = (bias == 2) ? "tok_strength" : "tok_cardio";
        var cur = getTokens(bias) + delta;
        if (cur < 0) { cur = 0; }
        Storage.setValue(key, cur);
    }

    function getWins() as Number { var v = Storage.getValue("wins") as Number?; return (v != null) ? v : 0; }
    function getLosses() as Number { var v = Storage.getValue("losses") as Number?; return (v != null) ? v : 0; }
    function getFlags() as Array<Number> { ensureInit(); return Storage.getValue("dex_flags") as Array<Number>; }

    function getLineWins(lineId as Number) as Number {
        ensureInit();
        var arr = Storage.getValue("line_wins") as Array<Number>;
        return arr[lineId - 1];
    }

    function getOwnedStage(lineId as Number) as Number {
        var f = getFlags()[lineId - 1];
        if ((f & FLAG_S3) != 0) { return 3; }
        if ((f & FLAG_S2) != 0) { return 2; }
        if ((f & FLAG_S1) != 0) { return 1; }
        return 0;
    }

    function getOwnedCount() as Number {
        var flags = getFlags();
        var count = 0;
        for (var i = 0; i < DinoData.TOTAL_LINES; i++) {
            var f = flags[i];
            if ((f & FLAG_S1) != 0) { count++; }
            if ((f & FLAG_S2) != 0) { count++; }
            if ((f & FLAG_S3) != 0) { count++; }
        }
        return count;
    }

    function unlockStage1(lineId as Number) as Boolean {
        if (getOwnedStage(lineId) > 0) { return false; }
        var cost = DinoData.LINE_UNLOCK_COINS[lineId - 1];
        if (getCoins() < cost) { return false; }
        addCoins(-cost);
        var flags = getFlags();
        flags[lineId - 1] = flags[lineId - 1] | FLAG_S1 | FLAG_SEEN;
        Storage.setValue("dex_flags", flags as Array<Application.Storage.ValueType>);
        return true;
    }

    function getEvoCost(lineId as Number, nextStage as Number) as Dictionary {
        var winsReq = (nextStage == 2) ? 3 : 6;
        var baseCoins = (nextStage == 2) ? 120 : 240;
        var tokNeed = (nextStage == 2) ? 1 : 2;
        var bias = DinoData.LINE_EVO_BIAS[lineId - 1];
        var tokAvail = (bias == 0) ? (getTokens(1) + getTokens(2)) : getTokens(bias);
        var useTok = (tokAvail >= tokNeed);
        var finalCoins = useTok ? (baseCoins / 2) : baseCoins;
        return { :winsReq => winsReq, :coins => finalCoins, :useTok => useTok, :tokNeed => tokNeed, :bias => bias };
    }

    function canEvolve(lineId as Number) as Boolean {
        var st = getOwnedStage(lineId);
        if (st < 1 || st >= 3) { return false; }
        var req = getEvoCost(lineId, st + 1);
        return (getLineWins(lineId) >= (req[:winsReq] as Number)) && (getCoins() >= (req[:coins] as Number));
    }

    function evolveLine(lineId as Number) as Boolean {
        var st = getOwnedStage(lineId);
        if (!canEvolve(lineId)) { return false; }
        var nextStage = st + 1;
        var req = getEvoCost(lineId, nextStage);
        addCoins(-(req[:coins] as Number));
        if (req[:useTok] as Boolean) {
            var bias = req[:bias] as Number;
            var need = req[:tokNeed] as Number;
            if (bias == 0) {
                var cTok = getTokens(1);
                var takeC = (cTok >= need) ? need : cTok;
                addTokens(1, -takeC);
                if (need - takeC > 0) { addTokens(2, -(need - takeC)); }
            } else {
                addTokens(bias, -need);
            }
        }
        var flags = getFlags();
        flags[lineId - 1] = flags[lineId - 1] | ((nextStage == 2) ? FLAG_S2 : FLAG_S3);
        Storage.setValue("dex_flags", flags as Array<Application.Storage.ValueType>);
        if (DinoData.getLineId(getActiveDex()) == lineId) {
            setActiveDex(DinoData.getDexId(lineId, nextStage));
        }
        return true;
    }

    function recordBattle(playerDex as Number, enemyDex as Number, playerWon as Boolean) as Number {
        ensureInit();
        var flags = getFlags();
        var enemyLine = DinoData.getLineId(enemyDex);
        flags[enemyLine - 1] = flags[enemyLine - 1] | FLAG_SEEN;
        var reward = 3;
        if (playerWon) {
            reward = 10;
            flags[enemyLine - 1] = flags[enemyLine - 1] | FLAG_BEATEN;
            Storage.setValue("wins", getWins() + 1);
            var pLine = DinoData.getLineId(playerDex);
            var lwins = Storage.getValue("line_wins") as Array<Number>;
            if (lwins[pLine - 1] < 255) { lwins[pLine - 1] = lwins[pLine - 1] + 1; }
            Storage.setValue("line_wins", lwins as Array<Application.Storage.ValueType>);
        } else {
            Storage.setValue("losses", getLosses() + 1);
        }
        Storage.setValue("dex_flags", flags as Array<Application.Storage.ValueType>);
        addCoins(reward);
        return reward;
    }
}
