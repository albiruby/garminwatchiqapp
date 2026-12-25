import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

// Three outings a day. Each asks for two kinds of dog and a number of real steps.
module Outing {
    const STEPS = [1000, 2500, 5000];
    const TRAILS = [1, 2, 4];
    const BONES = [2, 4, 7];

    // [size, region, wanted type, wanted type]
    function offer(k as Number) as Array<Number> {
        var seed = Save.day % 10000 * 31 + k * 7;
        var open = 0;
        while (open < Data.REGIONS && Save.isOpen(open)) {
            open++;
        }
        var a = seed * 7 % 10;
        return [k, seed % open, a, (a + 1 + seed % 9) % 10] as Array<Number>;
    }

    // How many of the two wanted types the team covers
    function matches(o as Array<Number>, team as Array<Number>) as Number {
        var n = 0;
        for (var w = 2; w < 4; w++) {
            for (var i = 0; i < team.size(); i++) {
                if (team[i] >= 0 && Save.kind(team[i]) == o[w]) {
                    n++;
                    break;
                }
            }
        }
        return n;
    }

    function wanted(o as Array<Number>) as String {
        return Art.typeName(o[2]) + " + " + Art.typeName(o[3]);
    }
}

// Pick one of today's outings.
class OutingsScene extends RowsScene {
    function initialize() {
        RowsScene.initialize();
        sel = 1;
    }

    function size() as Number {
        return 3;
    }

    function row(i as Number) as Array {
        var o = Outing.offer(i);
        return [null, Outing.STEPS[i] + " " + Art.s(Rez.Strings.Steps), Outing.wanted(o), true];
    }

    function open(i as Number) as Void {
        Nav.push(new TeamScene(Outing.offer(i)));
    }
}

// Fill three places, then set off.
class TeamScene extends Scene {
    var team as Array<Number> = [-1, -1, -1] as Array<Number>;
    var sel as Number = 0;
    private var _offer as Array<Number>;

    function initialize(offer as Array<Number>) {
        Scene.initialize();
        _offer = offer;
    }

    private function placeX(i as Number) as Number {
        return Art.w / 2 + (i - 1) * 30 * Art.z;
    }

    private function filled() as Boolean {
        return team[0] >= 0 || team[1] >= 0 || team[2] >= 0;
    }

