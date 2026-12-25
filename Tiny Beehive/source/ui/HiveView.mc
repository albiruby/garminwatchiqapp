import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

//! SCR-01: the hive. index 0 is Harvest, 1..4 are the entries of the bottom menu.
class HiveView extends PagerView {
    private const FILL_STEP = 10;
    private const SYNC_FRAMES = 25;

    private var _grid as HexGrid?;
    //! Levels on screen; they ease towards the real ones.
    private var _shown as Array<Number> = [0, 0, 0, 0, 0, 0] as Array<Number>;
    //! [frame A, frame B] of each flying bee, never more than three pairs (FR-004).
    private var _bees as Array<Array<WatchUi.BitmapResource> > = [] as Array<Array<WatchUi.BitmapResource> >;
    private var _hintUntil as Number = 0;

    function initialize(game as Game) {
        PagerView.initialize(game);
    }

    function onLayout(dc as Graphics.Dc) as Void {
        PagerView.onLayout(dc);
        _grid = new HexGrid(Ui.px(195), Ui.px(188), Ui.px(48), Ui.px(5));
    }

    function onShow() as Void {
        _game.sync();
        index = 0;
        _hintUntil = 0;
        loadBees();
        startAnimation();
    }

    function onHide() as Void {
        PagerView.onHide();
        _bees = [] as Array<Array<WatchUi.BitmapResource> >;
    }

    private function loadBees() as Void {
        _bees = [] as Array<Array<WatchUi.BitmapResource> >;
        var ids = _game.state.activeBeeIds;
        for (var i = 0; i < ids.size(); i++) {
            _bees.add([
                WatchUi.loadResource(GameData.BEE_FRAME_A[ids[i]]) as WatchUi.BitmapResource,
                WatchUi.loadResource(GameData.BEE_FRAME_B[ids[i]]) as WatchUi.BitmapResource
            ] as Array<WatchUi.BitmapResource>);
        }
    }

    protected function onFrame() as Void {
        if (frame % SYNC_FRAMES == 0) {
            _game.sync();
        }
        for (var i = 0; i < _shown.size(); i++) {
            var gap = _game.state.cellProgress[i] - _shown[i];
            if (gap > FILL_STEP) {
                gap = FILL_STEP;
            }
            _shown[i] += gap;
        }
    }

    function count() as Number {
        return 5;
    }

    function activate() as Void {
        if (index == 0) {
            harvest();
        } else if (index == 1) {
            open(new GardenView(_game));
        } else if (index == 2) {
            open(new DexView(_game));
        } else if (index == 3) {
            open(new NurseryView(_game));
        } else {
            open(new SettingsView(_game));
        }
    }

    //! Touch: the hive itself harvests, the bottom bar works like the menu.
    function tap(x as Number, y as Number) as Void {
        if (y < Ui.px(312)) {
            index = 0;
        } else if (y < Ui.px(350)) {
            var item = (x - Ui.px(195 - 90)) / Ui.px(36);
            if (item < 0 || item > 4) {
                return;
            }
            index = item;
        }
        activate();
    }

    private function harvest() as Void {
        var s = _game.state;
        if (s.readyCells() == 0) {
            Haptics.deny();
            _hintUntil = frame + 10;
            WatchUi.requestUpdate();
            return;
        }
        for (var i = 0; i < _shown.size(); i++) {
            if (s.cellProgress[i] >= 100) {
                _shown[i] = 0;
            }
        }
        var result = HiveLogic.harvest(s);
        _game.commit();
        Haptics.sweet();
        var cards = [] as Array<RevealCard>;
        for (var i = 0; i < result.newHoney.size(); i++) {
            cards.add(new RevealCard(RevealCard.HONEY, result.newHoney[i], 0, 0));
        }
        cards.add(new RevealCard(RevealCard.SUMMARY, 0, result.cells, result.drops));
        open(new RevealView(_game, cards));
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var grid = _grid;
        if (grid == null) {
            return;
        }
        drawHive(dc, grid);
        drawBees(dc, grid);
        drawHud(dc);
        drawMenu(dc);
    }

    private function drawHive(dc as Graphics.Dc, grid as HexGrid) as Void {
        var s = _game.state;
        Ui.ink(dc, Ui.WALL[s.hiveTheme]);
        for (var i = 0; i < grid.walls.size(); i++) {
            dc.fillPolygon(grid.walls[i]);
        }
        Ui.ink(dc, Ui.EMPTY);
        for (var i = 0; i < grid.chambers.size(); i++) {
            dc.fillPolygon(grid.chambers[i]);
        }
        for (var i = 0; i < _shown.size(); i++) {
            drawCell(dc, grid, i);
        }
        drawQueen(dc, grid);
    }

