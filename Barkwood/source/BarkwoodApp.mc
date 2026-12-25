import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

class BarkwoodApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        Save.load();
    }

    function onStop(state as Dictionary?) as Void {
        Save.store();
    }

    function getInitialView() {
        Nav.push(new HomeScene());
        return [new StageView(), new StageInput()];
    }
}

// One screen of the game. The stage draws the top scene and feeds it input.
class Scene {
    var t as Number = 0;

    function tick() as Void {
        t++;
    }

    function draw(dc as Dc) as Void {
    }

    // START button, or a tap that the scene does not place itself
    function press() as Void {
    }

    // UP and DOWN buttons, or a vertical swipe: -1 or +1
    function move(d as Number) as Void {
    }

    function swipe(d as Number) as Void {
        move(d);
    }

    function tap(x as Number, y as Number) as Void {
        press();
    }
}

module Nav {
    var stack as Array<Scene> = [] as Array<Scene>;

    var note as String = "";
    var left as Number = 0;

    // A short message on top of whatever is on screen
    function say(s as String) as Void {
        note = s;
        left = 25;
    }

    function push(s as Scene) as Void {
        stack.add(s);
    }

    function top() as Scene {
        return stack[stack.size() - 1];
    }

    // false when only the home scene is left, so the system closes the app
    function pop() as Boolean {
        if (stack.size() < 2) {
            return false;
        }
        Art.party = false;
        stack = stack.slice(0, stack.size() - 1);
        Save.store();
        return true;
    }

    function home() as Void {
        stack = stack.slice(0, 1);
        Save.store();
    }
}

class StageView extends WatchUi.View {
    private var _timer as Timer.Timer = new Timer.Timer();

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        Save.sync();
        _timer.start(method(:onTick), 100, true);
    }

    function onHide() as Void {
        _timer.stop();
        Save.store();
    }

    function onTick() as Void {
        Nav.top().tick();
        if (Nav.left > 0) {
            Nav.left--;
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        Art.begin(dc);
        Nav.top().draw(dc);
        if (Nav.left > 0) {
            Art.pill(dc, Art.h * 17 / 100, Nav.note, Art.AMBER);
        }
    }
}

class StageInput extends WatchUi.InputDelegate {
    function initialize() {
        InputDelegate.initialize();
    }

    function onKey(e as KeyEvent) as Boolean {
        var k = e.getKey();
        if (k == WatchUi.KEY_ENTER) {
            Nav.top().press();
        } else if (k == WatchUi.KEY_UP) {
            Nav.top().move(-1);
        } else if (k == WatchUi.KEY_DOWN) {
            Nav.top().move(1);
        } else if (k == WatchUi.KEY_ESC) {
            return Nav.pop();
        } else {
            return false;
        }
        return true;
    }

    function onTap(e as ClickEvent) as Boolean {
        var c = e.getCoordinates();
        Nav.top().tap(c[0], c[1]);
        return true;
    }

    function onSwipe(e as SwipeEvent) as Boolean {
        var d = e.getDirection();
        if (d == WatchUi.SWIPE_UP) {
            Nav.top().swipe(1);
        } else if (d == WatchUi.SWIPE_DOWN) {
            Nav.top().swipe(-1);
        } else if (d == WatchUi.SWIPE_RIGHT) {
            return Nav.pop();
        }
        return true;
    }
}
