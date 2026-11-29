import Toybox.Application;
import Toybox.Lang;

// Versioned save with checksum and full backup.
// v1 (old 18-screen build) is read with the old checksum and migrated to v2:
// Coins and Spore Dust become one currency, level/quest/lab fields are dropped.
module SaveManager {
    const KEY = "mt";
    const KEY_BAK = "mt_bak";
    const VERSION = 2;

    function defaults() as Dictionary {
        var dex = new Array<Number>[SpeciesData.COUNT];
        var vars = new Array<Number>[SpeciesData.COUNT];
        var equip = new Array<Number>[ItemData.EQUIP_COUNT];
        var decor = new Array<Number>[ItemData.DECOR_COUNT];
        var ep = new Array<Number>[BiomeData.COUNT];
        var expDone = new Array<Number>[BiomeData.COUNT];
        for (var i = 0; i < SpeciesData.COUNT; i++) { dex[i] = 0; vars[i] = 0; }
        for (var i = 0; i < ItemData.EQUIP_COUNT; i++) { equip[i] = 0; }
        for (var i = 0; i < ItemData.DECOR_COUNT; i++) { decor[i] = 0; }
        for (var i = 0; i < BiomeData.COUNT; i++) { ep[i] = 0; expDone[i] = 0; }
        return {
            "v" => VERSION, "onboarded" => false, "coins" => 50, "tickets" => 1,
            "epToday" => 0, "lastDay" => 0, "lastSteps" => 0, "lastDistCm" => 0,
            "lastMod" => 0, "lastVig" => 0, "trekDay" => 0, "biome" => 0,
            "haptics" => true, "lowAnim" => false, "nightMode" => false,
            "nightVars" => 0, "pityRare" => 0, "pityEpic" => 0, "pityLegend" => 0,
            "encounters" => 0, "discoveries" => 0, "expeditions" => 0,
            "bestSteps" => 0, "streakDays" => 0, "activeMask" => 0,
            "lastRunMax" => 0, "bestPace" => 0,
            "dex" => dex, "vars" => vars, "equip" => equip, "decor" => decor,
            "ep" => ep, "expDone" => expDone, "tx" => {} as Dictionary, "chk" => 0
        };
    }

    function sameKind(v, def) as Boolean {
        if (def instanceof Dictionary) { return v instanceof Dictionary; }
        if (def instanceof Array) { return v instanceof Array; }
        if (def instanceof Boolean) { return v instanceof Boolean; }
        if (def instanceof String) { return v instanceof String; }
        return v instanceof Number || v instanceof Float || v instanceof Long || v instanceof Double;
    }

    function fit(a, n as Number, fill as Number) as Array<Number> {
        var src = a as Array<Number> or Null;
        var out = new Array<Number>[n];
        for (var i = 0; i < n; i++) { out[i] = (src != null && i < src.size()) ? src[i] : fill; }
        return out;
    }

    function copyScalar(out as Dictionary, src as Dictionary, key as String) as Void {
        var v = src.get(key);
        if (v != null && sameKind(v, out[key])) { out.put(key, v); }
    }

    function migrate(d as Dictionary) as Dictionary {
        var ver = d.get("v");
        var oldVersion = ver == null ? 1 : ver as Number;
        var out = defaults();
        if (oldVersion <= 1) {
            var oldCoins = d.get("coins");
            var oldSpore = d.get("spore");
            var coins = oldCoins == null ? 50 : oldCoins as Number;
            var dust = oldSpore == null ? 0 : oldSpore as Number;
            out.put("coins", coins + dust * 10);
            copyScalar(out, d, "onboarded");
            copyScalar(out, d, "tickets");
            copyScalar(out, d, "epToday");
            copyScalar(out, d, "lastDay");
            copyScalar(out, d, "lastSteps");
            copyScalar(out, d, "lastDistCm");
            copyScalar(out, d, "lastMod");
            copyScalar(out, d, "lastVig");
            copyScalar(out, d, "trekDay");
            copyScalar(out, d, "biome");
            copyScalar(out, d, "haptics");
            copyScalar(out, d, "lowAnim");
            copyScalar(out, d, "nightVars");
            copyScalar(out, d, "pityRare");
            copyScalar(out, d, "pityEpic");
            copyScalar(out, d, "pityLegend");
            copyScalar(out, d, "encounters");
            copyScalar(out, d, "discoveries");
            copyScalar(out, d, "expeditions");
            copyScalar(out, d, "bestSteps");
            copyScalar(out, d, "streakDays");
            copyScalar(out, d, "activeMask");
            copyScalar(out, d, "lastRunMax");
            copyScalar(out, d, "bestPace");
            out.put("dex", fit(d.get("dex"), SpeciesData.COUNT, 0));
            out.put("vars", fit(d.get("vars"), SpeciesData.COUNT, 0));
            out.put("equip", fit(d.get("equip"), ItemData.EQUIP_COUNT, 0));
            out.put("decor", fit(d.get("decor"), ItemData.DECOR_COUNT, 0));
            out.put("ep", fit(d.get("ep"), BiomeData.COUNT, 0));
            out.put("expDone", fit(d.get("expDone"), BiomeData.COUNT, 0));
            var tx = d.get("tx");
            if (tx != null && tx instanceof Dictionary) { out.put("tx", tx); }
        } else {
            var keys = out.keys();
            for (var i = 0; i < keys.size(); i++) {
                var k = keys[i];
                if (k.equals("chk")) { continue; }
                var v = d.get(k);
                if (v != null && sameKind(v, out[k])) { out.put(k, v); }
            }
            out.put("dex", fit(d.get("dex"), SpeciesData.COUNT, 0));
            out.put("vars", fit(d.get("vars"), SpeciesData.COUNT, 0));
            out.put("equip", fit(d.get("equip"), ItemData.EQUIP_COUNT, 0));
            out.put("decor", fit(d.get("decor"), ItemData.DECOR_COUNT, 0));
            out.put("ep", fit(d.get("ep"), BiomeData.COUNT, 0));
            out.put("expDone", fit(d.get("expDone"), BiomeData.COUNT, 0));
            var tx2 = d.get("tx");
            if (tx2 != null && tx2 instanceof Dictionary) { out.put("tx", tx2); }
        }
        out.put("v", VERSION);
        out.put("chk", 0);
        return out;
    }

