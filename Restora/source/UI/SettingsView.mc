import Toybox.Lang;
import Toybox.WatchUi;

//! On-watch settings (same properties as the phone settings page).
//! Rows show their value on the right: On (green) / Off (grey) / 3 s.
module SettingsMenu {
    function build() as WatchUi.CustomMenu {
        var menu = MenuKit.newMenu(Tr.s(Rez.Strings.Settings), null, false);
        menu.addItem(toggle(:haptics, Rez.Strings.Haptics, Tr.s(Rez.Strings.HapticsSub), SettingsRepository.hapticsEnabled()));
        menu.addItem(toggle(:tones, Rez.Strings.Tones, Tr.s(Rez.Strings.TonesSub), SettingsRepository.tonesEnabled()));
        var cd = new RowItem(:countdown, Tr.s(Rez.Strings.Countdown), Tr.s(Rez.Strings.CountdownSub), RowItem.ICON_NONE,
            SettingsRepository.countdownSec().toString() + " s");
        cd.valueOn = true;
        menu.addItem(cd);
        menu.addItem(valueRow(:restSec, Rez.Strings.Rest, Rez.Strings.RestSub, secText(SettingsRepository.restSec())));
        menu.addItem(toggle(:autoAdvance, Rez.Strings.AutoNext, Tr.s(Rez.Strings.AutoNextSub), SettingsRepository.autoAdvance()));
        menu.addItem(toggle(:adaptive, Rez.Strings.Adaptive, Tr.s(Rez.Strings.AdaptiveSub), Adapt.enabled()));
        if (ActivityLogKit.supported()) {
            menu.addItem(toggle(:recordActivity, Rez.Strings.Connect, Tr.s(Rez.Strings.ConnectSub),
                SettingsRepository.recordActivity()));
        }
        menu.addItem(toggle(:hrSnapshot, Rez.Strings.HrHrv, Tr.f(Rez.Strings.HrHrvSub, [SensorAvailability.summary()]),
            SettingsRepository.hrSnapshot()));
        menu.addItem(toggle(:motion, Rez.Strings.Motion, Tr.s(Rez.Strings.MotionSub), MotionConfig.enabled()));
        menu.addItem(toggle(:reducedMotion, Rez.Strings.Reduced, Tr.s(Rez.Strings.ReducedSub), MotionConfig.reduced()));
        menu.addItem(toggle(:exerciseAnim, Rez.Strings.FigureGuide, Tr.s(Rez.Strings.FigureGuideSub),
            SettingsRepository.getBool("exerciseAnim", true)));
        menu.addItem(toggle(:breathingAnim, Rez.Strings.BreathPulse, Tr.s(Rez.Strings.BreathPulseSub),
            SettingsRepository.getBool("breathingAnim", true)));
        menu.addItem(toggle(:figXray, Rez.Strings.Xray, Tr.s(Rez.Strings.XraySub),
            SettingsRepository.figureXray()));
        var detail = new RowItem(:motionDetail, Tr.s(Rez.Strings.MotionDetail), Tr.s(Rez.Strings.MotionDetailSub),
            RowItem.ICON_NONE, detailName(MotionConfig.detail()));
        detail.valueOn = true;
        menu.addItem(detail);
        var p = SettingsRepository.customPattern();
        menu.addItem(valueRow(:cbIn, Rez.Strings.CustomIn, Rez.Strings.CustomBreathingSub, p[0].toString() + " s"));
        menu.addItem(valueRow(:cbHold, Rez.Strings.CustomHold, Rez.Strings.AfterInhale, p[1].toString() + " s"));
        menu.addItem(valueRow(:cbOut, Rez.Strings.CustomOut, Rez.Strings.CustomBreathingSub, p[2].toString() + " s"));
        menu.addItem(valueRow(:cbPause, Rez.Strings.CustomPause, Rez.Strings.AfterExhale, p[3].toString() + " s"));
        menu.addItem(valueRow(:cbMin, Rez.Strings.CustomLen, Rez.Strings.SessionMinutes,
            SettingsRepository.customMinutes().toString() + " min"));
        menu.addItem(new RowItem(:about, Tr.s(Rez.Strings.About), Tr.s(Rez.Strings.AboutSub), RowItem.ICON_NONE, null));
        return menu;
    }

