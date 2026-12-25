import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// One of your dogs, pottering about on the home screen.
class Pal {
    // what a dog can be up to: frames, ticks per frame, art pixels moved per tick, shortest stay
    const ACTS = [
        [[0, 0, 0, 0, 1], 5, 0, 30],     // sits
        [[4, 5, 6, 5], 2, 1, 30],        // walks
        [[16, 17, 18, 19], 1, 3, 14],    // runs
        [[31, 30, 31, 12], 3, 0, 24],    // sniffs
        [[10, 11], 8, 0, 30],            // lies
        [[8, 9], 8, 0, 50],              // sleeps
        [[15, 7], 5, 0, 20],             // play bow and hop
        [[20, 21], 2, 0, 24],            // digs
        [[31, 22], 3, 0, 12],            // barks
        [[0, 23, 23, 23], 6, 0, 24],     // howls
        [[24, 25], 3, 0, 20],            // begs
        [[26, 27], 2, 0, 16],            // scratches
        [[28, 29], 4, 0, 24],            // rolls over
        [[2, 3], 4, 0, 24]               // is petted
    ];
    const PETTED = 13;
    const ODDS = [0, 0, 0, 1, 1, 1, 1, 2, 2, 3, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];

    var id as Number;
    var x as Number; // art pixels from the left
    var lane as Number;
    var act as Number = 0;
    var t as Number = 0;
    var stay as Number;
    var flip as Boolean;

    function initialize(dog as Number, place as Number, row as Number) {
        id = dog;
        x = place;
        lane = row;
        flip = Art.rnd(2) == 1;
        stay = 5 + Art.rnd(25);
    }

    function start(a as Number) as Void {
        act = a;
        t = 0;
        stay = ACTS[a][3] as Number;
        if (a != PETTED) {
            stay += Art.rnd(20);
        }
    }

    function tick() as Void {
        t++;
        var pace = ACTS[act][2] as Number;
        if (pace > 0) {
            x += flip ? -pace : pace;
            var right = Art.w / Art.z - 14;
            if (x < 14) {
                x = 14;
                flip = false;
            } else if (x > right) {
                x = right;
                flip = true;
            }
        }
        if (t >= stay) {
            start(ODDS[Art.rnd(ODDS.size())]);
        }
    }

    function frame() as Number {
        var f = ACTS[act][0] as Array<Number>;
        return f[t / (ACTS[act][1] as Number) % f.size()];
    }
}

// Home: your favourite and a few more of the pack, out together in the current region.
class HomeScene extends Scene {
    private var _pals as Array<Pal> = [] as Array<Pal>;
    private var _from as Number = -1;

    function initialize() {
        Scene.initialize();
    }

    // A new mix of dogs whenever the pack or the favourite changes.
    private function gather() as Void {
        _from = Save.total * 1000 + Save.buddy;
        var others = [] as Array<Number>;
        for (var id = 0; id < Data.DOGS; id++) {
            if (id != Save.buddy && Save.hasMet(id)) {
                others.add(id);
            }
        }
        _pals = [] as Array<Pal>;
        for (var lane = 0; lane < 5; lane++) {
            var id = Save.buddy;
            if (lane != 3) {
                if (others.size() == 0) {
                    continue;
                }
                id = others[Art.rnd(others.size())];
                others.remove(id);
            }
            _pals.add(new Pal(id, [24, 70, 40, 52, 78][lane], lane));
        }
    }

    function tick() as Void {
        Scene.tick();
        if (_from != Save.total * 1000 + Save.buddy) {
            gather();
        }
        // now and then the whole pack goes wild
        if (_pals.size() > 2 && Art.rnd(400) == 0) {
            for (var i = 0; i < _pals.size(); i++) {
                _pals[i].start(2);
            }
            Nav.say("ZOOMIES!");
        }
        for (var i = 0; i < _pals.size(); i++) {
            _pals[i].tick();
        }
        if (t % 50 == 0) {
            Save.sync();
        }
    }

    private function foot(p as Pal, line as Number) as Number {
        return line + (p.lane * 2 - 4) * Art.z;
    }

