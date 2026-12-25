import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-03 Peak Map: all 12 peaks with their state.
class PeakMenu extends PixelMenu {
    function initialize() {
        var state = getApp().state();
        PixelMenu.initialize(Ui.str(Rez.Strings.MenuPeaks) + " " + Menus.flagCount(state) + "/" + PeakCatalog.COUNT, false);
        for (var id = 0; id < PeakCatalog.COUNT; id++) {
            addItem(new PeakRow(id));
        }
        var open = SummitLogic.openPeak(state);
        setFocus(open >= 0 ? open : 0);
    }
}

class PeakRow extends PixelRow {
    private var _peakId as Number;

    function initialize(peakId as Number) {
        PixelRow.initialize(peakId, Names.peak(peakId));
        _peakId = peakId;
    }

    function update(state as ClimbState) as Void {
        var status = Rez.Strings.PeakLocked;
        _subColor = Ui.SOFT;
        _flagPeak = -1;
        if (SummitLogic.isSummited(state, _peakId)) {
            status = Rez.Strings.PeakDone;
            _flagPeak = _peakId;
            _sprite = null;
        } else if (SummitLogic.isUnlocked(state, _peakId)) {
            status = _peakId == state.activePeakId ? Rez.Strings.PeakActive : Rez.Strings.PeakReady;
            _subColor = Ui.GOLD;
            _sprite = Sprite.icon(Rez.JsonData.IconPeaks);
            _spriteSize = 4;
        } else if (_sprite == null) {
            _sprite = Sprite.icon(Rez.JsonData.IconLock);
            _spriteSize = 4;
        }
        _sub = PeakCatalog.targetMeters(_peakId) + " m, " + Ui.str(status);
    }
}

class PeakMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var app = getApp();
        var state = app.state();
        var peakId = item.getId() as Number;
        if (SummitLogic.selectPeak(state, peakId)) {
            app.save();
            Ui.buzz(state, 100);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        } else if (peakId == state.activePeakId) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        } else {
            Ui.toast(SummitLogic.isSummited(state, peakId) ? Rez.Strings.PeakDone : Rez.Strings.PeakLocked);
        }
    }
}
