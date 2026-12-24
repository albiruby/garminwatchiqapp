import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

// SCR-00: mini track with the four racers, place and gap. Uses only drawing
// calls and the system font. It never writes to the save.
(:glance)
class GpGlance extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var state = StorageManager.load();
        var reading = FuelEconomy.read();
        var target = state.weeklyTargetMinutes;
        var elapsed = WeekClock.elapsedMinutes(Time.now());
        var player = state.lastClaimedMinutes;
        var racing = WeekClock.mondayOfKey(state.currentWeekKey);
        var monday = WeekClock.mondayOf(reading.today);
        var title = WatchUi.loadResource(Rez.Strings.GlanceTitle) as String;
        var text;

        if (racing == null) {
            player = 0;
            text = WatchUi.loadResource(Rez.Strings.GlanceStart) as String;
        } else if (racing < monday) {
            player = 0;
            target = state.nextTargetMinutes;
            text = WatchUi.loadResource(Rez.Strings.GlanceReward) as String;
        } else {
            var rank = RaceStandingsEngine.playerRank(player, target, elapsed);
            var fresh = FuelEconomy.currentMinutes(state, reading) - player;
            title = "P" + rank;
            if (fresh > 0) {
                text = Lang.format(WatchUi.loadResource(Rez.Strings.BoostReady) as String, [fresh]);
            } else if (rank == 1) {
                text = WatchUi.loadResource(Rez.Strings.Leading) as String;
            } else {
                var gap = RaceStandingsEngine.minutesToNextRank(player, target, elapsed);
                text = Lang.format(WatchUi.loadResource(Rez.Strings.Gap) as String, [gap, rank - 1]);
            }
        }

        var h = dc.getHeight();
        var radius = h / 4;
        var cx = radius + 6;
        var cy = h / 2;
        dc.setColor(0x555555, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(5);
        dc.drawCircle(cx, cy, radius);
        dc.setPenWidth(1);

        var order = RaceStandingsEngine.raceOrder(player, target, elapsed);
        var degrees = RaceStandingsEngine.carDegrees(order, target);
        var place = RaceStandingsEngine.playerRank(player, target, elapsed) - 1;
        for (var i = 3; i >= 0; i--) {
            dc.setColor(i == place ? 0x4FBF45 : 0xF58A1F, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(TrackLut.x(degrees[i], radius, cx), TrackLut.y(degrees[i], radius, cy), i == place ? 6 : 4);
        }

        var left = cx + radius + 8;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, cy, Graphics.FONT_XTINY, title + "\n" + text, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
