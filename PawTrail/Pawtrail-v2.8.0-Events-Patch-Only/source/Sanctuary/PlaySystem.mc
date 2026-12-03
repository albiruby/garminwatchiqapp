import Toybox.Lang;
import Toybox.Math;

// Interactive Sanctuary Toys (v2.8 Event Coin Multiplier support)
class PlaySystem {
    const MODE_NONE = 0;
    const MODE_YARN = 1;
    const MODE_LASER = 2;

    var mode as Number = MODE_NONE;
    var x as Float = 195.0;
    var y as Float = 260.0;
    var vx as Float = 0.0;
    var vy as Float = 0.0;
    var timer as Float = 0.0;
    var retargetTimer as Float = 0.0;
    var laserTargetX as Float = 195.0;
    var laserTargetY as Float = 240.0;
    var batCooldown as Float = 0.0;

    function initialize() {
    }

    function startYarn(state as GameState, w as Number, h as Number) as Void {
        mode = MODE_YARN;
        var fb = PlatformGraph.getBounds(PlatformGraph.P_FLOOR, w, h);
        x = (w / 2).toFloat();
        y = ((fb[2] as Number) - 70).toFloat();
        vx = ((Math.rand() % 2) == 0) ? 115.0 : -115.0;
        vy = -85.0;
        timer = 14.0;
        batCooldown = 0.0;
        recordPlay(state);
    }

    function startLaser(state as GameState, w as Number, h as Number) as Void {
        mode = MODE_LASER;
        var fb = PlatformGraph.getBounds(PlatformGraph.P_FLOOR, w, h);
        x = (w / 2).toFloat();
        y = ((fb[2] as Number) - 18).toFloat();
        laserTargetX = x;
        laserTargetY = y;
        timer = 14.0;
        retargetTimer = 0.1;
        batCooldown = 0.0;
        recordPlay(state);
    }

    function stopToys() as Void {
        mode = MODE_NONE;
        timer = 0.0;
    }

    private function recordPlay(state as GameState) as Void {
        state.dailyPlays += 1;
        state.totalPlays += 1;
        state.leaguePoints += 10;
        state.evaluateTrophies();
    }

    function update(dt as Float, cats as Array, state as GameState, w as Number, h as Number) as Boolean {
        if (mode == MODE_NONE) { return false; }

        timer -= dt;
        if (timer <= 0.0) {
            mode = MODE_NONE;
            return false;
        }
        if (batCooldown > 0.0) {
            batCooldown -= dt;
        }

        var fb = PlatformGraph.getBounds(PlatformGraph.P_FLOOR, w, h);
        var minX = ((fb[0] as Number) + 12).toFloat();
        var maxX = ((fb[1] as Number) - 12).toFloat();
        var floorY = ((fb[2] as Number) - 6).toFloat();
        var earnedReward = false;

        if (mode == MODE_YARN) {
            vy += 420.0 * dt;
            x += vx * dt;
            y += vy * dt;

            if (y >= floorY) {
                y = floorY;
                if (vy.abs() > 35.0) { vy = -vy * 0.62; }
                else { vy = 0.0; }
                vx *= 0.94;
            }
            if (x < minX) { x = minX; vx = vx.abs() * 0.8; }
            if (x > maxX) { x = maxX; vx = -vx.abs() * 0.8; }

            if (batCooldown <= 0.0) {
                for (var i = 0; i < cats.size(); i++) {
                    var c = cats[i] as CatEntity;
                    if (c.plat == PlatformGraph.P_FLOOR && (c.x - x).abs() < 26.0 && (c.y - y).abs() < 34.0) {
                        vx = (c.facingRight ? 130.0 : -130.0);
                        vy = -120.0;
                        batCooldown = 0.7;
                        rewardCatPlay(c, state);
                        earnedReward = true;
                        break;
                    }
                }
            }
        } else if (mode == MODE_LASER) {
            retargetTimer -= dt;
            if (retargetTimer <= 0.0) {
                var spanX = (maxX - minX).toNumber();
                if (spanX < 20) { spanX = 20; }
                laserTargetX = minX + (Math.rand() % spanX).toFloat();
                laserTargetY = floorY - (Math.rand() % 42).toFloat();
                retargetTimer = 0.75 + ((Math.rand() % 10) * 0.08);
            }
            x += (laserTargetX - x) * 0.18;
            y += (laserTargetY - y) * 0.18;

            if (batCooldown <= 0.0) {
                for (var j = 0; j < cats.size(); j++) {
                    var cat = cats[j] as CatEntity;
                    if (cat.plat == PlatformGraph.P_FLOOR && (cat.x - x).abs() < 24.0 && (cat.y - y).abs() < 42.0) {
                        batCooldown = 0.85;
                        retargetTimer = 0.0;
                        rewardCatPlay(cat, state);
                        earnedReward = true;
                        break;
                    }
                }
            }
        }

        return earnedReward;
    }

    private function rewardCatPlay(cat as CatEntity, state as GameState) as Void {
        var mult = EventManager.getCoinMultiplier(state);
        var cd = cat.catData;
        var nh = (cd.get("happy") as Number) + 6;
        if (nh > 100) { nh = 100; }
        var nb = (cd.get("bond") as Number) + 2;
        if (nb > 100) { nb = 100; }
        cd.put("happy", nh);
        cd.put("bond", nb);
        cd.put("xp", (cd.get("xp") as Number) + 8);
        state.coins += (3 * mult);
        cat.triggerEmote("♥", 0.9);
    }
}
