import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

// All 12 Interactive Sub-Menus powered by 16-bit PixelMenuView (v2.8 Event Quest, Claim, Boosted Adopt & Event Mode Toggle)
module SubViews {
    function openHabitats(state as GameState, eng as SanctuaryEngine) as Void {
        var items = [];
        for (var i = 0; i < 5; i++) {
            var name = MainMenuHub.getHabitatName(i);
            var unlocked = state.isHabitatUnlocked(i);
            var sub = (state.activeHabitat == i) ? L.s(Rez.Strings.StatusActive) :
                      (unlocked ? "Unlocked" : (L.s(Rez.Strings.StatusLocked) + " (" + (CatCatalog.HABITAT_COST[i] as Number).toString() + "c)"));
            items.add({ "title" => name, "sub" => sub, "id" => i });
        }
        var v = new PixelMenuView(L.s(Rez.Strings.MenuHabitats), items);
        var h = new HabitatHandler(state, eng);
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_LEFT);
    }

    function openCatDex(state as GameState, eng as SanctuaryEngine) as Void {
        var items = [];
        for (var sp = 0; sp < CatCatalog.TOTAL_SPECIES; sp++) {
            var disc = state.isDiscovered(sp);
            var title = disc ? CatCatalog.getName(sp) : "??? #" + (sp + 1).toString();
            var rar = CatCatalog.getRarityLabel(CatCatalog.getRarity(sp));
            var habName = MainMenuHub.getHabitatName(CatCatalog.getHabitat(sp));
            var sub = disc ? (rar + " - " + habName) : habName;
            items.add({ "title" => title, "sub" => sub, "id" => sp });
        }
        var v = new PixelMenuView("CatDex " + state.getDiscoveredCount().toString() + "/36", items);
        var h = new CatDexHandler(state, eng);
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_LEFT);
    }

    function openAdopt(state as GameState, eng as SanctuaryEngine) as Void {
        var items = [];
        for (var i = 0; i < state.boxes.size(); i++) {
            var b = state.boxes[i] as Dictionary;
            var prog = b.get("prog") as Number;
            var goal = b.get("goal") as Number;
            var tier = b.get("tier") as Number;
            var tName = (tier == 2) ? "Royal Carrier" : ((tier == 1) ? "Deluxe Carrier" : "Paw Carrier");
            var sub = (prog >= goal) ? L.s(Rez.Strings.StatusReady) : (prog.toString() + "/" + goal.toString() + " pts");
            items.add({ "title" => tName, "sub" => sub, "id" => 100 + i });
        }
        items.add({ "title" => "Buy Paw Carrier",    "sub" => "60c (1500 pts)",  "id" => 1 });
        items.add({ "title" => "Buy Deluxe Carrier", "sub" => "140c (3000 pts)", "id" => 2 });
        items.add({ "title" => "Buy Royal Carrier",  "sub" => "260c + 2 Bells",  "id" => 3 });
        var v = new PixelMenuView(L.s(Rez.Strings.MenuAdopt), items);
        var h = new AdoptHandler(state, eng);
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_LEFT);
    }

    function openMiniGameMenu(state as GameState, eng as SanctuaryEngine) as Void {
        var items = [
            { "title" => L.s(Rez.Strings.GameYarnPop), "sub" => L.s(Rez.Strings.GameYarnPopSub), "id" => 0 },
            { "title" => L.s(Rez.Strings.GameBoxHunt), "sub" => L.s(Rez.Strings.GameBoxHuntSub), "id" => 1 },
            { "title" => L.s(Rez.Strings.GameZoomies), "sub" => L.s(Rez.Strings.GameZoomiesSub), "id" => 2 }
        ];
        var v = new PixelMenuView(L.s(Rez.Strings.MenuMiniGames), items);
        var h = new MiniGameLauncherHandler(state, eng);
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_LEFT);
    }

    function openBuildMenu(state as GameState, eng as SanctuaryEngine) as Void {
        var items = [
            { "title" => L.s(Rez.Strings.BuildFurniture), "sub" => "Place & buy decor", "id" => :furn },
            { "title" => L.s(Rez.Strings.BuildThemes),    "sub" => ContentCatalog.THEME_NAMES[state.roomTheme] as String, "id" => :themes },
            { "title" => L.s(Rez.Strings.BuildStyles),    "sub" => ContentCatalog.STYLE_NAMES[state.artStyle] as String, "id" => :styles }
        ];
        var v = new PixelMenuView(L.s(Rez.Strings.MenuBuild), items);
        var h = new BuildCategoryHandler(state, eng);
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_LEFT);
    }

    function openQuests(state as GameState, eng as SanctuaryEngine) as Void {
        var items = [
            mkQuest(state, 0, "Feed Cats (2x)",       state.dailyFeeds,       2,    "30c"),
            mkQuest(state, 1, "Groom Room (1x)",      state.dailyGrooms,      1,    "25c"),
            mkQuest(state, 2, "Play Yarn/Laser (2x)", state.dailyPlays,       2,    "35c"),
            mkQuest(state, 3, "Walk 4,000 Steps",     state.stepsToday,       4000, "60c + 2 Catnip"),
            mkQuest(state, 4, "Run 5km (7d)",         state.runMetersWeek,    5000, "100c + 1 Bell"),
            mkQuest(state, 5, "Strength 20m (7d)",    state.strengthMinWeek,  20,   "80c + 1 Bell")
        ];
        var v = new PixelMenuView(L.s(Rez.Strings.MenuQuests), items);
        var h = new QuestHandler(state, eng);
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_LEFT);
    }

    private function mkQuest(state as GameState, idx as Number, label as String, cur as Number, goal as Number, rew as String) as Dictionary {
        var claimed = ((state.questClaimMask & (1 << idx)) != 0);
        var sub = claimed ? L.s(Rez.Strings.StatusClaimed) :
                  ((cur >= goal) ? (L.s(Rez.Strings.StatusClaim) + ": " + rew) : (cur.toString() + "/" + goal.toString()));
        return { "title" => label, "sub" => sub, "id" => idx };
    }

    function openTrophies(state as GameState) as Void {
        state.evaluateTrophies();
        var items = [];
        for (var i = 0; i < 33; i++) {
            var hasT = state.hasTrophy(i);
            items.add({
                "title" => (hasT ? "[*] " : "[ ] ") + (ContentCatalog.TROPHY_NAMES[i] as String),
                "sub" => hasT ? "Unlocked" : L.s(Rez.Strings.StatusLocked),
                "id" => i
            });
        }
        var v = new PixelMenuView("Trophies " + state.getTrophyCount().toString() + "/33", items);
        var h = new SimpleBackHandler();
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_LEFT);
    }

    function openLeague(state as GameState) as Void {
        var items = [
            { "title" => "Tier: " + state.getLeagueTierName(), "sub" => state.leaguePoints.toString() + " pts", "id" => :tier },
            { "title" => "Run 7d",      "sub" => (state.runMetersWeek / 1000).toString() + "." + ((state.runMetersWeek % 1000) / 100).toString() + " km", "id" => :run },
            { "title" => "Strength 7d", "sub" => state.strengthMinWeek.toString() + " min", "id" => :str },
            { "title" => "Steps Today", "sub" => state.stepsToday.toString(), "id" => :stp }
        ];
        var v = new PixelMenuView(L.s(Rez.Strings.MenuLeague), items);
        var h = new SimpleBackHandler();
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_LEFT);
    }

    // v2.8 Upgraded Menu 9: Live Event Quest + Claim Reward + Full 4-Category Schedule
    function openEvents(state as GameState, eng as SanctuaryEngine) as Void {
        var items = [];
        var ev = EventManager.getActiveEvent(state);
        var isMajor = ev.get("isMajor") as Boolean;
        if (isMajor) {
            var evName = ev.get("name") as String;
            var prog = state.getEventActionProgress();
            var claimed = state.isCurrentEventClaimed();
            var sub = claimed ? L.s(Rez.Strings.StatusClaimed) :
                      ((prog >= 3) ? L.s(Rez.Strings.EvClaimSub) : (L.s(Rez.Strings.EvQuestProg) + " " + prog.toString() + "/3"));
            items.add({ "title" => "LIVE: " + evName, "sub" => sub, "id" => -10 });
        } else {
            items.add({ "title" => L.s(Rez.Strings.EvNoneTitle), "sub" => EventManager.getEventModeLabel(state.eventMode), "id" => -1 });
        }
        var sched = EventManager.getUpcomingSchedule();
        for (var i = 0; i < sched.size(); i++) {
            var row = sched[i] as Dictionary;
            items.add({ "title" => row.get("title") as String, "sub" => row.get("sub") as String, "id" => i });
        }
        var v = new PixelMenuView(L.s(Rez.Strings.MenuEvents), items);
        var h = new EventMenuHandler(state, eng);
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_LEFT);
    }

    function openBreedEvolve(state as GameState, eng as SanctuaryEngine) as Void {
        var items = [{ "title" => "Breed 2 Adult Cats", "sub" => "Cost: 80c + 3 Catnip", "id" => -1 }];
        for (var i = 0; i < state.cats.size(); i++) {
            var c = state.cats[i] as Dictionary;
            var stg = c.get("stage") as Number;
            var stgStr = (stg == 0) ? L.s(Rez.Strings.StageKitten) : ((stg == 1) ? L.s(Rez.Strings.StageYoung) : L.s(Rez.Strings.StageAdult));
            var sub = (stg < 2) ? (stgStr + " -> Evolve (40c)") : (stgStr + " (Max)");
            items.add({ "title" => c.get("name").toString(), "sub" => sub, "id" => i });
        }
        var v = new PixelMenuView(L.s(Rez.Strings.MenuBreed), items);
        var h = new BreedEvolveHandler(state, eng);
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_LEFT);
    }

    function openRaceDay(state as GameState, eng as SanctuaryEngine) as Void {
        var view = new MiniGamesView(state, eng, MiniGamesView.MODE_ZOOMIES);
        WatchUi.pushView(view, new MiniGamesDelegate(view), WatchUi.SLIDE_LEFT);
    }

    // v2.8 Upgraded Menu 12: Adds inclusive Seasonal Events Mode toggle (All / Cat Days / Off)
    function openSettings(state as GameState, eng as SanctuaryEngine) as Void {
        var foodName = (state.selectedFood == 2) ? L.s(Rez.Strings.FoodSalmon) :
                       ((state.selectedFood == 1) ? L.s(Rez.Strings.FoodTuna) : L.s(Rez.Strings.FoodKibble));
        var items = [
            { "title" => L.s(Rez.Strings.ActSyncNow),   "sub" => state.stepsToday.toString() + " stp", "id" => :sync },
            { "title" => L.s(Rez.Strings.EvSettingLbl), "sub" => EventManager.getEventModeLabel(state.eventMode), "id" => :evmode },
            { "title" => "Bowl Food",                   "sub" => foodName, "id" => :food },
            { "title" => "Vibration",                   "sub" => state.vibeEnabled ? "ON" : "OFF", "id" => :vibe },
            { "title" => L.s(Rez.Strings.ActRun),       "sub" => (state.runMetersWeek / 1000).toString() + " km", "id" => :info1 },
            { "title" => L.s(Rez.Strings.ActStrength),  "sub" => state.strengthMinWeek.toString() + " min", "id" => :info2 }
        ];
        var v = new PixelMenuView(L.s(Rez.Strings.MenuSettings), items);
        var h = new SettingsHandler(state, eng);
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_LEFT);
    }
}

