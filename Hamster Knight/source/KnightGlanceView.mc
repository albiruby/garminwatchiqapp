import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! SCR-00: procedural mini hamster, ready chests and the current biome.
//! Reads the save but never writes it; the app credits the steps when it opens.
(:glance)
class KnightGlanceView extends WatchUi.GlanceView {
    // x, y, w, h, colour in mini pixels (13 x 12)
    private const BODY as Array<Number> = [
        3, 0, 7, 2, 0x8A94A3,
        2, 2, 9, 1, 0x4A5262,
        1, 3, 11, 7, 0xF7B267,
        1, 2, 2, 2, 0xD98841,
        10, 2, 2, 2, 0xD98841,
        5, 6, 6, 4, 0xF5DCAE,
        5, 4, 1, 2, 0x000000,
        9, 4, 1, 2, 0x000000,
        7, 6, 1, 1, 0x9B1D2E,
        4, 6, 1, 1, 0xFF8FAB,
        10, 6, 1, 1, 0xFF8FAB
    ];

    private var _timer as Timer.Timer?;
    private var _frame as Number = 0;
    private var _line as String = "";
    private var _biome as String = "";
    private var _ready as Boolean = false;

    function initialize() {
        GlanceView.initialize();
    }

    function onShow() as Void {
        var state = StorageManager.load();
        StepEconomy.sync(state);
        var chests = state.pendingChests;
        _ready = chests > 0;
        if (chests == 1) {
            _line = loadText(Rez.Strings.GlanceChest);
        } else if (chests > 1) {
            _line = Lang.format(loadText(Rez.Strings.GlanceChests), [chests]);
        } else {
            _line = Lang.format(loadText(Rez.Strings.GlanceSteps), [StepEconomy.stepsToNextChest(state)]);
        }
        var names = [Rez.Strings.Biome0, Rez.Strings.Biome1, Rez.Strings.Biome2, Rez.Strings.Biome3, Rez.Strings.Biome4] as Array<ResourceId>;
        _biome = loadText(names[state.activeBiomeId]);
        _timer = new Timer.Timer();
        (_timer as Timer.Timer).start(method(:onStep), 1500, true); // Garmin asks for less than 1 Hz
    }

    function onHide() as Void {
        if (_timer != null) {
            (_timer as Timer.Timer).stop();
            _timer = null;
        }
    }

    function onStep() as Void {
        _frame = 1 - _frame;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var px = h / 21;
        if (px < 2) {
            px = 2;
        }
        var top = (h - 12 * px) / 2 - _frame * px / 2;
        for (var i = 0; i < BODY.size(); i += 5) {
            dc.setColor(BODY[i + 4], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(BODY[i] * px, top + BODY[i + 1] * px, BODY[i + 2] * px, BODY[i + 3] * px);
        }
        dc.setColor(0xFF8FAB, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle((3 + _frame) * px, top + 10 * px, 2 * px, px);
        dc.fillRectangle((8 - _frame) * px, top + 10 * px, 2 * px, px);

        var x = 14 * px;
        var left = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        var font = dc.getTextWidthInPixels(_line, Graphics.FONT_GLANCE) > dc.getWidth() - x ? Graphics.FONT_XTINY : Graphics.FONT_GLANCE;
        dc.setColor(_ready ? 0xFFD23F : Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 32 / 100, font, _line, left);
        dc.setColor(0xC9D1D9, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 70 / 100, Graphics.FONT_GLANCE, _biome, left);
    }

    private function loadText(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }
}
