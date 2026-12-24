import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

//! SCR-01: kuali utama, Buddy Slime, saldo, dan pintu ke layar lain.
class CauldronView extends AnimatedScreen {
    private const BUTTON_Y = 288;
    private const GAIN_TICKS = 12; // satu halaman ringkasan klaim tampil 2,4 detik

    private var _action as Number = 0;
    private var _labels as Array<String>;
    private var _gain as Array<String>;
    private var _gainFrom as Number = 0;

    function initialize() {
        AnimatedScreen.initialize();
        _labels = [] as Array<String>;
        for (var i = 0; i < Names.ACTIONS.size(); i++) {
            _labels.add(Names.get(Names.ACTIONS[i] as ResourceId));
        }
        _gain = [] as Array<String>;
    }

    function onShow() as Void {
        claimSteps();
        AnimatedScreen.onShow();
    }

    //! UC-001: langkah sejak terakhir dibuka langsung menjadi bahan dan koin.
    private function claimSteps() as Void {
        var s = StorageManager.state();
        var before = s.lastRecordedSteps;
        var date = s.lastStepDate;
        var yesterday = Time.today().subtract(new Time.Duration(43200)) as Moment;
        var got = StepEconomy.claim(s, ActivityMonitor.getInfo().steps, ForageDrop.dateText(Time.now()),
            ForageDrop.dateText(yesterday), System.getClockTime().hour);
        if (before == s.lastRecordedSteps && date.equals(s.lastStepDate)) {
            return;
        }
        StorageManager.saveInventory(s);
        StorageManager.saveEconomy(s);
        StorageManager.saveSteps(s);

        _gain = [] as Array<String>;
        _gainFrom = _frame;
        if (got[0] > 0) {
            _gain.add(Names.fill(Rez.Strings.GainItems, got[0] * 3));
        }
        if (got[1] > 0) {
            _gain.add(Names.fill(Rez.Strings.GainCoins, got[1]));
        }
        if (got[2] > 0) {
            _gain.add(Names.get(Rez.Strings.GainCharm));
        }
    }

    function tick() as Void {
        (Ui.painter as CauldronPainter).stepBubbles(4);
    }

    function draw(dc as Dc) as Void {
        var s = StorageManager.state();
        var buddy = s.buddySlimeId;
        var element = buddy >= 0 ? SlimeCodec.elementOf(buddy) : 2; // tanpa Buddy: ramuan hijau
        var tone = SlimeRenderer.color(element, 1);
        var painter = Ui.painter as CauldronPainter;
        painter.drawRim(dc, s.cauldronTheme, CauldronPainter.dim(tone, 26));
        painter.drawRipples(dc, CauldronPainter.dim(tone, 42), _frame);
        painter.drawBubbles(dc, CauldronPainter.dim(tone, 70), SlimeRenderer.color(element, 3));

        if (buddy >= 0) {
            var k = Ui.scale(128);
            var size = SlimeRenderer.SIZE * k;
            var top = Ui.px(244) - size;
            Ui.panel(dc, Ui.cx, Ui.px(243), 22 * k, 3 * k, CauldronPainter.dim(tone, 14));
            SlimeRenderer.draw(dc, buddy, s.ownsShiny(buddy), _frame % SlimeRenderer.STEPS, Ui.cx - size / 2, top, k);
        } else {
            Ui.fit(dc, Ui.cx, Ui.WHITE, Names.get(s.totalDiscoveredCount == 0 ? Rez.Strings.FirstBrew : Rez.Strings.PickBuddy), false);
        }

        drawHud(dc, s);
        Ui.button(dc, Ui.px(BUTTON_Y), _labels[_action], Ui.PANEL_ON, true);
        for (var i = 0; i < _labels.size(); i++) {
            dc.setColor(i == _action ? Ui.WHITE : CauldronPainter.dim(tone, 60), Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(Ui.cx + Ui.px((i - 2) * 14 - 3), Ui.px(322), Ui.px(6), Ui.px(6));
        }
    }

    private function drawHud(dc as Dc, s as GameState) as Void {
        var from = (_frame - _gainFrom) / GAIN_TICKS * 2;
        if (from + 1 < _gain.size()) {
            Ui.fit(dc, Ui.px(64), Ui.GREEN, _gain[from], false);
            Ui.fit(dc, Ui.px(94), Ui.GOLD, _gain[from + 1], false);
            return;
        }
        Ui.fit(dc, Ui.px(64), Ui.WHITE, s.totalDiscoveredCount + "/" + SlimeCodec.TOTAL, false);
        if (from < _gain.size()) {
            Ui.fit(dc, Ui.px(94), Ui.GOLD, _gain[from], false);
            return;
        }
        Ui.tally(dc, Ui.cx - Ui.px(56), Ui.px(94), 0, s.jellyCoins);
        Ui.tally(dc, Ui.cx + Ui.px(56), Ui.px(94), 1, s.ingredientCount());
    }

    function move(step as Number) as Void {
        _action = Ui.wrap(_action + step, _labels.size());
    }

    function select() as Void {
        if (_action == 0) {
            Nav.open(new MixerView(null));
        } else if (_action == 1) {
            Nav.open(new SlimeDexView());
        } else if (_action == 2) {
            Nav.open(new ShopView(-1, 0));
        } else if (_action == 3) {
            Nav.open(new ShowcaseView());
        } else {
            Nav.open(new SettingsView());
        }
    }

    function tap(x as Number, y as Number) as Void {
        var hit = Ui.hit(x, y, Ui.px(BUTTON_Y));
        if (hit == null) {
            return;
        }
        if (hit == 0) {
            select();
        } else {
            move(hit);
        }
    }

    function back() as Boolean {
        return false;
    }
}
