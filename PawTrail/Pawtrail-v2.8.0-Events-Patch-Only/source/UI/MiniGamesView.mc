import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Timer;
import Toybox.WatchUi;

// 3 Playable 16-Bit Cat Mini-Games (v2.8 Event 2x Coin Multiplier & Event Quest Progress)
class MiniGamesView extends WatchUi.View {
    const MODE_YARN_POP = 0;
    const MODE_BOX_HUNT = 1;
    const MODE_ZOOMIES = 2;

    var _state as GameState;
    var _eng as SanctuaryEngine;
    var _mode as Number;
    var _timer as Timer.Timer or Null = null;

    var score as Number = 0;
    var timeLeft as Float = 15.0;
    var finished as Boolean = false;
    var rewardGiven as Boolean = false;
    var lastCoinsWon as Number = 0;

    var yarnX as Float = 80.0;
    var yarnVx as Float = 180.0;
    var combo as Number = 0;

    var hiddenBox as Number = 1;
    var selectedBox as Number = 1;
    var roundNum as Number = 1;
    var revealTimer as Float = 0.0;
    var lastHit as Boolean = false;

    var runnerDist as Float = 0.0;
    var walkTick as Number = 0;
    var activeSp as Number = 0;

    function initialize(st as GameState, eng as SanctuaryEngine, mode as Number) {
        View.initialize();
        _state = st;
        _eng = eng;
        _mode = mode;
        hiddenBox = Math.rand() % 3;
        var act = st.getActiveCats();
        if (act.size() > 0) {
            activeSp = ((act[0] as Dictionary).get("sp") as Number);
        }
    }

    function onShow() as Void {
        ThemeFonts.load();
        if (_timer == null) {
            _timer = new Timer.Timer();
            _timer.start(method(:onTick), 66, true);
        }
    }

    function onHide() as Void {
        if (_timer != null) {
            _timer.stop();
            _timer = null;
        }
    }

    function onTick() as Void {
        if (finished) {
            WatchUi.requestUpdate();
            return;
        }
        if (_mode == MODE_YARN_POP) {
            timeLeft -= 0.066;
            yarnX += yarnVx * 0.066;
            if (yarnX < 64.0) { yarnX = 64.0; yarnVx = yarnVx.abs(); }
            if (yarnX > 326.0) { yarnX = 326.0; yarnVx = -yarnVx.abs(); }
            if (timeLeft <= 0.0) { finishGame(); }
        } else if (_mode == MODE_BOX_HUNT) {
            if (revealTimer > 0.0) {
                revealTimer -= 0.066;
                if (revealTimer <= 0.0) {
                    roundNum += 1;
                    if (roundNum > 5) { finishGame(); }
                    else { hiddenBox = Math.rand() % 3; }
                }
            }
        } else if (_mode == MODE_ZOOMIES) {
            timeLeft -= 0.066;
            if (timeLeft <= 0.0 || runnerDist >= 100.0) { finishGame(); }
        }
        WatchUi.requestUpdate();
    }

