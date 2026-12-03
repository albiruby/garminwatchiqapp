import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

class GameState {
    const SAVE_KEY = "pawtrail_v2_state";
    const GLANCE_KEY = "pawtrail_v2_glance";
    const SCHEMA_VER = 200;

    // Economy
    var coins as Number = 120;
    var catnip as Number = 10;
    var bells as Number = 2;

    // Sanctuary Room & Customization
    var activeHabitat as Number = 0;
    var unlockedHabitats as Number = 1;
    var roomTheme as Number = 0;
    var artStyle as Number = 0;
    var messLevel as Number = 15;
    var selectedFood as Number = 0;
    var defaultToy as Number = 0;
    var vibeEnabled as Boolean = true;

    // Owned Cats & Discovery
    var cats as Array = [];
    var nextCatId as Number = 1;
    var discoveredMaskLo as Number = 0;
    var discoveredMaskHi as Number = 0;

    // Adoption Boxes / Carriers (max 4)
    var boxes as Array = [];

    // Build Mode: 16 furniture ownership bitmask + 3 room placement slots
    var furnitureOwned as Number = 7;
    var placedSlots as Array = [0, 1, 2];

    // Progression: Quests, 33 Trophies, Weekly Paw League, Race Day
    var dailyFeeds as Number = 0;
    var dailyGrooms as Number = 0;
    var dailyPlays as Number = 0;
    var dailyPets as Number = 0;
    var totalFeeds as Number = 0;
    var totalGrooms as Number = 0;
    var totalPlays as Number = 0;
    var totalMiniWins as Number = 0;
    var totalBreeds as Number = 0;
    var totalBoxesOpened as Number = 0;
    var questClaimMask as Number = 0;
    var trophyMaskLo as Number = 0;
    var trophyMaskHi as Number = 0;
    var leaguePoints as Number = 0;
    var raceBestScore as Number = 0;
    var lastDayKey as Number = 0;

    // Activity Synced Metrics
    var stepsToday as Number = 0;
    var lastSyncedSteps as Number = 0;
    var runMetersWeek as Number = 0;
    var strengthMinWeek as Number = 0;
    var lastActivityEpoch as Number = 0;

    // v2.8 Event & Personal Milestone Fields (100% backward-compatible with v2.x saves!)
    var installEpoch as Number = 0;
    var eventMode as Number = 0;           // 0=All, 1=Cat Days Only, 2=Off
    var eventClaimKey as Number = 0;       // Last claimed event key
    var eventActionKey as Number = 0;      // Current event key for action counter
    var eventActions as Number = 0;        // Event Quest progress (0..3)
    var stepGoalDay as Number = 0;         // Day key when Daily Step Goal bonus was awarded
    var stepGoalToday as Boolean = false;  // Transient/daily flag for celebration

    function initialize() {
    }

    function load() as Void {
        var raw = Storage.getValue(SAVE_KEY);
        if (raw == null || !(raw instanceof Dictionary)) {
            initFreshSave();
            save();
            return;
        }
        var d = raw as Dictionary;
        if (getNum(d, "ver", 0) != SCHEMA_VER) {
            initFreshSave();
            save();
            return;
        }

        coins = getNum(d, "coins", 120);
        catnip = getNum(d, "catnip", 10);
        bells = getNum(d, "bells", 2);
        activeHabitat = getNum(d, "hab", 0);
        unlockedHabitats = getNum(d, "uHab", 1);
        roomTheme = getNum(d, "theme", 0);
        artStyle = getNum(d, "style", 0);
        messLevel = getNum(d, "mess", 15);
        selectedFood = getNum(d, "food", 0);
        defaultToy = getNum(d, "toy", 0);
        vibeEnabled = getBool(d, "vibe", true);

        nextCatId = getNum(d, "nCid", 2);
        discoveredMaskLo = getNum(d, "dLo", 1);
        discoveredMaskHi = getNum(d, "dHi", 0);

        var loadedCats = d.get("cats");
        if (loadedCats != null && loadedCats instanceof Array && (loadedCats as Array).size() > 0) {
            cats = loadedCats as Array;
        } else {
            cats = [];
            addCat(0, "Oyen", 1, 0, true);
        }

        var loadedBoxes = d.get("boxes");
        if (loadedBoxes != null && loadedBoxes instanceof Array) {
            boxes = loadedBoxes as Array;
        } else {
            boxes = [];
        }

        furnitureOwned = getNum(d, "fOwn", 7);
        var loadedSlots = d.get("slots");
        if (loadedSlots != null && loadedSlots instanceof Array && (loadedSlots as Array).size() == 3) {
            placedSlots = loadedSlots as Array;
        }

        dailyFeeds = getNum(d, "dFeed", 0);
        dailyGrooms = getNum(d, "dGrm", 0);
        dailyPlays = getNum(d, "dPlay", 0);
        dailyPets = getNum(d, "dPet", 0);
        totalFeeds = getNum(d, "tFeed", 0);
        totalGrooms = getNum(d, "tGrm", 0);
        totalPlays = getNum(d, "tPlay", 0);
        totalMiniWins = getNum(d, "tMini", 0);
        totalBreeds = getNum(d, "tBrd", 0);
        totalBoxesOpened = getNum(d, "tBox", 0);
        questClaimMask = getNum(d, "qClm", 0);
        trophyMaskLo = getNum(d, "trLo", 0);
        trophyMaskHi = getNum(d, "trHi", 0);
        leaguePoints = getNum(d, "lgPt", 0);
        raceBestScore = getNum(d, "rcSc", 0);
        lastDayKey = getNum(d, "dKey", 0);

        stepsToday = getNum(d, "stTd", 0);
        lastSyncedSteps = getNum(d, "stSn", 0);
        runMetersWeek = getNum(d, "rnWk", 0);
        strengthMinWeek = getNum(d, "srWk", 0);
        lastActivityEpoch = getNum(d, "acEp", 0);

        // v2.8 safe defaults for existing v2.x saves
        installEpoch = getNum(d, "inEp", Time.now().value());
        eventMode = getNum(d, "evMd", 0);
        eventClaimKey = getNum(d, "evCk", 0);
        eventActionKey = getNum(d, "evAk", 0);
        eventActions = getNum(d, "evAc", 0);
        stepGoalDay = getNum(d, "sgDy", 0);
        stepGoalToday = (stepGoalDay == computeDayKey());

        checkDailyRollover();
        evaluateTrophies();
    }

