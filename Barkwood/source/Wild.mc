import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

// Today's giant: a guardian or working dog, grown to twice its size.
module Giant {
    var _day as Number = -1;
    var _id as Number = 0;
    var _name as String = "";

    function today() as Number {
        if (_day != Save.day) {
            _day = Save.day;
            var id = _day * 37 % Data.DOGS;
            while (Save.kind(id) != 0 && Save.kind(id) != 8) {
                id = (id + 1) % Data.DOGS;
            }
            _id = id;
            _name = Dogs.name(id);
        }
        return _id;
    }

    function name() as String {
        today();
        return _name;
    }
}

// An endless run. Friends join the train, a hurdle takes the last one away,
// and a full train goes wild: rainbow sky, nothing can stop it.
class ZoomiesScene extends Scene {
    const TRAIN = 5;
    const FEVER = 60;
    // things on the path: 0 hurdle, 1 bone in the air, 2 a friend
    private var _x as Array<Number> = [] as Array<Number>;
    private var _kind as Array<Number> = [] as Array<Number>;
    private var _who as Array<Number> = [] as Array<Number>;
    private var _train as Array<Number>;
    private var _pals as Array<Number> = [] as Array<Number>; // met dogs that are still at home
    private var _high as Array<Number> = [] as Array<Number>; // recent heights, newest first
    private var _air as Number = -1;
    private var _rest as Number = 0;
    private var _safe as Number = 0; // ticks without harm after a knock
    private var _fever as Number = 0;
    private var _run as Number = 0;
    private var _score as Number = 0;
    private var _won as Number = 0;
    private var _record as Boolean = false;
    private var _over as Boolean = false;

    function initialize() {
        Scene.initialize();
        _train = [Save.buddy] as Array<Number>;
        for (var id = 0; id < Data.DOGS; id++) {
            if (id != Save.buddy && Save.hasMet(id)) {
                _pals.add(id);
            }
        }
        for (var i = 0; i < TRAIN * 2; i++) {
            _high.add(0);
        }
        add(80);
    }

    function pace() as Number {
        return Save.min(9, 3 + _run / 1200) + (_fever > 0 ? 1 : 0);
    }

    private function add(x as Number) as Void {
        var k = Art.rnd(100);
        // a friend comes first, later on they get scarce and hurdles frequent
        var late = Save.min(16, _run / 450);
        k = _x.size() == 0 ? 2 : (k < 55 + late * 2 ? 0 : (k < 82 + late ? 1 : 2));
        var id = -1;
        if (k == 2) {
            if (_pals.size() == 0) {
                k = 1;
            } else {
                id = _pals[Art.rnd(_pals.size())];
                _pals.remove(id);
            }
        }
        _x.add(x);
        _kind.add(k);
        _who.add(id);
    }

