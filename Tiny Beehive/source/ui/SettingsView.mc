import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-06: haptic, hive theme, and a save reset that asks twice.
class SettingsView extends PagerView {
    //! 0 = list, 1 and 2 = the two confirmations.
    private var _resetStage as Number = 0;
    private var _resetDone as Boolean = false;

    function initialize(game as Game) {
        PagerView.initialize(game);
    }

    function count() as Number {
        return 3;
    }

    function move(step as Number) as Void {
        if (_resetStage == 0) {
            _resetDone = false;
            PagerView.move(step);
        }
    }

    function back() as Boolean {
        if (_resetStage == 0) {
            return false;
        }
        _resetStage = 0;
        WatchUi.requestUpdate();
        return true;
    }

    function activate() as Void {
        var s = _game.state;
        if (index == 0) {
            s.hapticEnabled = !s.hapticEnabled;
            Haptics.enabled = s.hapticEnabled;
            _game.commit();
            Haptics.tick();
        } else if (index == 1) {
            s.hiveTheme = (s.hiveTheme + 1) % GameState.THEME_COUNT;
            _game.commit();
            Haptics.tick();
        } else if (_resetStage < 2) {
            _resetStage++;
            _resetDone = false;
            Haptics.deny();
        } else {
            _game.reset();
            _resetStage = 0;
            _resetDone = true;
            Haptics.sweet();
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var s = _game.state;
        var x = Ui.px(195);
        if (_resetStage > 0) {
            Ui.hexagon(dc, x, Ui.px(110), Ui.px(52), Ui.WARN);
            Ui.hexagon(dc, x, Ui.px(110), Ui.px(45), Ui.EMPTY);
            Ui.large(dc, x, Ui.px(110), _resetStage + "/2", Ui.WARN);
            Ui.large(dc, x, Ui.px(200), Ui.str(_resetStage == 1 ? Rez.Strings.Reset1 : Rez.Strings.Reset2), Ui.TEXT);
            Ui.small(dc, x, Ui.px(234), Ui.str(Rez.Strings.ResetWarn), Ui.DIM);
            Ui.small(dc, x, Ui.px(276), Ui.str(Rez.Strings.YesSelect), Ui.WARN);
            Ui.small(dc, x, Ui.px(306), Ui.str(Rez.Strings.NoBack), Ui.GOLD);
            return;
        }
        Ui.small(dc, x, Ui.px(36), Ui.str(Rez.Strings.Settings), Ui.DIM);
        Ui.hexagon(dc, x, Ui.px(134), Ui.px(76), Ui.WALL[s.hiveTheme]);
        Ui.hexagon(dc, x, Ui.px(134), Ui.px(69), Ui.EMPTY);
        if (index == 0) {
            var on = s.hapticEnabled;
            Ui.ink(dc, on ? Ui.GOLD : 0x5E3A10);
            dc.fillRoundedRectangle(x - Ui.px(38), Ui.px(114), Ui.px(76), Ui.px(40), Ui.px(20));
            Ui.ink(dc, on ? 0xFFFFFF : Ui.DIM);
            dc.fillCircle(x + (on ? Ui.px(18) : -Ui.px(18)), Ui.px(134), Ui.px(15));
            Ui.large(dc, x, Ui.px(236), Ui.str(Rez.Strings.Haptic), Ui.TEXT);
            Ui.small(dc, x, Ui.px(270), Ui.str(on ? Rez.Strings.On : Rez.Strings.Off), Ui.GOLD);
        } else if (index == 1) {
            for (var i = 0; i < GameState.THEME_COUNT; i++) {
                var hx = x + Ui.px((i - 1) * 36);
                if (i == s.hiveTheme) {
                    Ui.hexagon(dc, hx, Ui.px(134), Ui.px(21), 0xFFFFFF);
                }
                Ui.hexagon(dc, hx, Ui.px(134), Ui.px(17), Ui.WALL[i]);
            }
            var names = [Rez.Strings.Theme0, Rez.Strings.Theme1, Rez.Strings.Theme2] as Array<ResourceId>;
            Ui.large(dc, x, Ui.px(236), Ui.str(Rez.Strings.Theme), Ui.TEXT);
            Ui.small(dc, x, Ui.px(270), Ui.str(names[s.hiveTheme]), Ui.GOLD);
        } else {
            Ui.ink(dc, Ui.WARN);
            dc.fillRectangle(x - Ui.px(26), Ui.px(112), Ui.px(52), Ui.px(8));
            dc.fillRectangle(x - Ui.px(9), Ui.px(103), Ui.px(18), Ui.px(9));
            dc.fillRoundedRectangle(x - Ui.px(21), Ui.px(124), Ui.px(42), Ui.px(46), Ui.px(6));
            Ui.large(dc, x, Ui.px(236), Ui.str(Rez.Strings.Reset), Ui.TEXT);
            Ui.small(dc, x, Ui.px(270), Ui.str(_resetDone ? Rez.Strings.ResetDone : Rez.Strings.ResetHint), _resetDone ? Ui.GOLD : Ui.DIM);
        }
        Ui.dots(dc, Ui.px(336), count(), index);
    }
}