    function initFreshSave() as Void {
        coins = 150;
        catnip = 12;
        bells = 3;
        activeHabitat = 0;
        unlockedHabitats = 1;
        roomTheme = 0;
        artStyle = 0;
        messLevel = 18;
        selectedFood = 0;
        defaultToy = 0;
        vibeEnabled = true;

        cats = [];
        nextCatId = 1;
        discoveredMaskLo = 0;
        discoveredMaskHi = 0;

        addCat(0, "Oyen", 2, 0, true);
        addCat(1, "Milo", 0, 0, true);

        boxes = [
            { "tier" => 0, "prog" => 650, "goal" => 1500, "hab" => 0 }
        ];

        furnitureOwned = 7;
        placedSlots = [0, 1, 2];

        dailyFeeds = 0;
        dailyGrooms = 0;
        dailyPlays = 0;
        dailyPets = 0;
        totalFeeds = 0;
        totalGrooms = 0;
        totalPlays = 0;
        totalMiniWins = 0;
        totalBreeds = 0;
        totalBoxesOpened = 0;
        questClaimMask = 0;
        trophyMaskLo = 0;
        trophyMaskHi = 0;
        leaguePoints = 50;
        raceBestScore = 0;
        lastDayKey = computeDayKey();
        stepsToday = 0;
        lastSyncedSteps = 0;
        runMetersWeek = 0;
        strengthMinWeek = 0;
        lastActivityEpoch = 0;

        installEpoch = Time.now().value();
        eventMode = 0;
        eventClaimKey = 0;
        eventActionKey = 0;
        eventActions = 0;
        stepGoalDay = 0;
        stepGoalToday = false;
        evaluateTrophies();
    }

    function save() as Void {
        var d = {
            "ver" => SCHEMA_VER,
            "coins" => coins,
            "catnip" => catnip,
            "bells" => bells,
            "hab" => activeHabitat,
            "uHab" => unlockedHabitats,
            "theme" => roomTheme,
            "style" => artStyle,
            "mess" => messLevel,
            "food" => selectedFood,
            "toy" => defaultToy,
            "vibe" => vibeEnabled,
            "nCid" => nextCatId,
            "dLo" => discoveredMaskLo,
            "dHi" => discoveredMaskHi,
            "cats" => cats,
            "boxes" => boxes,
            "fOwn" => furnitureOwned,
            "slots" => placedSlots,
            "dFeed" => dailyFeeds,
            "dGrm" => dailyGrooms,
            "dPlay" => dailyPlays,
            "dPet" => dailyPets,
            "tFeed" => totalFeeds,
            "tGrm" => totalGrooms,
            "tPlay" => totalPlays,
            "tMini" => totalMiniWins,
            "tBrd" => totalBreeds,
            "tBox" => totalBoxesOpened,
            "qClm" => questClaimMask,
            "trLo" => trophyMaskLo,
            "trHi" => trophyMaskHi,
            "lgPt" => leaguePoints,
            "rcSc" => raceBestScore,
            "dKey" => lastDayKey,
            "stTd" => stepsToday,
            "stSn" => lastSyncedSteps,
            "rnWk" => runMetersWeek,
            "srWk" => strengthMinWeek,
            "acEp" => lastActivityEpoch,
            "inEp" => installEpoch,
            "evMd" => eventMode,
            "evCk" => eventClaimKey,
            "evAk" => eventActionKey,
            "evAc" => eventActions,
            "sgDy" => stepGoalDay
        };
        Storage.setValue(SAVE_KEY, d);
        saveGlanceSummary();
    }

