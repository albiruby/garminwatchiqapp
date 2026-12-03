import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// 100% Cohesive 16-Bit Pixelated Cozy Menu (Replaces sterile system WatchUi.Menu2!)
// Uses Pixelify Sans fonts, warm wood-frame pixel borders, circular AMOLED safe-zone widths,
// gold highlight cursor, scrollbar indicator, and full Touch Tap + Swipe + Physical Button navigation.
class PixelMenuView extends WatchUi.View {
    var title as String;
    var items as Array;          // Array of { "title" => String, "sub" => String, "id" => Object }
    var selected as Number = 0;
    var scrollTop as Number = 0;
    const VISIBLE_ROWS = 4;

    function initialize(menuTitle as String, menuItems as Array) {
        View.initialize();
        title = menuTitle;
        items = menuItems;
    }

    function onShow() as Void {
        ThemeFonts.load();
    }

    function moveSelection(delta as Number) as Void {
        if (items.size() == 0) { return; }
        selected = (selected + delta + items.size()) % items.size();
        if (selected < scrollTop) {
            scrollTop = selected;
        } else if (selected >= scrollTop + VISIBLE_ROWS) {
            scrollTop = selected - VISIBLE_ROWS + 1;
        }
        WatchUi.requestUpdate();
    }

    function getSelectedItem() as Dictionary or Null {
        if (items.size() == 0 || selected < 0 || selected >= items.size()) {
            return null;
        }
        return items[selected] as Dictionary;
    }

    function hitTestRow(ty as Number, h as Number) as Number {
        var listTop = PlatformGraph.sy(80, h);
        var rowH = PlatformGraph.sy(64, h);
        if (ty < listTop) { return -1; }
        var rel = (ty - listTop) / rowH;
        if (rel >= 0 && rel < VISIBLE_ROWS) {
            var idx = scrollTop + rel;
            if (idx < items.size()) {
                return idx;
            }
        }
        return -1;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var fXs = ThemeFonts.xs();
        var fSm = ThemeFonts.sm();

        // 1. Cozy 16-bit dark wood background
        dc.setColor(0x1B120D, 0x1B120D);
        dc.clear();

        // Subtle wooden plank lines
        dc.setColor(0x241811, Graphics.COLOR_TRANSPARENT);
        for (var py = 36; py < h; py += 24) {
            dc.fillRectangle(0, py, w, 3);
        }

        // 2. Pixel Header Banner (safely inside upper circular chord)
        var hdrY = PlatformGraph.sy(28, h);
        var hdrH = 34;
        var hdrMaxW = LayoutMetrics.safeChordWidth(hdrY + hdrH, w, h, 24);
        var hdrW = PlatformGraph.sx(230, w);
        if (hdrW > hdrMaxW) { hdrW = hdrMaxW; }
        var hdrX = (w - hdrW) / 2;

        dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(hdrX, hdrY, hdrW, hdrH);
        dc.setColor(0x3B2618, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(hdrX + 3, hdrY + 3, hdrW - 6, hdrH - 6);
        dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, hdrY + 9, fSm, trimText(title, 18), Graphics.TEXT_JUSTIFY_CENTER);

        // 3. Pixel-Bordered Menu Cards (4 visible rows, circular-chord safe!)
        var listTop = PlatformGraph.sy(80, h);
        var rowH = PlatformGraph.sy(64, h);
        var cardH = rowH - 8;

        for (var r = 0; r < VISIBLE_ROWS; r++) {
            var idx = scrollTop + r;
            if (idx >= items.size()) { break; }

            var it = items[idx] as Dictionary;
            var ry = listTop + (r * rowH);
            var isSel = (idx == selected);

            // Compute exact safe width at both top & bottom edge of this card
            var cwTop = LayoutMetrics.safeChordWidth(ry, w, h, 22);
            var cwBot = LayoutMetrics.safeChordWidth(ry + cardH, w, h, 22);
            var cw = (cwTop < cwBot) ? cwTop : cwBot;
            var targetW = PlatformGraph.sx(292, w);
            if (cw > targetW) { cw = targetW; }
            var cx = (w - cw) / 2;

            // Outer pixel border + inner card fill
            dc.setColor(isSel ? 0xFFE066 : 0x523928, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx, ry, cw, cardH);
            dc.setColor(isSel ? 0x3F2B1D : 0x261A12, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx + 3, ry + 3, cw - 6, cardH - 6);

            // Pixel accent bar on left
            dc.setColor(isSel ? 0xFFE066 : 0x8C5E3C, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(cx + 6, ry + 8, 4, cardH - 16);

            var tStr = (isSel ? "> " : "") + (it.get("title") as String);
            var sStr = it.get("sub") as String;

            // Title (PixelifySm) + Subtitle (PixelifyXs) nicely padded inside card
            dc.setColor(isSel ? 0xFFE066 : 0xFFF6E8, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx + 16, ry + 8, fSm, trimText(tStr, 21), Graphics.TEXT_JUSTIFY_LEFT);

            if (sStr.length() > 0) {
                dc.setColor(isSel ? 0x99F0C8 : 0xC9B49E, Graphics.COLOR_TRANSPARENT);
                dc.drawText(cx + 16, ry + 30, fXs, trimText(sStr, 26), Graphics.TEXT_JUSTIFY_LEFT);
            }
        }

        // 4. Bottom Page / Scroll Counter Pill
        if (items.size() > VISIBLE_ROWS) {
            var footY = PlatformGraph.sy(344, h);
            var pgTxt = (selected + 1).toString() + "/" + items.size().toString();
            dc.setColor(0xC9B49E, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, footY, fXs, pgTxt, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    function trimText(s as String, maxLen as Number) as String {
        if (s.length() <= maxLen) { return s; }
        return s.substring(0, maxLen - 2) + "..";
    }
}

class PixelMenuDelegate extends WatchUi.BehaviorDelegate {
    var _view as PixelMenuView;
    var _callback as Method;

    function initialize(view as PixelMenuView, onSelectCallback as Method) {
        BehaviorDelegate.initialize();
        _view = view;
        _callback = onSelectCallback;
    }

    function onNextPage() as Boolean {
        _view.moveSelection(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.moveSelection(-1);
        return true;
    }

    function onSelect() as Boolean {
        var it = _view.getSelectedItem();
        if (it != null) {
            _callback.invoke(it.get("id"));
        }
        return true;
    }

    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        var coords = clickEvent.getCoordinates();
        var ty = coords[1] as Number;
        var hit = _view.hitTestRow(ty, 390);
        if (hit >= 0) {
            _view.selected = hit;
            var it = _view.getSelectedItem();
            if (it != null) {
                _callback.invoke(it.get("id"));
            }
            return true;
        }
        return false;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
