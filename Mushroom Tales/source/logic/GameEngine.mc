import Toybox.Lang;
import Toybox.Time;

// Owns the minimal Watch-First state: EP, tickets, coins, collection, garden,
// gear, biomes. No levels, quests, lab or sanctuary slots.
class GameEngine {
    // ---- persistent ---------------------------------------------------------
    var onboarded as Boolean = false;
    var coins as Number = 0;
    var tickets as Number = 0;
    var epToday as Number = 0;
    var lastDay as Number = 0;
    var lastSteps as Number = 0;
    var lastDistCm as Number = 0;
    var lastMod as Number = 0;
    var lastVig as Number = 0;
    var trekDay as Number = 0;
    var biome as Number = 0;
    var haptics as Boolean = true;
    var lowAnim as Boolean = false;
    var nightMode as Boolean = false;
    var nightVars as Number = 0;
    var pityRare as Number = 0;
    var pityEpic as Number = 0;
    var pityLegend as Number = 0;
    var encounters as Number = 0;
    var discoveries as Number = 0;
    var expeditions as Number = 0;
    var bestSteps as Number = 0;
    var streakDays as Number = 0;
    var activeMask as Number = 0;
    var lastRunMax as Number = 0;
    var bestPace as Number = 0;
    var dex as Array<Number> = [] as Array<Number>;
    var vars as Array<Number> = [] as Array<Number>;
    var equip as Array<Number> = [] as Array<Number>;
    var decor as Array<Number> = [] as Array<Number>;
    var ep as Array<Number> = [] as Array<Number>;
    var expDone as Array<Number> = [] as Array<Number>;
    var tx as Dictionary = {} as Dictionary;

    // ---- runtime ------------------------------------------------------------
    var mode = Modes.FOREST;
    var onboardScreen = 0;
    var cards as Array<Dictionary> = [] as Array<Dictionary>;
    var toastText as String or Null = null;
    var toastCol = 0x000000;
    var toastT = 0.0;
    var t = 0.0;
    var blessT = 0.0;
    var biomeReward as String or Null = null;
    var confirmCb as Method or Null = null;
    var confirmText = "";
    var confirmPending = false;
    var menuSel = 0;
    var encActive = false;
    var encGlowT = 0.0;
    var encType = 0;
    var encRare = false;
    var encRarity = 0;
    var encSpecies = 0;
    var encCorrect = 0;
    var encPick = -1;
    var encBonus = 1;

    function initialize() { fromDict(SaveManager.defaults()); }

    function fromDict(d as Dictionary) as Void {
        onboarded = d["onboarded"]; coins = d["coins"]; tickets = d["tickets"];
        epToday = d["epToday"]; lastDay = d["lastDay"]; lastSteps = d["lastSteps"];
        lastDistCm = d["lastDistCm"]; lastMod = d["lastMod"]; lastVig = d["lastVig"];
        trekDay = d["trekDay"]; biome = d["biome"]; haptics = d["haptics"];
        lowAnim = d["lowAnim"]; nightMode = d["nightMode"]; nightVars = d["nightVars"];
        pityRare = d["pityRare"]; pityEpic = d["pityEpic"]; pityLegend = d["pityLegend"];
        encounters = d["encounters"]; discoveries = d["discoveries"];
        expeditions = d["expeditions"]; bestSteps = d["bestSteps"];
        streakDays = d["streakDays"]; activeMask = d["activeMask"];
        lastRunMax = d["lastRunMax"]; bestPace = d["bestPace"];
        dex = d["dex"] as Array<Number>; vars = d["vars"] as Array<Number>;
        equip = d["equip"] as Array<Number>; decor = d["decor"] as Array<Number>;
        ep = d["ep"] as Array<Number>; expDone = d["expDone"] as Array<Number>;
        tx = d["tx"] as Dictionary;
    }

