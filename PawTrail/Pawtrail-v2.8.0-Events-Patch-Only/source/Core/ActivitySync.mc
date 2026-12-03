import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;
import Toybox.UserProfile;

module ActivitySync {
    // Syncs daily steps + Garmin Daily Step Goal celebration + 7-day Run & Strength workouts
    function sync(state as GameState) as Number {
        state.checkDailyRollover();
        var boxSpeedupTotal = 0;
        var mult = EventManager.getCoinMultiplier(state);

        // 1. Daily Steps & Daily Step Goal Reached via ActivityMonitor
        if (ActivityMonitor has :getInfo) {
            var info = ActivityMonitor.getInfo();
            if (info != null && info.steps != null) {
                var curSteps = info.steps as Number;
                state.stepsToday = curSteps;
                if (curSteps > state.lastSyncedSteps) {
                    var deltaSteps = curSteps - state.lastSyncedSteps;
                    state.lastSyncedSteps = curSteps;
                    var stepCoins = (deltaSteps / 50) * mult;
                    if (stepCoins > 0) {
                        state.coins += stepCoins;
                        state.leaguePoints += (deltaSteps / 100);
                    }
                    boxSpeedupTotal += deltaSteps;
                }
                // Check Daily Step Goal Reached!
                if (info.stepGoal != null) {
                    var goal = info.stepGoal as Number;
                    var todayKey = state.computeDayKey();
                    if (goal > 0 && curSteps >= goal) {
                        state.stepGoalToday = true;
                        if (state.stepGoalDay != todayKey) {
                            state.stepGoalDay = todayKey;
                            state.coins += (40 * mult);
                            state.catnip += 2;
                            state.leaguePoints += 35;
                            boxSpeedupTotal += 250;
                        }
                    }
                }
            }
        }

        // 2. Run & Strength Workouts via UserProfile.getUserActivityHistory()
        if (UserProfile has :getUserActivityHistory) {
            var iter = UserProfile.getUserActivityHistory();
            if (iter != null) {
                var nowSec = Time.now().value();
                var weekCutoff = nowSec - (7 * 86400);
                var runMeters = 0;
                var strengthMin = 0;
                var newestEpoch = state.lastActivityEpoch;
                var workoutBonus = 0;

                var sample = iter.next();
                var guard = 0;
                while (sample != null && guard < 40) {
                    guard += 1;
                    var stMoment = sample.startTime;
                    if (stMoment != null) {
                        var stSec = stMoment.value();
                        if ((nowSec - stSec) > 315576000) {
                            stSec += 631065600;
                        }
                        if (stSec >= weekCutoff) {
                            var sType = sample.type;
                            var dist = sample.distance;
                            var dur = sample.duration;
                            var durMin = (dur != null) ? (dur.value() / 60) : 0;

                            if (sType == Activity.SPORT_RUNNING) {
                                var dm = (dist != null) ? (dist as Number) : 0;
                                runMeters += dm;
                                if (stSec > state.lastActivityEpoch) {
                                    var bonus = dm / 2;
                                    if (bonus < 300) { bonus = 300; }
                                    workoutBonus += bonus;
                                    state.coins += (25 + (dm / 250)) * mult;
                                    state.catnip += 2;
                                    state.leaguePoints += 40 + (dm / 200);
                                }
                            } else if (sType == Activity.SPORT_TRAINING || sType == Activity.SPORT_FITNESS_EQUIPMENT) {
                                strengthMin += durMin;
                                if (stSec > state.lastActivityEpoch) {
                                    var sBonus = durMin * 20;
                                    if (sBonus < 250) { sBonus = 250; }
                                    workoutBonus += sBonus;
                                    state.coins += (20 + durMin) * mult;
                                    state.catnip += 2;
                                    state.leaguePoints += 35 + durMin;
                                }
                            }
                            if (stSec > newestEpoch) {
                                newestEpoch = stSec;
                            }
                        }
                    }
                    sample = iter.next();
                }
                state.runMetersWeek = runMeters;
                state.strengthMinWeek = strengthMin;
                state.lastActivityEpoch = newestEpoch;
                boxSpeedupTotal += workoutBonus;
            }
        }

        if (boxSpeedupTotal > 0) {
            state.advanceAdoptionBoxes(boxSpeedupTotal);
        }
        state.evaluateTrophies();
        return boxSpeedupTotal;
    }
}
