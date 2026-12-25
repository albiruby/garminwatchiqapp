import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Baris daftar: ikon opsional, judul, dan keterangan opsional.
typedef ListRow as [ResourceId?, String, String?];

//! Daftar tiga baris dengan pilihan di tengah. Dipakai menu, kategori, dan setelan.
class ListView extends WatchUi.View {
    const ROW_H = 72;

    var index as Number = 0;
    var rows as Array<ListRow>;
    private var _title as String;

    function initialize(title as String, items as Array<ListRow>, start as Number) {
        View.initialize();
        _title = title;
        rows = items;
        index = start;
    }

    function move(step as Number) as Void {
        index = (index + step + rows.size()) % rows.size();
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        Ui.clear(dc);
        Ui.chevrons(dc);
        Ui.label(dc, 58, _title, Ui.GOLD, true, 230);
        var mid = 206;
        dc.setColor(Ui.CARD, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(28, mid - 38, dc.getWidth() - 56, 76, 20);
        dc.setColor(Ui.RAIL_EDGE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(28, mid - 38, dc.getWidth() - 56, 76, 20);
        dc.setPenWidth(1);
        for (var d = -1; d <= 1; d++) {
            var i = index + d;
            // Daftar pendek tidak perlu menampilkan baris yang sama dua kali.
            if (rows.size() < 3 && (i < 0 || i >= rows.size())) {
                continue;
            }
            drawRow(dc, rows[(i + rows.size()) % rows.size()], mid + d * ROW_H, d == 0);
        }
    }

    private function drawRow(dc as Dc, row as ListRow, y as Number, active as Boolean) as Void {
        var x = active ? 60 : 78;
        if (row[0] != null) {
            Ui.draw(dc, row[0] as ResourceId, x + 14, y, 1);
            x += 42;
        }
        var sub = row[2];
        var top = sub == null ? y : y - 15;
        dc.setColor(active ? Ui.INK : Ui.MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, top, active ? Ui.fontM : Ui.fontS, row[1], Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        if (sub != null) {
            dc.setColor(Ui.MUTED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, y + 16, Ui.fontS, sub as String, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }
}

//! Navigasi daftar; pilihan dan kembali diteruskan ke Nav.
class ListDelegate extends WatchUi.BehaviorDelegate {
    private var _view as ListView;
    private var _pick as Method(index as Number) as Void;
    private var _back as Method() as Void;

    function initialize(view as ListView, pick as Method(index as Number) as Void, back as Method() as Void) {
        BehaviorDelegate.initialize();
        _view = view;
        _pick = pick;
        _back = back;
    }

    //! SELECT ditangani di sini, bukan di onSelect: onSelect juga dipicu ketukan layar, dan
    //! bila ia mengembalikan true, onTap (yang butuh koordinat) tidak pernah dipanggil.
    function onKey(evt as KeyEvent) as Boolean {
        if (evt.getKey() != WatchUi.KEY_ENTER) {
            return false;
        }
        _pick.invoke(_view.index);
        return true;
    }

    function onTap(evt as ClickEvent) as Boolean {
        var y = evt.getCoordinates()[1];
        if (y < 206 - 38) {
            _view.move(-1);
        } else if (y > 206 + 38) {
            _view.move(1);
        } else {
            _pick.invoke(_view.index);
        }
        return true;
    }

    function onNextPage() as Boolean {
        _view.move(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.move(-1);
        return true;
    }

    function onBack() as Boolean {
        _back.invoke();
        return true;
    }
}
