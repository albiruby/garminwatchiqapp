import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Lang;
import Toybox.Time;

// Progress. A "trail" is one chance to meet a dog: real steps earn them, a good game of fetch adds a few.
module Save {
    const KEY = "barkwood_1";
    const STEPS_PER_TRAIL = 500;
    const MAX_TRAILS = 30;
    const FETCH_PER_DAY = 5;
    const PETS_PER_DAY = 10;
    // dogs met in total before each region opens
    const OPENS = [0, 5, 10, 18, 26, 36, 48, 60, 75, 90, 110, 130, 150, 175];
    const HEARTS = [5, 15, 30, 60, 100];
    const RANKS = [0, 10, 30, 60, 120, 220, 350, 555];
    // goals: meet dogs, walk, pet, win a medal, find a trail with fetch, send a team out
    const GOALS = [2, 4000, 5, 1, 1, 1];
    const LURE_COST = 5;
    const RETRY_COST = 2;
    const MEDALS_PER_DAY = 5; // paid agility and zoomies runs together
    const GIANT_BONES = 10;
    const STAR_ODDS = 20;

    var met as Array<Number> = [] as Array<Number>;
    var bond as Dictionary = {};
    var perRegion as Array<Number> = [] as Array<Number>;
    var total as Number = 0;
    var region as Number = 0;
    var buddy as Number = Data.STARTER;
    var trails as Number = 3;
    var walked as Number = 0; // steps towards the next trail
    var day as Number = 0;
    var daySteps as Number = 0;
    var fetches as Number = 0;
    var pets as Number = 0;
    var bones as Number = 3;
    var lure as Boolean = false; // the next dog is a rare one
    var best as Number = 0; // agility medals won so far
    var medals as Number = 0; // paid runs today
    var wild as Number = 0; // best zoomies score
    var giant as Number = 0; // day the last giant was beaten
    var stars as Array<Number> = [] as Array<Number>; // star dogs, stored like met
    var done as Array<Number> = [0, 0, 0, 0, 0, 0] as Array<Number>;
    var trip as Array<Number> = [] as Array<Number>; // size, region, two types, steps left, three dogs

    function load() as Void {
        var d = Application.Storage.getValue(KEY);
        if (!(d instanceof Dictionary)) {
            d = {};
        }
        var m = d["met"];
        met = [] as Array<Number>;
        for (var i = 0; i <= Data.DOGS / 30; i++) {
            met.add((m instanceof Array && i < m.size()) ? m[i] as Number : 0);
        }
        bond = (d["bond"] instanceof Dictionary) ? d["bond"] as Dictionary : {};
        region = num(d, "region", 0);
        buddy = num(d, "buddy", Data.STARTER);
        trails = num(d, "trails", 3);
        walked = num(d, "walked", 0);
        day = num(d, "day", 0);
        daySteps = num(d, "daySteps", 0);
        fetches = num(d, "fetches", 0);
        pets = num(d, "pets", 0);
        bones = num(d, "bones", 3);
        lure = num(d, "lure", 0) == 1;
        best = num(d, "best", 0);
        medals = num(d, "medals", 0);
        done = list(d, "done", 6);
        trip = list(d, "trip", 8);
        wild = num(d, "wild", 0);
        giant = num(d, "giant", 0);
        stars = list(d, "stars", met.size());
        while (stars.size() < met.size()) {
            stars.add(0);
        }
        if (done.size() == 0) {
            done = [0, 0, 0, 0, 0, 0] as Array<Number>;
        }
        met[Data.STARTER / 30] |= 1 << (Data.STARTER % 30);
        count();
        sync();
    }

    function num(d as Dictionary, k as String, other as Number) as Number {
        var v = d[k];
        return (v instanceof Number) ? v : other;
    }

    // A saved list, or an empty one when it does not have the expected length
    function list(d as Dictionary, k as String, n as Number) as Array<Number> {
        var v = d[k];
        return (v instanceof Array && v.size() == n) ? v as Array<Number> : [] as Array<Number>;
    }