    function handleAction(tapX as Number, w as Number) as Void {
        if (finished) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            return;
        }
        if (_mode == MODE_YARN_POP) {
            var dist = (yarnX - 195.0).abs();
            if (dist < 42.0) {
                combo += 1;
                score += 10 + (combo * 3);
                yarnVx = (yarnVx > 0.0) ? (yarnVx + 12.0) : (yarnVx - 12.0);
                _eng.buzz();
            } else {
                combo = 0;
            }
        } else if (_mode == MODE_BOX_HUNT) {
            if (revealTimer > 0.0) { return; }
            if (tapX >= 0) {
                selectedBox = (tapX < (w / 3)) ? 0 : ((tapX < ((w * 2) / 3)) ? 1 : 2);
            }
            lastHit = (selectedBox == hiddenBox);
            if (lastHit) {
                score += 25;
                _eng.buzz();
            }
            revealTimer = 0.85;
        } else if (_mode == MODE_ZOOMIES) {
            runnerDist += 4.2;
            if (runnerDist > 100.0) { runnerDist = 100.0; }
            score = runnerDist.toNumber();
            walkTick += 1;
        }
        WatchUi.requestUpdate();
    }

    function cycleBox(delta as Number) as Void {
        if (_mode == MODE_BOX_HUNT && revealTimer <= 0.0) {
            selectedBox = (selectedBox + delta + 3) % 3;
            WatchUi.requestUpdate();
        }
    }

    private function finishGame() as Void {
        finished = true;
        if (!rewardGiven) {
            rewardGiven = true;
            var mult = EventManager.getCoinMultiplier(_state);
            lastCoinsWon = (10 + (score / 4)) * mult;
            _state.coins += lastCoinsWon;
            _state.catnip += 1;
            _state.totalMiniWins += 1;
            _state.leaguePoints += 20 + (score / 5);
            if (_mode == MODE_ZOOMIES && score > _state.raceBestScore) {
                _state.raceBestScore = score;
            }
            _state.advanceAdoptionBoxes(150 * mult);
            _state.recordEventAction();
            _state.evaluateTrophies();
            _state.save();
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var fSm = ThemeFonts.sm();
        var fMd = ThemeFonts.md();

        dc.setColor(0x1C1410, 0x1C1410);
        dc.clear();

        var title = (_mode == MODE_YARN_POP) ? L.s(Rez.Strings.GameYarnPop) :
                    ((_mode == MODE_BOX_HUNT) ? L.s(Rez.Strings.GameBoxHunt) : L.s(Rez.Strings.GameZoomies));
        dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, PlatformGraph.sy(38, h), fMd, title, Graphics.TEXT_JUSTIFY_CENTER);

        if (finished) {
            dc.setColor(0x99F0C8, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h / 2 - 38, fMd, L.s(Rez.Strings.GameDone), Graphics.TEXT_JUSTIFY_CENTER);
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h / 2 + 4, fMd, L.s(Rez.Strings.GameScore) + ": " + score.toString(), Graphics.TEXT_JUSTIFY_CENTER);
            dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h / 2 + 42, fSm, "+" + lastCoinsWon.toString() + "c  +1 Catnip", Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }

        if (_mode == MODE_YARN_POP) {
            var cx = w / 2;
            var cy = h / 2;
            dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
            dc.drawRectangle(cx - 36, cy - 36, 72, 72);
            dc.drawRectangle(cx - 33, cy - 33, 66, 66);
            var yx = ((yarnX * w) / 390.0).toNumber();
            dc.setColor(0xE84A5F, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(yx - 15, cy - 15, 30, 30);
            dc.setColor(0xFF9AA2, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(yx - 9, cy - 3, 18, 6);

            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h - 94, fSm, L.s(Rez.Strings.GameScore) + ": " + score.toString() + " (" + timeLeft.toNumber().toString() + "s)", Graphics.TEXT_JUSTIFY_CENTER);
            dc.setColor(0x99F0C8, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h - 66, fSm, L.s(Rez.Strings.GameTapGo), Graphics.TEXT_JUSTIFY_CENTER);
        } else if (_mode == MODE_BOX_HUNT) {
            var by = (h / 2) - 16;
            var usableW = LayoutMetrics.safeChordWidth(by + 54, w, h, 24);
            var gap = 12;
            var boxW = (usableW - (gap * 2)) / 3;
            if (boxW > 74) { boxW = 74; }
            var startX = (w - ((boxW * 3) + (gap * 2))) / 2;
            for (var i = 0; i < 3; i++) {
                var bx = startX + (i * (boxW + gap));
                var isSel = (i == selectedBox);
                dc.setColor(isSel ? 0xFFE066 : 0x4A3321, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(bx - 3, by - 3, boxW + 6, 54);
                dc.setColor(0xB8824D, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(bx, by, boxW, 48);
                dc.setColor(0x8C5830, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(bx, by + 18, boxW, 6);

                if (revealTimer > 0.0 && i == hiddenBox) {
                    SpriteManager.drawCat(dc, activeSp, SpriteData.FR_IDLE, bx + (boxW / 2), by + 10, true, 0);
                }
            }
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h - 84, fSm, "R" + roundNum.toString() + "/5  " + L.s(Rez.Strings.GameScore) + ": " + score.toString(), Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            var trackY = (h / 2) + 34;
            var usableW = LayoutMetrics.safeChordWidth(trackY + 14, w, h, 28);
            var leftX = (w - usableW) / 2;
            dc.setColor(0x5E432C, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(leftX, trackY, usableW, 12);
            dc.setColor(0xFFE066, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(leftX + usableW - 6, trackY - 36, 6, 48);

            var catX = leftX + ((runnerDist * usableW) / 100.0).toNumber();
            var fr = SpriteData.FR_WALK0 + (walkTick % 4);
            SpriteManager.drawCat(dc, activeSp, fr, catX, trackY, true, 0);

            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h - 90, fSm, runnerDist.toNumber().toString() + "% (" + timeLeft.toNumber().toString() + "s)", Graphics.TEXT_JUSTIFY_CENTER);
            dc.setColor(0x99F0C8, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h - 62, fSm, L.s(Rez.Strings.GameTapGo), Graphics.TEXT_JUSTIFY_CENTER);
        }
    }
}

class MiniGamesDelegate extends WatchUi.BehaviorDelegate {
    var _view as MiniGamesView;

    function initialize(v as MiniGamesView) {
        BehaviorDelegate.initialize();
        _view = v;
    }

    function onSelect() as Boolean {
        _view.handleAction(-1, 390);
        return true;
    }

    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        var c = clickEvent.getCoordinates();
        _view.handleAction(c[0] as Number, 390);
        return true;
    }

    function onNextPage() as Boolean {
        _view.cycleBox(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.cycleBox(-1);
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
