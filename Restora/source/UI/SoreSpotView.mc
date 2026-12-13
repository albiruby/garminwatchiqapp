import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Sore-spot picker: the exercise figure (natural style) with the chosen area
//! in the target-muscle red, turned around for areas behind the body.
//! UP / DOWN change the area, START opens the session built for it.
class SoreSpotView extends WatchUi.View {

    var region as Number = 0;
    hidden var _def = null;
    hidden var _fig as FigureRenderer = new FigureRenderer();

    function initialize() {
        View.initialize();
        load();
    }

    function sessionId() as String {
        return SoreMap.PREFIX + region.toString();
    }

    function move(d as Number) as Void {
        region = (region + d + SoreMap.REGION_COUNT) % SoreMap.REGION_COUNT;
        load();
        WatchUi.requestUpdate();
    }

    hidden function load() as Void {
        _def = SessionLibrary.planned(sessionId());
    }

    // 390-px grid, safe circle r170:
    //   48 icon / 64 SORE SPOT / body 92..260 (FigureRenderer.drawBodyMap) with
    //   UP / DOWN arrows at x +-120 / 282 area name / 310 "4 moves · 5 min"
    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Theme.WHITE, Theme.BG);
        dc.clear();
        var cx = Theme.cx(dc);
        Icons.draw(dc, Icons.TARGET, cx, Theme.px(dc, 48), Theme.px(dc, 20), Theme.GREEN);
        Theme.centerText(dc, Theme.px(dc, 64), Theme.label(), Theme.GREEN, Tr.s(Rez.Strings.SoreCaps));
        _fig.drawBodyMap(dc, cx, Theme.px(dc, FigureRenderer.BM_CY), dc.getHeight() / 390.0, region);
        Icons.draw(dc, Icons.UP, cx + Theme.px(dc, 112), Theme.px(dc, 150), Theme.px(dc, 12), Theme.SOFT);
        Icons.draw(dc, Icons.DOWN, cx + Theme.px(dc, 112), Theme.px(dc, 204), Theme.px(dc, 12), Theme.SOFT);
        Theme.text(dc, cx + Theme.px(dc, 112), Theme.px(dc, 166), Theme.label(), Theme.GREY,
            (region + 1).toString() + "/" + SoreMap.REGION_COUNT.toString(), Graphics.TEXT_JUSTIFY_CENTER);
        Theme.fitLine(dc, Theme.px(dc, 272), SoreMap.regionName(region), Theme.title(), Theme.body(), Theme.SAFE_PAGE, Theme.WHITE);
        if (_def != null) {
            var moves = _def[SessionLibrary.F_STEPS].size() - 1;   // first step is the settling breath
            Theme.centerText(dc, Theme.px(dc, 306), Theme.small(), Theme.GREY,
                Tr.f(Rez.Strings.SoreSub, [moves, RecordUtil.toMinutes(SessionLibrary.totalSeconds(_def))]));
        }
        Theme.startHint(dc);
    }
}

class SoreSpotDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view as SoreSpotView;

    function initialize(view as SoreSpotView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        SessionDetail.push(_view.sessionId());
        return true;
    }

    function onNextPage() as Boolean {
        _view.move(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.move(-1);
        return true;
    }

    function onSwipe(evt as WatchUi.SwipeEvent) as Boolean {
        var d = evt.getDirection();
        if (d == WatchUi.SWIPE_UP) {
            _view.move(1);
            return true;
        } else if (d == WatchUi.SWIPE_DOWN) {
            _view.move(-1);
            return true;
        }
        return false;
    }
}
