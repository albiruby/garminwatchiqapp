import Toybox.Lang;
import Toybox.WatchUi;

// 12-Menu Hub & Play Toy Picker — 100% Pixelated Cozy UI (v2.8 EventManager integrated)
module MainMenuHub {
    function openPlayPicker(state as GameState, eng as SanctuaryEngine) as Void {
        var items = [
            { "title" => L.s(Rez.Strings.PlayYarn),  "sub" => L.s(Rez.Strings.PlayYarnSub),  "id" => :yarn },
            { "title" => L.s(Rez.Strings.PlayLaser), "sub" => L.s(Rez.Strings.PlayLaserSub), "id" => :laser },
            { "title" => L.s(Rez.Strings.PlayStop),  "sub" => L.s(Rez.Strings.PlayStopSub),  "id" => :stop }
        ];
        var v = new PixelMenuView(L.s(Rez.Strings.PlayTitle), items);
        var d = new PlayPickerHandler(eng);
        WatchUi.pushView(v, new PixelMenuDelegate(v, d.method(:onPick)), WatchUi.SLIDE_UP);
    }

    function openMainMenu(state as GameState, eng as SanctuaryEngine) as Void {
        var evName = EventManager.getActiveEventName(state);
        var items = [
            { "title" => L.s(Rez.Strings.MenuHabitats),  "sub" => getHabitatName(state.activeHabitat), "id" => :habitats },
            { "title" => L.s(Rez.Strings.MenuCatDex),    "sub" => state.getDiscoveredCount().toString() + "/36", "id" => :catdex },
            { "title" => L.s(Rez.Strings.MenuAdopt),     "sub" => state.boxes.size().toString() + "/4 carriers", "id" => :adopt },
            { "title" => L.s(Rez.Strings.MenuMiniGames), "sub" => "Yarn / Box / Zoomies", "id" => :minigames },
            { "title" => L.s(Rez.Strings.MenuBuild),     "sub" => ContentCatalog.THEME_NAMES[state.roomTheme] as String, "id" => :build },
            { "title" => L.s(Rez.Strings.MenuQuests),    "sub" => "Daily & Weekly", "id" => :quests },
            { "title" => L.s(Rez.Strings.MenuTrophies),  "sub" => state.getTrophyCount().toString() + "/33", "id" => :trophies },
            { "title" => L.s(Rez.Strings.MenuLeague),    "sub" => state.getLeagueTierName() + " (" + state.leaguePoints.toString() + ")", "id" => :league },
            { "title" => L.s(Rez.Strings.MenuEvents),    "sub" => (evName != null) ? ("LIVE: " + evName) : "Holidays & Cat Days", "id" => :events },
            { "title" => L.s(Rez.Strings.MenuBreed),     "sub" => state.cats.size().toString() + " cats", "id" => :breed },
            { "title" => L.s(Rez.Strings.MenuRaceDay),   "sub" => "Best: " + state.raceBestScore.toString(), "id" => :raceday },
            { "title" => L.s(Rez.Strings.MenuSettings),  "sub" => state.stepsToday.toString() + " steps", "id" => :settings }
        ];
        var v = new PixelMenuView(L.s(Rez.Strings.MenuHubTitle), items);
        var h = new MainMenuHandler(state, eng);
        WatchUi.pushView(v, new PixelMenuDelegate(v, h.method(:onPick)), WatchUi.SLIDE_UP);
    }

    function getHabitatName(idx as Number) as String {
        if (idx == 1) { return L.s(Rez.Strings.HabSunroom); }
        if (idx == 2) { return L.s(Rez.Strings.HabAttic); }
        if (idx == 3) { return L.s(Rez.Strings.HabCabin); }
        if (idx == 4) { return L.s(Rez.Strings.HabRooftop); }
        return L.s(Rez.Strings.HabLiving);
    }
}

class PlayPickerHandler {
    var _eng as SanctuaryEngine;
    function initialize(eng as SanctuaryEngine) { _eng = eng; }
    function onPick(id as Object) as Void {
        if (id == :yarn) { _eng.actionPlayMode(PlaySystem.MODE_YARN); }
        else if (id == :laser) { _eng.actionPlayMode(PlaySystem.MODE_LASER); }
        else { _eng.actionPlayMode(PlaySystem.MODE_NONE); }
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class MainMenuHandler {
    var _state as GameState;
    var _eng as SanctuaryEngine;
    function initialize(st as GameState, eng as SanctuaryEngine) {
        _state = st;
        _eng = eng;
    }
    function onPick(id as Object) as Void {
        if (id == :habitats) { SubViews.openHabitats(_state, _eng); }
        else if (id == :catdex) { SubViews.openCatDex(_state, _eng); }
        else if (id == :adopt) { SubViews.openAdopt(_state, _eng); }
        else if (id == :minigames) { SubViews.openMiniGameMenu(_state, _eng); }
        else if (id == :build) { SubViews.openBuildMenu(_state, _eng); }
        else if (id == :quests) { SubViews.openQuests(_state, _eng); }
        else if (id == :trophies) { SubViews.openTrophies(_state); }
        else if (id == :league) { SubViews.openLeague(_state); }
        else if (id == :events) { SubViews.openEvents(_state, _eng); }
        else if (id == :breed) { SubViews.openBreedEvolve(_state, _eng); }
        else if (id == :raceday) { SubViews.openRaceDay(_state, _eng); }
        else if (id == :settings) { SubViews.openSettings(_state, _eng); }
    }
}
