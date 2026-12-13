import Toybox.Lang;

//! Sore-spot map: pick a body area, get a short session built from the
//! moves whose figure works that area (target muscles from the motion
//! model). Gentle moves only: drills and strength holds are left out,
//! stretches come first, moves the user keeps skipping come last.
//! Session ids are "sore_<region>", resolved by SessionLibrary.get.
module SoreMap {

    const PREFIX = "sore_";
    const MAX_MOVES = 4;
    const REGION_COUNT = 9;

    //! Region masks over MuscleIndex bits, in picker order (head to feet).
    function masks() as Array {
        return [
            MuscleIndex.M_NECK,
            MuscleIndex.M_SHLD_N | MuscleIndex.M_CHEST | MuscleIndex.M_FARM_N,
            MuscleIndex.M_BACK,
            MuscleIndex.M_HIPF_N | MuscleIndex.M_HIPF_F | MuscleIndex.M_ADD_N | MuscleIndex.M_ADD_F,
            MuscleIndex.M_GLUTE_N | MuscleIndex.M_GLUTE_F,
            MuscleIndex.M_QUAD_N | MuscleIndex.M_QUAD_F,
            MuscleIndex.M_HAM_N | MuscleIndex.M_HAM_F,
            MuscleIndex.M_CALF_N | MuscleIndex.M_CALF_F,
            MuscleIndex.M_FOOT_N | MuscleIndex.M_TIB_N
        ];
    }

    function regionName(r as Number) as String {
        var ids = [Rez.Strings.Sore0, Rez.Strings.Sore1, Rez.Strings.Sore2, Rez.Strings.Sore3, Rez.Strings.Sore4,
            Rez.Strings.Sore5, Rez.Strings.Sore6, Rez.Strings.Sore7, Rez.Strings.Sore8];
        return Tr.s(ids[r]);
    }

    //! Not for a sore muscle: fast drills and loaded strength holds.
    function excluded() as Array {
        return ["a_skip", "b_skip", "straight_leg_bounds", "quick_feet", "strides", "high_knees", "butt_kicks",
            "ankle_bounce", "wall_sit", "reverse_lunge", "single_leg_balance", "plank", "side_plank",
            "hollow_hold", "dead_bug", "reverse_crunch", "walk_cool"];
    }

    function seconds(type as Number) as Number {
        return (type == Models.TYPE_ALTERNATING) ? 60 : 45;
    }

    //! Ordered move ids for a region. info: id -> [type, tag]; s: Adapt stats.
    function pick(r as Number, info as Dictionary, s as Dictionary) as Array {
        var mask = masks()[r];
        var all = MuscleIndex.all();
        var skip = excluded();
        var ranked = [[], [], [], []];   // stretch, other, avoided stretch, avoided other
        for (var i = 0; i < all.size(); i++) {
            var id = all[i][0];
            if ((all[i][1] & mask) == 0 || skip.indexOf(id) >= 0 || info.get(id) == null) {
                continue;
            }
            var k = Models.TAG_STRETCH.equals(info.get(id)[1]) ? 0 : 1;
            if (Adapt.avoided(s, id)) {
                k += 2;
            }
            ranked[k].add(id);
        }
        var out = [];
        for (var k = 0; k < ranked.size() && out.size() < MAX_MOVES; k++) {
            for (var j = 0; j < ranked[k].size() && out.size() < MAX_MOVES; j++) {
                out.add(ranked[k][j]);
            }
        }
        return out;
    }

    function regionOf(id) {
        if (id == null || !(id instanceof String) || id.length() <= PREFIX.length()
            || !id.substring(0, PREFIX.length()).equals(PREFIX)) {
            return null;
        }
        var r = id.substring(PREFIX.length(), id.length()).toNumber();
        return (r != null && r >= 0 && r < REGION_COUNT) ? r : null;
    }

    //! Session definition for "sore_<r>", or null.
    function session(id) {
        var r = regionOf(id);
        if (r == null) {
            return null;
        }
        var info = {};
        var all = MuscleIndex.all();
        for (var i = 0; i < all.size(); i++) {
            var ex = ExerciseLibrary.get(all[i][0]);
            if (ex != null) {
                info.put(all[i][0], [ex[ExerciseLibrary.F_TYPE], ex[ExerciseLibrary.F_TAG]]);
            }
        }
        var moves = pick(r, info, Adapt.stats());
        var steps = [["slowbreath", 60]];
        for (var i = 0; i < moves.size(); i++) {
            steps.add([moves[i], seconds(info.get(moves[i])[0])]);
        }
        return [Tr.f(Rez.Strings.SoreSession, [regionName(r)]), Models.CAT_RECOVER, steps,
            Tr.s(Rez.Strings.SoreDesc), SessionLibrary.safetyText(SessionLibrary.SAFETY_GENERAL)];
    }
}
