import Toybox.Application;
import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// Everything that is drawn: scenery, dogs, text and small shapes.
module Art {
    const INK = 0x16122A;
    const PANEL = 0x2A2448;
    const CREAM = 0xFFF4DC;
    const SOFT = 0xB4ACD0;
    const AMBER = 0xFFC84C;
    const LEAF = 0x6CD08C;
    const ROSE = 0xF07080;
    const WALK = [4, 5, 6, 5];
    const RUN = [16, 17, 18, 19];
    const MAX_SHEETS = 10;

    var w as Number = 390;
    var h as Number = 390;
    var z as Number = 4; // screen pixels per art pixel
    var small;
    var medium;
    var large;
    var _text as Dictionary = {};
    var _icons as Dictionary = {};
    var _ids as Array<Number> = [] as Array<Number>;
    var _sheets as Array = [];
    var party as Boolean = false; // rainbow sky
    var _beat as Number = 0;
    var _world as Number = -1;
    var _far;
    var _near;

    function begin(dc as Dc) as Void {
        if (small == null) {
            w = dc.getWidth();
            h = dc.getHeight();
            z = (w + 40) / 98;
            small = WatchUi.loadResource(Rez.Fonts.BarkS);
            medium = WatchUi.loadResource(Rez.Fonts.BarkM);
            large = WatchUi.loadResource(Rez.Fonts.BarkL);
        }
        dc.setAntiAlias(true);
        dc.setColor(CREAM, INK);
        dc.clear();
    }

    function rnd(n as Number) as Number {
        return (Math.rand() & 0x3FFFFFFF) % n;
    }

    function s(id as ResourceId) as String {
        var v = _text[id];
        if (v == null) {
            v = WatchUi.loadResource(id) as String;
            _text[id] = v;
        }
        return v as String;
    }

    function regionName(r as Number) as String {
        return s([Rez.Strings.Reg0, Rez.Strings.Reg1, Rez.Strings.Reg2, Rez.Strings.Reg3, Rez.Strings.Reg4, Rez.Strings.Reg5, Rez.Strings.Reg6,
            Rez.Strings.Reg7, Rez.Strings.Reg8, Rez.Strings.Reg9, Rez.Strings.Reg10, Rez.Strings.Reg11, Rez.Strings.Reg12, Rez.Strings.Reg13][r]);
    }

    function typeName(k as Number) as String {
        return s([Rez.Strings.Type0, Rez.Strings.Type1, Rez.Strings.Type2, Rez.Strings.Type3, Rez.Strings.Type4,
            Rez.Strings.Type5, Rez.Strings.Type6, Rez.Strings.Type7, Rez.Strings.Type8, Rez.Strings.Type9][k]);
    }

    function rankName(k as Number) as String {
        return s([Rez.Strings.Rank0, Rez.Strings.Rank1, Rez.Strings.Rank2, Rez.Strings.Rank3,
            Rez.Strings.Rank4, Rez.Strings.Rank5, Rez.Strings.Rank6, Rez.Strings.Rank7][k]);
    }