    function draw(dc as Dc) as Void {
        var y = Art.h * 7 / 10;
        var line = Art.scenery(dc, Save.region, 30, y);
        var petted = null;
        for (var i = 0; i < _pals.size(); i++) {
            var p = _pals[i];
            Art.dog(dc, p.id, p.frame(), p.x * Art.z, foot(p, line), Art.z, p.flip, null);
            if (Save.isStar(p.id)) {
                Art.sparkle(dc, p.x * Art.z, foot(p, line), t + i * 3);
            }
            if (p.act == p.PETTED) {
                petted = p;
            }
        }
        if (petted instanceof Pal) {
            Art.hearts(dc, Art.h / 11, Save.hearts(petted.id), 5, 9);
            Art.label(dc, Art.h / 8, Art.small, Dogs.name(petted.id));
        } else {
            var c = System.getClockTime();
            Art.label(dc, Art.h / 22, Art.medium, c.hour.format("%d") + ":" + c.min.format("%02d"));
            Art.label(dc, Art.h / 22 + dc.getFontHeight(Art.medium) - 4, Art.small, Art.regionName(Save.region));
        }

        dc.setColor(Art.INK, Art.INK);
        dc.fillRectangle(0, y, Art.w, Art.h - y);
        Art.bar(dc, y + Art.h / 30, Art.w / 2, Save.walked.toFloat() / Save.STEPS_PER_TRAIL, Art.LEAF);
        Art.text(dc, Art.w / 2, y + Art.h / 15, Art.small, Art.SOFT, Save.walked + " / " + Save.STEPS_PER_TRAIL + " " + Art.s(Rez.Strings.Steps));
        if (Save.teamBack()) {
            Art.pill(dc, Art.h * 9 / 10, Art.s(Rez.Strings.TeamBack), Art.LEAF);
        } else if (Save.trails > 0) {
            Art.pill(dc, Art.h * 9 / 10, Art.s(Rez.Strings.Meet) + "  x" + Save.trails, Art.AMBER);
        } else {
            Art.text(dc, Art.w / 2, Art.h * 9 / 10 - dc.getFontHeight(Art.small) / 2, Art.small, Art.CREAM, Art.s(Rez.Strings.NoTrail));
        }
    }

    function press() as Void {
        if (Save.teamBack()) {
            Nav.push(new AwayScene());
        } else if (Save.trails > 0) {
            Save.trails--;
            var id = Dogs.pick(Save.region);
            Nav.push(new MeetScene(id));
        }
    }

    function move(d as Number) as Void {
        Nav.push(new MenuScene());
    }

    // Tap a dog to pet it, the button below to meet a new one.
    function tap(x as Number, y as Number) as Void {
        if (y > Art.h * 7 / 10) {
            press();
            return;
        }
        var best = null;
        var near = 16 * Art.z;
        for (var i = 0; i < _pals.size(); i++) {
            if (_pals[i].act == _pals[i].PETTED) {
                _pals[i].start(0);
            }
            var d = (_pals[i].x * Art.z - x).abs();
            if (d <= near) {
                near = d;
                best = _pals[i];
            }
        }
        if (best instanceof Pal) {
            best.start(best.PETTED);
            if (Save.pets < Save.PETS_PER_DAY) {
                Save.pets++;
                Save.progress(2, 1);
                Save.addBond(best.id, 1);
            }
        }
    }
}

// A dog on the trail thinks of a ball, a treat or a trick. Press while the same picture is lit.
class MeetScene extends Scene {
    private var _id as Number;
    private var _phase as Number = 0; // 0 arrives, 1 asks, 2 reacts, 3 joined, 4 leaves, 5 one more try?
    private var _wish as Number;
    private var _good as Number = 0;
    private var _bad as Number = 0;
    private var _hit as Boolean = false;
    private var _pace as Number;
    private var _known as Boolean;
    private var _star as Boolean;

    function initialize(id as Number) {
        Scene.initialize();
        _id = id;
        _wish = Art.rnd(3);
        _pace = 9 - Dogs.rarity(id);
        _known = Save.hasMet(id);
        _star = Art.rnd(Save.STAR_ODDS) == 0;
    }

    private function go(p as Number) as Void {
        _phase = p;
        t = 0;
    }

    private function lit() as Number {
        return t / (_pace - _good) % 3;
    }

    function tick() as Void {
        Scene.tick();
        if (_phase == 0 && t >= 24) {
            go(1);
        } else if (_phase == 2 && t >= 12) {
            if (_good == 3) {
                Save.meet(_id);
                if (_star) {
                    Save.addStar(_id);
                }
                Save.progress(0, 1);
                Save.addBond(_id, 3);
                go(3);
            } else if (_bad == 3) {
                go(Save.bones >= Save.RETRY_COST ? 5 : 4);
            } else {
                _wish = (_wish + 1 + Art.rnd(2)) % 3;
                go(1);
            }
        } else if (_phase == 5 && t >= 60) {
            go(4);
        } else if (_phase == 4 && t >= 40) {
            Nav.pop();
        }
    }