    function toggle(id, name, sub as String, on as Boolean) as RowItem {
        var item = new RowItem(id, Tr.s(name), sub, RowItem.ICON_NONE, Tr.onOff(on));
        item.valueOn = on;
        return item;
    }

    function valueRow(id, name, sub, value as String) as RowItem {
        var item = new RowItem(id, Tr.s(name), Tr.s(sub), RowItem.ICON_NONE, value);
        item.valueOn = true;
        return item;
    }

    function secText(v as Number) as String {
        return (v == 0) ? Tr.s(Rez.Strings.Off) : v.toString() + " s";
    }

    //! Next value in a cycle (wraps to the first).
    function cycle(values as Array, cur as Number) as Number {
        for (var i = 0; i < values.size(); i++) {
            if (values[i] == cur) {
                return values[(i + 1) % values.size()];
            }
        }
        return values[0];
    }

    function detailName(d as Number) as String {
        return Tr.s((d == MotionConfig.DETAIL_LOW) ? Rez.Strings.Low : Rez.Strings.Std);
    }

    function keyFor(id) as String {
        if (id == :haptics) {
            return "haptics";
        } else if (id == :autoAdvance) {
            return "autoAdvance";
        } else if (id == :motion) {
            return "motion";
        } else if (id == :reducedMotion) {
            return "reducedMotion";
        } else if (id == :exerciseAnim) {
            return "exerciseAnim";
        } else if (id == :breathingAnim) {
            return "breathingAnim";
        } else if (id == :figXray) {
            return "figXray";
        } else if (id == :tones) {
            return "tones";
        } else if (id == :recordActivity) {
            return "recordActivity";
        } else if (id == :adaptive) {
            return "adaptive";
        }
        return "hrSnapshot";
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var row = item as RowItem;
        var id = item.getId();
        if (id == :about) {
            var view = new OnboardingView(0, false);
            WatchUi.pushView(view, new OnboardingDelegate(view), WatchUi.SLIDE_LEFT);
            return;
        } else if (id == :countdown) {
            var cur = SettingsRepository.countdownSec();
            var nextVal = (cur == 3) ? 5 : ((cur == 5) ? 10 : 3);
            SettingsRepository.set("countdown", nextVal);
            row.value = nextVal.toString() + " s";
        } else if (id == :restSec) {
            var r = SettingsMenu.cycle([0, 10, 15, 30], SettingsRepository.restSec());
            SettingsRepository.set("restSec", r);
            row.value = SettingsMenu.secText(r);
        } else if (id == :cbIn || id == :cbHold || id == :cbOut || id == :cbPause || id == :cbMin) {
            var key = (id == :cbIn) ? "cbIn" : ((id == :cbHold) ? "cbHold" : ((id == :cbOut) ? "cbOut"
                : ((id == :cbPause) ? "cbPause" : "cbMin")));
            var vals = (id == :cbIn) ? [3, 4, 5, 6, 7, 8] : ((id == :cbOut) ? [3, 4, 5, 6, 7, 8, 9, 10]
                : ((id == :cbMin) ? [3, 5, 10, 15] : [0, 1, 2, 3, 4, 5, 6, 7]));
            var dflt = (id == :cbIn) ? 4 : ((id == :cbOut) ? 6 : ((id == :cbMin) ? 5 : ((id == :cbHold) ? 2 : 0)));
            var v = SettingsMenu.cycle(vals, SettingsRepository.getNum(key, dflt));
            SettingsRepository.set(key, v);
            row.value = v.toString() + ((id == :cbMin) ? " min" : " s");
        } else if (id == :motionDetail) {
            var d = (MotionConfig.detail() == MotionConfig.DETAIL_LOW) ? MotionConfig.DETAIL_STANDARD : MotionConfig.DETAIL_LOW;
            SettingsRepository.set("motionDetail", d);
            row.value = SettingsMenu.detailName(d);
        } else {
            var on = !row.valueOn;
            SettingsRepository.set(SettingsMenu.keyFor(id), on);
            row.valueOn = on;
            row.value = Tr.onOff(on);
        }
        WatchUi.requestUpdate();
    }
}
