import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Rows on a dark page, the chosen one in the middle.
class RowsScene extends Scene {
    var sel as Number = 0;

    function initialize() {
        Scene.initialize();
    }

    function size() as Number {
        return 0;
    }

    function row(i as Number) as Array { // [icon or null, title, line below, open]
        return [];
    }

    function open(i as Number) as Void {
    }

    function draw(dc as Dc) as Void {
        var rh = Art.h / 5;
        for (var k = -1; k <= 1; k++) {
            var i = sel + k;
            if (i < 0 || i >= size()) {
                continue;
            }
            var r = row(i);
            var cy = Art.h / 2 + k * rh;
            var x = Art.w * (k == 0 ? 10 : 15) / 100;
            if (k == 0) {
                dc.setColor(Art.PANEL, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(Art.w * 4 / 100, cy - rh / 2 + 3, Art.w * 92 / 100, rh - 6, 20);
            }
            if (r[0] != null) {
                Art.icon(dc, r[0] as ResourceId, x + 22, cy);
                x += 60;
            }
            var lh = dc.getFontHeight(Art.medium);
            dc.setColor(!(r[3] as Boolean) ? 0x7C74A0 : (k == 0 ? Art.CREAM : Art.SOFT), Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, cy - lh + 5, Art.medium, r[1] as String, Graphics.TEXT_JUSTIFY_LEFT);
            dc.setColor(k == 0 && r[3] as Boolean ? Art.AMBER : 0x7C74A0, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, cy + 2, Art.small, r[2] as String, Graphics.TEXT_JUSTIFY_LEFT);
        }
        // more rows this way
        for (var d = -1; d <= 1; d += 2) {
            if (sel + 2 * d >= 0 && sel + 2 * d < size()) {
                var ty = Art.h / 2 + d * Art.h * 39 / 100;
                dc.setColor(Art.SOFT, Graphics.COLOR_TRANSPARENT);
                dc.fillPolygon([[Art.w / 2 - 12, ty], [Art.w / 2 + 12, ty], [Art.w / 2, ty + d * 12]]);
            }
        }
    }

    function press() as Void {
        open(sel);
    }

    function move(d as Number) as Void {
        sel = (sel + d + size()) % size();
    }

    function tap(x as Number, y as Number) as Void {
        var k = (y * 5 / Art.h) - 2;
        var i = sel + k;
        if (k.abs() == 2) {
            move(k / 2);
        } else if (i >= 0 && i < size()) {
            sel = i;
            open(i);
        }
    }
}

class MenuScene extends RowsScene {
    function initialize() {
        RowsScene.initialize();
        sel = 1;
    }

    function size() as Number {
        return 10;
    }

    function row(i as Number) as Array {
        var bones = Save.bones + " " + Art.s(Rez.Strings.Bones);
        switch (i) {
            case 0:
                var sub = Art.s(Rez.Strings.OutingSub);
                if (Save.teamBack()) {
                    sub = Art.s(Rez.Strings.TeamBack);
                } else if (Save.trip.size() > 0) {
                    sub = Lang.format(Art.s(Rez.Strings.StepsLeft), [Save.trip[4]]);
                }
                return [Rez.Drawables.Ic_outing, Art.s(Rez.Strings.MenuOuting), sub, true];
            case 1:
                return [Rez.Drawables.Ic_zoom, "Zoomies", Lang.format(Art.s(Rez.Strings.Record), [Save.wild]), true];
            case 2:
                return [Rez.Drawables.Ic_giant, Art.s(Rez.Strings.MenuGiant), Save.giant == Save.day ? Art.s(Rez.Strings.GiantDone) : Giant.name(), true];
            case 3:
                return [Rez.Drawables.Ic_agility, Art.s(Rez.Strings.MenuAgility), Dogs.name(Save.buddy), true];
            case 4:
                return [Rez.Drawables.Ic_goals, Art.s(Rez.Strings.MenuGoals), bones, true];
            case 5:
                return [Rez.Drawables.Ic_book, Art.s(Rez.Strings.MenuBook), Save.total + " / " + Data.DOGS + "  " + Art.rankName(Save.rank()), true];
            case 6:
                return [Rez.Drawables.Ic_pack, Art.s(Rez.Strings.MenuPack), Dogs.name(Save.buddy), true];
            case 7:
                return [Rez.Drawables.Ic_map, Art.s(Rez.Strings.MenuMap), Art.regionName(Save.region), true];
            case 8:
                return [Rez.Drawables.Ic_fetch, Art.s(Rez.Strings.MenuFetch), Art.s(Rez.Strings.PlusTrail) + "  " + Save.fetches + " / " + Save.FETCH_PER_DAY, true];
            default:
                return [Rez.Drawables.Ic_bone, Art.s(Rez.Strings.MenuLure), Save.lure ? Art.s(Rez.Strings.RareLead)
                    : Save.bones + " / " + Save.LURE_COST + " " + Art.s(Rez.Strings.Bones), Save.lure || Save.bones >= Save.LURE_COST];
        }
    }

