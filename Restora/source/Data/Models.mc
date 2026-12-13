import Toybox.Lang;

//! Shared constants for RESTORA content, sessions and history records.
//! History records are plain Dictionaries with short String keys so they can
//! be persisted with Application.Storage (Symbols are not storable).
module Models {

    // ---- Module / category ids -------------------------------------------
    const CAT_BREATHE = 0;
    const CAT_MIND = 1;
    const CAT_CIRCULATE = 2;
    const CAT_MOBILITY = 3;
    const CAT_SLEEP = 4;
    const CAT_RECOVER = 5;
    const CAT_WARMUP = 6;
    const CAT_PREHAB = 7;
    const CAT_TRAVEL = 8;
    const CAT_DRILLS = 9;
    const CAT_CORE = 10;
    const CAT_DESK = 11;
    const CAT_HIPS = 12;
    const CAT_MORNING = 13;
    const CAT_COUNT = 14;    // ids are stored in history records: append, never renumber

    // ---- Exercise instruction types (Session Engine) ----------------------
    const TYPE_BREATHING = 0;   // inhale / hold / exhale / pause phases
    const TYPE_HOLD = 1;        // hold a position for a duration
    const TYPE_REPETITION = 2;  // repeat a gentle movement for a duration
    const TYPE_ALTERNATING = 3; // left side then right side
    const TYPE_INTERVAL = 4;    // work / rest intervals
    const TYPE_REST = 5;        // relaxation / meditation period
    const TYPE_TRANSITION = 6;  // move between positions

    // ---- Exercise tags: what the time counts toward in analytics ----------
    const TAG_BREATH = "br";   // breathing practice
    const TAG_MIND = "mi";     // meditation / attention
    const TAG_ELEV = "el";     // leg elevation / restorative positioning
    const TAG_ANKLE = "an";    // ankle movement
    const TAG_MOVE = "mv";     // other gentle movement
    const TAG_STRETCH = "st";  // mobility / stretching
    const TAG_REST = "rs";     // relaxation / supported rest
    const TAG_TRANS = "tr";    // transitions
    const TAG_LEFT = "L";      // left-side seconds (alternating)
    const TAG_RIGHT = "R";     // right-side seconds (alternating)

    // ---- Session record status --------------------------------------------
    const STATUS_COMPLETED = 0;
    const STATUS_CANCELLED = 1;

    // ---- Session record keys ----------------------------------------------
    const K_ID = "id";       // session id (String)
    const K_CAT = "cat";     // category (Number)
    const K_START = "start"; // start, epoch seconds UTC (Number)
    const K_DUR = "dur";     // actual active seconds, excl. countdown/pause (Number)
    const K_PLAN = "plan";   // planned seconds (Number)
    const K_STATUS = "st";   // STATUS_* (Number)
    const K_DONE = "done";   // completed exercises (Number)
    const K_SKIP = "skip";   // skipped exercises (Number)
    const K_TOTAL = "tot";   // total exercises in session (Number)
    const K_CYCLES = "cyc";  // completed breathing cycles (Number)
    const K_TAGS = "t";      // Dictionary tag => seconds
    const K_HR_BEFORE = "hrB"; // optional, Garmin measured
    const K_HR_AFTER = "hrA";  // optional, Garmin measured
    const K_HR_AVG = "hrAv";   // optional, average of Garmin HR samples during the session
    const K_HR_MIN = "hrMn";   // optional, lowest Garmin HR sample during the session
    const K_HRV_START = "hvS"; // optional, RMSSD ms of the first 2 min (Garmin RR, RESTORA calc)
    const K_HRV_END = "hvE";   // optional, RMSSD ms of the last 2 min (Garmin RR, RESTORA calc)

    const SECONDS_PER_DAY = 86400;

    function categoryName(cat as Number) as String {
        var ids = [Rez.Strings.Cat0, Rez.Strings.Cat1, Rez.Strings.Cat2, Rez.Strings.Cat3, Rez.Strings.Cat4,
            Rez.Strings.Cat5, Rez.Strings.Cat6, Rez.Strings.Cat7, Rez.Strings.Cat8, Rez.Strings.Cat9,
            Rez.Strings.Cat10, Rez.Strings.Cat11, Rez.Strings.Cat12, Rez.Strings.Cat13];
        if (cat >= 0 && cat < ids.size()) {
            return Tr.s(ids[cat]);
        }
        return "?";
    }

    function categorySubtitle(cat as Number) as String {
        var ids = [Rez.Strings.CatSub0, Rez.Strings.CatSub1, Rez.Strings.CatSub2, Rez.Strings.CatSub3,
            Rez.Strings.CatSub4, Rez.Strings.CatSub5, Rez.Strings.CatSub6, Rez.Strings.CatSub7, Rez.Strings.CatSub8,
            Rez.Strings.CatSub9, Rez.Strings.CatSub10, Rez.Strings.CatSub11, Rez.Strings.CatSub12, Rez.Strings.CatSub13];
        if (cat >= 0 && cat < ids.size()) {
            return Tr.s(ids[cat]);
        }
        return "";
    }
}
