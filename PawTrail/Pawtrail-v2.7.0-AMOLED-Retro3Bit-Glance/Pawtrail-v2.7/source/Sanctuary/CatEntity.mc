import Toybox.Lang;
import Toybox.Math;

// Natural Cozy Cat Entity Engine (v2.3):
// - True left/right facing locked accurately during walk, crouch, parabolic jump, and landing
// - Lifelike unhurried cozy cat pacing: 5-10s calm sits, 12-22s cozy naps, 14-24s jump cooldown,
//   graceful 34 px/s quadruped strolls synced to 4-frame leg cadence (still reacts instantly to Food/Yarn/Laser!)
class CatEntity {
    const ST_IDLE = 0;
    const ST_WALK = 1;
    const ST_CROUCH = 2;
    const ST_JUMP = 3;
    const ST_LAND = 4;
    const ST_SLEEP = 5;
    const ST_CURIOUS = 6;
    const ST_SCRATCH = 7;
    const ST_ZOOMIES = 8;
    const ST_EAT = 9;
    const ST_CHASE = 10;
    const ST_POUNCE = 11;
    // Keep the 48 px sprite body inside the platform edges (tail overhang looked like floating).
    const EDGE = 20;

    var catData as Dictionary;
    var species as Number = 0;
    var stage as Number = 1;

    // Position & Physics (foot-aligned coordinates)
    var x as Float = 195.0;
    var y as Float = 267.0;
    var vx as Float = 0.0;
    var targetX as Float = 195.0;
    var shadowY as Float = 267.0;
    var facingRight as Boolean = true;

    // Platform Navigation & Natural Cooldowns
    var plat as Number = PlatformGraph.P_FLOOR;
    var nextPlat as Number = PlatformGraph.P_FLOOR;
    var jumpStartX as Float = 0.0;
    var jumpStartY as Float = 0.0;
    var jumpEndX as Float = 0.0;
    var jumpEndY as Float = 0.0;
    var jumpT as Float = 0.0;
    var jumpDur as Float = 0.56;
    var jumpCooldown as Float = 8.0;
    var zoomiesCooldown as Float = 25.0;

    // Animation & Behavior Timers
    var state as Number = ST_IDLE;
    var stateTimer as Float = 5.0;
    var walkPhase as Float = 0.0;
    var dipY as Number = 0;
    var emote as String = "";
    var emoteTimer as Float = 0.0;

    function initialize(data as Dictionary, startPlat as Number, w as Number, h as Number, slotIdx as Number) {
        catData = data;
        species = data.get("sp") as Number;
        stage = data.get("stage") as Number;
        plat = startPlat;
        nextPlat = startPlat;

        var b = PlatformGraph.getBounds(plat, w, h);
        var xMin = (b[0] as Number) + EDGE;
        var xMax = (b[1] as Number) - EDGE;
        if (xMax - xMin < 12) {
            xMin = b[0] as Number;
            xMax = b[1] as Number;
        }
        var fy = b[2] as Number;

        var span = xMax - xMin;
        if (span < 12) { span = 12; }
        x = (xMin + ((span * (slotIdx + 1)) / 5)).toFloat();
        if (x < xMin.toFloat()) { x = xMin.toFloat(); }
        if (x > xMax.toFloat()) { x = xMax.toFloat(); }
        y = fy.toFloat();
        shadowY = y;
        targetX = x;
        facingRight = (slotIdx % 2) == 0;
        state = ST_IDLE;
        // Stagger initial timers naturally so cats don't move in unison
        stateTimer = 3.5 + (slotIdx * 2.8);
        jumpCooldown = 10.0 + (slotIdx * 4.5);
        zoomiesCooldown = 25.0 + (slotIdx * 10.0);
    }

    function getScale() as Number {
        if (stage <= 0) { return 2; }
        return 3;
    }

