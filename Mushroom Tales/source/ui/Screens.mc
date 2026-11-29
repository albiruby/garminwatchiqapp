import Toybox.Lang;
import Toybox.WatchUi;

function E() as GameEngine { return Globals.engine as GameEngine; }

function decorIcon(id as Number) as Number {
    if (id == 0) { return IconFactory.LEAF; }
    if (id == 1) { return IconFactory.LANTERN; }
    if (id == 2) { return IconFactory.ROOT; }
    if (id == 3) { return IconFactory.LEAF; }
    if (id == 4) { return IconFactory.MUSH; }
    if (id == 5) { return IconFactory.TREE; }
    if (id == 6) { return IconFactory.STONE; }
    if (id == 7) { return IconFactory.WATER; }
    if (id == 8) { return IconFactory.HOME; }
    if (id == 9) { return IconFactory.STONE; }
    if (id == 10) { return IconFactory.FLASK; }
    if (id == 11) { return IconFactory.WATER; }
    if (id == 12) { return IconFactory.TREE; }
    if (id == 13) { return IconFactory.LANTERN; }
    if (id == 14) { return IconFactory.LEAF; }
    if (id == 15) { return IconFactory.STONE; }
    if (id == 16) { return IconFactory.STAR; }
    if (id == 17) { return IconFactory.MUSH; }
    if (id == 18) { return IconFactory.HEART; }
    return IconFactory.STAR;
}

class GearScreen extends Screen {
    function initialize() { Screen.initialize(); }
    function title() as String { return "GEAR & DECOR"; }
    function subtitle() as String { return E().coins.toString() + " COINS"; }
    function accent() as Number { return MushroomPalette.GOLD; }
    function footer() as String { return "Tap again to buy or place"; }
    function action() as String { return "Tap again to buy or place"; }
    function actionAt(i as Number) as String {
        if (i >= ItemData.EQUIP_COUNT + ItemData.DECOR_COUNT) {
            return "Tap again to give";
        }
        return action();
    }
    function rows() as Array<Array> {
        var e = E();
        var out = [] as Array<Array>;
        var allOwned = true;
        for (var i = 0; i < ItemData.EQUIP_COUNT; i++) {
            var owned = e.equip[i] == 1;
            if (!owned) { allOwned = false; }
            var icon = i == 0 ? IconFactory.LANTERN :
                       (i == 1 ? IconFactory.BAG :
                       (i == 2 ? IconFactory.COMPASS : IconFactory.LENS));
            out.add([ItemData.EQUIP_NAME[i], "GEAR - " + ItemData.EQUIP_DESC[i],
                     MushroomPalette.GOLD, icon,
                     owned ? "OWNED" : ItemData.EQUIP_PRICE[i].toString() + "C"]);
        }
        for (var i = 0; i < ItemData.DECOR_COUNT; i++) {
            var owned = e.decor[i] == 1;
            if (!owned) { allOwned = false; }
            out.add([ItemData.DECOR_NAME[i], "DECOR - Auto-placed",
                     MushroomPalette.AQUA, decorIcon(i),
                     owned ? "PLACED" : ItemData.DECOR_PRICE[i].toString() + "C"]);
        }
        if (allOwned) {
            out.add(["Forest Blessing", "Give 100 coins to the garden",
                     MushroomPalette.GOLD, IconFactory.STAR, "GIVE"]);
        }
        return out;
    }
    function pick(i as Number, view as ListView) as Void {
        var e = E();
        if (i < ItemData.EQUIP_COUNT) {
            if (e.equip[i] == 1) { view.flash("Already owned"); return; }
            var err = e.buyEquip(i);
            if (err != null) { view.flash(err); return; }
            view.flash(ItemData.EQUIP_NAME[i] + " equipped");
        } else if (i < ItemData.EQUIP_COUNT + ItemData.DECOR_COUNT) {
            var id = i - ItemData.EQUIP_COUNT;
            if (e.decor[id] == 1) { view.flash("Already placed"); return; }
            var err2 = e.buyDecor(id);
            if (err2 != null) { view.flash(err2); return; }
            view.flash(ItemData.DECOR_NAME[id] + " placed in garden");
        } else {
            var err3 = e.bless();
            if (err3 != null) { view.flash(err3); return; }
            view.flash("The garden glows");
        }
        view.refresh();
    }
}

