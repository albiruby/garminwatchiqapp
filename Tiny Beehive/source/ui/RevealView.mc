import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class RevealCard {
    enum Kind {
        HONEY,
        BEE,
        SUMMARY
    }

    var kind as Kind;
    var id as Number;
    var cells as Number;
    var drops as Number;

    function initialize(k as Kind, itemId as Number, cellCount as Number, dropCount as Number) {
        kind = k;
        id = itemId;
        cells = cellCount;
        drops = dropCount;
    }
}

//! SCR-02: one card per new honey or bee, then the harvest summary.
class RevealView extends PagerView {
    private const ANIMATION_FRAMES = 14;

    private var _cards as Array<RevealCard>;
    private var _portrait as WatchUi.BitmapResource?;

    function initialize(game as Game, cards as Array<RevealCard>) {
        PagerView.initialize(game);
        _cards = cards;
    }

    function onShow() as Void {
        openCard();
    }

    function onHide() as Void {
        PagerView.onHide();
        _portrait = null;
    }

    private function openCard() as Void {
        var card = _cards[index];
        _portrait = card.kind == RevealCard.BEE
            ? WatchUi.loadResource(GameData.BEE_LARGE[card.id]) as WatchUi.BitmapResource
            : null;
        startAnimation();
        WatchUi.requestUpdate();
    }

    //! The card stands still after its entrance, so the timer can stop.
    protected function onFrame() as Void {
        if (frame >= ANIMATION_FRAMES) {
            stopAnimation();
        }
    }

    function count() as Number {
        return _cards.size();
    }

    function move(step as Number) as Void {
        if (step < 0) {
            if (index > 0) {
                index--;
                openCard();
            }
        } else {
            activate();
        }
    }

    function activate() as Void {
        if (index < _cards.size() - 1) {
            index++;
            openCard();
        } else if (!back()) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
    }

    //! Closing the last reveal of a finished collection leads to the ending, once.
    function back() as Boolean {
        var s = _game.state;
        if (!s.isComplete() || s.goldenSeen) {
            return false;
        }
        s.goldenSeen = true;
        _game.commit();
        var view = new GoldenHiveView(_game);
        WatchUi.switchToView(view, new PagerDelegate(view), WatchUi.SLIDE_IMMEDIATE);
        return true;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var card = _cards[index];
        var x = Ui.px(195);
        if (card.kind == RevealCard.HONEY) {
            Ui.large(dc, x, Ui.px(62), Ui.str(Rez.Strings.NewHoney), Ui.GOLD);
            drawJar(dc, x, Ui.px(172), GameData.HONEY_COLOR[card.id]);
            Ui.large(dc, x, Ui.px(272), Ui.str(GameData.HONEY_NAME[card.id]), Ui.TEXT);
            Ui.small(dc, x, Ui.px(304), Ui.str(GameData.GARDEN_NAME[card.id / HiveLogic.HONEY_PER_GARDEN]), Ui.DIM);
        } else if (card.kind == RevealCard.BEE) {
            Ui.large(dc, x, Ui.px(62), Ui.str(Rez.Strings.NewBee), Ui.GOLD);
            Ui.hexagon(dc, x, Ui.px(172), Ui.px(78), Ui.WALL[_game.state.hiveTheme]);
            Ui.hexagon(dc, x, Ui.px(172), Ui.px(70), Ui.EMPTY);
            var bee = _portrait;
            if (bee != null) {
                // Hop in: two bounces, then rest.
                var hop = frame < 8 ? [0, 10, 16, 10, 0, 6, 9, 5][frame] as Number : 0;
                dc.drawBitmap(x - 40, Ui.px(172) - 40 - hop, bee);
            }
            Ui.large(dc, x, Ui.px(272), Ui.str(GameData.BEE_NAME[card.id]), Ui.TEXT);
            Ui.small(dc, x, Ui.px(304), Ui.str(GameData.GARDEN_NAME[card.id / HiveLogic.BEES_PER_GARDEN]), Ui.DIM);
        } else {
            Ui.large(dc, x, Ui.px(62), Ui.str(Rez.Strings.Harvested), Ui.GOLD);
            drawJar(dc, x, Ui.px(172), Ui.GOLD);
            Ui.large(dc, x, Ui.px(272), "+" + card.drops, Ui.TEXT);
            Ui.small(dc, x, Ui.px(304), Ui.fmt(Rez.Strings.CellsDone, card.cells), Ui.DIM);
        }
        if (_cards.size() > 1) {
            Ui.dots(dc, Ui.px(338), _cards.size(), index);
        }
    }

    //! A drop falls, then the jar fills.
    private function drawJar(dc as Graphics.Dc, x as Number, y as Number, honey as Number) as Void {
        var w = Ui.px(56);
        var h = Ui.px(60);
        if (frame < 5) {
            Ui.drop(dc, x, y - Ui.px(84) + frame * Ui.px(16), Ui.px(11), honey);
        }
        Ui.ink(dc, 0xD8ECF2);
        dc.fillRoundedRectangle(x - w, y - h + Ui.px(12), 2 * w, 2 * h - Ui.px(12), Ui.px(14));
        Ui.ink(dc, Ui.EMPTY);
        dc.fillRoundedRectangle(x - w + Ui.px(5), y - h + Ui.px(17), 2 * w - Ui.px(10), 2 * h - Ui.px(22), Ui.px(10));
        var fill = frame < 4 ? 0 : (frame > 11 ? 8 : frame - 3);
        if (fill > 0) {
            var level = Ui.px(84) * fill / 8;
            Ui.ink(dc, honey);
            dc.fillRoundedRectangle(x - w + Ui.px(8), y + h - Ui.px(8) - level, 2 * w - Ui.px(16), level, Ui.px(8));
            Ui.ink(dc, 0xFFFFFF);
            dc.fillRectangle(x - w + Ui.px(14), y + h - level, Ui.px(4), level * 2 / 3);
        }
        if (frame >= 5) {
            Ui.ink(dc, Ui.WALL[_game.state.hiveTheme]);
            dc.fillRoundedRectangle(x - w + Ui.px(4), y - h - Ui.px(4), 2 * w - Ui.px(8), Ui.px(18), Ui.px(5));
        }
        if (frame > 9) {
            Ui.sparkle(dc, x + w + Ui.px(14), y - Ui.px(24), Ui.px(8));
            Ui.sparkle(dc, x - w - Ui.px(16), y + Ui.px(10), Ui.px(6));
        }
    }
}