    function fingerprintV1(d as Dictionary) as Number {
        var s = "";
        var ks = ["v", "coins", "spore", "xp", "lv", "tickets", "epToday",
                  "lastDay", "lastSteps", "lastDistCm", "lastMod", "lastVig",
                  "trekDay", "biome", "questDay", "questWeek", "nightVars",
                  "pityRare", "pityEpic", "pityLegend", "encounters",
                  "discoveries", "expeditions", "recipes", "decorPlaced",
                  "bestSteps", "streakDays", "activeMask", "lastRunMax", "bestPace"];
        for (var i = 0; i < ks.size(); i++) {
            var v = d.get(ks[i]);
            if (v != null) { s = s + v.toString() + ":"; }
        }
        var arrays = ["dex", "vars", "equip", "decor", "placed", "lab", "ep",
                      "expDone", "ach", "dq", "wq", "dp", "wp"];
        for (var a = 0; a < arrays.size(); a++) {
            var arr = d.get(arrays[a]) as Array<Number> or Null;
            if (arr != null) {
                for (var j = 0; j < arr.size(); j++) { s = s + arr[j].toString() + ","; }
            }
        }
        return hash(s);
    }

    function fingerprint(d as Dictionary) as Number {
        var s = "";
        var ks = ["v", "coins", "tickets", "epToday", "lastDay", "lastSteps",
                  "lastDistCm", "lastMod", "lastVig", "trekDay", "biome",
                  "nightVars", "pityRare", "pityEpic", "pityLegend", "encounters",
                  "discoveries", "expeditions", "bestSteps", "streakDays",
                  "activeMask", "lastRunMax", "bestPace"];
        for (var i = 0; i < ks.size(); i++) {
            var v = d.get(ks[i]);
            if (v != null) { s = s + v.toString() + ":"; }
        }
        var arrays = ["dex", "vars", "equip", "decor", "ep", "expDone"];
        for (var a = 0; a < arrays.size(); a++) {
            var arr = d.get(arrays[a]) as Array<Number> or Null;
            if (arr != null) {
                for (var j = 0; j < arr.size(); j++) { s = s + arr[j].toString() + ","; }
            }
        }
        return hash(s);
    }

    function hash(s as String) as Number {
        var sum = 0;
        var cs = s.toCharArray() as Array<Char>;
        for (var c = 0; c < cs.size(); c++) { sum = (sum + cs[c].toNumber()) % 1000000007; }
        return sum;
    }

    function verify(d as Dictionary) as Boolean {
        var chk = d.get("chk");
        if (chk == null) { return false; }
        var ver = d.get("v");
        var old = ver == null || (ver as Number) <= 1;
        var fp = old ? fingerprintV1(d) : fingerprint(d);
        return chk.equals(fp);
    }

    function load() as Dictionary or Null {
        var d = null;
        try { d = Application.Storage.getValue(KEY); } catch (e) { d = null; }
        if (d == null || !(d instanceof Dictionary) || !verify(d)) {
            try { d = Application.Storage.getValue(KEY_BAK); } catch (e) { d = null; }
            if (d == null || !(d instanceof Dictionary) || !verify(d)) {
                return null;
            }
        }
        return migrate(d);
    }

    function save(d as Dictionary) as Boolean {
        d.put("v", VERSION);
        d.put("chk", fingerprint(d));
        try {
            Application.Storage.setValue(KEY, d);
            Application.Storage.setValue(KEY_BAK, d);
        } catch (e) {
            return false;
        }
        return true;
    }

    function clear() as Void {
        Application.Storage.deleteValue(KEY);
        Application.Storage.deleteValue(KEY_BAK);
    }
}
