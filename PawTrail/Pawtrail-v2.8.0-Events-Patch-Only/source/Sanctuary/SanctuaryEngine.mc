import Toybox.Attention;
import Toybox.Lang;
import Toybox.Math;

// Main 15 FPS Sanctuary Simulation Coordinator (v2.8 Event Multiplier & Quest Tracking)
class SanctuaryEngine {
    var state as GameState;
    var catEntities as Array = [];
    var feeding as FeedingSystem;
    var play as PlaySystem;

    var particles as Array = [];
    var toastText as String = "";
    var toastTimer as Float = 0.0;
    var selectedDock as Number = 0;

    var screenW as Number = 390;
    var screenH as Number = 390;
    var tickCount as Number = 0;

    function initialize(st as GameState) {
        state = st;
        feeding = new FeedingSystem();
        play = new PlaySystem();
        rebuildCats(390, 390);
        if (state.stepGoalToday) {
            showToast(L.s(Rez.Strings.ToastStepGoal));
            spawnParticle(150.0, 140.0, "*", 0xFFE066);
            spawnParticle(230.0, 150.0, "*", 0x99F0C8);
        }
    }

    function rebuildCats(w as Number, h as Number) as Void {
        screenW = w;
        screenH = h;
        catEntities = [];
        var activeList = state.getActiveCats();
        var startPlats = [PlatformGraph.P_FLOOR, PlatformGraph.P_WINDOW, PlatformGraph.P_TREE_LOW, PlatformGraph.P_LEFT_SHELF];
        for (var i = 0; i < activeList.size(); i++) {
            var cDict = activeList[i] as Dictionary;
            var spPlat = startPlats[i % startPlats.size()] as Number;
            var ent = new CatEntity(cDict, spPlat, w, h, i);
            catEntities.add(ent);
        }
    }

    function showToast(msg as String) as Void {
        toastText = msg;
        toastTimer = 2.2;
    }

    function buzz() as Void {
        if (state.vibeEnabled && (Attention has :vibrate)) {
            Attention.vibrate([new Attention.VibeProfile(35, 45)]);
        }
    }

    function spawnParticle(px as Float, py as Float, txt as String, col as Number) as Void {
        if (particles.size() >= 10) {
            particles = particles.slice(1, particles.size());
        }
        particles.add({
            "x" => px,
            "y" => py,
            "vy" => -26.0,
            "txt" => txt,
            "col" => col,
            "t" => 1.1
        });
    }

    function actionFeed() as Void {
        var res = feeding.placeBowl(state, screenW, screenH);
        if (res == 0) {
            state.recordEventAction();
            showToast(L.s(Rez.Strings.ToastBowlPlaced));
            buzz();
            for (var i = 0; i < catEntities.size(); i++) {
                var c = catEntities[i] as CatEntity;
                c.wakeForTarget(PlatformGraph.P_FLOOR, feeding.bowlX, screenW, screenH, c.ST_WALK);
            }
            state.save();
        } else if (res == 1) {
            showToast(L.s(Rez.Strings.ToastBowlFull));
        } else {
            showToast(L.s(Rez.Strings.ToastNoCoins));
        }
    }

    function actionGroom() as Void {
        if (state.messLevel <= 5) {
            showToast(L.s(Rez.Strings.ToastAllGroomed));
            return;
        }
        var mult = EventManager.getCoinMultiplier(state);
        state.messLevel = 0;
        state.dailyGrooms += 1;
        state.totalGrooms += 1;
        state.coins += (10 * mult);
        state.leaguePoints += 12;
        state.recordEventAction();
        for (var i = 0; i < catEntities.size(); i++) {
            var c = catEntities[i] as CatEntity;
            var cd = c.catData;
            var nh = (cd.get("happy") as Number) + 10;
            if (nh > 100) { nh = 100; }
            cd.put("happy", nh);
            spawnParticle(c.x, c.y - 42.0, "♥", 0xFF6B8B);
        }
        state.evaluateTrophies();
        showToast(L.s(Rez.Strings.ToastFurTidy));
        buzz();
        state.save();
    }

    function actionPlayMode(which as Number) as Void {
        if (which == PlaySystem.MODE_YARN) {
            play.startYarn(state, screenW, screenH);
            state.recordEventAction();
            showToast(L.s(Rez.Strings.ToastYarnTossed));
            buzz();
        } else if (which == PlaySystem.MODE_LASER) {
            play.startLaser(state, screenW, screenH);
            state.recordEventAction();
            showToast(L.s(Rez.Strings.ToastLaserOn));
            buzz();
        } else {
            play.stopToys();
        }
        state.save();
    }

    function tryPetAt(tx as Number, ty as Number) as Boolean {
        for (var i = 0; i < catEntities.size(); i++) {
            var c = catEntities[i] as CatEntity;
            var halfW = (c.getScale() * 12) + 10;
            var topY = c.y.toNumber() - (c.getScale() * 22);
            if (tx >= (c.x.toNumber() - halfW) && tx <= (c.x.toNumber() + halfW) &&
                ty >= topY && ty <= (c.y.toNumber() + 8)) {
                var mult = EventManager.getCoinMultiplier(state);
                var cd = c.catData;
                var nh = (cd.get("happy") as Number) + 8;
                if (nh > 100) { nh = 100; }
                var nb = (cd.get("bond") as Number) + 3;
                if (nb > 100) { nb = 100; }
                cd.put("happy", nh);
                cd.put("bond", nb);
                state.dailyPets += 1;
                state.coins += (2 * mult);
                state.recordEventAction();
                c.triggerEmote("♥", 1.2);
                spawnParticle(c.x, c.y - 48.0, "♥", 0xFF7799);
                showToast(L.s(Rez.Strings.ToastPetPurr));
                buzz();
                return true;
            }
        }
        return false;
    }

    function update(dt as Float) as Void {
        tickCount += 1;
        if (toastTimer > 0.0) {
            toastTimer -= dt;
            if (toastTimer <= 0.0) { toastText = ""; }
        }

        if ((tickCount % 450) == 0) {
            if (state.messLevel < 100) { state.messLevel += 2; }
            for (var k = 0; k < catEntities.size(); k++) {
                var cd = (catEntities[k] as CatEntity).catData;
                var s = (cd.get("sat") as Number) - 1;
                if (s < 10) { s = 10; }
                cd.put("sat", s);
            }
        }

        for (var i = 0; i < catEntities.size(); i++) {
            var c = catEntities[i] as CatEntity;
            c.update(dt, screenW, screenH, feeding.active, feeding.bowlX, feeding.bowlY, play.mode, play.x, play.y);
        }

        if (feeding.update(dt, catEntities, state, screenW, screenH)) {
            spawnParticle(feeding.bowlX, feeding.bowlY - 22.0, "+♥", 0xFF8899);
        }
        if (play.update(dt, catEntities, state, screenW, screenH)) {
            var gain = 3 * EventManager.getCoinMultiplier(state);
            spawnParticle(play.x, play.y - 18.0, "+" + gain.toString() + "c", 0xFFD966);
        }

        var nextParts = [];
        for (var p = 0; p < particles.size(); p++) {
            var pt = particles[p] as Dictionary;
            var rem = (pt.get("t") as Float) - dt;
            if (rem > 0.0) {
                pt.put("t", rem);
                pt.put("y", (pt.get("y") as Float) + ((pt.get("vy") as Float) * dt));
                nextParts.add(pt);
            }
        }
        particles = nextParts;
    }
}