    private function drawCell(dc as Graphics.Dc, grid as HexGrid, i as Number) as Void {
        var level = _shown[i];
        var x = grid.centers[i + 1][0];
        var y = grid.centers[i + 1][1];
        if (level >= 100) {
            Ui.hexagon(dc, x, y, Ui.px(43), 0xFFE480);
            Ui.hexagon(dc, x, y, Ui.px(38), Ui.GOLD);
            Ui.drop(dc, x, y + Ui.px(3), Ui.px(13), 0xF08A00);
            var phase = (frame + i * 3) % 12;
            if (phase < 4) {
                Ui.sparkle(dc, x + Ui.px(16), y - Ui.px(16), Ui.px(phase == 1 || phase == 2 ? 8 : 5));
            } else if (phase > 6 && phase < 10) {
                Ui.sparkle(dc, x - Ui.px(18), y + Ui.px(12), Ui.px(5));
            }
            return;
        }
        if (level > 0) {
            Ui.ink(dc, GameData.GARDEN_COLOR[_game.state.activeGardenId]);
            dc.fillPolygon(grid.liquid(i + 1, level));
            var top = grid.surface(i + 1, level);
            var w = grid.halfWidthAt(top - y) - 1;
            Ui.ink(dc, 0xFFF3CC);
            dc.fillRectangle(x - w, top, 2 * w, 2);
        }
        Ui.smallShadow(dc, x, y, level + "%", level > 0 ? 0xFFFFFF : Ui.DIM);
    }

    //! The queen cell shows the Nectar reserve, counted in full cells.
    private function drawQueen(dc as Graphics.Dc, grid as HexGrid) as Void {
        var x = grid.centers[0][0];
        var y = grid.centers[0][1];
        var reserve = _game.state.storedNectar / 100;
        Ui.hexagon(dc, x, y, Ui.px(43), 0x5E3A10);
        Ui.crown(dc, x, reserve > 0 ? y - Ui.px(9) : y, Ui.px(15), Ui.GOLD);
        if (reserve > 0) {
            Ui.small(dc, x, y + Ui.px(16), "+" + reserve, Ui.TEXT);
        }
    }

    private function drawBees(dc as Graphics.Dc, grid as HexGrid) as Void {
        var n = _bees.size();
        for (var i = 0; i < n; i++) {
            var angle = frame * 0.05 + 2.0 * Math.PI * i / n;
            var bob = 5.0 * Math.sin(frame * 0.23 + i * 2.0);
            // An oval orbit: wide at the sides, clear of the texts above and the menu below.
            var x = grid.centers[0][0] + Ui.px(150) * Math.cos(angle);
            var y = grid.centers[0][1] + Ui.px(104) * Math.sin(angle) + bob;
            dc.drawBitmap(x.toNumber() - 16, y.toNumber() - 16, _bees[i][(frame + i) % 2]);
        }
    }

    private function drawHud(dc as Graphics.Dc) as Void {
        var s = _game.state;
        Ui.small(dc, Ui.px(195), Ui.px(29), Ui.str(GameData.GARDEN_NAME[s.activeGardenId]), Ui.DIM);
        if (s.activeGardenId == StepEconomy.NIGHT_GARDEN && StepEconomy.isNightHour(System.getClockTime().hour)) {
            Ui.small(dc, Ui.px(274), Ui.px(54), "x1.5", 0xB9AEFF);
        }
        Ui.drops(dc, Ui.px(195), Ui.px(54), s.honeyDrops.toString(), Ui.TEXT);
    }

    private function drawMenu(dc as Graphics.Dc) as Void {
        var ready = _game.state.readyCells();
        for (var i = 0; i < 5; i++) {
            var x = Ui.px(195 + (i - 2) * 36);
            var y = Ui.px(332);
            var on = i == index;
            if (on) {
                Ui.ink(dc, 0x5E3A10);
                dc.fillCircle(x, y, Ui.px(17));
            }
            var color = on ? Ui.GOLD : Ui.DIM;
            if (i == 0) {
                Ui.drop(dc, x, y + 1, Ui.px(8), ready > 0 ? Ui.GOLD : Ui.DIM);
            } else if (i == 1) {
                Ui.flower(dc, x, y, Ui.px(6), color, Ui.DARK);
            } else if (i == 2) {
                Ui.hexagon(dc, x, y, Ui.px(12), color);
                Ui.hexagon(dc, x, y, Ui.px(6), Ui.DARK);
            } else if (i == 3) {
                Ui.egg(dc, x, y, Ui.px(12), color, Ui.DARK);
            } else {
                Ui.gear(dc, x, y, Ui.px(11), color, Ui.DARK);
            }
        }
        var label;
        if (index == 0) {
            if (frame < _hintUntil) {
                label = Ui.str(Rez.Strings.NotReady);
            } else {
                label = Ui.str(Rez.Strings.Harvest) + (ready > 0 ? " " + ready : "");
            }
        } else {
            var names = [Rez.Strings.Gardens, Rez.Strings.Dex, Rez.Strings.Nursery, Rez.Strings.Settings] as Array<ResourceId>;
            label = Ui.str(names[index - 1]);
        }
        Ui.small(dc, Ui.px(195), Ui.px(362), label, index > 0 || ready > 0 ? Ui.TEXT : Ui.DIM);
    }
}
