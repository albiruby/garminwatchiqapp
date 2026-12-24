import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-03: Up/Down swaps the dish in the lit slot, START keeps it and moves on.
class ArrangeView extends WatchUi.View {
    public var box as BentoRenderer?;
    private var _slot as Number;
    private var _draft as Array<Number>;
    private var _owned as Array<Number> = [] as Array<Number>;
    private var _index as Number = 0;

    function initialize(slot as Number) {
        View.initialize();
        _slot = slot;
        _draft = Store.slots.slice(0, 3);
        selectSlot(slot);
    }

    function onLayout(dc as Dc) as Void {
        box = new BentoRenderer(dc.getWidth(), dc.getHeight());
    }

    function selectSlot(slot as Number) as Void {
        _slot = slot;
        _draft = Store.slots.slice(0, 3);
        _owned = [] as Array<Number>;
        for (var id = slot * 16; id < slot * 16 + 16; id++) {
            if (Store.hasDish(id)) {
                if (id == _draft[slot]) {
                    _index = _owned.size();
                }
                _owned.add(id);
            }
        }
        WatchUi.requestUpdate();
    }

    function currentSlot() as Number {
        return _slot;
    }

    function move(step as Number) as Void {
        _index = (_index + step + _owned.size()) % _owned.size();
        _draft[_slot] = _owned[_index];
        WatchUi.requestUpdate();
    }

    //! Saves the lit slot, then goes to the next one or finishes.
    function confirm() as Void {
        Store.setSlot(_slot, _draft[_slot]);
        Ui.buzz(30, 40);
        var set = ComboEngine.discover();
        if (set >= 0) {
            Flow.openSetFound(set);
        } else if (_slot < 2) {
            selectSlot(_slot + 1);
        } else {
            Flow.home();
        }
    }

    function onUpdate(dc as Dc) as Void {
        var b = box;
        if (b == null) {
            return;
        }
        b.draw(dc, _draft, Store.boxThemeId, _slot);
        if (_owned.size() > 1) {
            drawArrows(dc, b.slotX[_slot], b.slotY[_slot], 12 * b.scale + 5);
        }
        // The name goes on the side away from the lit slot.
        var y = _slot == 0 ? b.cy * 34 / 100 : b.cy * 158 / 100;
        var name = Ui.dishName(_draft[_slot]);
        dc.setColor(Ui.PANEL, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, y - 34, b.cx * 2, 68);
        dc.setColor(BentoRenderer.THEMES[Store.boxThemeId][0], Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, y - 34, b.cx * 2, 3);
        dc.fillRectangle(0, y + 31, b.cx * 2, 3);
        Ui.write(dc, b.cx, y - 11, Ui.fit(dc, name, b.cx * 145 / 100), Ui.TEXT, name, Ui.CENTER);
        Ui.write(dc, b.cx, y + 16, Ui.small(), Ui.GOLD, (_index + 1) + "/" + _owned.size(), Ui.CENTER);
    }

    private function drawArrows(dc as Dc, x as Number, y as Number, gap as Number) as Void {
        dc.setColor(0x3A2218, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[x - 14, y - gap], [x + 14, y - gap], [x, y - gap - 13]] as Array<Point2D>);
        dc.fillPolygon([[x - 14, y + gap], [x + 14, y + gap], [x, y + gap + 13]] as Array<Point2D>);
    }
}

class ArrangeDelegate extends WatchUi.BehaviorDelegate {
    private var _view as ArrangeView;

    function initialize(view as ArrangeView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.move(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.move(-1);
        return true;
    }

    function onKey(event as KeyEvent) as Boolean {
        if (event.getKey() == WatchUi.KEY_ENTER) {
            _view.confirm();
            return true;
        }
        return false;
    }

    //! Tap the lit slot to keep it, or another slot to edit that one.
    function onTap(event as ClickEvent) as Boolean {
        var b = _view.box;
        if (b != null) {
            var at = event.getCoordinates();
            var slot = b.slotAt(at[0], at[1]);
            if (slot == _view.currentSlot()) {
                _view.confirm();
            } else if (slot >= 0) {
                _view.selectSlot(slot);
            }
        }
        return true;
    }

    function onBack() as Boolean {
        Flow.home();
        return true;
    }
}