    function store() as Void {
        Application.Storage.setValue(KEY, {
            "met" => met, "bond" => bond, "region" => region, "buddy" => buddy, "trails" => trails, "walked" => walked,
            "day" => day, "daySteps" => daySteps, "fetches" => fetches, "pets" => pets,
            "bones" => bones, "lure" => lure ? 1 : 0, "best" => best, "medals" => medals, "done" => done, "trip" => trip,
            "wild" => wild, "giant" => giant, "stars" => stars
        } as Dictionary<Application.PropertyKeyType, Application.PropertyValueType>);
    }

    function count() as Void {
        total = 0;
        perRegion = [] as Array<Number>;
        for (var r = 0; r < Data.REGIONS; r++) {
            var n = 0;
            for (var i = Data.FIRST[r]; i < Data.FIRST[r + 1]; i++) {
                if (hasMet(i)) {
                    n++;
                }
            }
            perRegion.add(n);
            total += n;
        }
    }

    function hasMet(id as Number) as Boolean {
        return (met[id / 30] & (1 << (id % 30))) != 0;
    }

    function meet(id as Number) as Void {
        if (!hasMet(id)) {
            met[id / 30] |= 1 << (id % 30);
            perRegion[Dogs.regionOf(id)]++;
            var was = rank();
            total++;
            if (rank() > was) {
                Nav.say(Art.rankName(rank()));
            }
        }
    }

    function isOpen(r as Number) as Boolean {
        return total >= OPENS[r];
    }

    function addBond(id as Number, n as Number) as Void {
        var v = bond[id];
        bond[id] = ((v instanceof Number) ? v : 0) + n;
    }

    function hearts(id as Number) as Number {
        var v = bond[id];
        var n = 0;
        while (v instanceof Number && n < HEARTS.size() && v >= HEARTS[n]) {
            n++;
        }
        return n;
    }

    function dayOf(m as Time.Moment) as Number {
        var g = Time.Gregorian.info(m, Time.FORMAT_SHORT);
        return (g.year as Number) * 372 + (g.month as Number) * 31 + (g.day as Number);
    }

    // Turns the steps walked since the last look into trails, days with the app closed included.
    function sync() as Void {
        var now = dayOf(Time.now());
        var info = ActivityMonitor.getInfo();
        var s = (info.steps != null) ? info.steps as Number : 0;
        var gained = 0;
        if (day == 0) {
            day = now;
        } else if (now != day) {
            var past = ActivityMonitor.getHistory();
            for (var i = 0; i < past.size(); i++) {
                var h = past[i];
                if (h.startOfDay != null && h.steps != null) {
                    var d = dayOf(h.startOfDay as Time.Moment);
                    if (d == day) {
                        gained += max(0, (h.steps as Number) - daySteps);
                    } else if (d > day && d < now) {
                        gained += h.steps as Number;
                    }
                }
            }
            gained += s;
            day = now;
            fetches = 0;
            pets = 0;
            medals = 0;
            done = [0, 0, 0, 0, 0, 0] as Array<Number>;
        } else {
            gained = max(0, s - daySteps);
        }
        progress(1, s - done[1]);
        daySteps = s;
        if (trip.size() > 0) {
            trip[4] = max(0, trip[4] - gained);
        }
        walked += gained;
        trails = min(MAX_TRAILS, trails + walked / STEPS_PER_TRAIL);
        walked = walked % STEPS_PER_TRAIL;
    }

    function rank() as Number {
        var n = 0;
        while (n + 1 < RANKS.size() && total >= RANKS[n + 1]) {
            n++;
        }
        return n;
    }

    // Which of the six goals is number i today
    function goal(i as Number) as Number {
        return (day + i * (1 + day % 2)) % 6;
    }

    function progress(g as Number, n as Number) as Void {
        var before = done[g];
        done[g] = before + n;
        if (before < GOALS[g] && done[g] >= GOALS[g] && (goal(0) == g || goal(1) == g || goal(2) == g)) {
            bones += 3;
            Nav.say(Art.s(Rez.Strings.GoalDone));
        }
    }