    function getFrame() as Number {
        if (state == ST_SLEEP) {
            return SpriteData.FR_SLEEP;
        }
        if (state == ST_JUMP || state == ST_POUNCE) {
            return SpriteData.FR_JUMP;
        }
        if (state == ST_WALK || state == ST_ZOOMIES || state == ST_CHASE) {
            var idx = (walkPhase.toNumber()) % 4;
            if (idx < 0) { idx = 0; }
            return SpriteData.FR_WALK0 + idx;
        }
        return SpriteData.FR_IDLE;
    }

    function triggerEmote(txt as String, dur as Float) as Void {
        emote = txt;
        emoteTimer = dur;
    }

    function wakeForTarget(destPlat as Number, destX as Float, w as Number, h as Number, modeState as Number) as Void {
        if (state == ST_JUMP || state == ST_CROUCH || state == ST_LAND) {
            return;
        }
        if (plat == destPlat) {
            targetX = destX;
            if ((targetX - x).abs() > 2.0) {
                facingRight = (targetX > x);
            }
            state = modeState;
            stateTimer = 5.0;
            dipY = 0;
        } else {
            var stepPlat = PlatformGraph.getNextStepToward(plat, destPlat);
            beginPlatformJump(stepPlat, destX, w, h);
        }
    }

    function beginPlatformJump(destPlat as Number, preferredX as Float, w as Number, h as Number) as Void {
        nextPlat = destPlat;
        var b = PlatformGraph.getBounds(destPlat, w, h);
        var xMin = (b[0] as Number) + EDGE;
        var xMax = (b[1] as Number) - EDGE;
        if (xMax <= xMin) {
            xMin = b[0] as Number;
            xMax = b[1] as Number;
        }
        var clampedX = preferredX;
        if (clampedX < xMin.toFloat()) { clampedX = xMin.toFloat(); }
        if (clampedX > xMax.toFloat()) { clampedX = xMax.toFloat(); }

        jumpStartX = x;
        jumpStartY = y;
        jumpEndX = clampedX;
        jumpEndY = (b[2] as Number).toFloat();

        // Lock facing direction accurately toward jump destination!
        if ((jumpEndX - jumpStartX).abs() > 2.0) {
            facingRight = (jumpEndX > jumpStartX);
        }

        state = ST_CROUCH;
        stateTimer = 0.22;
        dipY = 3;
        vx = 0.0;
        jumpCooldown = 14.0 + ((Math.rand() % 11).toFloat());
    }