    function toDict() as Dictionary {
        return {
            "v" => SaveManager.VERSION, "onboarded" => onboarded, "coins" => coins,
            "tickets" => tickets, "epToday" => epToday, "lastDay" => lastDay,
            "lastSteps" => lastSteps, "lastDistCm" => lastDistCm,
            "lastMod" => lastMod, "lastVig" => lastVig, "trekDay" => trekDay,
            "biome" => biome, "haptics" => haptics, "lowAnim" => lowAnim,
            "nightMode" => nightMode, "nightVars" => nightVars,
            "pityRare" => pityRare, "pityEpic" => pityEpic, "pityLegend" => pityLegend,
            "encounters" => encounters, "discoveries" => discoveries,
            "expeditions" => expeditions, "bestSteps" => bestSteps,
            "streakDays" => streakDays, "activeMask" => activeMask,
            "lastRunMax" => lastRunMax, "bestPace" => bestPace,
            "dex" => dex, "vars" => vars, "equip" => equip, "decor" => decor,
            "ep" => ep, "expDone" => expDone, "tx" => tx, "chk" => 0
        };
    }

    function load() as Void {
        var d = SaveManager.load();
        if (d == null) { d = SaveManager.defaults(); }
        fromDict(d);
        if (onboarded) {
            claimActivity();
            autoTrek();
            for (var i = 0; i < BiomeData.COUNT; i++) {
                CollectionService.checkBiomeReward(self, i);
            }
            if (biomeReward != null) {
                card("BIOME COMPLETE", biomeReward as String,
                    ["+100 coins", "Two hidden species now appear"], 0, 0, MushroomPalette.GOLD);
                biomeReward = null;
            }
            ExpeditionEngine.checkUnlocks(self);
            save();
        }
    }

    function save() as Boolean {
        if (Preview.ON) { return true; }
        if (!onboarded) { return false; }
        if (!SaveManager.save(toDict())) {
            toast("Watch storage full", MushroomPalette.CORAL);
            return false;
        }
        return true;
    }

    function resetAll() as Void {
        SaveManager.clear();
        fromDict(SaveManager.defaults());
        cards = [] as Array<Dictionary>;
        toastText = null;
        biomeReward = null;
        mode = Modes.ONBOARD;
        onboardScreen = 0;
        save();
    }

    // ---- rewards ------------------------------------------------------------
    function grant(id as String, c as Number, s as Number, x as Number) as Boolean {
        if (tx.hasKey(id)) { return false; }
        tx.put(id, TimeUtil.today());
        coins += c;
        return true;
    }

    function card(title as String, big as String, lines as Array<String>,
                  iconKind as Number, iconArg as Number, col as Number) as Void {
        cards = [{
            "t" => title, "b" => big, "l" => lines,
            "i" => iconKind, "a" => iconArg, "c" => col
        }] as Array<Dictionary>;
        mode = Modes.CARD;
    }

    function nextCard() as Void {
        cards = [] as Array<Dictionary>;
        if (mode == Modes.CARD) { mode = Modes.FOREST; }
    }

    function toast(text as String, col as Number) as Void {
        toastText = text;
        toastCol = col;
        toastT = 2.2;
    }

    function tick(dt as Float) as Void {
        t += dt;
        if (toastT > 0) { toastT -= dt; }
        if (blessT > 0) { blessT -= dt; }
        if (encGlowT > 0) { encGlowT -= dt; }
        if (mode == Modes.FOREST && cards.size() > 0 && onboarded) { mode = Modes.CARD; }
    }

    // ---- onboarding ---------------------------------------------------------
    function needsOnboarding() as Boolean { return !onboarded; }

    function finishOnboarding() as Void {
        onboarded = true;
        mode = Modes.FOREST;
        CollectionService.discover(self, 0, false);
        CollectionService.discover(self, 1, false);
        claimActivity();
        autoTrek();
        ExpeditionEngine.checkUnlocks(self);
        card("WELCOME", "Field Keeper",
            ["Two Mosswood mushrooms are waiting",
             "Tap a garden mushroom to read its Field Note"],
            0, 0, MushroomPalette.AQUA);
        save();
    }

    // ---- activity -----------------------------------------------------------
    function autoTrek() as Void {
        var day = TimeUtil.today();
        if (trekDay == day) { return; }
        trekDay = day;
        ExpeditionEngine.addEp(self, 20);
        toast("+20 EP daily trek", MushroomPalette.AQUA);
    }