class SimpleBackHandler {
    function initialize() {}
    function onPick(id as Object) as Void { WatchUi.popView(WatchUi.SLIDE_RIGHT); }
}

class EventMenuHandler {
    var _state as GameState;
    var _eng as SanctuaryEngine;
    function initialize(st as GameState, eng as SanctuaryEngine) { _state = st; _eng = eng; }
    function onPick(id as Object) as Void {
        var idx = id as Number;
        if (idx == -10) {
            var ev = EventManager.getActiveEvent(_state);
            var key = ev.get("key") as Number;
            if (!_state.isCurrentEventClaimed() && _state.getEventActionProgress() >= 3) {
                _state.eventClaimKey = key;
                _state.coins += 80;
                _state.catnip += 3;
                _state.bells += 1;
                _state.leaguePoints += 50;
                // Unlock a festive furniture piece (Fairy Lights #13) if not yet owned!
                if (!_state.isFurnitureOwned(13)) {
                    _state.ownFurniture(13);
                }
                _eng.showToast(L.s(Rez.Strings.ToastEventClaimed));
                _eng.buzz();
                _state.save();
            }
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class HabitatHandler {
    var _state as GameState;
    var _eng as SanctuaryEngine;
    function initialize(st as GameState, eng as SanctuaryEngine) { _state = st; _eng = eng; }
    function onPick(id as Object) as Void {
        var idx = id as Number;
        if (!_state.isHabitatUnlocked(idx)) {
            var cost = CatCatalog.HABITAT_COST[idx] as Number;
            if (_state.coins < cost) {
                _eng.showToast(L.s(Rez.Strings.ToastNoCoins));
                WatchUi.popView(WatchUi.SLIDE_RIGHT);
                return;
            }
            _state.coins -= cost;
            _state.unlockHabitat(idx);
        }
        _state.activeHabitat = idx;
        _state.roomTheme = idx;
        SpriteManager.clearRoomCache();
        _eng.rebuildCats(_eng.screenW, _eng.screenH);
        _state.save();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class CatDexHandler {
    var _state as GameState;
    var _eng as SanctuaryEngine;
    function initialize(st as GameState, eng as SanctuaryEngine) { _state = st; _eng = eng; }
    function onPick(id as Object) as Void {
        var sp = id as Number;
        for (var i = 0; i < _state.cats.size(); i++) {
            var c = _state.cats[i] as Dictionary;
            if ((c.get("sp") as Number) == sp) {
                c.put("hab", _state.activeHabitat);
                c.put("active", true);
                SpriteManager.clearRoomCache();
                _eng.rebuildCats(_eng.screenW, _eng.screenH);
                _eng.showToast(CatCatalog.getName(sp) + " active!");
                _state.save();
                break;
            }
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class AdoptHandler {
    var _state as GameState;
    var _eng as SanctuaryEngine;
    function initialize(st as GameState, eng as SanctuaryEngine) { _state = st; _eng = eng; }
    function onPick(id as Object) as Void {
        var vId = id as Number;
        if (vId >= 100) {
            var bIdx = vId - 100;
            if (bIdx < _state.boxes.size()) {
                var b = _state.boxes[bIdx] as Dictionary;
                if ((b.get("prog") as Number) >= (b.get("goal") as Number)) {
                    var sp = CatCatalog.pickSpeciesForHabitat(b.get("hab") as Number, b.get("tier") as Number, Math.rand().abs());
                    // v2.8 Event themed breed boost (40% chance during active event!)
                    var ev = EventManager.getActiveEvent(_state);
                    var boostSp = ev.get("catBoost") as Number;
                    if (boostSp >= 0 && (Math.rand() % 100) < 40) {
                        sp = boostSp;
                    }
                    _state.addCat(sp, null, 0, _state.activeHabitat, true);
                    _state.totalBoxesOpened += 1;
                    _state.leaguePoints += 45;
                    var nextB = [];
                    for (var k = 0; k < _state.boxes.size(); k++) {
                        if (k != bIdx) { nextB.add(_state.boxes[k]); }
                    }
                    _state.boxes = nextB;
                    _eng.rebuildCats(_eng.screenW, _eng.screenH);
                    _eng.showToast(L.s(Rez.Strings.ToastBoxOpened));
                    _state.save();
                }
            }
        } else {
            if (_state.boxes.size() >= 4) {
                _eng.showToast(L.s(Rez.Strings.ToastBoxFull));
            } else {
                var cost = (vId == 3) ? 260 : ((vId == 2) ? 140 : 60);
                var bellCost = (vId == 3) ? 2 : 0;
                var goal = (vId == 3) ? 4500 : ((vId == 2) ? 3000 : 1500);
                if (_state.coins >= cost && _state.bells >= bellCost) {
                    _state.coins -= cost;
                    _state.bells -= bellCost;
                    _state.boxes.add({ "tier" => (vId - 1), "prog" => 0, "goal" => goal, "hab" => _state.activeHabitat });
                    _eng.showToast(L.s(Rez.Strings.ToastBoxBought));
                    _state.save();
                } else {
                    _eng.showToast(L.s(Rez.Strings.ToastNoCoins));
                }
            }
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class MiniGameLauncherHandler {
    var _state as GameState;
    var _eng as SanctuaryEngine;
    function initialize(st as GameState, eng as SanctuaryEngine) { _state = st; _eng = eng; }
    function onPick(id as Object) as Void {
        var view = new MiniGamesView(_state, _eng, id as Number);
        WatchUi.pushView(view, new MiniGamesDelegate(view), WatchUi.SLIDE_LEFT);
    }
}

class BuildCategoryHandler {
    var _state as GameState;
    var _eng as SanctuaryEngine;
    function initialize(st as GameState, eng as SanctuaryEngine) { _state = st; _eng = eng; }
    function onPick(id as Object) as Void {
        var items = [];
        if (id == :furn) {
            for (var i = 0; i < 16; i++) {
                var owned = _state.isFurnitureOwned(i);
                items.add({ "title" => ContentCatalog.FURNITURE_NAMES[i] as String, "sub" => owned ? "Owned (Place)" : ((ContentCatalog.FURNITURE_COSTS[i] as Number).toString() + "c"), "id" => i });
            }
            var v1 = new PixelMenuView(L.s(Rez.Strings.BuildFurniture), items);
            var h1 = new BuildApplyHandler(_state, _eng, 0);
            WatchUi.pushView(v1, new PixelMenuDelegate(v1, h1.method(:onPick)), WatchUi.SLIDE_LEFT);
        } else if (id == :themes) {
            for (var j = 0; j < 6; j++) {
                items.add({ "title" => ContentCatalog.THEME_NAMES[j] as String, "sub" => (_state.roomTheme == j) ? L.s(Rez.Strings.StatusActive) : "Select", "id" => j });
            }
            var v2 = new PixelMenuView(L.s(Rez.Strings.BuildThemes), items);
            var h2 = new BuildApplyHandler(_state, _eng, 1);
            WatchUi.pushView(v2, new PixelMenuDelegate(v2, h2.method(:onPick)), WatchUi.SLIDE_LEFT);
        } else {
            for (var k = 0; k < 3; k++) {
                items.add({ "title" => ContentCatalog.STYLE_NAMES[k] as String, "sub" => (_state.artStyle == k) ? L.s(Rez.Strings.StatusActive) : "Select", "id" => k });
            }
            var v3 = new PixelMenuView(L.s(Rez.Strings.BuildStyles), items);
            var h3 = new BuildApplyHandler(_state, _eng, 2);
            WatchUi.pushView(v3, new PixelMenuDelegate(v3, h3.method(:onPick)), WatchUi.SLIDE_LEFT);
        }
    }
}

class BuildApplyHandler {
    var _state as GameState;
    var _eng as SanctuaryEngine;
    var _kind as Number;
    function initialize(st as GameState, eng as SanctuaryEngine, kind as Number) { _state = st; _eng = eng; _kind = kind; }
    function onPick(id as Object) as Void {
        var idx = id as Number;
        if (_kind == 0) {
            if (!_state.isFurnitureOwned(idx)) {
                var c = ContentCatalog.FURNITURE_COSTS[idx] as Number;
                if (_state.coins < c) {
                    _eng.showToast(L.s(Rez.Strings.ToastNoCoins));
                    WatchUi.popView(WatchUi.SLIDE_RIGHT);
                    return;
                }
                _state.coins -= c;
                _state.ownFurniture(idx);
            }
            _state.placedSlots[0] = idx;
        } else if (_kind == 1) {
            _state.roomTheme = idx;
        } else {
            _state.artStyle = idx;
        }
        _eng.showToast(L.s(Rez.Strings.ToastEquipped));
        _state.save();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class QuestHandler {
    var _state as GameState;
    var _eng as SanctuaryEngine;
    function initialize(st as GameState, eng as SanctuaryEngine) { _state = st; _eng = eng; }
    function onPick(id as Object) as Void {
        var idx = id as Number;
        if ((_state.questClaimMask & (1 << idx)) != 0) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return;
        }
        var ok = false;
        if (idx == 0 && _state.dailyFeeds >= 2) { _state.coins += 30; ok = true; }
        else if (idx == 1 && _state.dailyGrooms >= 1) { _state.coins += 25; ok = true; }
        else if (idx == 2 && _state.dailyPlays >= 2) { _state.coins += 35; ok = true; }
        else if (idx == 3 && _state.stepsToday >= 4000) { _state.coins += 60; _state.catnip += 2; ok = true; }
        else if (idx == 4 && _state.runMetersWeek >= 5000) { _state.coins += 100; _state.bells += 1; ok = true; }
        else if (idx == 5 && _state.strengthMinWeek >= 20) { _state.coins += 80; _state.bells += 1; ok = true; }
        if (ok) {
            _state.questClaimMask = _state.questClaimMask | (1 << idx);
            _state.leaguePoints += 30;
            _eng.showToast(L.s(Rez.Strings.ToastClaimed));
            _state.save();
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class BreedEvolveHandler {
    var _state as GameState;
    var _eng as SanctuaryEngine;
    function initialize(st as GameState, eng as SanctuaryEngine) { _state = st; _eng = eng; }
    function onPick(id as Object) as Void {
        var idx = id as Number;
        if (idx == -1) {
            if (_state.coins >= 80 && _state.catnip >= 3) {
                _state.coins -= 80;
                _state.catnip -= 3;
                var sp = CatCatalog.pickSpeciesForHabitat(_state.activeHabitat, 1, Math.rand().abs());
                _state.addCat(sp, null, 0, _state.activeHabitat, true);
                _state.totalBreeds += 1;
                _eng.rebuildCats(_eng.screenW, _eng.screenH);
                _eng.showToast(L.s(Rez.Strings.ToastBred));
                _state.save();
            } else {
                _eng.showToast(L.s(Rez.Strings.ToastNoCoins));
            }
        } else if (idx >= 0 && idx < _state.cats.size()) {
            var c = _state.cats[idx] as Dictionary;
            var stg = c.get("stage") as Number;
            if (stg < 2 && _state.coins >= 40) {
                _state.coins -= 40;
                c.put("stage", stg + 1);
                _eng.rebuildCats(_eng.screenW, _eng.screenH);
                _eng.showToast(L.s(Rez.Strings.ToastEvolved));
                _state.save();
            } else if (stg < 2) {
                _eng.showToast(L.s(Rez.Strings.ToastNoCoins));
            }
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class SettingsHandler {
    var _state as GameState;
    var _eng as SanctuaryEngine;
    function initialize(st as GameState, eng as SanctuaryEngine) { _state = st; _eng = eng; }
    function onPick(id as Object) as Void {
        if (id == :sync) {
            var pts = ActivitySync.sync(_state);
            _eng.showToast("+" + pts.toString() + " box pts!");
            _state.save();
        } else if (id == :evmode) {
            _state.eventMode = (_state.eventMode + 1) % 3;
            _eng.showToast(EventManager.getEventModeLabel(_state.eventMode));
            _state.save();
        } else if (id == :food) {
            _state.selectedFood = (_state.selectedFood + 1) % 3;
            _state.save();
        } else if (id == :vibe) {
            _state.vibeEnabled = !_state.vibeEnabled;
            _state.save();
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