    function update(dt as Float, w as Number, h as Number, foodActive as Boolean, foodX as Float, foodY as Float, toyMode as Number, toyX as Float, toyY as Float) as Void {
        if (emoteTimer > 0.0) {
            emoteTimer -= dt;
            if (emoteTimer <= 0.0) { emote = ""; }
        }
        if (jumpCooldown > 0.0) { jumpCooldown -= dt; }
        if (zoomiesCooldown > 0.0) { zoomiesCooldown -= dt; }

        // 1. Crouch anticipation -> Launch parabolic jump
        if (state == ST_CROUCH) {
            dipY = 3;
            stateTimer -= dt;
            if (stateTimer <= 0.0) {
                state = ST_JUMP;
                jumpT = 0.0;
                jumpDur = 0.56;
                dipY = 0;
            }
            return;
        }

        // 2. Smooth parabolic jump arc (facing direction stays locked to jumpEndX!)
        if (state == ST_JUMP) {
            jumpT += dt / jumpDur;
            if (jumpT >= 1.0) {
                x = jumpEndX;
                y = jumpEndY;
                shadowY = jumpEndY;
                plat = nextPlat;
                state = ST_LAND;
                stateTimer = 0.16;
                dipY = 3;
                return;
            }
            var t = jumpT;
            x = jumpStartX + ((jumpEndX - jumpStartX) * t);
            var linearY = jumpStartY + ((jumpEndY - jumpStartY) * t);
            var arcH = 42.0;
            y = linearY - (4.0 * t * (1.0 - t) * arcH);
            shadowY = linearY;
            dipY = 0;
            return;
        }

        // 3. Soft landing settle -> calm sit on the new platform
        if (state == ST_LAND) {
            dipY = 3;
            stateTimer -= dt;
            if (stateTimer <= 0.0) {
                dipY = 0;
                state = ST_IDLE;
                // Rest calmly for 4-7.5s after landing (unless food/toy is active)
                stateTimer = (foodActive || toyMode > 0) ? 0.35 : (4.0 + ((Math.rand() % 36) * 0.1));
            }
            return;
        }

        // 4. Pounce on laser/yarn
        if (state == ST_POUNCE) {
            stateTimer -= dt;
            dipY = 0;
            if (stateTimer <= 0.0) {
                state = ST_IDLE;
                stateTimer = 0.8;
            }
            return;
        }

        // 5. Eating at floor bowl
        if (state == ST_EAT) {
            vx = 0.0;
            dipY = ((walkPhase.toNumber() % 2) == 0) ? 2 : 0;
            walkPhase += dt * 4.0;
            stateTimer -= dt;
            if (stateTimer <= 0.0 || !foodActive) {
                dipY = 0;
                state = ST_IDLE;
                stateTimer = 4.5 + ((Math.rand() % 30) * 0.1);
            }
            return;
        }

        // 6. Priority reaction: Floor Food Bowl wakes & calls cats down!
        if (foodActive) {
            var sat = catData.get("sat") as Number;
            if (sat < 100) {
                if (plat != PlatformGraph.P_FLOOR) {
                    wakeForTarget(PlatformGraph.P_FLOOR, foodX, w, h, ST_WALK);
                    return;
                } else {
                    var offsetSide = (x < foodX) ? -22.0 : 22.0;
                    targetX = foodX + offsetSide;
                    if ((x - targetX).abs() > 10.0) {
                        facingRight = (targetX > x);
                        state = ST_WALK;
                    }
                }
            }
        } else if (toyMode > 0) {
            // 7. Interactive Yarn Ball (1) or Red Laser Dot (2) chase!
            if (plat != PlatformGraph.P_FLOOR) {
                wakeForTarget(PlatformGraph.P_FLOOR, toyX, w, h, ST_CHASE);
                return;
            }
            targetX = toyX;
            if ((targetX - x).abs() > 2.0) {
                facingRight = (targetX > x);
            }
            if ((x - toyX).abs() < 24.0 && (y - toyY).abs() < 42.0) {
                state = ST_POUNCE;
                stateTimer = 0.30;
                triggerEmote("!", 0.8);
                return;
            } else {
                state = ST_CHASE;
            }
        }

        // 8. Graceful horizontal quadruped walking / zoomies / chasing (ZERO bunny-hop: dipY = 0!)
        if (state == ST_WALK || state == ST_ZOOMIES || state == ST_CHASE) {
            dipY = 0;
            var dx = targetX - x;
            var dist = dx.abs();
            var maxSpd = 34.0;   // Unhurried, realistic cozy house-cat stroll
            var animRate = 4.8;
            if (state == ST_ZOOMIES) {
                maxSpd = 92.0;
                animRate = 9.5;
            } else if (state == ST_CHASE) {
                maxSpd = 82.0;
                animRate = 8.5;
            }

            if (dist < 5.0) {
                vx = 0.0;
                x = targetX;
                state = ST_IDLE;
                // Calm natural pause (5.0 - 10.0s) after finishing a walk
                stateTimer = 5.0 + ((Math.rand() % 50) * 0.1);
                return;
            }

            // Always face the true direction of travel (never default to right when vx is near 0!)
            facingRight = (dx > 0.0);

            var desiredSpd = maxSpd;
            if (dist < 22.0) {
                desiredSpd = maxSpd * (0.40 + (0.60 * (dist / 22.0)));
            }
            var desiredVx = (dx > 0.0) ? desiredSpd : -desiredSpd;
            vx = vx + ((desiredVx - vx) * 0.20);
            x += vx * dt;

            var pb = PlatformGraph.getBounds(plat, w, h);
            var minX = ((pb[0] as Number) + EDGE).toFloat();
            var maxX = ((pb[1] as Number) - EDGE).toFloat();
            if (x < minX) { x = minX; targetX = maxX; facingRight = true; }
            if (x > maxX) { x = maxX; targetX = minX; facingRight = false; }
            y = (pb[2] as Number).toFloat();
            shadowY = y;

            walkPhase += dt * animRate;
            return;
        }

        // 9. Calm Idle / Cozy Nap / Curious / Scratch
        dipY = 0;
        vx = 0.0;
        stateTimer -= dt;
        if (state == ST_SLEEP && emoteTimer <= 0.0) {
            triggerEmote("zZz", 3.2);
        } else if (state == ST_SCRATCH && emoteTimer <= 0.0) {
            triggerEmote("///", 1.4);
        }

        if (stateTimer <= 0.0) {
            pickNextBehavior(w, h);
        }
    }

