import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-02: pilih 1 elemen, 1 cetakan, 1 topping, lalu BREW.
class MixerView extends Screen {
    private const SLOT_Y = 146;
    private const BUTTON_Y = 290;
    private const CHARM = 3;
    private const BREW = 4;
    private const STEPS = [Rez.Strings.CatElement, Rez.Strings.CatShape, Rez.Strings.CatTopping, Rez.Strings.LuckyCharm, Rez.Strings.Ac0];

    private var _pick as Array<Number>;
    private var _focus as Number = 0; // 0..2 slot bahan, 3 Lucky Charm, 4 BREW
    private var _charm as Boolean = false;

    //! pick = pilihan sebelumnya untuk "Racik lagi", null untuk mulai dari bahan yang tersedia.
    function initialize(pick as Array<Number>?) {
        Screen.initialize();
        var s = StorageManager.state();
        if (pick != null) {
            _pick = pick;
            _focus = BREW;
            return;
        }
        _pick = [0, 0, 0] as Array<Number>;
        for (var k = 0; k < 3; k++) {
            var stock = s.stock[k];
            for (var i = stock.size() - 1; i >= 0; i--) {
                if (stock[i] > 0) {
                    _pick[k] = i;
                }
            }
        }
    }

    private function ready() as Boolean {
        return BrewEngine.canBrew(StorageManager.state(), _pick[0], _pick[1], _pick[2]);
    }

    //! Tombol charm hanya tampil saat racikan bisa jalan.
    private function hasCharm() as Boolean {
        return ready() && StorageManager.state().luckyCharms > 0;
    }

    function draw(dc as Dc) as Void {
        var s = StorageManager.state();
        Ui.backdrop(dc);
        Ui.fit(dc, Ui.px(68), Ui.MUTED, Names.get(STEPS[_focus] as ResourceId), false);
        for (var i = 0; i < 3; i++) {
            drawSlot(dc, s, i);
        }
        Ui.text(dc, Ui.cx, Ui.px(213), Ui.micro, Ui.WHITE,
            _focus < 3 ? Names.item(_focus, _pick[_focus]) : Names.slime(_pick[0], _pick[1]));
        drawRecipe(dc, s);
        drawInfo(dc, s);
        drawButton(dc, s);
    }

    private function drawSlot(dc as Dc, s as GameState, i as Number) as Void {
        var x = Ui.cx + (i - 1) * Ui.px(92);
        var y = Ui.px(SLOT_Y);
        var on = i == _focus;
        Ui.panel(dc, x, y, Ui.px(84), Ui.px(84), on ? Ui.PANEL_ON : Ui.PANEL);
        var iconY = y - Ui.px(8);
        if (i == 2) {
            if (_pick[2] == 0) {
                Ui.panel(dc, x, iconY, Ui.px(26), Ui.px(8), Ui.MUTED); // Polos = tanpa topping
            } else {
                SlimeRenderer.drawTopping(dc, _pick[2], x, iconY, Ui.scale(96));
            }
        } else {
            var k = Ui.scale(64);
            SlimeRenderer.drawBody(dc, _pick[0], i == 0 ? 0 : _pick[1], x - 16 * k, iconY - 23 * k, k);
        }
        var n = s.stock[i][_pick[i]];
        Ui.text(dc, x, y + Ui.px(30), Ui.micro, n > 0 ? Ui.WHITE : Ui.RED, "x" + n);
        if (on) {
            Ui.arrow(dc, x, y - Ui.px(52), 0, Ui.WHITE);
            Ui.arrow(dc, x, y + Ui.px(52), 1, Ui.WHITE);
        }
    }

    //! Indikator resep: empat titik ekspresi + bintang bila masih ada yang belum terbuka.
    private function drawRecipe(dc as Dc, s as GameState) as Void {
        var have = BrewEngine.ownedCount(s, _pick[0], _pick[1], _pick[2]);
        var label = have == 0 ? Names.get(Rez.Strings.RecipeNew)
            : have < 4 ? Names.fill(Rez.Strings.RecipeSome, have) : Names.get(Rez.Strings.RecipeDone);
        var color = have == 0 ? Ui.GREEN : have < 4 ? Ui.GOLD : Ui.MUTED;
        var y = Ui.px(233);
        var width = dc.getTextWidthInPixels(label, Ui.micro as FontResource);
        var pip = Ui.px(10);
        var step = Ui.px(14);
        var x = Ui.cx - (width + 4 * step + Ui.px(8)) / 2;
        for (var i = 0; i < 4; i++) {
            dc.setColor(i < have ? color : Ui.SHADOW, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x + i * step, y - pip / 2, pip, pip);
        }
        Ui.text(dc, x + 4 * step + Ui.px(8) + width / 2, y, Ui.micro, color, label);
        if (have < 4) {
            SlimeRenderer.drawIcon(dc, 3, x - Ui.px(14), y, 2);
        }
    }

