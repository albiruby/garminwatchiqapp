import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Shared look: fonts, colours, text, buttons and haptics.
module Ui {
    const GOLD = 0xFFD23F;
    const WHITE = 0xFFF6E6;
    const SOFT = 0xC9D1D9;
    const DIM = 0x8A94A3;
    const PANEL = 0x2A2238;
    const GREEN = 0x6CC24A;
    const RED = 0xE5383B;
    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

    var _small as FontResource?;
    var _medium as FontResource?;
    var _large as FontResource?;

    function small() as FontResource {
        if (_small == null) {
            _small = WatchUi.loadResource(Rez.Fonts.PixelS) as FontResource;
        }
        return _small as FontResource;
    }

    function medium() as FontResource {
        if (_medium == null) {
            _medium = WatchUi.loadResource(Rez.Fonts.PixelM) as FontResource;
        }
        return _medium as FontResource;
    }

    function large() as FontResource {
        if (_large == null) {
            _large = WatchUi.loadResource(Rez.Fonts.PixelL) as FontResource;
        }
        return _large as FontResource;
    }

    function str(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function fmt(id as ResourceId, args as Array) as String {
        return Lang.format(str(id), args);
    }

    //! Layout is designed on 390 px and scaled to the actual round screen.
    function s(dc as Dc, value as Number) as Number {
        return value * dc.getWidth() / 390;
    }

    function clear(dc as Dc, color as Number) as Void {
        dc.setColor(color, color);
        dc.clear();
        dc.setAntiAlias(false);
    }

    function text(dc as Dc, x as Number, y as Number, font as FontResource, value as String, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, value, CENTER);
    }

    //! Draws with the given font, or the small one when the text is wider than maxW.
    function fit(dc as Dc, x as Number, y as Number, font as FontResource, value as String, color as Number, maxW as Number) as Void {
        text(dc, x, y, dc.getTextWidthInPixels(value, font) > maxW ? small() : font, value, color);
    }

    function pill(dc as Dc, x as Number, y as Number, w as Number, h as Number, label as String, selected as Boolean, accent as Number) as Void {
        dc.setColor(selected ? accent : PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x, y, w, h, h / 3);
        if (!selected) {
            dc.setColor(DIM, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(2);
            dc.drawRoundedRectangle(x, y, w, h, h / 3);
        }
        fit(dc, x + w / 2, y + h / 2, medium(), label, selected ? 0x14101A : WHITE, w - h / 2);
    }

    function bar(dc as Dc, x as Number, y as Number, w as Number, h as Number, value as Number, max as Number, color as Number) as Void {
        dc.setColor(PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, w, h);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, value >= max ? w : (w.toFloat() * value / max).toNumber(), h);
        dc.setColor(DIM, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRectangle(x, y, w, h);
    }

    function tierColor(gearId as Number) as Number {
        return ([0xC9D1D9, 0x5AD1E6, 0xE58BFF] as Array<Number>)[GameData.gearTier(gearId)];
    }

    function tierName(gearId as Number) as String {
        return str(([Rez.Strings.TierCommon, Rez.Strings.TierRare, Rez.Strings.TierEpic] as Array<ResourceId>)[GameData.gearTier(gearId)]);
    }

    function slotName(slot as Number) as String {
        return str(([Rez.Strings.Weapon, Rez.Strings.Shield, Rez.Strings.Helm] as Array<ResourceId>)[slot]);
    }

    //! Short tap for choices, longer buzz for rewards and hits.
    function buzz(strength as Number, ms as Number) as Void {
        if (Game.state().hapticEnabled && Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(strength, ms)] as Array<Attention.VibeProfile>);
        }
    }
}

//! One or two side-by-side buttons: Up/Down moves, Select or a tap activates.
class ButtonRow {
    var selected as Number = 0;
    private var _labels as Array<String>;
    private var _box as Array<Number> = [0, 0, 0, 0]; // x, y, w (each), h

    function initialize(labels as Array<String>) {
        _labels = labels;
    }

    function move() as Boolean {
        selected = (selected + 1) % _labels.size();
        WatchUi.requestUpdate();
        return true;
    }

    //! Button under the point, or -1.
    function hit(x as Number, y as Number) as Number {
        if (y < _box[1] - 12 || y > _box[1] + _box[3] + 24) {
            return -1;
        }
        for (var i = 0; i < _labels.size(); i++) {
            var left = _box[0] + i * (_box[2] + 8);
            if (x >= left && x < left + _box[2]) {
                return i;
            }
        }
        return -1;
    }

    function draw(dc as Dc, y as Number) as Void {
        var n = _labels.size();
        var w = n == 1 ? Ui.s(dc, 200) : Ui.s(dc, 128);
        var h = Ui.s(dc, 46);
        var x = (dc.getWidth() - n * w - (n - 1) * 8) / 2;
        _box = [x, y, w, h];
        for (var i = 0; i < n; i++) {
            Ui.pill(dc, x + i * (w + 8), y, w, h, _labels[i], i == selected, Ui.GOLD);
        }
    }
}