    function draw(dc as Dc) as Void {
        var y = Art.h * 62 / 100;
        var foot = Art.scenery(dc, _offer[1], 50, y);
        Art.label(dc, Art.h / 14, Art.small, Art.typeName(_offer[2]) + " +");
        Art.label(dc, Art.h / 14 + 27, Art.small, Art.typeName(_offer[3]));
        for (var i = 0; i < 3; i++) {
            var x = placeX(i);
            if (team[i] >= 0) {
                Art.dog(dc, team[i], sel == i ? 2 + t / 4 % 2 : 0, x, foot, Art.z, false, null);
            } else {
                dc.setColor(Art.INK, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, foot - 9 * Art.z, 8 * Art.z);
                Art.text(dc, x, foot - 9 * Art.z - dc.getFontHeight(Art.medium) / 2, Art.medium, Art.CREAM, "+");
            }
            if (sel == i) {
                dc.setColor(Art.AMBER, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(x - 9 * Art.z, foot + 4, 18 * Art.z, 6, 3);
            }
        }
        dc.setColor(Art.INK, Art.INK);
        dc.fillRectangle(0, y, Art.w, Art.h - y);
        var m = Outing.matches(_offer, team);
        for (var i = 0; i < 2; i++) {
            dc.setColor(i < m ? Art.LEAF : Art.PANEL, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(Art.w / 2 + (i * 2 - 1) * 14, y + Art.h / 24, 9);
        }
        Art.text(dc, Art.w / 2, y + Art.h / 12, Art.small, Art.CREAM, Lang.format(Art.s(Rez.Strings.Prize),
            [Outing.BONES[_offer[0]] + m * 2, Outing.TRAILS[_offer[0]]]));
        Art.pill(dc, Art.h * 85 / 100, Art.s(Rez.Strings.SetOff), !filled() ? Art.PANEL : (sel == 3 ? Art.AMBER : Art.SOFT));
    }

    function press() as Void {
        if (sel < 3) {
            var ids = [] as Array<Number>;
            var rest = [] as Array<Number>;
            for (var id = 0; id < Data.DOGS; id++) {
                if (Save.hasMet(id) && team.indexOf(id) < 0) {
                    var k = Save.kind(id);
                    (k == _offer[2] || k == _offer[3] ? ids : rest).add(id);
                }
            }
            ids.addAll(rest);
            if (ids.size() > 0) {
                Nav.push(new PickScene(ids, self));
            }
        } else if (filled()) {
            Save.setOff(_offer, team);
            Nav.home();
            Nav.push(new AwayScene());
        }
    }

    function choose(id as Number) as Void {
        team[sel] = id;
        sel++;
    }

    function move(d as Number) as Void {
        sel = (sel + d + 4) % 4;
    }

    function tap(x as Number, y as Number) as Void {
        sel = y > Art.h * 62 / 100 ? 3 : Save.min(2, Save.max(0, (x - Art.w / 2 + 45 * Art.z) / (30 * Art.z)));
        press();
    }
}

// The dog grid, used to fill a place in the team.
class PickScene extends GridScene {
    private var _for as TeamScene;

    function initialize(ids as Array<Number>, team as TeamScene) {
        GridScene.initialize(Art.s(Rez.Strings.Pick), ids);
        _for = team;
    }

    function press() as Void {
        _for.choose(ids[cur]);
        Nav.pop();
    }
}

// The team on its way, and the welcome when the steps are done.
class AwayScene extends Scene {
    private var _prize as String or Null = null;
    private var _trip as Array<Number>;

    function initialize() {
        Scene.initialize();
        _trip = Save.trip;
    }

    function tick() as Void {
        Scene.tick();
        if (t % 30 == 0) {
            Save.sync();
        }
    }

    function draw(dc as Dc) as Void {
        var y = Art.h * 7 / 10;
        var home = _prize != null || Save.teamBack();
        var foot = Art.scenery(dc, _trip[1], home ? 60 : t, y);
        for (var i = 0; i < 3; i++) {
            var id = _trip[5 + i];
            if (id >= 0) {
                var f = home ? 2 + (t / 4 + i) % 2 : Art.WALK[(t / 2 + i) % 4];
                Art.dog(dc, id, f, Art.w / 2 + (1 - i) * 26 * Art.z, foot + (i - 1) * Art.z * 2, Art.z, false, null);
            }
        }
        dc.setColor(Art.INK, Art.INK);
        dc.fillRectangle(0, y, Art.w, Art.h - y);
        if (_prize != null) {
            Art.text(dc, Art.w / 2, y + Art.h / 20, Art.medium, Art.AMBER, _prize as String);
            Art.text(dc, Art.w / 2, y + Art.h / 7, Art.small, Art.LEAF, Save.lure ? Art.s(Rez.Strings.RareLead) : Art.s(Rez.Strings.WellDone));
        } else if (home) {
            Art.pill(dc, Art.h * 83 / 100, Art.s(Rez.Strings.TeamBack), Art.AMBER);
        } else {
            var all = Outing.STEPS[_trip[0]];
            Art.bar(dc, y + Art.h / 20, Art.w * 6 / 10, (all - _trip[4]).toFloat() / all, Art.LEAF);
            Art.text(dc, Art.w / 2, y + Art.h / 10, Art.small, Art.CREAM, Lang.format(Art.s(Rez.Strings.StepsLeft), [_trip[4]]));
        }
    }

    function press() as Void {
        if (_prize != null) {
            Nav.home();
        } else if (Save.teamBack()) {
            var got = Save.welcome();
            _prize = Lang.format(Art.s(Rez.Strings.Prize), got);
            t = 0;
            Art.buzz();
        }
    }
}

// Twelve hurdles with your favourite. Press to jump.
class AgilityScene extends Scene {
    const HURDLES = 12;
    private var _x as Array<Number> = [] as Array<Number>; // art pixels ahead of the dog
    private var _air as Number = -1; // ticks since take-off, -1 on the ground
    private var _rest as Number = 0; // ticks to find its feet again after a jump
    private var _next as Number = 0;
    private var _clean as Number = 0;
    private var _down as Array<Boolean> = [] as Array<Boolean>;
    private var _slip as Number = 0;
    private var _scroll as Number = 0;
    private var _over as Boolean = false;
    private var _won as Number = 0;

    function initialize() {
        Scene.initialize();
        var x = 110;
        for (var i = 0; i < HURDLES; i++) {
            _x.add(x);
            _down.add(false);
            x += (i < 5 ? 48 : 64) + Art.rnd(34);
        }
    }

    function height() as Number {
        return _air < 0 ? 0 : _air * (9 - _air) * 16 / 20;
    }

    function tick() as Void {
        Scene.tick();
        if (_over) {
            return;
        }
        if (_air >= 0) {
            _air++;
            if (_air > 9) {
                _air = -1;
                _rest = 5;
            }
        } else if (_rest > 0) {
            _rest--;
        }
        if (_slip > 0) {
            _slip--;
        }
        var pace = _next < 6 ? 3 : 4;
        _scroll += pace;
        for (var i = 0; i < HURDLES; i++) {
            _x[i] -= pace;
        }
        if (_next < HURDLES && _x[_next] <= 2) {
            if (height() >= 11) {
                _clean++;
            } else {
                _down[_next] = true;
                _slip = 6;
                Art.buzz();
            }
            _next++;
        }
        if (_next == HURDLES && _x[HURDLES - 1] < -30) {
            _over = true;
            t = 0;
            _won = _clean >= 12 ? 3 : (_clean >= 10 ? 2 : (_clean >= 7 ? 1 : 0));
            if (_won > 0) {
                Save.medal(_won);
            }
        }
    }

    function draw(dc as Dc) as Void {
        var y = Art.h * 7 / 10;
        var foot = Art.scenery(dc, Save.region, _scroll, y);
        var dogX = Art.w * 3 / 10;
        for (var i = 0; i < HURDLES; i++) {
            var x = dogX + _x[i] * Art.z;
            if (!_over && x > -20 && x < Art.w + 20) {
                Art.hurdle(dc, x, foot, _down[i]);
            }
        }
        var frame = Art.RUN[t % 4];
        if (_over) {
            frame = _won > 0 ? [2, 3, 15, 7][t / 4 % 4] : 0;
            dogX = Art.w / 2;
        } else if (_air >= 0) {
            frame = _air < 7 ? 7 : 19;
        } else if (_slip > 0) {
            frame = 15;
        }
        Art.dog(dc, Save.buddy, frame, dogX, foot - height() * Art.z * 2 / 3, Art.z, false, null);
        Art.label(dc, Art.h / 14, Art.medium, _clean + " / " + HURDLES);

        dc.setColor(Art.INK, Art.INK);
        dc.fillRectangle(0, y, Art.w, Art.h - y);
        if (_over) {
            Art.text(dc, Art.w / 2, y + Art.h / 20, Art.medium, Art.AMBER,
                Art.s([Rez.Strings.NoMedal, Rez.Strings.Bronze, Rez.Strings.Silver, Rez.Strings.Gold][_won]));
            Art.text(dc, Art.w / 2, y + Art.h / 7, Art.small, Art.SOFT, Lang.format(Art.s(Rez.Strings.Best), [Save.best]));
        } else {
            Art.bar(dc, y + Art.h / 20, Art.w / 2, _next.toFloat() / HURDLES, Art.LEAF);
            Art.text(dc, Art.w / 2, y + Art.h / 9, Art.small, Art.SOFT, Art.s(Rez.Strings.Jump));
        }
    }

    function press() as Void {
        if (_over) {
            if (t > 8) {
                Nav.pop();
            }
        } else if (_air < 0 && _rest == 0) {
            _air = 0;
        }
    }

    function move(d as Number) as Void {
        press();
    }
}

// Today's three goals. Rewards arrive by themselves.
class GoalsScene extends RowsScene {
    function initialize() {
        RowsScene.initialize();
        sel = 1;
    }

    function size() as Number {
        return 3;
    }

    function row(i as Number) as Array {
        var g = Save.goal(i);
        var name = Art.s([Rez.Strings.Goal0, Rez.Strings.Goal1, Rez.Strings.Goal2, Rez.Strings.Goal3, Rez.Strings.Goal4, Rez.Strings.Goal5][g]);
        var need = Save.GOALS[g];
        return [Save.done[g] >= need ? Rez.Drawables.Ic_trick : Rez.Drawables.Ic_goals, name, Save.min(need, Save.done[g]) + " / " + need, true];
    }
}
