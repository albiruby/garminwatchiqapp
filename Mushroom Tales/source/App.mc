import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class MushroomTalesApp extends Application.AppBase {
    function initialize() { AppBase.initialize(); }

    function onStart(state as Dictionary?) as Void {
        Scale.init();
        IconFactory.warm();
        Globals.engine = new GameEngine();
        Globals.engine.load();
        if (Preview.ON) {
            applyPreview(Globals.engine as GameEngine);
        } else if (Globals.engine.needsOnboarding()) {
            Globals.engine.mode = Modes.ONBOARD;
        }
    }

    function applyPreview(e as GameEngine) as Void {
        e.onboarded = true;
        e.onboardScreen = 0;
        var found = [0, 1, 2, 3, 5, 8, 9, 10, 12, 14, 15, 24, 25, 36, 48];
        for (var i = 0; i < found.size(); i++) { e.dex[found[i]] = 1; }
        e.vars[0] = 1;
        e.vars[8] = 1;
        e.vars[12] = 1;
        e.coins = 240;
        e.tickets = 2;
        e.ep[0] = 350;
        e.biome = 0;
        e.encounters = 24;
        e.discoveries = 15;
        e.expeditions = 1;
        e.equip[0] = 1;
        e.equip[1] = 1;
        e.decor[0] = 1;
        e.decor[3] = 1;
        e.decor[4] = 1;
        e.decor[11] = 1;
        e.decor[13] = 1;
        e.bestSteps = 14210;
        e.streakDays = 4;
        e.cards = [] as Array<Dictionary>;
        e.mode = Modes.FOREST;
        e.biomeReward = null;
        if (Preview.SCREEN == 5 || Preview.SCREEN == 6) {
            e.openEncounter();
        } else if (Preview.SCREEN == 7) {
            e.card("NEW SPECIES", "Starspore",
                ["Rare - Cave", "Recorded in MycoDex", "+25 coins"],
                1, 20, MushroomPalette.VIOLET);
        } else if (Preview.SCREEN == 8) {
            e.mode = Modes.ONBOARD;
        } else if (Preview.SCREEN == 9) {
            e.mode = Modes.MENU;
        } else if (Preview.SCREEN == 12) {
            e.tickets = 0;
        } else if (Preview.SCREEN == 13) {
            for (var i = 0; i < ItemData.DECOR_COUNT; i++) { e.decor[i] = 1; }
        } else if (Preview.SCREEN == 14) {
            e.nightMode = true;
        } else if (Preview.SCREEN == 15) {
            e.card("NEW SPECIES", "Heartwood Sovereign",
                ["Legendary - Bark", "Recorded in MycoDex", "+60 coins"],
                1, 11, MushroomPalette.GOLD);
        } else if (Preview.SCREEN == 16) {
            e.mode = Modes.ONBOARD;
            e.onboardScreen = 2;
        } else if (Preview.SCREEN == 17) {
            for (var i = 0; i < SpeciesData.COUNT; i++) { e.dex[i] = 0; e.vars[i] = 0; }
            for (var i = 0; i < ItemData.EQUIP_COUNT; i++) { e.equip[i] = 0; }
            for (var i = 0; i < ItemData.DECOR_COUNT; i++) { e.decor[i] = 0; }
            e.mode = Modes.FOREST;
        } else if (Preview.SCREEN == 21) {
            for (var i = 0; i < ItemData.EQUIP_COUNT; i++) { e.equip[i] = 1; }
            for (var i = 0; i < ItemData.DECOR_COUNT; i++) { e.decor[i] = 1; }
        }
    }

    function onStop(state as Dictionary?) as Void {
        if (!Preview.ON && Globals.engine != null) { Globals.engine.save(); }
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var v = new GameView(Globals.engine as GameEngine);
        Globals.view = v;
        return [v, new MushroomTalesDelegate(v)];
    }
}