class BiomesScreen extends Screen {
    function initialize() { Screen.initialize(); }
    function title() as String { return "BIOMES"; }
    function subtitle() as String {
        var n = 0;
        for (var i = 0; i < BiomeData.COUNT; i++) {
            if (ExpeditionEngine.unlocked(E(), i)) { n += 1; }
        }
        return n.toString() + "/5 OPEN";
    }
    function accent() as Number { return MushroomPalette.AQUA; }
    function footer() as String { return "Tap again to set active"; }
    function action() as String { return "Tap again to set active"; }
    function actionAt(i as Number) as String {
        if (!ExpeditionEngine.unlocked(E(), i)) { return "Tap for trail hint"; }
        return action();
    }
    function biomeIcon(i as Number) as Number {
        if (i == 0) { return IconFactory.TREE; }
        if (i == 1) { return IconFactory.MUSH; }
        if (i == 2) { return IconFactory.WATER; }
        if (i == 3) { return IconFactory.SPORE; }
        return IconFactory.MOON;
    }
    function rows() as Array<Array> {
        var e = E();
        var out = [] as Array<Array>;
        for (var i = 0; i < BiomeData.COUNT; i++) {
            var open = ExpeditionEngine.unlocked(e, i);
            var sub = open
                ? CollectionService.biomeCount(e, i).toString() + "/12  " +
                  e.ep[i].toString() + " EP"
                : ExpeditionEngine.hintFor(e, i);
            out.add([BiomeData.short(i), sub, BiomeData.accent(i),
                     biomeIcon(i),
                     e.biome == i ? "ACTIVE" : (open ? "OPEN" : "LOCK")]);
        }
        return out;
    }
    function pick(i as Number, view as ListView) as Void {
        var e = E();
        if (!ExpeditionEngine.unlocked(e, i)) {
            view.flash(ExpeditionEngine.hintFor(e, i));
            return;
        }
        if (!e.setBiome(i)) {
            view.flash("Could not save. Try again.");
            return;
        }
        view.refresh();
        view.flash(BiomeData.name(i) + " active");
    }
}

class SettingsScreen extends Screen {
    function initialize() { Screen.initialize(); }
    function title() as String { return "SETTINGS"; }
    function subtitle() as String {
        return CollectionService.dexCount(E()).toString() + "/" +
               SpeciesData.COUNT.toString() + " FUNGI - " +
               E().streakDays.toString() + "D STREAK";
    }
    function accent() as Number { return MushroomPalette.CREAM; }
    function footer() as String { return "Saved on the watch"; }
    function action() as String { return "Tap again to toggle"; }
    function actionAt(i as Number) as String {
        if (i == 3) { return "Tap again to reset"; }
        if (i == 4) { return "Tap again to read"; }
        return "Tap again to toggle";
    }
    function rows() as Array<Array> {
        var e = E();
        return [
            ["Vibration", "Haptic feedback", MushroomPalette.AQUA,
             IconFactory.GEAR, e.haptics ? "ON" : "OFF"],
            ["Low animation", "Calmer garden", MushroomPalette.AQUA,
             IconFactory.EYE, e.lowAnim ? "ON" : "OFF"],
            ["Night mode", "Garden palette only", MushroomPalette.VIOLET,
             IconFactory.MOON, e.nightMode ? "ON" : "OFF"],
            ["Reset save", "Start a new forest", MushroomPalette.CORAL,
             IconFactory.CROSS, "RESET"],
            ["Disclaimer", "All mushrooms are fictional", MushroomPalette.MUTED,
             IconFactory.BOOK, "READ"]
        ] as Array<Array>;
    }
    function pick(i as Number, view as ListView) as Void {
        var e = E();
        if (i == 0) {
            e.haptics = !e.haptics;
            if (!e.save()) { view.flash("Could not save. Try again."); }
            view.refresh();
        }
        else if (i == 1) {
            e.lowAnim = !e.lowAnim;
            if (!e.save()) { view.flash("Could not save. Try again."); }
            view.refresh();
        }
        else if (i == 2) {
            e.nightMode = !e.nightMode;
            if (!e.save()) { view.flash("Could not save. Try again."); }
            view.refresh();
        }
        else if (i == 3) {
            e.ask("Erase all progress?", e.method(:doReset));
            Nav.toForest();
        } else {
            e.card("DISCLAIMER", "Fictional mushrooms",
                   [TextData.DISCLAIMER], 0, 0, MushroomPalette.AQUA);
            Nav.toForest();
        }
    }
}