    private function height() as Number {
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
                _rest = 3;
            }
        } else if (_rest > 0) {
            _rest--;
        }
        _high = ([height()] as Array<Number>).addAll(_high.slice(0, TRAIN * 2 - 1)) as Array<Number>;
        _safe = Save.max(0, _safe - 1);
        _fever = Save.max(0, _fever - 1);
        Art.party = _fever > 0;
        var p = pace();
        _run += p;
        if (t % 5 == 0) {
            _score += _train.size() * (_fever > 0 ? 2 : 1);
        }
        for (var i = 0; i < _x.size(); i++) {
            _x[i] -= p;
        }
        while (_x[_x.size() - 1] < 70) {
            add(_x[_x.size() - 1] + p * 16 + Art.rnd(p * 12));
        }
        if (_x[0] <= 2) {
            reach(_kind[0], _who[0]);
            _x = _x.slice(1, null) as Array<Number>;
            _kind = _kind.slice(1, null) as Array<Number>;
            _who = _who.slice(1, null) as Array<Number>;
        }
    }

    // The leader gets to the next thing on the path
    private function reach(k as Number, id as Number) as Void {
        if (k == 0) {
            if (height() >= 11 || _fever > 0) {
                _score += 2 * _train.size();
            } else if (_safe == 0) {
                Art.buzz();
                if (_train.size() == 1) {
                    finish();
                } else {
                    _pals.add(_train[_train.size() - 1]);
                    _train = _train.slice(0, _train.size() - 1) as Array<Number>;
                    _safe = 12;
                }
            }
        } else if (k == 1) {
            if (height() >= 8) {
                _score += 5 * _train.size();
            }
        } else {
            if (_train.size() < TRAIN) {
                _train.add(id);
            } else {
                _pals.add(id);
            }
            _score += 10;
            if (_train.size() == TRAIN && _fever == 0) {
                _fever = FEVER;
                Art.buzz();
            }
        }
    }

    private function finish() as Void {
        _over = true;
        _air = -1;
        Art.party = false;
        t = 0;
        _record = _score > Save.wild;
        _won = Save.pay(Save.min(8, _score / 60));
        Save.wild = Save.max(Save.wild, _score);
        Save.addBond(Save.buddy, 2);
    }

    function draw(dc as Dc) as Void {
        var y = Art.h * 7 / 10;
        var foot = Art.scenery(dc, Save.region, _run, y);
        var z = Art.z;
        var lead = _over ? Art.w / 2 : Art.w * 46 / 100;
        if (_over) {
            Art.dog(dc, _train[0], [10, 11][t / 6 % 2], lead, foot, z, false, null);
        } else {
            for (var i = 0; i < _x.size(); i++) {
                var x = lead + _x[i] * z;
                if (x > Art.w + 14 * z) {
                    continue;
                }
                if (_kind[i] == 0) {
                    Art.hurdle(dc, x, foot, false);
                } else if (_kind[i] == 1) {
                    Art.icon(dc, Rez.Drawables.Ic_bone, x, foot - 20 * z);
                } else {
                    Art.dog(dc, _who[i], 24 + t / 3 % 2, x, foot, z, true, null);
                }
            }
            for (var i = _train.size() - 1; i >= 0; i--) {
                if (i == 0 || _safe % 2 == 0) {
                    var up = _high[i * 2];
                    Art.dog(dc, _train[i], up > 0 ? 7 : Art.RUN[(t + i) % 4], lead - i * 9 * z, foot - up * z * 2 / 3, z, false, null);
                }
            }
        }
        dc.setColor(Art.INK, Art.INK);
        dc.fillRectangle(0, y, Art.w, Art.h - y);
        if (_over) {
            Art.label(dc, Art.h / 14, Art.medium, Art.s(_record ? Rez.Strings.NewBest : Rez.Strings.SoTired));
            Art.text(dc, Art.w / 2, y + Art.h / 20, Art.medium, Art.AMBER, Lang.format(Art.s(Rez.Strings.Score), [_score]));
            Art.text(dc, Art.w / 2, y + Art.h / 7, Art.small, Art.SOFT, "+" + _won + " " + Art.s(Rez.Strings.Bones));
            return;
        }
        Art.label(dc, Art.h / 14, _fever > 0 ? Art.large : Art.medium, _fever > 0 ? "ZOOMIES!" : _score.toString());
        // one paw print a place in the train
        for (var i = 0; i < TRAIN; i++) {
            dc.setColor(i < _train.size() ? Art.AMBER : Art.PANEL, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(Art.w / 2 + (i - 2) * 30, y + Art.h / 16, 10);
        }
        Art.text(dc, Art.w / 2, y + Art.h / 8, Art.small, Art.SOFT, _fever > 0 ? _score.toString() : Art.s(Rez.Strings.Jump));
    }

    function press() as Void {
        if (_over) {
            if (t > 10) {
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

// Tug of war with the giant. Pull while it is calm, let go while it growls.
class GiantScene extends Scene {
    private var _id as Number;
    private var _team as Array<Number>;
    private var _power as Number = 35;
    private var _pos as Number = 500; // 1000 wins, 0 loses
    private var _mood as Number = 0; // 0 calm, 1 about to growl, 2 growls
    private var _left as Number = 14;
    private var _round as Number = 0;
    private var _end as Number = 0; // 1 won, 2 lost
    private var _tug as Number = 0;
    private var _new as Boolean = false;

    function initialize() {
        Scene.initialize();
        _id = Giant.today();
        _team = [Save.buddy] as Array<Number>;
        var mine = [] as Array<Number>;
        for (var id = 0; id < Data.DOGS; id++) {
            if (id != Save.buddy && Save.hasMet(id)) {
                mine.add(id);
            }
        }
        while (_team.size() < 3 && mine.size() > 0) {
            var id = mine[Art.rnd(mine.size())];
            mine.remove(id);
            _team.add(id);
        }
        // dogs that know you well pull harder
        for (var i = 0; i < _team.size(); i++) {
            _power += Save.hearts(_team[i]);
        }
    }

    function tick() as Void {
        Scene.tick();
        if (_end > 0) {
            return;
        }
        _tug = Save.max(0, _tug - 1);
        _pos -= _mood == 2 ? 6 : 4 + Save.min(4, _round / 2);
        _left--;
        if (_left <= 0) {
            _mood = (_mood + 1) % 3;
            if (_mood == 0) {
                _round++;
                _left = 14 + Art.rnd(14);
            } else if (_mood == 1) {
                _left = 5;
            } else {
                _left = 9 + Art.rnd(7);
                Art.buzz();
            }
        }
        judge();
    }

    private function judge() as Void {
        if (_pos >= 1000) {
            _end = 1;
            _new = !Save.hasMet(_id);
            Save.beatGiant(_id);
            Art.buzz();
        } else if (_pos <= 0) {
            _end = 2;
        }
        if (_end > 0) {
            t = 0;
        }
    }

    function draw(dc as Dc) as Void {
        var y = Art.h * 7 / 10;
        var foot = Art.scenery(dc, Dogs.regionOf(_id), 40, y);
        var z = Art.z;
        var slide = (500 - _pos) * 14 * z / 500;
        var gx = Art.w * 73 / 100 + slide;
        var gf = 15;
        if (_end == 1) {
            gx = Art.w * 68 / 100;
            gf = 28 + t / 4 % 2;
        } else if (_end == 2) {
            gf = 2 + t / 4 % 2;
        } else if (_mood == 2) {
            gf = t % 4 < 2 ? 22 : 31;
        }
        Art.dog(dc, _id, gf, gx, foot, z * 2, true, _mood == 2 && _end == 0 ? 0xFFB0A8 : null);
        var lead = Art.w * 34 / 100 + slide + (_tug > 0 ? -z : 0);
        if (_end == 0) {
            var ry = foot - 6 * z;
            // its mouth: low while it pulls, high while it growls
            var ex = gx - (_mood == 2 ? 21 : 18) * z;
            var ey = foot - (_mood == 2 ? 29 : 6) * z;
            dc.setPenWidth(z + 4);
            dc.setColor(Art.INK, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(lead + 9 * z, ry, ex, ey);
            dc.setPenWidth(z);
            dc.setColor(0xD8A860, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(lead + 9 * z, ry, ex, ey);
            dc.setPenWidth(1);
        }
        for (var i = _team.size() - 1; i >= 0; i--) {
            var f = _end == 1 ? 2 + (t / 4 + i) % 2 : (_end == 2 ? 10 : 15);
            Art.dog(dc, _team[i], f, lead - i * 9 * z, foot + i * z, z, false, null);
        }

        dc.setColor(Art.INK, Art.INK);
        dc.fillRectangle(0, y, Art.w, Art.h - y);
        if (_end == 0) {
            Art.pill(dc, Art.h * 12 / 100, Art.s(_mood == 0 ? Rez.Strings.Pull : Rez.Strings.Hold),
                _mood == 0 ? Art.LEAF : (_mood == 1 ? Art.AMBER : Art.ROSE));
            Art.bar(dc, y + Art.h / 20, Art.w * 6 / 10, _pos / 1000.0, _mood == 2 ? Art.ROSE : Art.LEAF);
            Art.text(dc, Art.w / 2, y + Art.h / 10, Art.small, Art.CREAM, Giant.name());
        } else {
            Art.text(dc, Art.w / 2, y + Art.h / 20, Art.medium, Art.AMBER, Art.s(_end == 1 ? Rez.Strings.GiantWin : Rez.Strings.GiantLose));
            if (_end == 1) {
                Art.text(dc, Art.w / 2, y + Art.h / 7, Art.small, Art.LEAF, _new ? Art.s(Rez.Strings.Joined) : "+" + Save.GIANT_BONES + " " + Art.s(Rez.Strings.Bones));
            } else {
                Art.text(dc, Art.w / 2, y + Art.h / 7, Art.small, Art.SOFT, Art.s(Rez.Strings.TryAgain));
            }
        }
    }

    function press() as Void {
        if (_end > 0) {
            if (t > 12) {
                Nav.pop();
                if (_end == 1) {
                    Nav.push(new CardScene(_id));
                }
            }
            return;
        }
        if (_mood == 2) {
            _pos -= 90;
        } else {
            _pos += _power;
        }
        _tug = 2;
        judge();
    }

    function move(d as Number) as Void {
        press();
    }
}
