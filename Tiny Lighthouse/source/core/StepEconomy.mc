import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Time;

//! BR-001: 500 steps bring a visitor, 100 steps earn a Sea Shell.
(:glance)
module StepEconomy {
    const STEPS_PER_VISITOR = 500;
    const STEPS_PER_SHELL = 100;

    //! Steps walked since the last sync. The counter restarts at midnight, so on a new
    //! date every step counts; a missing or shrinking counter never goes negative.
    function delta(steps as Number?, today as Number, lastDate as Number, lastSteps as Number) as Number {
        if (steps == null || steps < 0) { return 0; }
        if (today != lastDate) { return steps; }
        return steps > lastSteps ? steps - lastSteps : 0;
    }

    function visitors(delta as Number, carry as Number) as Number {
        return (delta + carry) / STEPS_PER_VISITOR;
    }

    function shells(delta as Number, carry as Number) as Number {
        return (delta + carry) / STEPS_PER_SHELL;
    }

    //! Local date as yyyymmdd.
    function today() as Number {
        var t = Time.Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return (t.year as Number) * 10000 + (t.month as Number) * 100 + (t.day as Number);
    }

    function currentSteps() as Number? {
        return ActivityMonitor.getInfo().steps;
    }
}