    function open(i as Number) as Void {
        if (i == 0) {
            Nav.push(Save.trip.size() > 0 ? new AwayScene() : new OutingsScene());
        } else if (i == 1) {
            Nav.push(new ZoomiesScene());
        } else if (i == 2) {
            if (Save.giant != Save.day) {
                Nav.push(new GiantScene());
            }
        } else if (i == 3) {
            Nav.push(new AgilityScene());
        } else if (i == 4) {
            Nav.push(new GoalsScene());
        } else if (i == 5 || i == 7) {
            Nav.push(new RegionsScene(i == 5));
        } else if (i == 6) {
            var mine = [] as Array<Number>;
            for (var id = 0; id < Data.DOGS; id++) {
                if (Save.hasMet(id)) {
                    mine.add(id);
                }
            }
            Nav.push(new GridScene(Art.s(Rez.Strings.MenuPack), mine));
        } else if (i == 8) {
            Nav.push(new FetchScene());
        } else if (!Save.lure && Save.bones >= Save.LURE_COST) {
            Save.bones -= Save.LURE_COST;
            Save.lure = true;
            Save.store();
        }
    }
}

// The 14 regions, either to travel to or to read about.
class RegionsScene extends RowsScene {
    private var _book as Boolean;

    function initialize(book as Boolean) {
        RowsScene.initialize();
        _book = book;
        sel = Save.region;
    }

    function size() as Number {
        return Data.REGIONS;
    }

    function row(i as Number) as Array {
        var sub = Save.perRegion[i] + " / " + (Data.FIRST[i + 1] - Data.FIRST[i]);
        var ok = _book || Save.isOpen(i);
        if (!ok) {
            sub = Lang.format(Art.s(Rez.Strings.NeedDogs), [Save.OPENS[i]]);
        } else if (!_book && i == Save.region) {
            sub = Art.s(Rez.Strings.Here);
        }
        return [null, Art.regionName(i), sub, ok];
    }

    function open(i as Number) as Void {
        if (_book) {
            var ids = [] as Array<Number>;
            for (var id = Data.FIRST[i]; id < Data.FIRST[i + 1]; id++) {
                ids.add(id);
            }
            Nav.push(new GridScene(Art.regionName(i), ids));
        } else if (Save.isOpen(i)) {
            Save.region = i;
            Nav.home();
        }
    }
}

// Nine dogs to a page. Breeds not met yet are shadows.
class GridScene extends Scene {
    private var _title as String;
    var ids as Array<Number>;
    var cur as Number = 0;

    function initialize(title as String, dogs as Array<Number>) {
        Scene.initialize();
        _title = title;
        ids = dogs;
    }

    private function cw() as Number {
        return 28 * (Art.z - 1) + 4;
    }

    private function ch() as Number {
        return 24 * (Art.z - 1) + 4;
    }

    private function top() as Number {
        return Art.h * 47 / 100 - ch() * 3 / 2;
    }

