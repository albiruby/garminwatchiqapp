import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-03: animasi masak, POP, lalu hasil racikan.
class RevealView extends AnimatedScreen {
    private const POP = 8; // tick saat slime melompat keluar (1,6 detik)
    private const LAND = 13; // slime mendarat; keterangan dan tombol mulai tampil
    private const BUTTON_Y = 290;
    private const JUMP = [70, 14, -16, -8, 0];

    private var _result as BrewResult;
    private var _pick as Array<Number>;
    private var _rank as Number;
    private var _action as Number;

    function initialize(result as BrewResult, pick as Array<Number>, rank as Number) {
        AnimatedScreen.initialize();
        _result = result;
        _pick = pick;
        _rank = rank;
        _action = StorageManager.state().buddySlimeId < 0 ? 0 : 1;
    }

    function tick() as Void {
        if (_frame == 1 || _frame == 4) {
            Haptics.play(40, 90);   // blub, blub
        } else if (_frame == POP) {
            Haptics.play(100, 220); // POP!
        }
        (Ui.painter as CauldronPainter).stepBubbles(_frame < POP ? 9 : 3);
    }

    function draw(dc as Dc) as Void {
        var painter = Ui.painter as CauldronPainter;
        var theme = StorageManager.state().cauldronTheme;
        var tone = SlimeRenderer.color(_pick[0], 1);
        if (_frame == POP) {
            painter.drawRim(dc, theme, SlimeRenderer.color(_pick[0], 3));
            return;
        }
        var glow = _frame < POP ? 24 + _frame * 7 : 22;
        painter.drawRim(dc, theme, CauldronPainter.dim(tone, glow));
        painter.drawRipples(dc, CauldronPainter.dim(tone, glow + 18), _frame * 3);
        painter.drawBubbles(dc, CauldronPainter.dim(tone, glow + 45 > 100 ? 100 : glow + 45), SlimeRenderer.color(_pick[0], 3));
        if (_frame < POP) {
            Ui.fit(dc, Ui.cx, Ui.WHITE, Names.get(Rez.Strings.Brewing), true);
            return;
        }
        drawResult(dc, tone);
    }

    private function drawResult(dc as Dc, tone as Number) as Void {
        var r = _result;
        var since = _frame - POP - 1;
        var landed = _frame > LAND;
        var k = Ui.scale(128);
        var size = SlimeRenderer.SIZE * k;
        var top = Ui.px(226) - size;
        if (landed) {
            Ui.panel(dc, Ui.cx, Ui.px(222), 22 * k, 3 * k, CauldronPainter.dim(tone, 12));
        } else {
            top += Ui.px(JUMP[since] as Number);
        }
        SlimeRenderer.draw(dc, r.id, r.isShiny, _frame % SlimeRenderer.STEPS, Ui.cx - size / 2, top, k);

        if (!landed) {
            return;
        }
        var part = _rank >= 0 ? _frame / 8 % 3 : 0; // naik rank: label, "Rank up!", dan nama rank bergantian
        if (part > 0) {
            Ui.fit(dc, Ui.px(73), Ui.GOLD, Names.get((part == 1 ? Rez.Strings.RankUp : Names.RANKS[_rank]) as ResourceId), false);
        } else {
            var label = r.isNewShiny ? Rez.Strings.NewShiny : r.isNew ? Rez.Strings.NewSlime : Rez.Strings.Duplicate;
            Ui.fit(dc, Ui.px(73), r.isNewShiny ? Ui.GOLD : r.isNew ? Ui.GREEN : Ui.MUTED, Names.get(label), false);
        }
        Ui.text(dc, Ui.cx - Ui.px(112), Ui.px(158), Ui.micro, Ui.MUTED, Names.number(r.id));
        SlimeRenderer.drawIcon(dc, 0, Ui.cx + Ui.px(110), Ui.px(147), 2);
        Ui.text(dc, Ui.cx + Ui.px(110), Ui.px(169), Ui.micro, Ui.GOLD, "+" + r.coins);
        Ui.caption(dc, r.id, _frame / 8 % 2 == 0 ? Names.expression(r.id) : Names.topping(r.id));
        var pinned = StorageManager.state().buddySlimeId == r.id;
        var action = _action == 0 ? (pinned ? Rez.Strings.IsBuddy : Rez.Strings.PinBuddy)
            : _action == 1 ? Rez.Strings.BrewAgain : Rez.Strings.Close;
        Ui.button(dc, Ui.px(BUTTON_Y), Names.get(action), Ui.PANEL_ON, true);
    }

    function move(step as Number) as Void {
        if (_frame > LAND) {
            _action = Ui.wrap(_action + step, 3);
        }
    }

    function select() as Void {
        if (_frame <= LAND) {
            _frame = _frame < POP ? POP - 1 : LAND; // lewati animasi; hasil sudah tersimpan
        } else if (_action == 0) {
            StorageManager.pinBuddy(StorageManager.state(), _result.id);
        } else if (_action == 1) {
            Nav.replace(new MixerView(_pick));
        } else {
            back();
        }
    }

    function tap(x as Number, y as Number) as Void {
        var hit = Ui.hit(x, y, Ui.px(BUTTON_Y));
        if (_frame <= LAND || hit == 0) {
            select();
        } else if (hit != null) {
            move(hit);
        }
    }
}
