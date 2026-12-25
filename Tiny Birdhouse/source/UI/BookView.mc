import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// SCR-03: BirdBook, one bird per page so only one sprite is ever loaded.
class BookView extends WatchUi.View {
    var _id = 0;
    var _art = null;

    function initialize() {
        View.initialize();
        _art = BirdArt.load(0);
    }

    function move(step) {
        _id = (_id + step + BirdCatalog.COUNT) % BirdCatalog.COUNT;
        _art = null;
        _art = BirdArt.load(_id);
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var found = StorageManager.hasBird(_id);
        var f = UiFonts.small();
        var just = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(0x000000, 0x000000);
        dc.clear();

        text(dc, 40, UiFonts.medium(), BirdCatalog.str(Rez.Strings.Book), 0xFFF4DC, just);
        text(dc, 68, f, StorageManager.bookCount() + "/" + BirdCatalog.COUNT, 0xFFD84A, just);

        dc.setColor(found ? 0x2A4458 : 0x20140C, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(Scene.CX, 146, 62);
        BirdArt.bird(dc, _art, Scene.CX, 194, 4, false, false, false, found ? null : 0x5A4636);

        text(dc, 230, UiFonts.medium(), found ? BirdCatalog.name(_id) : "???", 0xFFF4DC, just);
        var top = "#" + (_id + 1);
        if (BirdCatalog.isRare(_id)) { top += "  " + BirdCatalog.str(Rez.Strings.Rare); }
        text(dc, 258, f, top, BirdCatalog.isRare(_id) ? 0xFFB3CB : 0xB8A48C, just);

        var hint = BirdCatalog.periodName(BirdCatalog.periodOf(_id)) + " + " + BirdCatalog.seedName(BirdCatalog.SEED_OF[_id]);
        text(dc, 286, f, hint, 0x9AD6EE, just);
        if (BirdCatalog.isRare(_id)) {
            text(dc, 312, f, "+ " + BirdCatalog.decorName(BirdCatalog.DECOR_OF[_id]), 0x9AD6EE, just);
        }
        var foot = found
            ? BirdCatalog.str(Rez.Strings.Visits) + ": " + StorageManager.d["visitCounts"][_id]
            : BirdCatalog.str(Rez.Strings.Hint);
        text(dc, 342, f, foot, 0xFFD84A, just);
    }

    function text(dc, y, font, s, color, just) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(Scene.CX, y, font, s, just);
    }
}

class BookDelegate extends WatchUi.BehaviorDelegate {
    var _v;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _v = view;
    }

    function onNextPage() as Boolean {
        _v.move(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _v.move(-1);
        return true;
    }

    // START only. onSelect would also swallow screen taps before onTap sees them.
    function onKey(evt as WatchUi.KeyEvent) as Boolean {
        if (evt.getKey() != WatchUi.KEY_ENTER) { return false; }
        _v.move(1);
        return true;
    }

    // Upper half of the screen: previous bird, lower half: next bird.
    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        _v.move(evt.getCoordinates()[1] < Scene.CX ? -1 : 1);
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}

// Shown once, when all 40 birds are in the BirdBook.
class MasterView extends WatchUi.View {
    var _art;

    function initialize() {
        View.initialize();
        _art = [BirdArt.load(11), BirdArt.load(39)];
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var just = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(0x000000, 0x000000);
        dc.clear();
        dc.setPenWidth(12);
        dc.setColor(0xFFD84A, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(Scene.CX, Scene.CX, 186);
        dc.setPenWidth(1);
        BirdArt.bird(dc, _art[0], 140, 180, 4, false, false, false, null);
        BirdArt.bird(dc, _art[1], 250, 180, 4, false, false, true, null);
        dc.drawText(Scene.CX, 222, UiFonts.large(), BirdCatalog.str(Rez.Strings.Master1), just);
        dc.setColor(0xFFD84A, Graphics.COLOR_TRANSPARENT);
        dc.drawText(Scene.CX, 260, UiFonts.large(), BirdCatalog.str(Rez.Strings.Master2), just);
        dc.setColor(0xFFF4DC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(Scene.CX, 300, UiFonts.small(), BirdCatalog.str(Rez.Strings.Master3), just);
    }
}

class MasterDelegate extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
