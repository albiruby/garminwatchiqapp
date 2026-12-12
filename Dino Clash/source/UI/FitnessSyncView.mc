import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class FitnessSyncView extends WatchUi.View {
    var summary as Dictionary;

    function initialize() {
        View.initialize();
        summary = FitnessSync.syncAll();
    }

    function doSync() as Void {
        summary = FitnessSync.syncAll();
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(UiLayout.COL_BG, UiLayout.COL_BG);
        dc.clear();

        var fSmall = UiLayout.fontSmall(w);
        var fTiny  = UiLayout.fontTiny(w);
        dc.setColor(UiLayout.COL_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 12) / 100, fSmall, "FITNESS SYNC", Graphics.TEXT_JUSTIFY_CENTER);

        var y0 = (h * 25) / 100;
        var y1 = (h * 68) / 100;
        var sr = UiLayout.safeRectX(w, h, y0, y1, 18);
        UiLayout.drawBox(dc, sr[0], y0, sr[1], y1 - y0, UiLayout.COL_AMBER);

        var padX = sr[0] + 10;
        var rowH = (y1 - y0 - 8) / 4;
        var lines = [
            "STEPS: " + summary[:todaySteps] + " (+" + summary[:stepCoins] + "C)",
            "CARDIO: +" + summary[:cardioCoins] + "C  T:" + SaveStore.getTokens(1),
            "STRNGTH: +" + summary[:strCoins] + "C  T:" + SaveStore.getTokens(2),
            "TOTAL: " + SaveStore.getCoins() + " COINS"
        ];
        for (var i = 0; i < 4; i++) {
            dc.setColor((i == 3) ? UiLayout.COL_GOLD : UiLayout.COL_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(padX, y0 + 4 + (i * rowH) + (rowH / 2), fTiny, lines[i] as String,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        var yBtn = (h * 74) / 100;
        var hBtn = (h * 11) / 100;
        var bsr = UiLayout.safeRectX(w, h, yBtn, yBtn + hBtn, 22);
        var bw = (bsr[1] * 68) / 100;
        var bx = (w - bw) / 2;
        dc.setColor(UiLayout.COL_AMBER, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx, yBtn, bw, hBtn);
        dc.setColor(UiLayout.COL_BG, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, yBtn + (hBtn / 2), fTiny, "SYNC NOW", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

class FitnessSyncDelegate extends WatchUi.BehaviorDelegate {
    var view as FitnessSyncView;
    function initialize(v as FitnessSyncView) { BehaviorDelegate.initialize(); view = v; }
    function onSelect() as Boolean { view.doSync(); return true; }
    function onTap(evt as WatchUi.ClickEvent) as Boolean { view.doSync(); return true; }
}