    function draw(dc as Dc) as Void {
        var y = Art.h * 66 / 100;
        var foot = Art.scenery(dc, Save.region, 40, y);
        var x = Art.w / 2;
        var frame = (t % 24 < 2) ? 1 : 0;
        var flip = false;
        if (_phase == 0) {
            x += (24 - t) * Art.w / 36;
            frame = Art.WALK[t / 2 % 4];
            flip = true;
        } else if (_phase == 2) {
            var glad = [[18, 7], [12, 13], [24, 25]][_wish] as Array<Number>;
            frame = _hit ? glad[t / 3 % 2] : 0;
            flip = !_hit;
        } else if (_phase == 3) {
            frame = [2, 3, 2, 3, 28, 29, 28, 29, 15, 7, 15, 7][t / 4 % 12];
        } else if (_phase == 4) {
            x += t * Art.w / 36;
            frame = Art.WALK[t / 2 % 4];
        }
        Art.dog(dc, _id, frame, x, foot, Art.z, flip, null);
        if (_star) {
            Art.sparkle(dc, x, foot, t);
        }

        dc.setColor(Art.INK, Art.INK);
        dc.fillRectangle(0, y, Art.w, Art.h - y);
        var mid = (y + Art.h) / 2;
        if (_phase == 1 || _phase == 2) {
            bubble(dc, foot - 31 * Art.z);
            Art.hearts(dc, Art.h / 12, _good, 3, 11);
            var gap = Art.w / 5;
            for (var i = 0; i < 3; i++) {
                var ix = Art.w / 2 + (i - 1) * gap;
                var on = (_phase == 1) ? i == lit() : (_hit && i == _wish);
                dc.setColor(on ? Art.CREAM : Art.PANEL, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(ix, y + Art.h / 8, Art.w / 12);
                if (on) {
                    dc.setColor(Art.INK, Graphics.COLOR_TRANSPARENT);
                    dc.fillCircle(ix, y + Art.h / 8, Art.w / 12 - 4);
                }
                Art.icon(dc, wishIcon(i), ix, y + Art.h / 8);
            }
            for (var i = 0; i < 3; i++) {
                dc.setColor(i < 3 - _bad ? Art.AMBER : Art.PANEL, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(Art.w / 2 + (i - 1) * 18, Art.h * 95 / 100, 5);
            }
            Art.text(dc, Art.w / 2, Art.h * 86 / 100, Art.small, Art.SOFT, Art.s(Rez.Strings.Match));
        } else if (_phase == 3) {
            var lines = Art.wrap(dc, Dogs.name(_id), Art.medium, Art.w * 74 / 100);
            var ly = mid - (lines.size() * 34 + 30) / 2 - 6;
            for (var i = 0; i < lines.size(); i++) {
                Art.text(dc, Art.w / 2, ly + i * 34, Art.medium, Art.AMBER, lines[i]);
            }
            Art.text(dc, Art.w / 2, ly + lines.size() * 34 + 2, Art.small, Art.CREAM, Art.s(_star ? Rez.Strings.Star : (_known ? Rez.Strings.Again : Rez.Strings.Joined)));
        } else if (_phase == 5) {
            Art.text(dc, Art.w / 2, mid - 58, Art.medium, Art.CREAM, Art.s(Rez.Strings.Retry));
            Art.pill(dc, mid + 12, Save.RETRY_COST + " / " + Save.bones + " " + Art.s(Rez.Strings.Bones), Art.AMBER);
        } else if (_phase == 4) {
            Art.text(dc, Art.w / 2, mid - 24, Art.medium, Art.CREAM, Art.s(Rez.Strings.Left));
        }
    }

    private function wishIcon(i as Number) as ResourceId {
        return [Rez.Drawables.Ic_fetch, Rez.Drawables.Ic_treat, Rez.Drawables.Ic_trick][i];
    }

    private function bubble(dc as Dc, cy as Number) as Void {
        var x = Art.w / 2 + 13 * Art.z;
        dc.setColor(Art.CREAM, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, cy, 34);
        dc.fillCircle(x - 30, cy + 34, 8);
        dc.setColor(0x4C4480, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, cy, 30);
        Art.icon(dc, wishIcon(_wish), x, cy);
    }

    function press() as Void {
        if (_phase == 1) {
            _hit = lit() == _wish;
            if (_hit) {
                _good++;
                Art.buzz();
            } else {
                _bad++;
            }
            go(2);
        } else if (_phase == 5 && t > 10) {
            Save.bones -= Save.RETRY_COST;
            _bad = 2;
            go(1);
        } else if (_phase == 3 && t > 5) {
            Nav.pop();
            Nav.push(new CardScene(_id));
        }
    }
}

// Three throws with your dog. Stop the marker on the green part of the bar.
class FetchScene extends Scene {
    private var _phase as Number = 0; // 0 aim, 1 run out, 2 run back, 3 result
    private var _goal as Number = 50;
    private var _power as Number = 0;
    private var _throws as Number = 0;
    private var _score as Number = 0;
    private var _won as Boolean = false;

    function initialize() {
        Scene.initialize();
        aim();
    }

    private function aim() as Void {
        _phase = 0;
        t = 0;
        _goal = 30 + Art.rnd(55);
    }

    private function marker() as Number {
        var p = t * (5 + _throws) % 200;
        return p > 100 ? 200 - p : p;
    }

    function tick() as Void {
        Scene.tick();
        if (_phase == 1 && t >= 16) {
            _phase = 2;
            t = 0;
        } else if (_phase == 2 && t >= 16) {
            _throws++;
            if (_throws < 3) {
                aim();
                return;
            }
            _phase = 3;
            t = 0;
            Save.addBond(Save.buddy, _score);
            _won = _score >= 5 && Save.fetches < Save.FETCH_PER_DAY && Save.trails < Save.MAX_TRAILS;
            if (_won) {
                Save.fetches++;
                Save.progress(4, 1);
                Save.trails++;
                Art.buzz();
            }
        }
    }

    function draw(dc as Dc) as Void {
        var y = Art.h * 7 / 10;
        var foot = Art.scenery(dc, Save.region, 20, y);
        var from = Art.w * 26 / 100;
        var reach = Art.w * (25 + _power / 3) / 100;
        var x = from;
        var ballX = from + 10 * Art.z;
        var ballY = foot - 10 * Art.z;
        var frame = (t % 24 < 2) ? 1 : 0;
        if (_phase == 1) {
            x = from + reach * t / 16;
            var p = Save.min(16, t * 2);
            ballX = from + reach * p / 16;
            ballY = foot - 2 * Art.z - (Math.sin(p * Math.PI / 16) * 26 * Art.z).toNumber();
            frame = Art.RUN[t % 4];
        } else if (_phase == 2) {
            x = from + reach * (16 - t) / 16;
            ballX = x - 11 * Art.z;
            frame = Art.RUN[t % 4];
        } else if (_phase == 3) {
            frame = 2 + t / 4 % 2;
        }
        Art.dog(dc, Save.buddy, frame, x, foot, Art.z, _phase == 2, null);
        dc.setColor(Art.INK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(ballX, ballY, 2 * Art.z + 2);
        dc.setColor(0xD4E44C, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(ballX, ballY, 2 * Art.z);
        Art.label(dc, Art.h / 14, Art.medium, _score + " / 9");

        dc.setColor(Art.INK, Art.INK);
        dc.fillRectangle(0, y, Art.w, Art.h - y);
        if (_phase == 3) {
            Art.text(dc, Art.w / 2, y + Art.h / 20, Art.medium, Art.AMBER, Art.s(_score >= 5 ? Rez.Strings.FetchOk : Rez.Strings.FetchLow));
            if (_won) {
                Art.text(dc, Art.w / 2, y + Art.h / 7, Art.small, Art.LEAF, Art.s(Rez.Strings.PlusTrail));
            }
            return;
        }
        var bw = Art.w * 6 / 10;
        var bx = (Art.w - bw) / 2;
        var by = y + Art.h / 12;
        Art.bar(dc, by, bw, 0.0, Art.LEAF);
        dc.setColor(0x4C9C74, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx + bw * (_goal - 14) / 100, by, bw * 28 / 100, Art.h / 40);
        dc.setColor(Art.LEAF, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx + bw * (_goal - 6) / 100, by, bw * 12 / 100, Art.h / 40);
        dc.setColor(Art.CREAM, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(bx + bw * (_phase == 0 ? marker() : _power) / 100 - 4, by - 9, 8, Art.h / 40 + 18, 4);
        Art.text(dc, Art.w / 2, y + Art.h / 6, Art.small, Art.SOFT, Art.s(Rez.Strings.Throw));
    }

    function press() as Void {
        if (_phase == 0) {
            _power = marker();
            var off = (_power - _goal).abs();
            _score += off <= 6 ? 3 : (off <= 14 ? 2 : (off <= 28 ? 1 : 0));
            _phase = 1;
            t = 0;
        } else if (_phase == 3 && t > 5) {
            Nav.pop();
        }
    }
}
