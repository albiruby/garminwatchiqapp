import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-06: haptic toggle and the two-step save reset.
class SettingsView extends ListView {
    function initialize() {
        ListView.initialize();
    }

    protected function itemCount() as Number {
        return 2;
    }

    protected function itemTitle(i as Number) as String {
        return Ui.str(i == 0 ? Rez.Strings.Haptic : Rez.Strings.ResetSave);
    }

    protected function itemNote(i as Number) as String {
        if (i == 0) {
            return Ui.str(Game.state().hapticEnabled ? Rez.Strings.On : Rez.Strings.Off);
        }
        return Ui.str(Rez.Strings.ResetHint);
    }

    protected function noteColor(i as Number) as Number {
        return i == 0 && Game.state().hapticEnabled ? Ui.GREEN : Ui.SOFT;
    }

    protected function drawHeader(dc as Dc) as Void {
        Ui.text(dc, dc.getWidth() / 2, Ui.s(dc, 70), Ui.medium(), Ui.str(Rez.Strings.Settings), Ui.GOLD);
    }

    protected function activate(i as Number) as Void {
        if (i == 0) {
            var state = Game.state();
            state.hapticEnabled = !state.hapticEnabled;
            Game.save();
            Ui.buzz(50, 60);
        } else {
            open(new ResetView());
        }
    }
}

//! Two questions; "No" is preselected and swaps sides so a double tap cannot erase.
class ResetView extends GameView {
    private var _stage as Number = 1;
    private var _buttons as ButtonRow;

    function initialize() {
        GameView.initialize();
        _buttons = new ButtonRow([Ui.str(Rez.Strings.No), Ui.str(Rez.Strings.Yes)]);
    }

    protected function frameMs() as Number {
        return 0;
    }

    function onPage(direction as Number) as Boolean {
        return _buttons.move();
    }

    function onSelectKey() as Boolean {
        return activate(_buttons.selected);
    }

    function onTapAt(x as Number, y as Number) as Boolean {
        var button = _buttons.hit(x, y);
        return button < 0 ? true : activate(button);
    }

    private function activate(button as Number) as Boolean {
        var yes = _stage == 1 ? 1 : 0;
        if (button != yes) {
            return close();
        }
        if (_stage == 1) {
            _stage = 2;
            _buttons = new ButtonRow([Ui.str(Rez.Strings.Yes), Ui.str(Rez.Strings.No)]);
            _buttons.selected = 1;
            WatchUi.requestUpdate();
            return true;
        }
        Game.reset();
        Ui.buzz(75, 150);
        return close();
    }

    function onUpdate(dc as Dc) as Void {
        var mid = dc.getWidth() / 2;
        Ui.clear(dc, 0x000000);
        Ui.text(dc, mid, Ui.s(dc, 90), Ui.medium(), Ui.str(Rez.Strings.ResetSave), Ui.RED);
        Ui.fit(dc, mid, Ui.s(dc, 170), Ui.medium(), Ui.str(_stage == 1 ? Rez.Strings.ResetAsk1 : Rez.Strings.ResetAsk2), Ui.WHITE, Ui.s(dc, 370));
        Ui.text(dc, mid, Ui.s(dc, 212), Ui.small(), _stage + "/2", Ui.DIM);
        _buttons.draw(dc, Ui.s(dc, 250));
    }
}