    function saveGlanceSummary() as Void {
        var ev = EventManager.getActiveEvent(self);
        var evSky = ev.get("skyCol") as Number;
        var evId = ev.get("id") as Number;
        Storage.setValue(GLANCE_KEY, {
            "evSky" => evSky,
            "evId" => evId
        });
    }

    function recordEventAction() as Void {
        var ev = EventManager.getActiveEvent(self);
        if (!(ev.get("isMajor") as Boolean)) { return; }
        var key = ev.get("key") as Number;
        if (eventActionKey != key) {
            eventActionKey = key;
            eventActions = 0;
        }
        if (eventActions < 3) {
            eventActions += 1;
        }
    }

    function getEventActionProgress() as Number {
        var ev = EventManager.getActiveEvent(self);
        var key = ev.get("key") as Number;
        if (key == 0 || eventActionKey != key) {
            return 0;
        }
        return eventActions;
    }

    function isCurrentEventClaimed() as Boolean {
        var ev = EventManager.getActiveEvent(self);
        var key = ev.get("key") as Number;
        return (key != 0 && eventClaimKey == key);
    }

    function addCat(sp as Number, customName as String or Null, stage as Number, hab as Number, setActive as Boolean) as Dictionary {
        var nm = customName;
        if (nm == null || nm.length() == 0) {
            nm = CatCatalog.getShortName(sp);
        }
        var c = {
            "id" => nextCatId,
            "sp" => sp,
            "name" => nm,
            "stage" => stage,
            "xp" => stage * 100,
            "sat" => 78,
            "happy" => 84,
            "bond" => 20,
            "gen" => 1,
            "hab" => hab,
            "active" => setActive
        };
        nextCatId += 1;
        cats.add(c);
        markDiscovered(sp);
        evaluateTrophies();
        return c;
    }

    function markDiscovered(sp as Number) as Void {
        if (sp >= 0 && sp < 30) {
            discoveredMaskLo = discoveredMaskLo | (1 << sp);
        } else if (sp >= 30 && sp < 36) {
            discoveredMaskHi = discoveredMaskHi | (1 << (sp - 30));
        }
    }

    function isDiscovered(sp as Number) as Boolean {
        if (sp >= 0 && sp < 30) {
            return (discoveredMaskLo & (1 << sp)) != 0;
        } else if (sp >= 30 && sp < 36) {
            return (discoveredMaskHi & (1 << (sp - 30))) != 0;
        }
        return false;
    }

    function getDiscoveredCount() as Number {
        var cnt = 0;
        for (var i = 0; i < 36; i++) {
            if (isDiscovered(i)) { cnt += 1; }
        }
        return cnt;
    }

    function getActiveCats() as Array {
        var res = [];
        for (var i = 0; i < cats.size(); i++) {
            var c = cats[i] as Dictionary;
            if ((c.get("active") as Boolean) && (c.get("hab") as Number) == activeHabitat) {
                res.add(c);
            }
            if (res.size() >= 4) { break; }
        }
        if (res.size() == 0 && cats.size() > 0) {
            var lim = cats.size() < 2 ? cats.size() : 2;
            for (var j = 0; j < lim; j++) {
                res.add(cats[j]);
            }
        }
        return res;
    }

    function isHabitatUnlocked(hab as Number) as Boolean {
        return (unlockedHabitats & (1 << hab)) != 0;
    }

    function unlockHabitat(hab as Number) as Void {
        unlockedHabitats = unlockedHabitats | (1 << hab);
    }

    function isFurnitureOwned(idx as Number) as Boolean {
        return (furnitureOwned & (1 << idx)) != 0;
    }

    function ownFurniture(idx as Number) as Void {
        furnitureOwned = furnitureOwned | (1 << idx);
    }

    function advanceAdoptionBoxes(points as Number) as Void {
        if (points <= 0 || boxes.size() == 0) { return; }
        for (var i = 0; i < boxes.size(); i++) {
            var b = boxes[i] as Dictionary;
            var prog = (b.get("prog") as Number) + points;
            var goal = b.get("goal") as Number;
            if (prog > goal) { prog = goal; }
            b.put("prog", prog);
        }
    }