    function claimActivity() as Void {
        var m = ActivityAdapter.readMotion();
        var runs = ActivityAdapter.readRuns();
        var day = TimeUtil.today();
        if (day != lastDay) {
            lastDay = day;
            lastSteps = 0; lastDistCm = 0; lastMod = 0; lastVig = 0;
            epToday = 0; trekDay = 0;
        }
        var steps = m["steps"] as Number;
        var distCm = m["distCm"] as Number;
        var mod = m["mod"] as Number;
        var vig = m["vig"] as Number;
        var gained = EpMath.totalEp(
            EpMath.delta(steps, lastSteps), EpMath.delta(distCm, lastDistCm),
            EpMath.delta(mod, lastMod), EpMath.delta(vig, lastVig), epToday);
        epToday += gained;
        if (gained > 0) {
            ExpeditionEngine.addEp(self, gained);
            toast("+" + gained.toString() + " EP", MushroomPalette.AQUA);
        }
        lastSteps = steps; lastDistCm = distCm; lastMod = mod; lastVig = vig;
        if (steps > bestSteps) { bestSteps = steps; }

        // Backfill days the app was not opened.
        var days = m["days"] as Array<Array<Number>>;
        for (var i = 0; i < days.size(); i++) {
            var row = days[i] as Array<Number>;
            var d = row[0];
            if (d >= day) { continue; }
            var key = "bf" + d.toString();
            if (tx.hasKey(key)) { continue; }
            tx.put(key, day);
            var g = EpMath.applyCap(EpMath.baseEp(row[1], row[2]), 0);
            if (g > 0) { ExpeditionEngine.addEp(self, g); }
            if (row[1] > bestSteps) { bestSteps = row[1]; }
            var ad = "ad" + d.toString();
            if (row[1] >= 8000 && !tx.hasKey(ad)) { tx.put(ad, day); streakDays += 1; }
        }

        // Run history: tickets, pity and coins. Never EP.
        for (var r = 0; r < runs.size(); r++) {
            var run = runs[r] as Array<Number>;
            var st = run[0];
            var rk = "run" + st.toString();
            if (st <= lastRunMax || tx.hasKey(rk)) { continue; }
            tx.put(rk, day);
            if (st > lastRunMax) { lastRunMax = st; }
            var meters = run[1];
            if (meters >= 3000) { ExpeditionEngine.addTickets(self, 1); }
            if (meters >= 10000) { ExpeditionEngine.addTickets(self, 1); }
            if (meters >= 5000) { pityRare += 1; }
            var wk = TimeUtil.weekOf(TimeUtil.dayOf(st));
            var fk = "rw" + wk.toString();
            if (!tx.hasKey(fk)) { tx.put(fk, day); coins += 20; }
            var pace = run[2] * 1000 / meters;
            if (bestPace == 0 || pace < bestPace) {
                if (bestPace != 0) { coins += 50; }
                bestPace = pace;
            }
        }
    }

    // ---- encounters ---------------------------------------------------------
    function openEncounter() as Void {
        if (tickets <= 0) { toast(TextData.EMPTY_TICKETS, MushroomPalette.MUTED); return; }
        tickets -= 1;
        encActive = true;
        encGlowT = 2.5;
        encRare = Util.rnd(100) < 8;
        encType = EncounterEngine.rollType();
        if (Preview.ON && Preview.SCREEN == 5) { encType = EncounterEngine.T_QUICK; }
        if (Preview.ON && Preview.SCREEN == 6) { encType = EncounterEngine.T_PICK; encRare = false; }
        encRarity = EncounterEngine.rollRarity(self, encRare);
        encSpecies = EncounterEngine.pickSpecies(self, biome, encRarity, TimeUtil.isNight());
        encCorrect = Util.rnd(3);
        encPick = 0;
        encBonus = 1;
        mode = Modes.ENCOUNTER;
    }

    function encounterConfirm(index as Number) as Void {
        if (!encActive) { return; }
        if (encType == EncounterEngine.T_QUICK) {
            encPick = 0;
            encBonus = 1;
        } else {
            encPick = index;
            encBonus = index == encCorrect ? 1 : 0;
        }
        resolveEncounter();
    }

