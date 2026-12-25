import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! SCR-04: lens upgrades, lens swap and Star Radar.
class ShopView extends ListView {
    private const RADAR_ROW = 5;
    private var _boughtRow as Number = 0;

    function initialize(game as Game) {
        ListView.initialize(game, Theme.str(Rez.Strings.Shop));
        _index = game.data.activeLensLevel - 1;
    }

    function rows() as Array<ListRow> {
        var list = [] as Array<ListRow>;
        var d = _game.data;
        for (var level = 1; level <= StepEconomy.MAX_LENS; level++) {
            var name = Lang.format(Theme.str(Rez.Strings.LensRow), [level]);
            var sub;
            var ready = true;
            if (level == d.activeLensLevel) {
                sub = Theme.str(Rez.Strings.InUse);
            } else if (level <= d.maxLensLevel) {
                sub = Theme.str(Rez.Strings.UseLens);
            } else if (level > d.maxLensLevel + 1) {
                sub = Lang.format(Theme.str(Rez.Strings.NeedLens), [level - 1]);
                ready = false;
            } else {
                sub = Lang.format(Theme.str(Rez.Strings.Price), [StepEconomy.lensPrice(level)]);
                ready = d.stardust >= StepEconomy.lensPrice(level);
            }
            list.add(new ListRow(level, name, sub, ready));
        }
        list.add(new ListRow(RADAR_ROW, Theme.str(Rez.Strings.Radar),
            Lang.format(Theme.str(Rez.Strings.RadarRow), [StepEconomy.RADAR_PRICE, d.radarCharges]),
            d.stardust >= StepEconomy.RADAR_PRICE));
        return list;
    }

    function move(step as Number) as Void {
        _boughtRow = 0;
        ListView.move(step);
    }

    function onRow(id as Number) as Void {
        var bought = false;
        if (id == RADAR_ROW) {
            bought = _game.buyRadar();
        } else if (id <= _game.data.maxLensLevel) {
            _game.useLens(id, Clock.today(), Clock.clearNow());
        } else {
            bought = _game.buyLens(id);
        }
        _boughtRow = bought ? id : 0;
        if (bought) {
            Haptics.pulse(_game.data.hapticEnabled, 60, 100);
        }
        refresh();
    }

    function drawFooter(dc as Dc, cx as Number) as Void {
        if (_boughtRow != 0) {
            Theme.text(dc, cx, 316, Theme.small(), Theme.str(Rez.Strings.Bought), Theme.GOLD);
        } else {
            var missing = missingStardust();
            if (missing > 0) {
                Theme.text(dc, cx, 316, Theme.small(), Lang.format(Theme.str(Rez.Strings.NeedMore), [missing]), Theme.MUTED);
            }
        }
        Theme.balance(dc, cx, 346, _game.data.stardust);
    }

    //! Stardust still needed for the highlighted row, 0 when it is not for sale or affordable.
    private function missingStardust() as Number {
        var level = _index + 1;
        var price = 0;
        if (level == RADAR_ROW) {
            price = StepEconomy.RADAR_PRICE;
        } else if (level == _game.data.maxLensLevel + 1) {
            price = StepEconomy.lensPrice(level);
        }
        return price > _game.data.stardust ? price - _game.data.stardust : 0;
    }
}