    function buzz() as Void {
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(50, 60)]);
        }
    }

    function blit(dc as Dc, bmp, x as Number, y as Number, bw as Number, scale as Number, flip as Boolean, tint) as Void {
        var m = new Graphics.AffineTransform();
        if (flip) {
            m.translate((bw * scale).toFloat(), 0.0);
            m.scale(-scale.toFloat(), scale.toFloat());
        } else {
            m.scale(scale.toFloat(), scale.toFloat());
        }
        var o = {:transform => m, :filterMode => Graphics.FILTER_MODE_POINT};
        if (tint != null) {
            o[:tintColor] = tint;
        }
        dc.drawBitmap2(x, y, bmp, o);
    }

    function sheet(id as Number) {
        var i = _ids.indexOf(id);
        if (i < 0) {
            if (_ids.size() >= MAX_SHEETS) {
                _ids = _ids.slice(1, null);
                _sheets = _sheets.slice(1, null);
            }
            _ids.add(id);
            _sheets.add(WatchUi.loadResource(Data.sheet(id)));
            i = _ids.size() - 1;
        }
        return _sheets[i];
    }

    // Dogs face right; foot is the ground line. The whole sheet is drawn and clipped to one cell.
    function dog(dc as Dc, id as Number, frame as Number, cx as Number, foot as Number, scale as Number, flip as Boolean, tint) as Void {
        var x = cx - 14 * scale;
        var y = foot - 24 * scale;
        var col = flip ? 3 - frame % 4 : frame % 4;
        dc.setClip(x, y, 28 * scale, 24 * scale);
        blit(dc, sheet(id), x - col * 28 * scale, y - frame / 4 * 24 * scale, 112, scale, flip, tint);
        dc.clearClip();
    }

    // Little stars around a star dog, taking turns to shine
    function sparkle(dc as Dc, cx as Number, foot as Number, t as Number) as Void {
        for (var i = 0; i < 4; i++) {
            var on = (t / 2 + i * 3) % 8;
            if (on < 5) {
                var x = cx + [-12, 11, -4, 5][i] * z;
                var y = foot - [17, 20, 25, 8][i] * z;
                var r = [1, 2, 3, 2, 1][on] * z;
                dc.setColor(on == 2 ? CREAM : AMBER, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x - z / 2, y - r, z, 2 * r);
                dc.fillRectangle(x - r, y - z / 2, 2 * r, z);
            }
        }
    }

    function hurdle(dc as Dc, x as Number, foot as Number, down as Boolean) as Void {
        // far post, near post, then the striped bar between them
        block(dc, x + 2 * z, foot - 9 * z, 2 * z, 9 * z, CREAM);
        block(dc, x - 4 * z, foot - 8 * z, 2 * z, 10 * z, CREAM);
        var top = down ? foot - z : foot - 7 * z;
        block(dc, x - 5 * z, top, 10 * z, 2 * z, ROSE);
        dc.setColor(CREAM, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - 3 * z, top, 2 * z, 2 * z);
        dc.fillRectangle(x + z, top, 2 * z, 2 * z);
    }

    // A filled box with the same dark edge as the dogs
    function block(dc as Dc, x as Number, y as Number, bw as Number, bh as Number, color as Number) as Void {
        dc.setColor(INK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - z, y - z, bw + 2 * z, bh + 2 * z);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, bw, bh);
    }

    function hour() as Number {
        return System.getClockTime().hour;
    }

    function isNight() as Boolean {
        return hour() < 5 || hour() >= 19;
    }

    // Sky, skyline and path down to y. Returns the line that paws stand on.
    function scenery(dc as Dc, r as Number, scroll as Number, y as Number) as Number {
        if (r != _world) {
            _far = null;
            _near = null;
            _far = WatchUi.loadResource(Data.far(r));
            _near = WatchUi.loadResource(Data.near(r));
            _world = r;
        }
        var hr = hour();
        var sky = [0x7CC4F0, 0xA4DCF8, 0xD0F0FC];
        var tint = null;
        if (isNight()) {
            sky = [0x141438, 0x242458, 0x3C3C7C];
            tint = 0x7078B8;
        } else if (hr < 7 || hr >= 17) {
            sky = [0x8078C0, 0xE094A8, 0xFCC890];
            tint = 0xFFD4BC;
        }
        var top = y - 46 * z;
        var ground = top + 28 * z;
        if (party) {
            var rainbow = [0xF07080, 0xFF9C54, 0xFFC84C, 0x6CD08C, 0x5CB4F0, 0xB07CE8];
            _beat++;
            sky = [rainbow[_beat / 2 % 6], rainbow[(_beat / 2 + 1) % 6], rainbow[(_beat / 2 + 2) % 6]];
            tint = null;
        }
        for (var i = 0; i < 3; i++) {
            dc.setColor(sky[i], sky[i]);
            dc.fillRectangle(0, ground * i / 3, w, ground / 3 + 2);
        }
        if (isNight() && !party) {
            dc.setColor(CREAM, Graphics.COLOR_TRANSPARENT);
            for (var i = 0; i < 14; i++) {
                dc.fillRectangle((i * 97 + 31) % w, (i * 53 + 17) % (ground - 12 * z), z / 2, z / 2);
            }
        }
        strip(dc, _far, 128, scroll / 3, ground - 34 * z, tint);
        strip(dc, _near, 160, scroll, top, tint);
        return top + 41 * z;
    }

    function strip(dc as Dc, bmp, bw as Number, scroll as Number, y as Number, tint) as Void {
        var x = -(scroll % bw) * z;
        while (x < w) {
            blit(dc, bmp, x, y, bw, z, false, tint);
            x += bw * z;
        }
    }

    function text(dc as Dc, x as Number, y as Number, font, color as Number, str as String) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, str, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Text on top of scenery gets a dark edge so it reads on any sky.
    function label(dc as Dc, y as Number, font, str as String) as Void {
        for (var i = 0; i < 4; i++) {
            text(dc, w / 2 + [-2, 2, 0, 0][i], y + [0, 0, -2, 2][i], font, INK, str);
        }
        text(dc, w / 2, y, font, CREAM, str);
    }

    // Splits at the space nearest the middle when the text is wider than room.
    function wrap(dc as Dc, str as String, font, room as Number) as Array<String> {
        if (dc.getTextWidthInPixels(str, font) <= room) {
            return [str] as Array<String>;
        }
        var best = -1;
        var c = str.toCharArray();
        for (var i = 0; i < c.size(); i++) {
            if (c[i] == ' ' && (best < 0 || (i - c.size() / 2).abs() < (best - c.size() / 2).abs())) {
                best = i;
            }
        }
        if (best < 0) {
            return [str] as Array<String>;
        }
        return [str.substring(0, best), str.substring(best + 1, str.length())] as Array<String>;
    }

    function pill(dc as Dc, cy as Number, str as String, color as Number) as Void {
        var pw = dc.getTextWidthInPixels(str, small) + h / 9;
        var ph = h / 10;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle((w - pw) / 2, cy - ph / 2, pw, ph, ph / 2);
        text(dc, w / 2, cy - dc.getFontHeight(small) / 2, small, INK, str);
    }

    function bar(dc as Dc, y as Number, bw as Number, part as Float, color as Number) as Void {
        var bh = h / 40;
        dc.setColor(PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle((w - bw) / 2, y, bw, bh, bh / 2);
        if (part > 0) {
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle((w - bw) / 2, y, Save.max(bh, (bw * part).toNumber()), bh, bh / 2);
        }
    }

    function hearts(dc as Dc, cy as Number, n as Number, of as Number, r as Number) as Void {
        var x = w / 2 - (of - 1) * r * 3 / 2;
        for (var i = 0; i < of; i++) {
            heart(dc, x + i * r * 3, cy, r + 2, INK);
            heart(dc, x + i * r * 3, cy, r, i < n ? ROSE : SOFT);
        }
    }

    function heart(dc as Dc, x as Number, y as Number, r as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x - r / 2, y - r / 3, r * 5 / 9 + 1);
        dc.fillCircle(x + r / 2, y - r / 3, r * 5 / 9 + 1);
        dc.fillPolygon([[x - r, y], [x + r, y], [x, y + r]]);
    }

    function icon(dc as Dc, id as ResourceId, cx as Number, cy as Number) as Void {
        var b = _icons[id];
        if (b == null) {
            b = WatchUi.loadResource(id);
            _icons[id] = b;
        }
        dc.drawBitmap(cx - 22, cy - 20, b);
    }
}
