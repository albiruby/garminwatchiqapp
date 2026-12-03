import Toybox.Lang;

// Grounded Floor Cat Food Bowl System (Kibble / Tuna / Salmon)
// 3 servings per bowl, rising pixel steam, immediately calls cats down from shelves/window.
class FeedingSystem {
    var active as Boolean = false;
    var foodType as Number = 0;      // 0=Kibble(free), 1=Tuna(15c), 2=Salmon(35c)
    var servings as Number = 0;      // 3..0
    var bowlX as Float = 195.0;
    var bowlY as Float = 267.0;
    var steamPhase as Float = 0.0;
    var eatCooldown as Float = 0.0;

    function initialize() {
    }

    function placeBowl(state as GameState, w as Number, h as Number) as Number {
        if (active && servings > 0) {
            return 1; // Already out
        }
        var fType = state.selectedFood;
        var cost = (fType == 2) ? 35 : ((fType == 1) ? 15 : 0);
        if (state.coins < cost) {
            return 2; // Not enough coins
        }
        state.coins -= cost;
        active = true;
        foodType = fType;
        servings = 3;
        var fb = PlatformGraph.getBounds(PlatformGraph.P_FLOOR, w, h);
        bowlX = (w / 2).toFloat();
        bowlY = (fb[2] as Number).toFloat();
        eatCooldown = 0.0;

        state.dailyFeeds += 1;
        state.totalFeeds += 1;
        state.leaguePoints += 12;
        state.evaluateTrophies();
        return 0; // Success
    }

    function update(dt as Float, cats as Array, state as GameState, w as Number, h as Number) as Boolean {
        if (!active || servings <= 0) {
            active = false;
            return false;
        }
        steamPhase += dt * 3.5;
        if (eatCooldown > 0.0) {
            eatCooldown -= dt;
        }

        // Check if any cat on the floor is close enough to eat (generous hitbox: dx < 38, dy < 32)
        var ateNow = false;
        if (eatCooldown <= 0.0) {
            for (var i = 0; i < cats.size(); i++) {
                var cat = cats[i] as CatEntity;
                if (cat.plat == PlatformGraph.P_FLOOR && cat.state != cat.ST_JUMP && cat.state != cat.ST_CROUCH) {
                    var dx = (cat.x - bowlX).abs();
                    var dy = (cat.y - bowlY).abs();
                    if (dx < 38.0 && dy < 32.0) {
                        var cd = cat.catData;
                        var satGain = (foodType == 2) ? 35 : ((foodType == 1) ? 24 : 16);
                        var hapGain = (foodType == 2) ? 18 : ((foodType == 1) ? 12 : 8);
                        var xpGain  = (foodType == 2) ? 25 : ((foodType == 1) ? 16 : 10);

                        var nSat = (cd.get("sat") as Number) + satGain;
                        if (nSat > 100) { nSat = 100; }
                        var nHap = (cd.get("happy") as Number) + hapGain;
                        if (nHap > 100) { nHap = 100; }
                        var nBond = (cd.get("bond") as Number) + 3;
                        if (nBond > 100) { nBond = 100; }

                        cd.put("sat", nSat);
                        cd.put("happy", nHap);
                        cd.put("bond", nBond);
                        cd.put("xp", (cd.get("xp") as Number) + xpGain);

                        cat.state = cat.ST_EAT;
                        cat.stateTimer = 0.9;
                        cat.facingRight = (cat.x < bowlX);
                        cat.triggerEmote("♥", 1.1);

                        servings -= 1;
                        eatCooldown = 0.85;
                        ateNow = true;
                        if (servings <= 0) {
                            active = false;
                        }
                        break;
                    }
                }
            }
        }
        return ateNow;
    }
}