    function setOff(offer as Array<Number>, team as Array<Number>) as Void {
        trip = [offer[0], offer[1], offer[2], offer[3], Outing.STEPS[offer[0]], team[0], team[1], team[2]] as Array<Number>;
        progress(5, 1);
        store();
    }

    function teamBack() as Boolean {
        return trip.size() > 0 && trip[4] <= 0;
    }

    // Pays out a finished outing: [bones, trails]
    function welcome() as Array<Number> {
        var team = [trip[5], trip[6], trip[7]] as Array<Number>;
        var m = Outing.matches(trip, team);
        var got = [Outing.BONES[trip[0]] + m * 2, Outing.TRAILS[trip[0]]] as Array<Number>;
        bones += got[0];
        trails = min(MAX_TRAILS, trails + got[1]);
        if (trip[0] == 2 && m == 2) {
            lure = true;
        }
        for (var i = 0; i < 3; i++) {
            if (team[i] >= 0) {
                addBond(team[i], 5);
            }
        }
        trip = [] as Array<Number>;
        store();
        return got;
    }

    function medal(n as Number) as Void {
        best++;
        progress(3, 1);
        addBond(buddy, n);
        pay(n);
    }

    // Bones for a run, a few times a day. Returns what was paid.
    function pay(n as Number) as Number {
        if (n <= 0 || medals >= MEDALS_PER_DAY) {
            return 0;
        }
        medals++;
        bones += n;
        return n;
    }

    // The giant joins the pack
    function beatGiant(id as Number) as Void {
        if (giant != day) {
            giant = day;
            bones += GIANT_BONES;
            addBond(id, 10);
        }
        meet(id);
        store();
    }

    function isStar(id as Number) as Boolean {
        return (stars[id / 30] & (1 << (id % 30))) != 0;
    }

    function addStar(id as Number) as Void {
        stars[id / 30] |= 1 << (id % 30);
    }

    // Kind of dog without loading the region tables one after another
    function kind(id as Number) as Number {
        return Data.KINDS.substring(id, id + 1).toNumber() as Number;
    }

    function max(a as Number, b as Number) as Number {
        return a > b ? a : b;
    }

    function min(a as Number, b as Number) as Number {
        return a < b ? a : b;
    }
}

// Breed facts. One region's table is kept in memory at a time.
module Dogs {
    var _r as Number = -1;
    var _table as Dictionary = {};

    function regionOf(id as Number) as Number {
        var r = 0;
        while (id >= Data.FIRST[r + 1]) {
            r++;
        }
        return r;
    }

    function fact(id as Number, key as String) {
        var r = regionOf(id);
        if (r != _r) {
            _table = Application.loadResource(Data.regionJson(r)) as Dictionary;
            _r = r;
        }
        return (_table[key] as Array)[id - Data.FIRST[r]];
    }

    function name(id as Number) as String {
        return fact(id, "n") as String;
    }

    function rarity(id as Number) as Number {
        return fact(id, "r") as Number;
    }

    // Dogs of a region not met yet, each as often as its rarity weighs
    function pool(r as Number, weights as Array<Number>) as Array<Number> {
        var out = [] as Array<Number>;
        for (var id = Data.FIRST[r]; id < Data.FIRST[r + 1]; id++) {
            if (!Save.hasMet(id)) {
                var n = weights[rarity(id)];
                for (var k = 0; k < n; k++) {
                    out.add(id);
                }
            }
        }
        return out;
    }

    // A dog not met yet, well-known breeds first; any dog once all are met.
    // A lure brings a rare one, and is kept while this region has none left.
    function pick(r as Number) as Number {
        if (Save.lure) {
            var rare = pool(r, [0, 0, 1] as Array<Number>);
            if (rare.size() > 0) {
                Save.lure = false;
                return rare[Art.rnd(rare.size())];
            }
        }
        var any = pool(r, [6, 3, 1] as Array<Number>);
        if (any.size() == 0) {
            return Data.FIRST[r] + Art.rnd(Data.FIRST[r + 1] - Data.FIRST[r]);
        }
        return any[Art.rnd(any.size())];
    }
}
