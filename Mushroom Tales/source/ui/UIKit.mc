import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

// Night Forest UI language: dark surfaces, cream type, coral action, gold value,
// aqua progress, violet rare. Hard pixel edges, no gradients, no glass.
module UIKit {
    const LEFT = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    const RIGHT = Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER;
    const CARD_W = 246;

    var _fonts as Array<WatchUi.Resource>? = null;

    function font(i as Number) as WatchUi.Resource {
        if (_fonts == null) {
            _fonts = [WatchUi.loadResource(Rez.Fonts.PixS),
                      WatchUi.loadResource(Rez.Fonts.PixM),
                      WatchUi.loadResource(Rez.Fonts.PixL)] as Array<WatchUi.Resource>;
        }
        return _fonts[i];
    }

    function rect(dc, c as Number, x as Number, y as Number,
                  w as Number, h as Number) as Void {
        dc.setColor(c, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, w, h);
    }

    function background(dc) as Void {
        MushroomPalette.bg(dc);
    }

    // Hard-edged pixel rectangle with a small stair-stepped chamfer. The radius
    // is capped so every panel keeps the same pixel language.
    function shape(dc, x as Number, y as Number, w as Number,
                   h as Number, c as Number, r as Number) as Void {
        if (w <= 0 || h <= 0) { return; }
        var rr = r;
        if (rr < 0) { rr = 0; }
        if (rr > 3) { rr = 3; }
        if (rr == 0) { rect(dc, c, x, y, w, h); return; }
        rect(dc, c, x + rr, y, w - 2 * rr, h);
        rect(dc, c, x, y + rr, w, h - 2 * rr);
        for (var i = 1; i <= rr; i++) {
            var inset = rr - i;
            rect(dc, c, x + inset, y + i - 1, w - 2 * inset, 1);
            rect(dc, c, x + inset, y + h - i, w - 2 * inset, 1);
        }
    }

    // Border-only pixel frame. No drawRoundedRectangle, no anti-aliased edges.
    function frame(dc, x as Number, y as Number, w as Number,
                   h as Number, c as Number, width as Number, r as Number) as Void {
        if (w <= 0 || h <= 0 || width <= 0) { return; }
        var rr = r;
        if (rr < 0) { rr = 0; }
        if (rr > 3) { rr = 3; }
        for (var i = 0; i < width; i++) {
            var inset = rr - i;
            if (inset < 0) { inset = 0; }
            rect(dc, c, x + inset, y + i, w - 2 * inset, 1);
            rect(dc, c, x + inset, y + h - 1 - i, w - 2 * inset, 1);
        }
        for (var j = 0; j < width; j++) {
            var inset2 = rr - j;
            if (inset2 < 0) { inset2 = 0; }
            rect(dc, c, x + j, y + inset2, 1, h - 2 * inset2);
            rect(dc, c, x + w - 1 - j, y + inset2, 1, h - 2 * inset2);
        }
    }

    // Stepped pixel ellipse. a/b are radii, matching Dc.fillEllipse semantics.
    function pixelEllipse(dc, cx as Number, cy as Number,
                          a as Number, b as Number, c as Number) as Void {
        if (a <= 0 || b <= 0) { return; }
        for (var yy = -b; yy < b; yy += 2) {
            var rem = 1.0 - (yy * yy).toFloat() / (b * b).toFloat();
            if (rem < 0.0) { rem = 0.0; }
            var half = (a * Math.sqrt(rem)).toNumber();
            rect(dc, c, cx - half, cy + yy, half * 2, 2);
        }
    }

    function panel(dc, x as Number, y as Number, w as Number,
                   h as Number, fill as Number, border as Number, r as Number) as Void {
        shape(dc, x, y, w, h, fill, r);
        frame(dc, x, y, w, h, border, 2, r);
    }