    private function drawInfo(dc as Dc, s as GameState) as Void {
        var y = Ui.px(253);
        if (!ready()) {
            Ui.text(dc, Ui.cx, y, Ui.micro, Ui.MUTED, Names.fill(Rez.Strings.NextDrop, StepEconomy.stepsToNextDrop(s)));
        } else if (BrewEngine.isPity(s)) {
            Ui.text(dc, Ui.cx, y, Ui.micro, Ui.GOLD, Names.get(Rez.Strings.ShinySure));
        } else {
            var chance = _charm ? BrewEngine.CHANCE_CHARM : BrewEngine.CHANCE_BASE;
            Ui.text(dc, Ui.cx, y, Ui.micro, _charm ? Ui.GOLD : Ui.MUTED, Names.fill(Rez.Strings.ShinyChance, chance));
        }
    }

    private function drawButton(dc as Dc, s as GameState) as Void {
        var y = Ui.px(BUTTON_Y);
        var width = Ui.px(208);
        var x = Ui.cx;
        if (hasCharm()) {
            var cx = Ui.cx - Ui.px(82);
            if (_focus == CHARM) {
                Ui.panel(dc, cx, y, Ui.px(50), Ui.px(46), Ui.WHITE);
            }
            Ui.panel(dc, cx, y, Ui.px(44), Ui.px(40), _charm ? 0x1F6A2C : Ui.PANEL);
            SlimeRenderer.drawIcon(dc, 2, cx, y, 2);
            width = Ui.px(158);
            x = Ui.cx + Ui.px(25);
        }
        var can = ready();
        if (_focus == BREW) {
            Ui.panel(dc, x, y, width + Ui.px(6), Ui.px(46), Ui.WHITE);
        }
        Ui.panel(dc, x, y, width, Ui.px(40), can ? 0xD2451E : 0x3A2430);
        Ui.fitIn(dc, x, y, width - Ui.px(12), can ? Ui.WHITE : Ui.RED,
            Names.get(can ? Rez.Strings.BrewNow : Rez.Strings.NeedMore), false);
    }

    function move(step as Number) as Void {
        if (_focus < 3) {
            _pick[_focus] = Ui.wrap(_pick[_focus] + step, StorageManager.state().stock[_focus].size());
        } else if (hasCharm()) {
            _focus = _focus == CHARM ? BREW : CHARM;
        }
    }

    function select() as Void {
        if (_focus < 2) {
            _focus += 1;
        } else if (_focus == 2) {
            _focus = BREW;
        } else if (_focus == CHARM) {
            _charm = !_charm;
        } else {
            press();
        }
    }

    function back() as Boolean {
        if (_focus == 0) {
            return Screen.back();
        }
        _focus = _focus >= 3 ? 2 : _focus - 1;
        return true;
    }

    //! BREW, atau pintasan ke Shop untuk bahan pertama yang habis (JNY-003).
    private function press() as Void {
        var s = StorageManager.state();
        if (!ready()) {
            for (var i = 0; i < 3; i++) {
                if (s.stock[i][_pick[i]] == 0) {
                    Nav.open(new ShopView(i, _pick[i]));
                    return;
                }
            }
        }
        var rank = Ranks.reached(s.totalDiscoveredCount);
        var result = BrewEngine.brew(s, _pick[0], _pick[1], _pick[2], _charm);
        // disimpan sebelum animasi agar hasil tidak hilang bila app tertutup mendadak (NFR-004)
        StorageManager.saveCollection(s);
        StorageManager.saveInventory(s);
        StorageManager.saveEconomy(s);
        var after = Ranks.reached(s.totalDiscoveredCount);
        Nav.replace(new RevealView(result, _pick, after > rank ? after : -1));
    }

    function tap(x as Number, y as Number) as Void {
        if ((y - Ui.px(SLOT_Y)).abs() < Ui.px(62)) {
            for (var i = 0; i < 3; i++) {
                if ((x - Ui.cx - (i - 1) * Ui.px(92)).abs() > Ui.px(46)) {
                    continue;
                }
                if (i == _focus) {
                    move(y < Ui.px(SLOT_Y - 24) ? -1 : 1);
                } else {
                    _focus = i;
                }
            }
        } else if ((y - Ui.px(BUTTON_Y)).abs() < Ui.px(30)) {
            if (hasCharm() && x < Ui.cx - Ui.px(56)) {
                _focus = CHARM;
                _charm = !_charm;
            } else {
                _focus = BREW;
                press();
            }
        }
    }
}