    function resolveEncounter() as Void {
        encActive = false;
        encounters += 1;
        var rw = EncounterEngine.reward(encRarity);
        var gained = rw[0];
        if (encType == EncounterEngine.T_PICK && encBonus == 0) { gained = gained / 2; }
        var result = CollectionService.discover(self, encSpecies, TimeUtil.isNight());
        var lines = [] as Array<String>;
        var rarName = MushroomPalette.RARITY_NAME[encRarity];
        var title = encRare ? "RARE FIND" : "NEW SPECIES";
        lines.add(rarName + " - " + TextData.HABITAT[SpeciesData.HAB[encSpecies]]);
        var gardenLine = "";
        if (result.equals("new")) {
            lines.add("Recorded in MycoDex");
        } else if (result.equals("variant")) {
            title = "NEW VARIANT";
            lines.add(TextData.VARIANT[SpeciesData.VAR[encSpecies]] + " variant recorded");
            gained += 5;
        } else {
            title = encRare ? "RARE FIND" : "KNOWN SPECIES";
            gained += EncounterEngine.duplicateCoins(encRarity);
        }
        if (encType == EncounterEngine.T_PICK) {
            if (encBonus == 1) {
                gained += 10;
                if (Util.rnd(100) < 10) {
                    var d = EconomyService.randomDecor(self);
                    if (d >= 0) {
                        decor[d] = 1;
                        gardenLine = "Garden: " + ItemData.DECOR_NAME[d];
                    }
                }
            } else {
                lines.add("Half bonus this time");
            }
        }
        if (encRare) { gained += 10; }
        if (biomeReward != null) {
            gardenLine = "Biome complete: +100 coins";
            biomeReward = null;
        }
        if (gardenLine.length() > 0) { lines.add(gardenLine); }
        coins += gained;
        lines.add("+" + gained.toString() + " coins");
        card(title, SpeciesData.NAME[encSpecies], lines, 1, encSpecies,
             MushroomPalette.rarity(encRarity));
        save();
    }

    function inspect(sp as Number) as Void {
        var known = dex[sp] != 0;
        var lines = [] as Array<String>;
        lines.add(MushroomPalette.RARITY_NAME[SpeciesData.RARITY[sp]] + " - " +
                  TextData.HABITAT[SpeciesData.HAB[sp]]);
        var tag = "SPECIMEN";
        if (known) {
            lines.add(SpeciesData.LORE[sp]);
            if (vars[sp] != 0) {
                tag = TextData.VARIANT[SpeciesData.VAR[sp]] + " VARIANT";
            }
        } else {
            lines.add("Undiscovered");
            lines.add("Keep exploring this biome");
        }
        card(tag, known ? SpeciesData.NAME[sp] : "???", lines, 1, sp,
             MushroomPalette.rarity(SpeciesData.RARITY[sp]));
    }

    // ---- actions ------------------------------------------------------------
    function setBiome(i as Number) as Boolean {
        if (!ExpeditionEngine.unlocked(self, i)) {
            toast("Biome still locked", MushroomPalette.MUTED);
            return false;
        }
        biome = i;
        toast(BiomeData.name(i), BiomeData.accent(i));
        return save();
    }

    function buyEquip(i as Number) as String or Null {
        var err = EconomyService.buyEquip(self, i);
        if (err != null) { return err; }
        if (!save()) { return "Could not save. Try again."; }
        return null;
    }

    function buyDecor(id as Number) as String or Null {
        var err = EconomyService.buyDecor(self, id);
        if (err != null) { return err; }
        if (!save()) { return "Could not save. Try again."; }
        return null;
    }

    // Repeatable endgame sink. The fireflies are a temporary visual thank-you;
    // no new persistent state is needed.
    function bless() as String or Null {
        if (coins < 100) { return "Need 100 coins"; }
        coins -= 100;
        blessT = 12.0;
        card("FOREST BLESSING", "A gift of coins",
            ["The garden glows with new fireflies.", "Thank you, Keeper."],
            0, 0, MushroomPalette.AQUA);
        save();
        return null;
    }

    function openMenu() as Void {
        mode = Modes.MENU;
        menuSel = 0;
    }

    function closeMenu() as Void { mode = Modes.FOREST; }

    function ask(text as String, cb as Method) as Void {
        confirmText = text;
        confirmCb = cb;
        confirmPending = true;
        card("CONFIRM", text, ["This cannot be undone"], 0, 0, MushroomPalette.CORAL);
    }

    function confirmYes() as Void {
        if (confirmPending && confirmCb != null) { confirmCb.invoke(); }
        confirmPending = false;
        confirmCb = null;
        nextCard();
    }

    function confirmNo() as Void {
        confirmPending = false;
        confirmCb = null;
        nextCard();
    }

    function doReset() as Void {
        resetAll();
        toast("New forest started", MushroomPalette.GREEN);
    }
}