    function unlockTrophy(idx as Number) as Void {
        if (idx >= 0 && idx < 30) {
            trophyMaskLo = trophyMaskLo | (1 << idx);
        } else if (idx >= 30 && idx < 33) {
            trophyMaskHi = trophyMaskHi | (1 << (idx - 30));
        }
    }

    function hasTrophy(idx as Number) as Boolean {
        if (idx >= 0 && idx < 30) {
            return (trophyMaskLo & (1 << idx)) != 0;
        } else if (idx >= 30 && idx < 33) {
            return (trophyMaskHi & (1 << (idx - 30))) != 0;
        }
        return false;
    }

    function getTrophyCount() as Number {
        var c = 0;
        for (var i = 0; i < 33; i++) {
            if (hasTrophy(i)) { c += 1; }
        }
        return c;
    }

    function evaluateTrophies() as Void {
        var disc = getDiscoveredCount();
        if (cats.size() >= 1) { unlockTrophy(0); }
        if (cats.size() >= 3) { unlockTrophy(1); }
        if (cats.size() >= 6) { unlockTrophy(2); }
        if (cats.size() >= 12) { unlockTrophy(3); }
        if (disc >= 5) { unlockTrophy(4); }
        if (disc >= 12) { unlockTrophy(5); }
        if (disc >= 24) { unlockTrophy(6); }
        if (disc >= 36) { unlockTrophy(7); }
        if (totalFeeds >= 1) { unlockTrophy(8); }
        if (totalFeeds >= 20) { unlockTrophy(9); }
        if (totalFeeds >= 100) { unlockTrophy(10); }
        if (totalGrooms >= 1) { unlockTrophy(11); }
        if (totalGrooms >= 25) { unlockTrophy(12); }
        if (totalPlays >= 1) { unlockTrophy(13); }
        if (totalPlays >= 25) { unlockTrophy(14); }
        if (totalMiniWins >= 1) { unlockTrophy(15); }
        if (totalMiniWins >= 10) { unlockTrophy(16); }
        if (totalMiniWins >= 30) { unlockTrophy(17); }
        if (totalBoxesOpened >= 1) { unlockTrophy(18); }
        if (totalBoxesOpened >= 10) { unlockTrophy(19); }
        if (totalBreeds >= 1) { unlockTrophy(20); }
        if (totalBreeds >= 5) { unlockTrophy(21); }
        if (stepsToday >= 3000) { unlockTrophy(22); }
        if (stepsToday >= 8000) { unlockTrophy(23); }
        if (stepsToday >= 12000) { unlockTrophy(24); }
        if (runMetersWeek >= 5000) { unlockTrophy(25); }
        if (runMetersWeek >= 20000) { unlockTrophy(26); }
        if (strengthMinWeek >= 30) { unlockTrophy(27); }
        if (coins >= 500) { unlockTrophy(28); }
        if (coins >= 2000) { unlockTrophy(29); }
        if (leaguePoints >= 500) { unlockTrophy(30); }
        if (unlockedHabitats >= 31) { unlockTrophy(31); }
        if (raceBestScore >= 100) { unlockTrophy(32); }
    }

    function getLeagueTierName() as String {
        if (leaguePoints >= 2500) { return "Celestial"; }
        if (leaguePoints >= 1500) { return "Lion"; }
        if (leaguePoints >= 900) { return "Panther"; }
        if (leaguePoints >= 450) { return "Lynx"; }
        if (leaguePoints >= 180) { return "Tabby"; }
        return "Kitten";
    }

    function checkDailyRollover() as Void {
        var todayKey = computeDayKey();
        if (lastDayKey != todayKey) {
            dailyFeeds = 0;
            dailyGrooms = 0;
            dailyPlays = 0;
            dailyPets = 0;
            questClaimMask = 0;
            lastSyncedSteps = 0;
            stepGoalToday = false;
            lastDayKey = todayKey;
            messLevel += 20;
            if (messLevel > 100) { messLevel = 100; }
        }
    }

    function computeDayKey() as Number {
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return (info.year * 10000) + (info.month * 100) + info.day;
    }

    private function getNum(d as Dictionary, key as String, defVal as Number) as Number {
        var v = d.get(key);
        if (v != null && (v instanceof Number)) {
            return v as Number;
        }
        return defVal;
    }

    private function getBool(d as Dictionary, key as String, defVal as Boolean) as Boolean {
        var v = d.get(key);
        if (v != null && (v instanceof Boolean)) {
            return v as Boolean;
        }
        return defVal;
    }
}