    function draw(dc as Dc) as Void {
        var page = cur / 9;
        Art.text(dc, Art.w / 2, top() - dc.getFontHeight(Art.small) - 4, Art.small, Art.AMBER, _title);
        for (var k = 0; k < 9 && page * 9 + k < ids.size(); k++) {
            var id = ids[page * 9 + k];
            var cx = Art.w / 2 + (k % 3 - 1) * cw();
            var y = top() + k / 3 * ch();
            var on = page * 9 + k == cur;
            dc.setColor(on ? 0x7468B0 : 0x3C3464, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(cx - cw() / 2 + 1, y + 1, cw() - 2, ch() - 2, 12);
            var seen = Save.hasMet(id);
            Art.dog(dc, id, on && seen ? 2 + t / 4 % 2 : 0, cx, y + ch() - 3, Art.z - 1, false, seen ? null : 0x000000);
        }
        var y = top() + 3 * ch() + 2;
        var id = ids[cur];
        var name = Save.hasMet(id) ? Dogs.name(id) : Art.s(Rez.Strings.NotMet);
        var lines = Art.wrap(dc, name, Art.small, Art.w * 72 / 100);
        for (var i = 0; i < lines.size(); i++) {
            Art.text(dc, Art.w / 2, y + i * 24, Art.small, Art.CREAM, lines[i]);
        }
        if (lines.size() == 1) {
            Art.text(dc, Art.w / 2, y + 26, Art.small, 0x7C74A0, (page + 1) + " / " + ((ids.size() + 8) / 9));
        }
    }

    function press() as Void {
        Nav.push(new CardScene(ids[cur]));
    }

    function move(d as Number) as Void {
        cur = (cur + d + ids.size()) % ids.size();
    }

    function swipe(d as Number) as Void {
        var pages = (ids.size() + 8) / 9;
        cur = (cur / 9 + d + pages) % pages * 9;
    }

    function tap(x as Number, y as Number) as Void {
        var c = (x - Art.w / 2 + cw() * 3 / 2) / cw();
        var r = (y - top()) / ch();
        var i = cur / 9 * 9 + r * 3 + c;
        if (y >= top() && c >= 0 && c < 3 && r < 3 && i < ids.size()) {
            cur = i;
            press();
        }
    }
}

// One breed at home.
class CardScene extends Scene {
    private var _id as Number;

    function initialize(id as Number) {
        Scene.initialize();
        _id = id;
    }

    function draw(dc as Dc) as Void {
        var seen = Save.hasMet(_id);
        var r = Dogs.regionOf(_id);
        var y = Art.h * 55 / 100;
        var foot = Art.scenery(dc, r, 70, y);
        // a little show of everything the dog can do: two frames each
        var show = [0, 1, 2, 3, 24, 25, 15, 7, 20, 21, 31, 22, 0, 23, 26, 27, 28, 29, 10, 11, 8, 9];
        var pose = show[t / 24 % 11 * 2 + t / 4 % 2];
        Art.dog(dc, _id, seen ? pose : 0, Art.w / 2, foot, Art.z, false, seen ? null : 0x000000);
        if (Save.isStar(_id)) {
            Art.sparkle(dc, Art.w / 2, foot, t);
        }
        dc.setColor(Art.INK, Art.INK);
        dc.fillRectangle(0, y, Art.w, Art.h - y);
        if (seen) {
            Art.hearts(dc, Art.h / 12, Save.hearts(_id), 5, 9);
        }
        var lines = Art.wrap(dc, seen ? Dogs.name(_id) : Art.s(Rez.Strings.NotMet), Art.medium, Art.w * 86 / 100);
        var ly = y + Art.h / 50;
        for (var i = 0; i < lines.size(); i++) {
            Art.text(dc, Art.w / 2, ly, Art.medium, Art.AMBER, lines[i]);
            ly += 34;
        }
        var fci = Dogs.fact(_id, "f") as Number;
        var line = Art.typeName(Dogs.fact(_id, "t") as Number) + (fci > 0 ? ", FCI " + fci : "");
        Art.text(dc, Art.w / 2, ly, Art.small, Art.CREAM, line);
        if (lines.size() == 1) {
            Art.text(dc, Art.w / 2, ly + 28, Art.small, Art.SOFT, Art.regionName(r));
        }
        if (seen && _id == Save.buddy) {
            Art.text(dc, Art.w / 2, Art.h * 88 / 100 - 15, Art.small, Art.LEAF, Art.s(Rez.Strings.OnWalk));
        } else if (seen) {
            Art.pill(dc, Art.h * 88 / 100, Art.s(Rez.Strings.WalkWith), Art.LEAF);
        }
    }

    function press() as Void {
        if (Save.hasMet(_id) && _id != Save.buddy) {
            Save.buddy = _id;
            Nav.home();
        }
    }
}