    function pickNextBehavior(w as Number, h as Number) as Void {
        var r = Math.rand() % 100;
        var b = PlatformGraph.getBounds(plat, w, h);
        var xMin = (b[0] as Number) + EDGE;
        var xMax = (b[1] as Number) - EDGE;
        if (xMax - xMin < 12) {
            xMin = b[0] as Number;
            xMax = b[1] as Number;
        }
        var span = xMax - xMin;
        if (span < 12) { span = 12; }

        if (r < 34) {
            // Calm stroll to a meaningfully different spot on the current platform
            var nextX = (xMin + (Math.rand() % span)).toFloat();
            if ((nextX - x).abs() < 24.0) {
                nextX = (x > ((xMin + xMax) / 2).toFloat()) ? xMin.toFloat() : xMax.toFloat();
            }
            targetX = nextX;
            facingRight = (targetX > x);
            state = ST_WALK;
            stateTimer = 8.0;
        } else if (r < 50 && jumpCooldown <= 0.0) {
            // Realistic occasional hop to an adjacent platform (gated by 14-24s cooldown!)
            var nbrs = PlatformGraph.getNeighbors(plat);
            var pick = nbrs[Math.rand() % nbrs.size()] as Number;
            var nb = PlatformGraph.getBounds(pick, w, h);
            var nxMin = (nb[0] as Number) + EDGE;
            var nxMax = (nb[1] as Number) - EDGE;
            if (nxMax <= nxMin) {
                nxMin = nb[0] as Number;
                nxMax = nb[1] as Number;
            }
            var nSpan = nxMax - nxMin;
            if (nSpan < 8) { nSpan = 8; }
            var destX = (nxMin + (Math.rand() % nSpan)).toFloat();
            beginPlatformJump(pick, destX, w, h);
        } else if (r < 76) {
            // Long, peaceful cozy cat nap (14-22s on Window/Cat Tree, 10-16s elsewhere)
            state = ST_SLEEP;
            var baseNap = (plat == PlatformGraph.P_WINDOW || plat == PlatformGraph.P_TREE_TOP) ? 14.0 : 10.0;
            stateTimer = baseNap + ((Math.rand() % 80) * 0.1);
            triggerEmote("zZz", 3.2);
        } else if (r < 86) {
            // Calm curious look-around (3.5-5.0s)
            state = ST_CURIOUS;
            facingRight = !facingRight;
            stateTimer = 3.5 + ((Math.rand() % 15) * 0.1);
            triggerEmote("?", 1.6);
        } else if (r < 95) {
            // Unhurried self-groom / scratch (3.0-4.5s)
            state = ST_SCRATCH;
            stateTimer = 3.0 + ((Math.rand() % 15) * 0.1);
            triggerEmote("///", 1.5);
        } else if (plat == PlatformGraph.P_FLOOR && zoomiesCooldown <= 0.0) {
            // Rare playful zoomies burst across the floor!
            targetX = (x > (w / 2).toFloat()) ? xMin.toFloat() : xMax.toFloat();
            facingRight = (targetX > x);
            state = ST_ZOOMIES;
            stateTimer = 3.2;
            zoomiesCooldown = 32.0;
            triggerEmote("!", 1.5);
        } else {
            // Just keep chilling peacefully
            state = ST_IDLE;
            stateTimer = 5.0 + ((Math.rand() % 40) * 0.1);
        }
    }
}