    function shadowPanel(dc, x as Number, y as Number, w as Number,
                         h as Number, fill as Number, border as Number, r as Number) as Void {
        shape(dc, x + 2, y + 2, w, h, MushroomPalette.SHADOW, r);
        shape(dc, x, y, w, h, fill, r);
        frame(dc, x, y, w, h, border, 2, r);
    }

    function text(dc, x as Number, y as Number, f as WatchUi.Resource,
                  s as String, col as Number, just as Number) as Void {
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, f, s, just);
    }

    function fit(dc, s as String, f as WatchUi.Resource,
                 maxW as Number) as String {
        if (dc.getTextWidthInPixels(s, f) <= maxW) { return s; }
        while (s.length() > 1 && dc.getTextWidthInPixels(s + "..", f) > maxW) {
            s = s.substring(0, s.length() - 1);
        }
        return s + "..";
    }

    function wrap(dc, s as String, f as WatchUi.Resource,
                  maxW as Number, maxLines as Number) as Array<String> {
        if (dc.getTextWidthInPixels(s, f) <= maxW) { return [s]; }
        if (maxLines <= 1) { return [fit(dc, s, f, maxW)]; }
        var out = [] as Array<String>;
        var cur = "";
        var rest = s;
        while (rest.length() > 0) {
            var sp = rest.find(" ");
            var word = sp == null ? rest : rest.substring(0, sp);
            rest = sp == null ? "" : rest.substring(sp + 1, rest.length());
            if (word.length() == 0) { continue; }
            var t = cur.length() == 0 ? word : cur + " " + word;
            if (dc.getTextWidthInPixels(t, f) <= maxW || cur.length() == 0) {
                cur = t;
            } else {
                out.add(cur);
                cur = word;
                if (out.size() == maxLines - 1) {
                    cur = rest.length() > 0 ? cur + " " + rest : cur;
                    rest = "";
                }
            }
        }
        if (cur.length() > 0) { out.add(cur); }
        for (var i = 0; i < out.size(); i++) { out[i] = fit(dc, out[i], f, maxW); }
        return out;
    }

    function lines(dc, cx as Number, y as Number, f as WatchUi.Resource,
                   ls as Array<String>, col as Number) as Number {
        var lh = dc.getFontHeight(f);
        for (var i = 0; i < ls.size(); i++) {
            text(dc, cx, y + lh / 2 + i * lh, f, ls[i], col, CENTER);
        }
        return y + lh * ls.size();
    }

    function linesSpaced(dc, cx as Number, y as Number,
                         f as WatchUi.Resource, ls as Array<String>,
                         col as Number, lh as Number) as Number {
        for (var i = 0; i < ls.size(); i++) {
            text(dc, cx, y + lh / 2 + i * lh, f, ls[i], col, CENTER);
        }
        return y + lh * ls.size();
    }

    // Large title at y=54 so even a 225 px title stays inside the top chord.
    function title(dc, s as String, accent as Number) as Void {
        var f = font(2);
        var maxW = Scale.mip ? 250 : 225;
        if (dc.getTextWidthInPixels(s, f) > maxW) { f = font(1); }
        text(dc, dc.getWidth() / 2, 54, f, fit(dc, s, f, maxW), accent, CENTER);
    }

    function subtitle(dc, s as String, col as Number) as Void {
        if (s.length() == 0) { return; }
        text(dc, dc.getWidth() / 2, 84, font(0), fit(dc, s, font(0), 300), col, CENTER);
    }

    function chip(dc, cx as Number, cy as Number, label as String,
                  fill as Number, fg as Number, border as Number) as Number {
        var f = font(1);
        var t = fit(dc, label, f, 210);
        var w = dc.getTextWidthInPixels(t, f) + 18;
        var h = 26;
        var x = cx - w / 2;
        var y = cy - h / 2;
        shape(dc, x, y, w, h, fill, 2);
        if (border >= 0) { frame(dc, x, y, w, h, border, 2, 2); }
        text(dc, cx, cy, f, t, fg, CENTER);
        return w;
    }

    // Button styles: coral primary, dark secondary with gold border, gold value.
    function button(dc, x as Number, y as Number, w as Number,
                    h as Number, label as String, fill as Number, fg as Number,
                    border as Number, focused as Boolean, enabled as Boolean) as Void {
        var f = font(h >= 38 ? 1 : 0);
        if (enabled) { shape(dc, x + 2, y + 2, w, h, MushroomPalette.SHADOW, 3); }
        shape(dc, x, y, w, h, enabled ? fill : MushroomPalette.PANEL2, 3);
        frame(dc, x, y, w, h, enabled ? border : MushroomPalette.PANEL2, 2, 3);
        if (focused) { frame(dc, x - 2, y - 2, w + 4, h + 4, MushroomPalette.CREAM, 2, 3); }
        text(dc, x + w / 2, y + h / 2, f,
             fit(dc, label, f, w - (Scale.mip ? 6 : 12)),
             enabled ? fg : MushroomPalette.LOCKED, CENTER);
    }

    function bar(dc, x as Number, y as Number, w as Number,
                 h as Number, pct as Number, col as Number) as Void {
        rect(dc, MushroomPalette.OUTLINE, x, y, w, h);
        var fw = ((w - 2) * Util.clamp(pct, 0, 100) / 100).toNumber();
        if (fw > 0) { rect(dc, col, x + 1, y + 1, fw, h - 2); }
    }

    function pixelCircle(dc, cx as Number, cy as Number,
                         r as Number, col as Number) as Void {
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        for (var y = -r; y < r; y += 2) {
            var rem = r * r - y * y;
            if (rem < 0) { rem = 0; }
            var half = Math.sqrt(rem.toFloat()).toNumber();
            dc.fillRectangle(cx - half, cy + y, half * 2, 2);
        }
    }

    function medallion(dc, cx as Number, cy as Number, r as Number,
                       fill as Number, border as Number) as Void {
        pixelCircle(dc, cx, cy, r + 2, border);
        pixelCircle(dc, cx, cy, r, fill);
    }

    function chevron(dc, x as Number, cy as Number, dir as Number,
                     col as Number) as Void {
        if (dir > 0) {
            rect(dc, col, x, cy - 8, 4, 4);
            rect(dc, col, x + 4, cy - 4, 4, 4);
            rect(dc, col, x + 8, cy, 4, 4);
            rect(dc, col, x + 4, cy + 4, 4, 4);
            rect(dc, col, x, cy + 8, 4, 4);
        } else {
            rect(dc, col, x + 8, cy - 8, 4, 4);
            rect(dc, col, x + 4, cy - 4, 4, 4);
            rect(dc, col, x, cy, 4, 4);
            rect(dc, col, x + 4, cy + 4, 4, 4);
            rect(dc, col, x + 8, cy + 8, 4, 4);
        }
    }

    function textOn(c as Number) as Number {
        return c == MushroomPalette.VIOLET ? MushroomPalette.CREAM : MushroomPalette.OUTLINE;
    }

    // Field Note card. Cream paper on the dark forest, fixed inside the circle.
    function card(dc, c as Dictionary) as Void {
        var f0 = font(0);
        var f1 = font(1);
        var cx = dc.getWidth() / 2;
        var y0 = 48;
        var cw = CARD_W;
        var ch = 294;
        var x0 = cx - cw / 2;
        var accent = c["c"] as Number;
        shadowPanel(dc, x0, y0, cw, ch, MushroomPalette.CREAM,
                    MushroomPalette.OUTLINE, 14);

        // Tag chip. Scaled screens use a slightly taller chip so the baked font
        // still fits inside it.
        var tag = fit(dc, c["t"] as String, f0, 200);
        var tw = dc.getTextWidthInPixels(tag, f0) + 18;
        var tagH = Scale.mip ? 24 : 22;
        var tagY = y0 + 4;
        shape(dc, cx - tw / 2, tagY, tw, tagH, accent, 2);
        text(dc, cx, tagY + tagH / 2, f0, tag, textOn(accent), CENTER);

        // Name.
        var big = c["b"] as String;
        var bf = dc.getTextWidthInPixels(big, f1) <= 190 ? f1 : f0;
        text(dc, cx, y0 + 48, bf, fit(dc, big, bf, 214), MushroomPalette.OUTLINE, CENTER);

        // Large specimen print in a dark plate.
        panel(dc, cx - 64, y0 + 62, 128, 124, MushroomPalette.PANEL2,
              MushroomPalette.OUTLINE, 10);
        if ((c["i"] as Number) == 1) {
            var vc = 0;
            if (Globals.engine != null) {
                var ge = Globals.engine as GameEngine;
                var sp = c["a"] as Number;
                if (ge.vars[sp] != 0) { vc = SpeciesData.VAR[sp]; }
            }
            SpriteFactory.draw(dc, c["a"] as Number, cx, y0 + 124, 4, vc, false);
        } else {
            IconFactory.draw(dc, IconFactory.MUSH, cx, y0 + 124, 6,
                             MushroomPalette.CREAM, MushroomPalette.PANEL2);
        }

        // Details and reward chip. The last line is the coin reward when present.
        var details = [] as Array<String>;
        var src = c["l"] as Array<String>;
        for (var i = 0; i < src.size(); i++) {
            var w = wrap(dc, src[i], f0, 210, 2);
            for (var j = 0; j < w.size(); j++) { details.add(w[j]); }
        }
        var reward = "";
        if (details.size() > 0) {
            var last = details[details.size() - 1];
            if (last.find("+") == 0 && last.find("coins") != null) {
                reward = last;
                details = details.slice(0, details.size() - 1);
            }
        }
        var maxDetails = reward.length() > 0 ? 2 : 3;
        while (details.size() > maxDetails) { details = details.slice(0, details.size() - 1); }
        var y = y0 + 192;
        for (var i = 0; i < details.size(); i++) {
            text(dc, cx, y + 9, f0, details[i], MushroomPalette.OUTLINE, CENTER);
            y += 20;
        }
        if (reward.length() > 0) {
            chip(dc, cx, y0 + 242, reward, MushroomPalette.GOLD,
                 MushroomPalette.OUTLINE, -1);
        }

        if (Globals.engine != null && (Globals.engine as GameEngine).confirmPending) {
            button(dc, cx - 100, y0 + 260, 94, 30, "CONFIRM",
                   MushroomPalette.CORAL, MushroomPalette.OUTLINE,
                   MushroomPalette.OUTLINE, false, true);
            button(dc, cx + 6, y0 + 260, 94, 30, "CANCEL",
                   MushroomPalette.PANEL, MushroomPalette.CREAM,
                   MushroomPalette.GOLD, false, true);
        } else {
            button(dc, cx - 50, y0 + 260, 100, 30, "OK",
                   MushroomPalette.CORAL, MushroomPalette.OUTLINE,
                   MushroomPalette.OUTLINE, false, true);
        }
    }

    function backButton(dc, focused as Boolean) as Void {
        button(dc, 150, 330, 90, 30, "BACK", MushroomPalette.PANEL,
               MushroomPalette.CREAM, MushroomPalette.GOLD, focused, true);
    }
}

module Nav {
    var depth = 0;
    function push(screen as Screen) as Void {
        var v = new ListView(screen);
        WatchUi.pushView(v, new ListDelegate(v), WatchUi.SLIDE_LEFT);
        depth += 1;
    }
    function pushView(v as WatchUi.View, d as WatchUi.InputDelegate) as Void {
        WatchUi.pushView(v, d, WatchUi.SLIDE_LEFT);
        depth += 1;
    }
    function pushDex() as Void {
        var v = new DexView();
        pushView(v, new DexDelegate(v));
    }
    function pop() as Void {
        if (depth > 0) { depth -= 1; }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
    function toForest() as Void {
        while (depth > 0) { depth -= 1; WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); }
    }
}
