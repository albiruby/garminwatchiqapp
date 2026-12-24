import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-07: getar, tema kuali, info, dan hapus data dengan konfirmasi 2 langkah.
class SettingsView extends Screen {
    private const HAPTIC = 0;
    private const THEME = 1;
    private const INFO = 2;
    private const RESET = 3;
    private const ROWS = [Rez.Strings.Haptic, Rez.Strings.Theme, Rez.Strings.Info, Rez.Strings.ResetSave];

    private var _row as Number = 0;
    private var _reset as Number = 0; // 0 diam, 1 tanya, 2 yakin, 3 selesai

    function initialize() {
        Screen.initialize();
    }

    function draw(dc as Dc) as Void {
        Ui.backdrop(dc);
        Ui.fit(dc, Ui.px(60), Ui.MUTED, Names.get(Rez.Strings.Ac4), false);
        for (var o = -1; o <= 1; o++) {
            var i = Ui.wrap(_row + o, ROWS.size());
            Ui.row(dc, o, Names.get(ROWS[i] as ResourceId), value(i));
        }
    }

    private function value(i as Number) as String {
        var s = StorageManager.state();
        if (i == HAPTIC) {
            return Names.get(s.hapticEnabled ? Rez.Strings.On : Rez.Strings.Off);
        }
        if (i == THEME) {
            return Names.get(Names.THEMES[s.cauldronTheme] as ResourceId);
        }
        if (i == INFO) {
            return Names.get(Rez.Strings.InfoValue);
        }
        if (_reset == 0) {
            return s.totalDiscoveredCount + "/" + SlimeCodec.TOTAL;
        }
        return Names.get(_reset == 1 ? Rez.Strings.ResetAsk : _reset == 2 ? Rez.Strings.ResetSure : Rez.Strings.ResetDone);
    }

    function move(step as Number) as Void {
        _row = Ui.wrap(_row + step, ROWS.size());
        _reset = 0;
    }

    function select() as Void {
        var s = StorageManager.state();
        if (_row == HAPTIC) {
            s.hapticEnabled = !s.hapticEnabled;
            StorageManager.savePreferences(s);
            Haptics.play(60, 80);
        } else if (_row == THEME) {
            s.cauldronTheme = (s.cauldronTheme + 1) % Names.THEMES.size();
            StorageManager.savePreferences(s);
        } else if (_row == RESET) {
            if (_reset == 2) {
                StorageManager.reset();
            }
            _reset = (_reset + 1) % 4;
        }
    }

    function back() as Boolean {
        if (_reset == 1 || _reset == 2) {
            _reset = 0;
            return true;
        }
        return Screen.back();
    }

    function tap(x as Number, y as Number) as Void {
        if ((y - Ui.cx).abs() <= Ui.px(36)) {
            select();
        } else {
            move(y < Ui.cx ? -1 : 1);
        }
    }
}
